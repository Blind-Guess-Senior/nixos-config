#!/usr/bin/env python3
import errno
import json
import os
import re
import ctypes as ffi
from pathlib import Path
import select
import signal
import sys
import subprocess
import time
import unicodedata

MAX_UNITS = 48.0
TICK = 0.28
LOOKAHEAD = 0.15
LRC_REFRESH_TICKS = 4
TS_RE = re.compile(r"\[(\d{1,3}):(\d{2})(?:[.:](\d{1,3}))?\]")
COPY_FILE = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "waybar-current-lyric")

def char_w(ch: str) -> float:
    if unicodedata.east_asian_width(ch) in ("W", "F"):
        return 1.75
    if ch in "ilIjftr.,:;!|' ":
        return 0.55
    if ch in "WMmwGOQD@#%&":
        return 1.30
    return 1.0

def str_w(s: str) -> float:
    return sum(char_w(c) for c in s)

def slice_units(s: str, start: int, max_units: float) -> str:
    n = len(s)
    res = []
    units = 0.0
    i = start
    while True:
        ch = s[i % n]
        w = char_w(ch)
        if units + w > max_units:
            break
        res.append(ch)
        units += w
        i += 1
    return "".join(res)

def parse_lrc(raw: str):
    by_ts = {}
    for line in raw.splitlines():
        matches = list(TS_RE.finditer(line))
        if not matches:
            continue
        lyric = TS_RE.sub("", line).strip()
        if not lyric:
            continue
        for m in matches:
            mins = int(m.group(1))
            secs = int(m.group(2))
            frac = float(f"0.{m.group(3)}") if m.group(3) else 0.0
            ts = mins * 60.0 + secs + frac
            if ts not in by_ts:
                by_ts[ts] = [lyric, ""]
            elif not by_ts[ts][1] and lyric != by_ts[ts][0]:
                by_ts[ts][1] = lyric
    return sorted((ts, v[0], v[1]) for ts, v in by_ts.items())


ORPHEUS_BUS = b"io.github.yucling.OpenOrpheus"
ORPHEUS_PATH = b"/io/github/yucling/OpenOrpheus/Lyrics"
ORPHEUS_IFACE = b"io.github.yucling.OpenOrpheus.Lyrics"


def parse_orpheus_lyrics(raw: str):
    try:
        data = json.loads(raw)
    except Exception:
        return []
    if not isinstance(data, dict):
        return []

    def line_text(item):
        if not isinstance(item, dict):
            return ""
        words = item.get("words")
        if isinstance(words, list):
            return "".join(str(w.get("text", "")) for w in words if isinstance(w, dict)).strip()
        return str(item.get("text", "")).strip()

    by_ts = {}
    for item in data.get("regular") or data.get("per-word") or []:
        if not isinstance(item, dict) or "start_time" not in item:
            continue
        text = line_text(item)
        if text:
            by_ts.setdefault(float(item["start_time"]) / 1000.0, [text, ""])

    if not by_ts:
        return []

    for item in data.get("translate") or data.get("translated") or []:
        if not isinstance(item, dict) or "start_time" not in item:
            continue
        text = line_text(item)
        if not text:
            continue
        ts = float(item["start_time"]) / 1000.0
        key = ts if ts in by_ts else min(by_ts, key=lambda k: abs(k - ts))
        if abs(key - ts) <= 0.25 and not by_ts[key][1] and text != by_ts[key][0]:
            by_ts[key][1] = text

    return sorted((ts, v[0], v[1]) for ts, v in by_ts.items())

OUTPUT = os.environ.get("WAYBAR_OUTPUT_NAME", "default")
RUNTIME = Path(os.environ["XDG_RUNTIME_DIR"])
# Waybar passes the output name to exec, but not to click or scroll commands.
PLAYER = RUNTIME / "waybar-media.player"
FIELDS = ("playerInstance", "playerName", "status", "mpris:length", "mpris:trackid",
          "title", "artist", "album", "xesam:asText")
