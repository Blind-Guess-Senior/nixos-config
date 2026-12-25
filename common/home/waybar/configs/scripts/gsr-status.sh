#!/usr/bin/env bash
set -u

last=""

emit() {
  local unit target out
  unit=$(systemctl --user list-units --state=active --plain --no-legend 'gsr-replay@*.service' | awk 'NR==1 {print $1}')
  if [ -n "$unit" ]; then
    target="${unit#gsr-replay@}"
    target="${target%.service}"
    out=$(printf '{"text":" %s","tooltip":"Replay 录制中 (%s)\\n左键: 保存回放\\n右键: 停止录制","class":"recording"}' "$target" "$target")
  else
    out='{"text":"","class":"stopped"}'
  fi

  if [ "$out" != "$last" ]; then
    printf '%s\n' "$out"
    last="$out"
  fi
}

exec 3< <(exec dbus-monitor --session --profile \
  "type='signal',sender='org.freedesktop.systemd1',interface='org.freedesktop.DBus.Properties',member='PropertiesChanged'")
mon_pid=$!
trap 'kill "$mon_pid" 2>/dev/null || true' EXIT
trap 'exit 0' INT TERM

emit

while IFS= read -r -u 3 line; do
  case "$line" in
    *"/org/freedesktop/systemd1/unit/gsr_2dreplay_40"*)
      while IFS= read -r -u 3 -t 0.05 _; do :; done
      emit
      ;;
  esac
done
