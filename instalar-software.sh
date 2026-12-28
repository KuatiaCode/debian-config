#!/usr/bin/env bash
# Instalador de software por grupos para Debian 13 (trixie) + Sway.
# Lista basada exclusivamente en el software instalado desde
# ~/.bash_history de Debian.
#
# Uso:
#   ./instalar-software.sh --list
#   ./instalar-software.sh --dry-run [grupo...]
#   ./instalar-software.sh [--all | grupo...]
#
# Ejemplos:
#   ./instalar-software.sh base
#   ./instalar-software.sh multimedia
#   sudo ./instalar-software.sh --all
#
# Solo instala paquetes de los repositorios Debian. Las aplicaciones externas
# o manuales que aparecen en el historial de Debian se listan en --help/--list.

set -euo pipefail

declare -A GRUPOS=(
  [base]="nala sudo flatpak git curl wget unzip fontconfig build-essential
    intel-microcode firmware-misc-nonfree firmware-iwlwifi firmware-realtek
    intel-media-va-driver mesa-va-drivers libva-wayland2 vainfo
    bluez bluez-tools ntfs-3g tlp network-manager
    sway swaybg swaylock swayidle xwayland wl-clipboard grim slurp brightnessctl
    mako-notifier fuzzel wlogout lxpolkit polkitd pkexec
    xdg-desktop-portal xdg-desktop-portal-wlr
    pipewire wireplumber pipewire-pulse pipewire-alsa pavucontrol
    gvfs-backends udisks2
    kitty pluma thunar thunar-archive-plugin xarchiver xz-utils file-roller
    fastfetch btop cava duf lsd tree bat vim htop neovim starship rustup
    nwg-look nwg-displays qt6ct qt5ct speedtest-cli"

  [multimedia]="mpv"
)

ORDEN=(base multimedia)

mostrar_ayuda() {
  cat <<'EOF'
Uso: ./instalar-software.sh [opciones] [grupo...]

Instala por grupos los paquetes usados en Debian 13 (trixie) según
~/.bash_history. Sin argumentos muestra esta ayuda.

Opciones:
  -l, --list       Muestra los grupos y sus paquetes
  -n, --dry-run    Muestra los comandos sin ejecutarlos
  -a, --all        Selecciona todos los grupos
  -h, --help       Muestra esta ayuda

Grupos:
  base             Entorno Sway/Wayland, terminal, escritorio y utilidades
  multimedia       mpv

Requiere sudo si no se ejecuta como root. Ejecuta primero --dry-run para revisar.

No incluidos (instalación externa o manual, según el historial de Debian):
  - Brave Origin y OnlyOffice: repositorios propios (apt install brave-origin,
    onlyoffice-desktopeditors).
  - VS Code, LocalSend y Discord: paquetes .deb oficiales.
  - Bitwarden y Stremio: Flatpak desde flathub.
  - Antigravity CLI (agy) y opencode: instaladores propios.
  - tldr: cargo install tlrc --locked.
EOF
}

listar() {
  for g in "${ORDEN[@]}"; do
    # shellcheck disable=SC2086
    set -- ${GRUPOS[$g]}
    printf '%-12s (%d): %s\n\n' "$g" "$#" "$*"
  done
}

if [[ $# -eq 0 ]]; then
  mostrar_ayuda
  exit 0
fi

seleccion=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) mostrar_ayuda; exit 0 ;;
    -l|--list) listar; exit 0 ;;
    -a|--all) seleccion+=("${ORDEN[@]}"); shift ;;
    -n|--dry-run) DRY_RUN=1; shift ;;
    -*) echo "Opción desconocida: $1" >&2; mostrar_ayuda >&2; exit 2 ;;
    *)
      if [[ -z "${GRUPOS[$1]+x}" ]]; then
        echo "Grupo desconocido: $1 (usa --list)" >&2
        exit 2
      fi
      seleccion+=("$1"); shift ;;
  esac
done

if [[ ${#seleccion[@]} -eq 0 ]]; then
  echo "Elige al menos un grupo o usa --all." >&2
  exit 2
fi

# Quitar duplicados conservando el orden
mapfile -t seleccion < <(printf '%s\n' "${seleccion[@]}" | awk '!visto[$0]++')

if [[ -z "${DRY_RUN:-}" ]]; then
  if ! command -v apt-get >/dev/null 2>&1; then
    echo "apt-get no está disponible." >&2
    exit 1
  fi
fi
if [[ $EUID -eq 0 ]]; then
  APT=(apt-get)
else
  APT=(sudo apt-get)
fi

ejecutar() {
  if [[ -n "${DRY_RUN:-}" ]]; then
    printf '[dry-run] '
    printf '%q ' "$@"
    echo
  else
    "$@"
  fi
}

echo "Grupos seleccionados: ${seleccion[*]}"
ejecutar "${APT[@]}" update
for g in "${seleccion[@]}"; do
  # shellcheck disable=SC2206
  paquetes=(${GRUPOS[$g]})
  echo
  echo "==> Instalando grupo '$g' (${#paquetes[@]} paquetes)"
  ejecutar "${APT[@]}" install -y "${paquetes[@]}"
done

echo
if [[ -n "${DRY_RUN:-}" ]]; then
  echo "Simulación terminada; no se instaló nada."
else
  echo "Instalación terminada. Revisa los avisos de apt y reinicia la sesión si actualizaste el kernel o gráficos."
fi
