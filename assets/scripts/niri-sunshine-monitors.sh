#!/usr/bin/env bash
set -euo pipefail

export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-1}"
if [ -z "${NIRI_SOCKET:-}" ]; then
  NIRI_SOCKET="$(ls /run/user/"$(id -u)"/niri.*.sock 2>/dev/null | head -n1 || true)"
  export NIRI_SOCKET
fi

KEEP_MONITOR="Samsung Electric Company Odyssey G70B H1AK500000"

case "${1:-off}" in
  off)
    niri msg outputs | awk -F'"' -v keep="$KEEP_MONITOR" '
      /^Output "/ && $2 != keep {
        cmd = sprintf("niri msg output \"%s\" off", $2)
        system(cmd)
      }
    '
    systemctl --user stop hypridle
    systemctl --user stop quickshell
    swaync-client -dn
    ;;
  on)
    niri msg outputs | awk -F'"' '
      /^Output "/ {
        cmd = sprintf("niri msg output \"%s\" on", $2)
        system(cmd)
      }
    '
    systemctl --user start hypridle
    systemctl --user start quickshell
    swaync-client -df
    ;;
  *)
    echo "Usage: $0 {off|on}" >&2
    exit 1
    ;;
esac
