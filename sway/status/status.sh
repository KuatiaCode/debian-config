#!/bin/bash
# Genera los módulos de estado para i3blocks/swaybar.
# Uso: status.sh <modulo>
# i3blocks pasa BLOCK_BUTTON cuando se hace clic en el bloque.

export PATH="/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

MODULE="${1:-}"
BUTTON="${BLOCK_BUTTON:-}"

# Iconos Nerd Font (FiraCode Nerd Font Mono)
ICON_CLOCK=$''
ICON_CALENDAR=$'󰃭'
ICON_BAT_FULL=$'󰁹'
ICON_BAT_3=$'󰂀'
ICON_BAT_2=$'󰁾'
ICON_BAT_1=$'󰁻'
ICON_BAT_EMPTY=$'󰂃'
ICON_BOLT=$'󰂄'
ICON_CPU=$''
ICON_RAM=$''
ICON_WIFI=$'󰖩'
ICON_BT=$'󰂯'
ICON_VOL=$'󰕾'
ICON_MUTE=$'󰖁'
ICON_CLIP=$''
ICON_TEMP=$''
ICON_MUSIC=$'󰎇'
ICON_PLAY=$''
ICON_PAUSE=$'󰏤'
ICON_DISK=$''
ICON_KB=$'󰌌'
ICON_PRES=$'󰐨'

emit() {
    local text="$1"
    local color="${2:-}"
    if [ -n "$color" ]; then
        printf '%s\n\n%s\n' "$text" "$color"
    else
        printf '%s\n' "$text"
    fi
}

# Elige el reproductor MPRIS relevante (no el primero que aparezca: el
# altavoz Bluetooth via mpris-proxy suele estar Stopped y sin metadatos).
# Prefiere uno en Playing; si no, uno en Paused con metadatos.
# Salida: "<jugador>\t<estado>\t<artista - título>" o fallo si no hay ninguno.
select_media_player() {
    local p st meta
    for want in Playing Paused; do
        while IFS= read -r p; do
            [ -z "$p" ] && continue
            st=$(timeout 1 playerctl -p "$p" status 2>/dev/null) || continue
            [ "$st" = "$want" ] || continue
            meta=$(timeout 1 playerctl -p "$p" metadata --format '{{artist}} - {{title}}' 2>/dev/null) || continue
            meta=$(printf '%s' "$meta" | sed 's/^[[:space:]-]*//; s/[[:space:]]*$//')
            [ -z "$meta" ] && continue
            printf '%s\t%s\t%s\n' "$p" "$st" "$meta"
            return 0
        done < <(playerctl -l 2>/dev/null)
    done
    return 1
}

# Acciones al hacer clic. Se lanzan en segundo plano para no bloquear i3blocks.
case "${MODULE}:${BUTTON}" in
    cpu:1|ram:1)
        command -v kitty >/dev/null 2>&1 && setsid -f kitty -e btop >/dev/null 2>&1
        ;;
    wifi:1)
        # Panel Wi-Fi de GNOME: lista y permite cambiar de red (a diferencia
        # de nm-connection-editor, que solo edita conexiones existentes).
        if command -v gnome-control-center >/dev/null 2>&1; then
            setsid -f env XDG_CURRENT_DESKTOP=GNOME gnome-control-center wifi >/dev/null 2>&1
        elif command -v nm-connection-editor >/dev/null 2>&1; then
            setsid -f nm-connection-editor >/dev/null 2>&1
        elif command -v wpa_gui >/dev/null 2>&1; then
            setsid -f wpa_gui >/dev/null 2>&1
        fi
        ;;
    bluetooth:1)
        command -v blueman-manager >/dev/null 2>&1 && setsid -f blueman-manager >/dev/null 2>&1
        ;;
    keyboard:1)
        # Alterna el grupo XKB (US <-> latam) en todos los teclados.
        swaymsg input type:keyboard xkb_switch_layout next >/dev/null 2>&1
        ;;
    presentation:1)
        # Modo presentación: activa/desactiva el bloqueo automático.
        "$HOME/.local/bin/presentation" toggle >/dev/null 2>&1
        ;;
    volume:1)
        command -v pavucontrol >/dev/null 2>&1 && setsid -f pavucontrol >/dev/null 2>&1
        ;;
    clipboard:1)
        command -v nwg-clipman >/dev/null 2>&1 && setsid -f nwg-clipman >/dev/null 2>&1
        ;;
    media:1)
        if command -v playerctl >/dev/null 2>&1; then
            if selection=$(select_media_player); then
                IFS=$'\t' read -r mplayer _ _ <<< "$selection"
                playerctl -p "$mplayer" play-pause >/dev/null 2>&1
            fi
        fi
        ;;
    media:2)
        command -v playerctl >/dev/null 2>&1 && playerctl previous >/dev/null 2>&1
        ;;
    media:3)
        command -v playerctl >/dev/null 2>&1 && playerctl next >/dev/null 2>&1
        ;;