FORMAT = "\x1f".join("{{" + field + "}}" for field in FIELDS) + "\x1e"
def duration(seconds):
    minutes, seconds = divmod(int(seconds), 60)
    if minutes >= 60:
        return f"{minutes // 60}:{minutes % 60:02}:{seconds:02}"
    return f"{minutes}:{seconds:02}"


def waybar_library(soname):
    # NixOS stores Waybar's shared libraries outside the system loader path.
    for line in Path(f"/proc/{os.getppid()}/maps").read_text().splitlines():
        if f"/lib/{soname}." in line:
            return ffi.CDLL(line.split()[-1])
    return ffi.CDLL(soname)


TRANSPORT_ERRS = frozenset((
    -errno.ECONNRESET,
    -errno.ENOTCONN,
    -errno.EPIPE,
    -errno.ESHUTDOWN,
    -errno.EBADF,
))


def dbus_readers():
    # playerctl --follow extrapolates position and may reset it on pause.
    # Open the session bus lazily on first use (avoiding idle auth timeout) and
    # reconnect automatically if the bus drops or fails before becoming ready.
    lib = waybar_library("libsystemd.so.0")

    open_user = lib.sd_bus_open_user
    open_user.argtypes = [ffi.c_void_p]
    open_user.restype = ffi.c_int

    set_timeout = lib.sd_bus_set_method_call_timeout
    set_timeout.argtypes = [ffi.c_void_p, ffi.c_uint64]
    set_timeout.restype = ffi.c_int

    is_open = lib.sd_bus_is_open
    is_open.argtypes = [ffi.c_void_p]
    is_open.restype = ffi.c_int

    is_ready = lib.sd_bus_is_ready
    is_ready.argtypes = [ffi.c_void_p]
    is_ready.restype = ffi.c_int

    close_bus = lib.sd_bus_flush_close_unref
    close_bus.argtypes = [ffi.c_void_p]
    close_bus.restype = ffi.c_void_p

    get = lib.sd_bus_get_property_trivial
    get.argtypes = [ffi.c_void_p, ffi.c_char_p, ffi.c_char_p, ffi.c_char_p,
                    ffi.c_char_p, ffi.c_void_p, ffi.c_char, ffi.c_void_p]
    get.restype = ffi.c_int

    new_call = lib.sd_bus_message_new_method_call
    new_call.argtypes = [ffi.c_void_p, ffi.c_void_p, ffi.c_char_p,
                         ffi.c_char_p, ffi.c_char_p, ffi.c_char_p]
    new_call.restype = ffi.c_int

    call_bus = lib.sd_bus_call
    call_bus.argtypes = [ffi.c_void_p, ffi.c_void_p, ffi.c_uint64,
                         ffi.c_void_p, ffi.c_void_p]
    call_bus.restype = ffi.c_int

    read_basic = lib.sd_bus_message_read_basic
    read_basic.argtypes = [ffi.c_void_p, ffi.c_char, ffi.c_void_p]
    read_basic.restype = ffi.c_int

    unref = lib.sd_bus_message_unref
    unref.argtypes = [ffi.c_void_p]
    unref.restype = ffi.c_void_p

    bus = ffi.c_void_p()

    def drop_bus():
        nonlocal bus
        if bus:
            close_bus(bus)
            bus = ffi.c_void_p()

    def ensure_bus():
        nonlocal bus
        if bus and is_open(bus) > 0:
            return bus
        drop_bus()
        new_bus = ffi.c_void_p()
        if open_user(ffi.byref(new_bus)) < 0:
            return None
        set_timeout(new_bus, ffi.c_uint64(250000))
        bus = new_bus
        return bus

    def check_health(result):
        if result in TRANSPORT_ERRS or (bus and (is_open(bus) <= 0 or is_ready(bus) <= 0)):
            drop_bus()
            return False
        return True

    def read_position(player):
        name = ("org.mpris.MediaPlayer2." + player).encode()
        value = ffi.c_int64()
        for _ in range(2):
            conn = ensure_bus()
            if not conn:
                return None
            result = get(conn, name, b"/org/mpris/MediaPlayer2",
                         b"org.mpris.MediaPlayer2.Player",
                         b"Position", None, b"x", ffi.byref(value))
            if result >= 0:
                return max(0, value.value) / 1e6
            if check_health(result):
                return None
        return None

    def read_orpheus_lyrics():
        for _ in range(2):
            conn = ensure_bus()
            if not conn:
                return ""
            req = ffi.c_void_p()
            reply = ffi.c_void_p()
            try:
                r = new_call(conn, ffi.byref(req), ORPHEUS_BUS, ORPHEUS_PATH,
                             ORPHEUS_IFACE, b"GetLyrics")
                if r < 0:
                    if check_health(r):
                        return ""
                    continue
                r = call_bus(conn, req, 0, None, ffi.byref(reply))
                if r < 0:
                    if check_health(r):
                        return ""
                    continue
                val = ffi.c_char_p()
                if read_basic(reply, b"s", ffi.byref(val)) < 0 or not val.value:
                    return ""
                return val.value.decode("utf-8", errors="replace")
            finally:
                if reply:
                    unref(reply)
                if req:
                    unref(req)
        return ""

    return read_position, read_orpheus_lyrics


