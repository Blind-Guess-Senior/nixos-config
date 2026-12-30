#!/usr/bin/env python3
"""Control CLI for local Fcitx5 + Qwen3-ASR voice input stack."""

from __future__ import annotations

import argparse
import datetime as dt
import json
import os
import subprocess
import sys
from pathlib import Path

SERVICES = ("qwen3-asr-server.service", "vinput-daemon.service")


def xdg_dir(env_var: str, fallback_rel: Path) -> Path:
    base = os.getenv(env_var, "").strip()
    return (Path(base) if base else Path.home() / fallback_rel) / "vinput"


def state_dir() -> Path:
    return xdg_dir("XDG_STATE_HOME", Path(".local/state"))


def cache_dir() -> Path:
    return xdg_dir("XDG_CACHE_HOME", Path(".cache"))


def history_file() -> Path:
    return state_dir() / "history.jsonl"


def failed_dir() -> Path:
    return cache_dir() / "failed"


def latest_failed_link() -> Path:
    return cache_dir() / "last-failed.wav"


def provider_script() -> Path:
    config_base = os.getenv("XDG_CONFIG_HOME", "").strip()
    root = Path(config_base) if config_base else Path.home() / ".config"
    return root / "vinput/providers/openai_batch.py"


def systemctl(*args: str, check: bool = True) -> subprocess.CompletedProcess[str]:
    return subprocess.run(["systemctl", "--user", *args], check=check, text=True)


def cmd_on(_: argparse.Namespace) -> int:
    systemctl("start", *SERVICES)
    print("Voice input: ON")
    return 0


def cmd_off(_: argparse.Namespace) -> int:
    systemctl("stop", *reversed(SERVICES))
    print("Voice input: OFF (VRAM released)")
    return 0


def cmd_toggle(args: argparse.Namespace) -> int:
    res = subprocess.run(
        ["systemctl", "--user", "is-active", "--quiet", SERVICES[0]],
        check=False,
    )
    return cmd_off(args) if res.returncode == 0 else cmd_on(args)


def cmd_status(_: argparse.Namespace) -> int:
    systemctl("status", "--no-pager", *SERVICES, check=False)
    return 0


def read_history_lines() -> list[dict[str, object]]:
    path = history_file()
    if not path.is_file():
        return []
    entries: list[dict[str, object]] = []
    for raw in path.read_text(encoding="utf-8").splitlines():
        raw = raw.strip()
        if not raw:
            continue
        try:
            item = json.loads(raw)
        except json.JSONDecodeError:
            continue
        if isinstance(item, dict):
            entries.append(item)
    return entries


def cmd_history(args: argparse.Namespace) -> int:
    entries = read_history_lines()
    if not entries:
        print(f"No transcript history yet ({history_file()}).", file=sys.stderr)
        return 0

    total = len(entries)
    if args.all or args.limit <= 0:
        subset = entries
        start_idx = 1
    else:
        subset = entries[-args.limit :]
        start_idx = max(1, total - len(subset) + 1)

    for idx, item in enumerate(subset, start=start_idx):
        ts = str(item.get("ts", ""))[:19].replace("T", " ")
        dur = item.get("duration_s")
        dur_str = f" ({dur}s)" if dur is not None else ""
        text = item.get("text") or ""
        print(f"[{idx}] {ts}{dur_str}\n{text}\n")
    return 0


def cmd_last(_: argparse.Namespace) -> int:
    entries = read_history_lines()
    if not entries:
        print("No transcript history yet.", file=sys.stderr)
        return 1
    print(entries[-1].get("text") or "")
    return 0


def cmd_failed(_: argparse.Namespace) -> int:
    fdir = failed_dir()
    files = sorted(fdir.glob("*.wav"), key=lambda p: p.stat().st_mtime) if fdir.is_dir() else []
    if not files:
        print(f"No failed recordings saved ({fdir}).")
        return 0

    for wav in files:
        st = wav.stat()
        mtime = dt.datetime.fromtimestamp(st.st_mtime).strftime("%Y-%m-%d %H:%M:%S")
        size_mib = st.st_size / (1024 * 1024)
        print(f"{mtime}  {size_mib:6.2f} MiB  {wav}")

    latest = latest_failed_link()
    if latest.is_symlink():
        print(f"Latest: {latest} -> {latest.resolve()}")
    return 0


