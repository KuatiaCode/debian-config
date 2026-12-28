# debian-config

Configuraciones y scripts propios del escritorio Debian (Sway, Gruvbox, aplicaciones ligeras).

Cada herramienta o software tiene su propio directorio en la raíz del repo. Dentro de
cada uno se copia el contenido de su configuración (normalmente el contenido de
`~/.config/<herramienta>/`), no la carpeta `.config` completa ni perfiles enormes de
aplicaciones.

## Estructura actual

| Directorio | Origen en el sistema | Contenido / notas |
|---|---|---|
| `applications/` | `~/.local/share/applications/` | Lanzadores propios: `scrcpy.desktop`, `zen.desktop`, `org.gnome.Settings.desktop` |
| `btop/` | `~/.config/btop/` | `btop.conf` y `themes/` (sin `btop.log`) |
| `cava/` | `~/.config/cava/` | `config` y `shaders/` |
| `dconf/` | `~/.config/dconf/` | `user` |
| `fastfetch/` | `~/.config/fastfetch/` | `config.jsonc` |
| `foot/` | `~/.config/foot/` | `foot.ini`: equivalente a kitty (Gruvbox Dark Hard, FiraCode, transparencia, cursor bloque, portapapeles) |
| `fuzzel/` | `~/.config/fuzzel/` | `fuzzel.ini` |
| `gammastep/` | `~/.config/gammastep/` | `config.ini` con tono cálido fijo 3500 K, sin coordenadas |
| `gtk/` | `~/.config/gtk-3.0/` + `~/.gtkrc-2.0` + `~/.gtk-bookmarks` | Ajustes GTK y bookmarks |
| `i3blocks/` | `~/.config/i3blocks/` | `config` |
| `kitty/` | `~/.config/kitty/` | `kitty.conf`, `current-theme.conf` |
| `local-bin/` | `~/.local/bin/` | Solo scripts propios: `battery-notify`, `clip-pick`, `clip-del`, `idle-action`, `lock`, `presentation`, `screenshot` |
| `mako/` | `~/.config/mako/` | `config` |
| `mpv/` | `~/.config/mpv/` | `mpv.conf`: Gruvbox Dark Hard, Wayland/VAAPI, subtítulos es/en |
| `nvim/` | `~/.config/nvim/` | Configuración LazyVim |
| `nwg-look/` | `~/.config/nwg-look/` | `config` |
| `pavucontrol/` | `~/.config/pavucontrol.ini` | Preferencias de pavucontrol |
| `pluma/` | `~/.config/pluma/` | `accels` |
| `shell/` | `~/.bashrc`, `~/.profile` | Configuración del shell |
| `starship/` | `~/.config/starship.toml` | Prompt de Starship |
| `sway/` | `~/.config/sway/` | `config`, `config.backup`, `outputs`, `workspaces`, `status/status.sh` |
| `swayidle/` | `~/.config/swayidle/` | `config` |
| `swayimg/` | `~/.config/swayimg/` | `config` |
| `swaylock/` | `~/.config/swaylock/` | `config` |
| `swaylock-effects/` | `~/.config/swaylock-effects/` | `config` |
| `systemd/` | `~/.config/systemd/user/` | Enlaces de máscara de PulseAudio (`pulseaudio.service` y `.socket` -> `/dev/null`) |
| `thunar/` | `~/.config/Thunar/` | `accels.scm`, `uca.xml` |
| `wlogout/` | `~/.config/wlogout/` | `layout`, `style.css` |
| `xarchiver/` | `~/.config/xarchiver/` | `xarchiverrc` |
| `xdg/` | `~/.config/mimeapps.list`, `user-dirs.dirs`, `user-dirs.locale` | MIME y carpetas XDG en español |
| `xfce4/` | `~/.config/xfce4/` | `helpers.rc` y ajustes xfconf de Thunar |
| `xsettingsd/` | `~/.config/xsettingsd/` | `xsettingsd.conf` |
| `zathura/` | `~/.config/zathura/` | `zathurarc` |

## Instalación de software

`instalar-software.sh` (en la raíz del repo) instala por grupos paquetes de los
repositorios Debian 13 usados en Debian según `~/.bash_history`. Incluye `mpv`
en el grupo `multimedia`:

```bash
cd ~/Documentos/debian-config

./instalar-software.sh --list                 # ver grupos y paquetes
./instalar-software.sh --dry-run --all        # simular sin instalar
./instalar-software.sh multimedia             # instalar solo un grupo
./instalar-software.sh base multimedia        # varios grupos
./instalar-software.sh --all                  # todos los grupos
```

Grupos: `base` (Sway/Wayland, terminal, escritorio y utilidades según el
historial de Debian) y `multimedia` (`mpv`).
Las apps externas o manuales del historial de Debian (Brave Origin, OnlyOffice,
VS Code, LocalSend, Discord, Bitwarden, Stremio, Antigravity CLI, opencode y
tldr) no se instalan desde este script; se listan en
`./instalar-software.sh --help`.

Configuración de mpv: `mpv/mpv.conf` se restaura en `~/.config/mpv/mpv.conf`.
Usa salida GPU con `hwdec=auto-safe` (VAAPI en Intel), OSD/subtítulos con
FiraCode Nerd Font Mono y paleta Gruvbox Dark Hard, y prefiere audio y
subtítulos en español antes que en inglés.

## Cómo copiar una herramienta nueva

