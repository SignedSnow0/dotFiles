#!/usr/bin/env bash

# Prompt for a sudo password via rofi when invoked as SUDO_ASKPASS.
function askpass() {
    rofi -dmenu -password -no-fixed-num-lines -p "Sudo password: "
}

# Grab all available .conf files (without the extension).
function get_configs() {
    # We use sudo here in case /etc/wireguard permissions are restricted.
    SUDO_ASKPASS=$0 sudo -A ls /etc/wireguard/ 2>/dev/null | grep '\.conf$' | sed 's/\.conf$//'
}

# List active WireGuard interfaces without needing root.
function get_ifaces() {
    ip -brief link show type wireguard 2>/dev/null | awk '{print $1}'
}

function json_status() {
    jq -cn \
        --arg text "$1" \
        --arg alt "$2" \
        --arg tooltip "$3" \
        --arg class "$4" \
        '{text: $text, alt: $alt, tooltip: $tooltip, class: $class}'
}

function toggle_wireguard() {
    local -a ifaces
    mapfile -t ifaces < <(get_ifaces)

    if ((${#ifaces[@]} > 0)); then
        # Disconnect every active interface.
        local iface
        for iface in "${ifaces[@]}"; do
            SUDO_ASKPASS=$0 sudo -A wg-quick down "$iface" >/dev/null 2>&1
        done
        SUDO_ASKPASS=$0 sudo -A resolvconf -u >/dev/null 2>&1
        json_status "" "disconnected" "Disconnected" "disconnected"
        return
    fi

    local configs
    configs=$(get_configs)

    if [[ -z "$configs" ]]; then
        # Ensure we can read the directory before deciding there are no configs.
        SUDO_ASKPASS=$0 sudo -A true 2>/dev/null
        configs=$(get_configs)
    fi

    if [[ -z "$configs" ]]; then
        json_status "No Configs" "disconnected" "No configs found in /etc/wireguard" "disconnected"
        return
    fi

    local selected
    selected=$(printf '%s\n' "$configs" | rofi -dmenu -p "Select WireGuard Config: ")

    if [[ -z "$selected" ]]; then
        json_status "" "disconnected" "Connection cancelled" "disconnected"
        return
    fi

    SUDO_ASKPASS=$0 sudo -A wg-quick up "$selected" >/dev/null 2>&1
    json_status "$selected" "connected" "Connected to $selected" "connected"
}

function status_wireguard() {
    local -a ifaces
    mapfile -t ifaces < <(get_ifaces)

    if ((${#ifaces[@]} == 0)); then
        json_status "" "disconnected" "Disconnected" "disconnected"
        return
    fi

    local joined
    printf -v joined '%s, ' "${ifaces[@]}"
    joined=${joined%, }
    json_status "$joined" "connected" "Connected to $joined" "connected"
}

case "$1" in
    -s | --status)
        status_wireguard
        ;;
    -t | --toggle)
        toggle_wireguard
        ;;
    *)
        askpass
        ;;
esac
