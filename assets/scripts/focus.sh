#!/usr/bin/env bash
VAR_FILE="/tmp/focus.txt"

FOCUSED=$(niri msg --json focused-output | jq -r ".name")
MONITORS=$(niri msg --json outputs | jq -r '.[].name')

NOT_FOCUSED=$(echo "$MONITORS" | grep -v "$FOCUSED")

initialize() {
    if [[ ! -f "$VAR_FILE" ]]; then
        echo "1" >"$VAR_FILE"
    fi
    var=$(cat "$VAR_FILE")
}

mode_on() {
    # turn montiors off
    while IFS= read -r line; do
        niri msg output "$line" off
    done <<<"$NOT_FOCUSED"

    notify-send 'Focus' 'Activated Focus Mode' --icon=/home/armin/dotfiles/assets/pics/NixOS.png -e -t 1500
    # sleep so that the notification stays up
    sleep 1.5
    systemctl --user stop hypridle
    swaync-client --dnd-on
}

mode_off() {
    # turn monitors on again
    while IFS= read -r line; do
        niri msg output "$line" on
    done <<<"$NOT_FOCUSED"

    systemctl --user start hypridle
    swaync-client --dnd-off
    notify-send 'Focus' 'Deactivated Focus Mode' --icon=/home/armin/dotfiles/assets/pics/NixOS.png -e -t 1500
}

main() {
    initialize

    if [[ "$var" -eq "0" ]]; then
        mode_off
        echo "1" >"$VAR_FILE"
    elif [[ "$var" -eq "1" ]]; then
        mode_on
        echo "0" >"$VAR_FILE"
    fi
}

main "$@"
