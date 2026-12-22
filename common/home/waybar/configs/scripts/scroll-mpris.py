#!/usr/bin/env python3
import json
import os
import re
import select
import signal
import subprocess
import time
import unicodedata

MAX_UNITS = 48.0
TICK = 0.28
LOOKAHEAD = 0.15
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

def write_copy_cache(text: str):
    try:
        with open(COPY_FILE, "w", encoding="utf-8") as f:
            f.write(text)
    except OSError:
        pass

# playerctl follows MPRIS signals and interpolates position locally. Lyrics
# can span many lines, so delimit the complete record before decoding it.
FIELDS = ("status", "position", "title", "artist", "album", "playerName", "xesam:asText")
FORMAT = "\x1f".join("{{" + field + "}}" for field in FIELDS) + "\x1e"


def events(stream):
    pending = b""
    record = bytearray()
    delay = None
    while True:
        if not select.select([stream], [], [], delay)[0]:
            delay = yield None
            continue
        chunk = os.read(stream.fileno(), 65536)
        if not chunk:
            return
        pending += chunk
        *lines, pending = pending.split(b"\n")
        for line in lines:
            if not record and not line:
                delay = yield []
            elif line.endswith(b"\x1e"):
                record.extend(line[:-1])
                delay = yield record.decode(errors="replace").split("\x1f", 6)
                record.clear()
            else:
                record.extend(line + b"\n")


def follow(stream):
    last_track = last_raw_lrc = stale_raw_lrc = None
    last_output = last_copied_cache = None
    offset = 0
    lrc_lines = []
    updates = events(stream)
    delay = None
    while True:
        try:
            state = updates.send(delay)
        except StopIteration:
            return
        delay = None
        if state is not None:
            if len(state) != 7 or state[0] == "Stopped" or not state[2]:
                last_track = last_raw_lrc = stale_raw_lrc = None
                lrc_lines = []
                if last_copied_cache != "":
                    write_copy_cache("")
                    last_copied_cache = ""
                last_output = None
                print(json.dumps({"text": "", "tooltip": "", "class": ["stopped"]}), flush=True)
                continue
            status, pos_us, title, artist, album, player, raw = state
            position = int(pos_us) / 1e6 if pos_us.isdigit() else 0
            updated = time.monotonic()
            track = (player, title, artist, album)
            if track != last_track:
                stale_raw_lrc = last_raw_lrc if last_track and last_track[0] == player else None
                last_track = track
                last_raw_lrc = None
                lrc_lines = []
                offset = 0
            if raw != stale_raw_lrc and raw != last_raw_lrc:
                stale_raw_lrc = None
                last_raw_lrc = raw
                lrc_lines = parse_lrc(raw)
        pos_sec = position
        if status == "Playing":
            pos_sec += time.monotonic() - updated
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

        # 把完整歌词（无歌词时为歌名）写入缓存文件，供左键一键复制
        if display_src != last_copied_cache:
            offset = 0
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

        output = {"text": shown, "tooltip": "\n".join(tip_lines), "class": cls}
        if output != last_output:
            print(json.dumps(output), flush=True)
            last_output = output
        if status == "Playing":
            if "scrolling" in cls:
                delay = TICK
            if cur_idx + 1 < len(lrc_lines):
                until_next = lrc_lines[cur_idx + 1][0] - pos_sec - LOOKAHEAD
                delay = min(delay or float("inf"), max(0.001, until_next))


if __name__ == "__main__":
    write_copy_cache("")
    print('{"text": ""}', flush=True)
    with subprocess.Popen(["playerctl", "--follow", "metadata", "--format", FORMAT],
                          stdout=subprocess.PIPE) as player:
        signal.signal(signal.SIGTERM, lambda *_: player.terminate())
        try:
            follow(player.stdout)
        finally:
            player.terminate()