esac

case "$MODULE" in
    time)
        emit "$ICON_CLOCK $(date '+%H:%M')"
        ;;

    date)
        # "Miércoles, 9 de Diciembre"
        text=$(date '+%A, %-d de %B' | sed 's/^\(.\)/\U\1/; s/ de \(.\)/ de \U\1/')
        emit "$ICON_CALENDAR $text"
        ;;

    keyboard)
        # Distribución activa del teclado físico (US / LAT).
        layout=$(swaymsg -t get_inputs 2>/dev/null | python3 -c '
import json, sys
try:
    data = json.load(sys.stdin)
except Exception:
    sys.exit(0)
for dev in data:
    if dev.get("type") != "keyboard":
        continue
    name = (dev.get("name") or "").lower()
    if "keyboard" not in name:
        continue
    active = dev.get("xkb_active_layout_name") or ""
    if not active:
        continue
    low = active.lower()
    if "latin" in low or "latam" in low:
        print("LAT")
    elif "english (us)" in low:
        print("US")
    elif low.startswith("spanish"):
        print("ES")
    else:
        print(active.split("(")[0].strip()[:4].upper())
    break
' 2>/dev/null)
        [ -z "$layout" ] && layout="?"
        emit "$ICON_KB $layout"
        ;;

    presentation)
        # Modo presentación: ON = no se bloquea ni apaga la pantalla sola.
        flag="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/presentation-mode"
        if [ -f "$flag" ]; then
            emit "$ICON_PRES ON" "#fe8019"
        else
            emit "$ICON_PRES OFF" "#928374"
        fi
        ;;

    battery)
        capacity=$(cat /sys/class/power_supply/BAT1/capacity 2>/dev/null || echo 0)
        status=$(cat /sys/class/power_supply/BAT1/status 2>/dev/null || echo Unknown)

        if [ "$status" = "Charging" ]; then
            icon="$ICON_BOLT"
            color="#b8bb26"
        elif [ "$capacity" -ge 90 ]; then
            icon="$ICON_BAT_FULL"
            color="#b8bb26"
        elif [ "$capacity" -ge 70 ]; then
            icon="$ICON_BAT_3"
            color="#b8bb26"
        elif [ "$capacity" -ge 50 ]; then
            icon="$ICON_BAT_2"
            color="#fabd2f"
        elif [ "$capacity" -ge 25 ]; then
            icon="$ICON_BAT_1"
            color="#fabd2f"
        else
            icon="$ICON_BAT_EMPTY"
            color="#fb4934"
        fi

        emit "$icon ${capacity}%" "$color"
        ;;

    cpu)
        usage=$(vmstat 1 2 2>/dev/null | tail -1 | awk '{printf "%.0f", 100 - $15}')
        [ -z "$usage" ] && usage=0
        if [ "$usage" -ge 80 ]; then
            color="#fb4934"
        elif [ "$usage" -ge 60 ]; then
            color="#fabd2f"
        else
            color="#b8bb26"
        fi
        emit "$ICON_CPU CPU ${usage}%" "$color"
        ;;

    ram)
        usage=$(awk '/MemTotal/{t=$2} /MemAvailable/{a=$2} END{printf "%.0f", (t-a)/t*100}' /proc/meminfo)
        if [ "$usage" -ge 85 ]; then
            color="#fb4934"
        elif [ "$usage" -ge 70 ]; then
            color="#fabd2f"
        else
            color="#b8bb26"
        fi
        emit "$ICON_RAM RAM ${usage}%" "$color"
        ;;


    wifi)
        iface=$(/usr/sbin/iw dev 2>/dev/null | awk '/Interface/{print $2; exit}')
        if [ -n "$iface" ]; then
            link=$(/usr/sbin/iw dev "$iface" link 2>/dev/null)
            if printf '%s' "$link" | grep -q '^Connected'; then
                ssid=$(printf '%s\n' "$link" | awk -F': ' '/SSID/{print $2; exit}')
                signal=$(printf '%s\n' "$link" | awk -F': ' '/signal/{print $2; exit}')
                sig=${signal%% *}
                [ ${#ssid} -gt 18 ] && ssid="${ssid:0:17}…"
                if [ -n "$sig" ] && [ "$sig" -le -75 ] 2>/dev/null; then
                    color="#fb4934"
                elif [ -n "$sig" ] && [ "$sig" -le -65 ] 2>/dev/null; then
                    color="#fabd2f"
                else
                    color="#b8bb26"
                fi
                emit "$ICON_WIFI ${ssid} ${sig}dBm" "$color"
            else
                emit "$ICON_WIFI off" "#928374"
            fi
        else
            emit "$ICON_WIFI --" "#928374"
        fi
        ;;

    bluetooth)
        powered=$(bluetoothctl show 2>/dev/null | awk -F': ' '/Powered/{print $2; exit}')
        if [ "$powered" = "yes" ]; then
            connected=$(bluetoothctl devices Connected 2>/dev/null | wc -l)
            if [ "$connected" -gt 0 ]; then
                emit "$ICON_BT ON ($connected)" "#b8bb26"
            else
                emit "$ICON_BT ON" "#b8bb26"
            fi
        else
            emit "$ICON_BT OFF" "#928374"
        fi
        ;;

    volume)
        out=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)
        if printf '%s' "$out" | grep -q MUTED; then
            emit "$ICON_MUTE mute" "#fb4934"
        else
            vol=$(printf '%s' "$out" | awk '{print $2}')
            pct=$(awk -v v="$vol" 'BEGIN{printf "%.0f", v * 100}')
            emit "$ICON_VOL ${pct}%"
        fi
        ;;

    temperature)
        temp=$(sensors -u 2>/dev/null | awk '/_input:/{printf "%.0f", $2; exit}')
        if [ -z "$temp" ]; then
            emit "$ICON_TEMP --" "#928374"
        else
            if [ "$temp" -ge 80 ]; then
                color="#fb4934"
            elif [ "$temp" -ge 65 ]; then
                color="#fabd2f"
            else
                color="#b8bb26"
            fi
            emit "$ICON_TEMP ${temp}°C" "$color"
        fi
        ;;

