#!/usr/bin/env bash
#
# QMK Lily58 helper GUI (Debian) — compile first, then (optionally) flash.
# Requires: zenity, qmk
#
# Usage: make executable and run (double-click if launched from a .desktop).
#

WORKDIR="/home/bodegafresh/git/qmk_firmware/keyboards/lily58/keymaps/bodegafresh_latam"
KEYBOARD="lily58"
KEYMAP="bodegafresh_latam"

# -------- helpers --------
need() {
  command -v "$1" >/dev/null 2>&1
}

alert() {
  zenity --error --width=500 --title="QMK Lily58 GUI" --text="$1"
}

info() {
  zenity --info --width=500 --title="QMK Lily58 GUI" --text="$1"
}

show_textfile() {
  # $1 = title, $2 = file
  zenity --width=900 --height=650 --title="$1" --text-info --filename="$2" --ok-label="Cerrar" --cancel-label="Cerrar"
}

run_and_capture() {
  # $1 = title (shown after), $2.. = command to run
  local title="$1"; shift
  local logfile
  logfile="$(mktemp)"
  {
    echo "== $(date '+%Y-%m-%d %H:%M:%S') =="
    echo "Dir: $WORKDIR"
    echo "Cmd: $*"
    echo "----------------------------------------"
    ( cd "$WORKDIR" && "$@" )
    echo "----------------------------------------"
    echo "Exit code: $?"
  } &> "$logfile"
  echo "$logfile"
}

# -------- checks --------
if ! need zenity; then
  echo "Falta 'zenity'. Instala con: sudo apt install -y zenity"
  exit 1
fi

if ! need qmk; then
  alert "Falta 'qmk'. Instala QMK (https://docs.qmk.fm/#/newbs_getting_started) o via apt si lo tienes empaquetado."
  exit 1
fi

if [ ! -d "$WORKDIR" ]; then
  alert "No existe el directorio de trabajo:\n$WORKDIR"
  exit 1
fi

# -------- flow --------
zenity --question --width=500 --title="QMK Lily58 GUI"       --text="¿Quieres COMPILAR el keymap '\n$KEYBOARD / $KEYMAP' ahora?"       --ok-label="Compilar" --cancel-label="Salir" || exit 0

# Clean (optional) — si falla, continuamos igualmente
CLEAN_LOG="$(run_and_capture "qmk clean" qmk clean)"
# No mostramos clean a menos que quieras debug: comentar la línea siguiente para ver el log
rm -f "$CLEAN_LOG"

# Compile
COMP_LOG="$(run_and_capture "Compilación QMK" qmk compile -kb "$KEYBOARD" -km "$KEYMAP")"

# Leer exit code real desde el log (última línea)
COMP_EXIT="$(tail -n1 "$COMP_LOG" | awk -F': ' '/Exit code:/ {print $2}')"
show_textfile "Resultado de la compilación" "$COMP_LOG"

if [ "$COMP_EXIT" != "0" ]; then
  alert "La compilación FALLÓ (exit $COMP_EXIT).\nRevisa el log mostrado. Corrige errores y vuelve a intentar."
  exit 1
fi

# Offer to flash
zenity --question --width=560 --title="QMK Lily58 GUI"       --text="✅ Compilación OK.\n\n¿Quieres FLASHEAR ahora?\n\nConsejo: Pon el teclado/mitad en modo bootloader (botón RESET) cuando se solicite."       --ok-label="Flashear" --cancel-label="Cancelar" || exit 0

FLASH_LOG="$(run_and_capture "Flasheo QMK" qmk flash -kb "$KEYBOARD" -km "$KEYMAP")"
show_textfile "Resultado del flasheo" "$FLASH_LOG"

info "Proceso terminado."
exit 0