Desde la raíz del repo (`~/Documentos/debian-config`):

```bash
cd ~/Documentos/debian-config

# Directorio completo de configuración
mkdir -p nombre-herramienta
cp -a ~/.config/nombre-herramienta/. nombre-herramienta/
```

El `/.` al final es importante: copia también archivos ocultos y evita que quede un
subdirectorio anidado (`nombre-herramienta/nombre-herramienta/`).

Para archivos sueltos o casos especiales:

```bash
# Un archivo suelto dentro de una carpeta de herramienta
mkdir -p pavucontrol
cp -a ~/.config/pavucontrol.ini pavucontrol/

# Scripts propios (solo scripts, sin binarios ni symlinks)
mkdir -p local-bin
cp -a ~/.local/bin/mi-script local-bin/

# Lanzadores .desktop
mkdir -p applications
cp -a ~/.local/share/applications/mi-app.desktop applications/
```

Usa siempre `cp -a` para conservar permisos (especialmente en `local-bin/`), enlaces y
fechas. Si la herramienta no encaja en un directorio existente, crea uno nuevo con su
nombre en minúsculas y añádelo a la tabla de arriba.

## Qué NO copiar sin revisar

Antes de `git add`/`git commit`, excluye o sanitiza:

- **Cachés, logs e historial**: `.cache/`, `*.log`, `btop.log`, `Cache/`, `GPUCache/`,
  `History`, `Session Storage`, `Local Storage` de navegadores, `*.tmp`.
- **Perfiles grandes de aplicaciones**: `BraveSoftware/`, `discord/`, `Code/`, `zen/`,
  `net.imput.helium/`, `Antigravity/`, `onlyoffice/`, `opencode/`, `~/.var/app/` completos.
  Si hace falta conservar bookmarks o preferencias, copia archivos concretos y con
  criterio, nunca la carpeta entera.
- **Credenciales y secretos**: `~/.ssh/`, `~/.gnupg/`, tokens, contraseñas, cookies,
  sesiones, archivos de configuración de clientes de nube, WiFi de NetworkManager,
  `.bash_history`, claves privadas o archivos `.env`.
- **Datos personales o ubicación**: coordenadas (como las que tenía `gammastep/config.ini`),
  rutas personales si no quieres exponerlas, bookmarks privados, correo, contactos.
- **Binarios pesados y enlaces externos**: `agy`, `uv`, `swaylock-effects`, binarios de
  `~/.local/opt`, instaladores `.deb`/`.AppImage`/tarballs. Se reinstalan o se documentan
  aparte; no se versionan aquí.

Si dudas de un archivo, `git status` y `git diff` antes de confirmar:

```bash
cd ~/Documentos/debian-config
git status --short
git diff --stat
```

## Cómo verificar la copia

Para comparar una herramienta con su origen:

```bash
diff -ru ~/.config/kitty kitty/ | head
diff -ru ~/.config/sway sway/ | head
```

En `local-bin/` comprueba los permisos:

```bash
ls -l local-bin/
```

## Cómo restaurar

Haz primero una copia de seguridad de la configuración actual:

```bash
cp -a ~/.config/kitty ~/.config/kitty.bak-$(date +%F)
mkdir -p ~/.config/kitty
cp -a kitty/. ~/.config/kitty/
```

Casos que no van a `~/.config/<herramienta>/`:

| Carpeta del repo | Destino |
|---|---|
| `shell/.bashrc`, `shell/.profile` | `~/.bashrc`, `~/.profile` |
| `gtk/` | `~/.config/gtk-3.0/` (settings/bookmarks) y `~/.gtkrc-2.0`, `~/.gtk-bookmarks` en `~` |
| `xdg/mimeapps.list`, `xdg/user-dirs.*` | `~/.config/` |
| `pavucontrol/pavucontrol.ini` | `~/.config/pavucontrol.ini` |
| `starship/starship.toml` | `~/.config/starship.toml` |
| `local-bin/*` | `~/.local/bin/` (conservar `chmod +x`) |
| `applications/*.desktop` | `~/.local/share/applications/` |
| `systemd/user/` | `~/.config/systemd/user/` y luego `systemctl --user daemon-reload` |

Para recargar según la herramienta:

```bash
swaymsg reload                 # Sway
makoctl reload                 # Mako
systemctl --user daemon-reload # systemd de usuario
```

El resto (kitty, foot, nvim, btop, fastfetch, etc.) se aplica al abrir una instancia nueva o
reiniciar la aplicación. En `gammastep/config.ini` de este repo el tono queda fijo en
3500 K y sin coordenadas: no necesita proveedor de ubicación ni cambios por horario.

## Flujo recomendado para actualizar el repo

1. Copiar la configuración modificada desde `~/.config/...` a su carpeta del repo con `cp -a`.
2. Revisar que no se hayan colado cachés, logs, credenciales o datos personales.
3. Comparar con `diff -ru` y revisar `git status` / `git diff`.
4. Hacer `git add`, `git commit` y, si corresponde, `git push` tras revisar que el repo
   pueda ser público sin filtrar información sensible.

Este repo guarda configuraciones, scripts propios y la lista de instalación
(`instalar-software.sh`); no guarda binarios, instaladores ni las herramientas
completas. Las versiones y decisiones de instalación se documentan en
`~/Documentos/ia/resumen-agy.txt`, `~/Documentos/ia/comparativa-software-mint-debian.txt`
y `AGENTS.md`.