#    swap)  # oculto: descomentar este bloque para volver a mostrarlo
#        read -r total free < <(awk '/SwapTotal/{t=$2} /SwapFree/{f=$2} END{print t, f}' /proc/meminfo)
#        if [ "${total:-0}" -eq 0 ]; then
#            emit "SWAP off" "#928374"
#        else
#            used=$(( (total - free) * 100 / total ))
#            color="#b8bb26"
#            [ "$used" -ge 70 ] && color="#fabd2f"
#            [ "$used" -ge 85 ] && color="#fb4934"
#            emit "SWAP ${used}%" "$color"
#        fi
#        ;;

#    clipboard)  # oculto: descomentar este bloque para volver a mostrarlo
#        entries=$(cliphist list 2>/dev/null | wc -l)
#        emit "$ICON_CLIP ${entries}"
#        ;;

    media)
        if command -v playerctl >/dev/null 2>&1 && selection=$(select_media_player); then
            IFS=$'\t' read -r mplayer mstatus meta <<< "$selection"
            [ ${#meta} -gt 28 ] && meta="${meta:0:27}…"
            if [ "$mstatus" = "Playing" ]; then
                icon="$ICON_PLAY"
            else
                icon="$ICON_PAUSE"
            fi
            emit "$icon $meta"
        else
            emit "$ICON_MUSIC --" "#928374"
        fi
        ;;

#    disk)  # oculto: descomentar este bloque para volver a mostrarlo
#        use=$(df --output=pcent / 2>/dev/null | tail -1 | tr -dc '0-9')
#        [ -z "$use" ] && use=0
#        if [ "$use" -ge 85 ]; then
#            color="#fb4934"
#        elif [ "$use" -ge 70 ]; then
#            color="#fabd2f"
#        else
#            color="#b8bb26"
#        fi
#        emit "$ICON_DISK / ${use}%" "$color"
#        ;;
esac