def records(stream):
    # A blank line means the last player disappeared. LRC itself is multiline.
    buf = bytearray()
    while True:
        chunk = os.read(stream.fileno(), 65536)
        if not chunk:
            return
        buf.extend(chunk)
        latest = None
        while buf:
            if buf.startswith(b"\n"):
                del buf[:1]
                latest = []
                continue
            end = buf.find(b"\x1e\n")
            if end < 0:
                break
            latest = buf[:end].decode(errors="replace").split("\x1f", len(FIELDS) - 1)
            del buf[:end + 2]
        if latest is not None:
            yield latest


def channel(name):
    path = RUNTIME / f"waybar-media-{OUTPUT}.{name}.fifo"
    try:
        os.mkfifo(path, 0o600)
    except FileExistsError:
        if not path.is_fifo():
            raise
    return path


def write_copy_cache(text: str):
    try:
        with open(COPY_FILE, "w", encoding="utf-8") as f:
            f.write(text)
    except Exception:
        pass


def states(stream, channels, position):
    def send(name, text):
        os.write(channels[name], (text + "\n").encode())

    last_clock = last_icon = None
    for fields in records(stream):
        if len(fields) != len(FIELDS) or fields[2] == "Stopped" or not fields[5]:
            for name in channels:
                send(name, "")
            PLAYER.unlink(missing_ok=True)
            last_clock = last_icon = None
            yield None, ""
            continue

        instance, player, status, length, _, title, artist, album, raw = fields
        if not PLAYER.exists() or PLAYER.read_text() != instance:
            tmp = PLAYER.with_suffix(f".{os.getpid()}.tmp")
            tmp.write_text(instance)
            tmp.replace(PLAYER)
        icon = "▶" if status == "Playing" else "⏸"
        if last_icon is None:
            send("prev-icon", "")
            send("next-icon", "")
        if icon != last_icon:
            send("toggle", icon)
            last_icon = icon
        total = duration(int(length) / 1e6) if length.isdigit() else ""
        while True:
            seconds = position(instance)
            clock = duration(seconds) if seconds is not None else ""
            clock = (clock + "/" + total) if clock or total else ""
            if clock != last_clock:
                send("clock", clock)
                last_clock = clock
            yield (status, seconds or 0, title, artist, album, player, instance), raw
            if select.select([stream], [], [], 0)[0]:
                break