def cmd_transcribe(args: argparse.Namespace) -> int:
    target = Path(args.file) if args.file else latest_failed_link()
    if not target.is_file():
        print(f"Audio file not found: {target}", file=sys.stderr)
        return 1

    env = os.environ.copy()
    env.setdefault("VINPUT_ASR_BASE_URL", "http://127.0.0.1:18080/v1")
    env.setdefault("VINPUT_ASR_API_KEY", "local")
    env.setdefault("VINPUT_ASR_MODEL", "Qwen3-ASR")

    res = subprocess.run(
        [sys.executable, str(provider_script()), str(target)],
        env=env,
        capture_output=True,
        text=True,
        check=False,
    )
    if res.returncode != 0:
        if res.stderr:
            sys.stderr.write(res.stderr)
        return res.returncode

    text = res.stdout.rstrip("\n")
    print(text)
    if args.copy:
        subprocess.run(["wl-copy"], input=text, text=True, check=True)
        print("(Copied to clipboard)", file=sys.stderr)
    return 0


def cmd_clean(args: argparse.Namespace) -> int:
    removed_files = 0
    removed_bytes = 0

    fdir = failed_dir()
    if fdir.is_dir():
        for wav in fdir.glob("*.wav"):
            try:
                removed_bytes += wav.stat().st_size
                wav.unlink()
                removed_files += 1
            except OSError as exc:
                print(f"Failed to remove {wav}: {exc}", file=sys.stderr)

    latest = latest_failed_link()
    if latest.is_symlink() or latest.exists():
        try:
            latest.unlink()
        except OSError:
            pass

    mib = removed_bytes / (1024 * 1024)
    print(f"Removed {removed_files} failed recording(s) ({mib:.2f} MiB).")

    if args.history:
        hfile = history_file()
        if hfile.exists():
            hfile.unlink()
            print(f"Removed transcript history ({hfile}).")
    return 0


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="vinputctl",
        description="Control local Fcitx5 + Qwen3-ASR voice input stack.",
    )
    sub = parser.add_subparsers(dest="command")

    p_on = sub.add_parser("on", aliases=["start"], help="Start ASR server and vinput daemon")
    p_on.set_defaults(func=cmd_on)

    p_off = sub.add_parser("off", aliases=["stop"], help="Stop services and release VRAM")
    p_off.set_defaults(func=cmd_off)

    p_toggle = sub.add_parser("toggle", help="Toggle voice input services on/off")
    p_toggle.set_defaults(func=cmd_toggle)

    p_status = sub.add_parser("status", aliases=["st"], help="Show service status")
    p_status.set_defaults(func=cmd_status)

    p_hist = sub.add_parser("history", aliases=["hist"], help="Show recent transcript history")
    p_hist.add_argument("limit", nargs="?", type=int, default=10, help="Number of entries (default: 10)")
    p_hist.add_argument("-a", "--all", action="store_true", help="Show all entries")
    p_hist.set_defaults(func=cmd_history)

    p_last = sub.add_parser("last", help="Print latest transcript text only")
    p_last.set_defaults(func=cmd_last)

    p_failed = sub.add_parser("failed", help="List saved failed recordings")
    p_failed.set_defaults(func=cmd_failed)

    p_tr = sub.add_parser("transcribe", aliases=["tr"], help="Transcribe an audio file")
    p_tr.add_argument("file", nargs="?", help="Audio file path (default: last-failed.wav)")
    p_tr.add_argument("-c", "--copy", action="store_true", help="Copy result to clipboard")
    p_tr.set_defaults(func=cmd_transcribe)

    p_clean = sub.add_parser("clean", help="Clean saved failed recordings")
    p_clean.add_argument("--history", action="store_true", help="Also remove transcript history")
    p_clean.set_defaults(func=cmd_clean)

    return parser


def main() -> int:
    parser = build_parser()
    args = parser.parse_args()
    if not hasattr(args, "func"):
        return cmd_status(args)
    try:
        return args.func(args)
    except subprocess.CalledProcessError as exc:
        return exc.returncode


if __name__ == "__main__":
    sys.exit(main())