def display(updates, orpheus_lyrics):
    last_track = None
    last_raw_lrc = ""
    stale_raw_lrc = None
    lrc_lines = []
    last_display_src = ""
    last_copied_cache = None
    offset = 0
    tick_cnt = 0

    for state, raw in updates:
        if not state or state[0] == "Stopped" or not state[2]:
            last_track = None
            last_raw_lrc = ""
            stale_raw_lrc = None
            lrc_lines = []
            last_display_src = ""
            offset = 0
            tick_cnt = 0
            if last_copied_cache != "":
                write_copy_cache("")
                last_copied_cache = ""
            print(json.dumps({"text": "", "tooltip": "", "class": ["stopped"]}), flush=True)
            time.sleep(0.5)
            continue

        status, pos_sec, title, artist, album, player, instance = state
        track = (instance, title, artist)

        if track != last_track:
            last_track = track
            stale_raw_lrc = last_raw_lrc if last_raw_lrc else None
            lrc_lines = []
            last_display_src = ""
            offset = 0
            tick_cnt = 0

        if tick_cnt % LRC_REFRESH_TICKS == 0:
            use_orpheus = not raw.strip() and (
                "orpheus" in instance.lower() or "orpheus" in player.lower()
            )
            if use_orpheus:
                if not lrc_lines:
                    src_raw = orpheus_lyrics()
                    if src_raw and src_raw != stale_raw_lrc and src_raw != last_raw_lrc:
                        stale_raw_lrc = None
                        last_raw_lrc = src_raw
                        lrc_lines = parse_orpheus_lyrics(src_raw)
                        offset = 0
            elif raw != stale_raw_lrc and raw != last_raw_lrc:
                stale_raw_lrc = None
                last_raw_lrc = raw
                lrc_lines = parse_lrc(raw) if raw.strip() else []
                offset = 0
        tick_cnt += 1

        song_label = f"{title} - {artist}" if artist else title

        # 查找当前歌词；前奏/无歌词时回退显示歌名-歌手
        cur_idx = -1
        if lrc_lines:
            t = pos_sec + LOOKAHEAD
            for idx, (ts, _, _) in enumerate(lrc_lines):
                if ts <= t:
                    cur_idx = idx
                else:
                    break

        if cur_idx >= 0:
            _, lyric, trans = lrc_lines[cur_idx]
            display_src = lyric
        else:
            lyric, trans = "", ""
            display_src = song_label

        if display_src != last_display_src:
            last_display_src = display_src
            offset = 0

        # 把完整歌词（无歌词时为歌名）写入缓存文件，供左键一键复制
        if display_src != last_copied_cache:
            write_copy_cache(display_src)
            last_copied_cache = display_src

        if str_w(display_src) <= MAX_UNITS:
            shown = display_src
            cls = [status.lower()]
        else:
            loop_str = display_src + "   ·   "
            shown = slice_units(loop_str, offset, MAX_UNITS)
            if status == "Playing":
                offset = (offset + 1) % len(loop_str)
            cls = [status.lower(), "scrolling"]

        # tooltip 首行永远放歌名-歌手
        tip_lines = [song_label]
        if album:
            tip_lines.append(f"[{album}]")
        if lyric:
            tip_lines.append("")
            tip_lines.append(lyric)
            if trans:
                tip_lines.append(trans)
        tip_lines.append(f"\n({player} · {status})")

        print(
            json.dumps({
                "text": shown,
                "tooltip": "\n".join(tip_lines),
                "class": cls,
            }),
            flush=True,
        )
        time.sleep(TICK)


if __name__ == "__main__":
    labels = ("clock", "toggle", "prev-icon", "next-icon")
    if len(sys.argv) > 1:
        command = sys.argv[1]
        if command in labels:
            os.execlp("cat", "cat", str(channel(command)))
        if command in ("next", "previous", "play-pause"):
            try:
                player = PLAYER.read_text()
            except FileNotFoundError:
                sys.exit("Waybar: no active media player")
            os.execlp("playerctl", "playerctl", "--player", player, command)
    else:
        channels = {name: os.open(channel(name), os.O_RDWR | os.O_NONBLOCK) for name in labels}
        position, orpheus_lyrics = dbus_readers()
        with subprocess.Popen(["playerctl", "--follow", "metadata", "--format", FORMAT],
                              stdout=subprocess.PIPE) as proc:
            signal.signal(signal.SIGTERM, lambda *_: proc.terminate())
            try:
                display(states(proc.stdout, channels, position), orpheus_lyrics)
            finally:
                proc.terminate()
                for fd in channels.values():
                    os.close(fd)
                PLAYER.unlink(missing_ok=True)
