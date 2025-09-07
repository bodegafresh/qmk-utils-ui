#!/usr/bin/env bash
# QMK Lily58 Assistant v3 — fixes selection parsing (uses --separator="|")
# Compile, then flash LEFT/RIGHT separately, with persistent log window.

set -u

APP_TITLE="QMK Lily58 Assistant v3"
WORKDIR="/home/bodegafresh/git/qmk_firmware/keyboards/lily58/keymaps/bodegafresh_latam"
KEYBOARD="lily58"
KEYMAP="bodegafresh_latam"

LOGFILE="$(mktemp -t qmk_l58v3_log.XXXXXX)"
trap 'rm -f "$LOGFILE"' EXIT

need() { command -v "$1" >/dev/null 2>&1; }
say_info() { yad --title="$APP_TITLE" --image=dialog-information --button=OK:0 --text="$1" >/dev/null; }
say_err()  { yad --title="$APP_TITLE" --image=dialog-error --button=OK:0 --text="$1" >/dev/null; }
ask_ok()   { yad --title="$APP_TITLE" --image=dialog-question --button=OK:0 --button=Cancelar:1 --text="$1"; return $?; }

logstamp() {
  {
    echo
    echo "==================== $(date '+%Y-%m-%d %H:%M:%S') ===================="
    echo "$*"
    echo "------------------------------------------------------------"
  } >>"$LOGFILE"
}

run_in_workdir() { ( cd "$WORKDIR" && "$@" ); }

run_and_log() {
  logstamp "CMD: $*"
  if command -v stdbuf >/dev/null 2>&1; then
    run_in_workdir stdbuf -oL -eL "$@" >>"$LOGFILE" 2>&1
  else
    run_in_workdir "$@" >>"$LOGFILE" 2>&1
  fi
  printf "Exit code: %s\n" "$?" >>"$LOGFILE"
}

ensure_env() {
  need yad || { echo "Falta 'yad'. Instala con: sudo apt install -y yad"; exit 1; }
  need qmk || { say_err "Falta 'qmk' en PATH. Instala/Configura QMK CLI."; exit 1; }
  [ -d "$WORKDIR" ] || { say_err "No existe el directorio de trabajo:\n$WORKDIR"; exit 1; }
}

start_log_window() {
  yad --title="$APP_TITLE — Log" --text="Log en: $LOGFILE"           --text-info --tail --fore=monospace --wrap --width=960 --height=640           --filename="$LOGFILE" &
  LOG_PID=$!
}

S_COMPILE="❌ Sin compilar"
S_L="⏸ Esperando"
S_R="⏸ Esperando"

status_html() {
  cat <<EOF
<b>Directorio</b>: <tt>$WORKDIR</tt>
<b>Keyboard / Keymap</b>: <tt>$KEYBOARD / $KEYMAP</tt>

<b>Estado</b>:
  • Compilación: $S_COMPILE
  • Flash IZQ:   $S_L
  • Flash DER:   $S_R

<i>Consejo</i>: Conecta una sola mitad a la vez y usa RESET para modo bootloader cuando QMK lo pida.
EOF
}

do_compile() {
  logstamp "qmk clean"
  run_and_log qmk clean

  logstamp "qmk compile -kb $KEYBOARD -km $KEYMAP"
  run_and_log qmk compile -kb "$KEYBOARD" -km "$KEYMAP"
  if tail -n1 "$LOGFILE" | grep -q "Exit code: 0"; then
    S_COMPILE="✅ OK"
    say_info "Compilación OK. Puedes proceder a flashear cada mitad."
  else
    S_COMPILE="❌ Error"
    say_err "Compilación FALLÓ. Revisa la ventana de LOG."
  fi
}

do_flash_half() {
  local side="$1"      # IZQ | DER
  local label="MITAD $side"
  ask_ok "Vas a flashear la <b>$label</b>.\n\n1) Conecta SOLO esa mitad por USB.\n2) Prepárate para ponerla en <b>modo bootloader</b> (RESET).\n\n¿Listo?"
  if [ $? -ne 0 ]; then return 0; fi

  logstamp "qmk flash -kb $KEYBOARD -km $KEYMAP  (# $label)"
  run_and_log qmk flash -kb "$KEYBOARD" -km "$KEYMAP"
  if tail -n1 "$LOGFILE" | grep -q "Exit code: 0"; then
    if [ "$side" = "IZQ" ]; then S_L="✅ OK"; else S_R="✅ OK"; fi
    say_info "Flasheo de $label completado."
  else
    if [ "$side" = "IZQ" ]; then S_L="❌ Error"; else S_R="❌ Error"; fi
    say_err "Flasheo de $label FALLÓ. Revisa el LOG."
  fi
}

# ---- main ----
ensure_env
start_log_window
say_info "Bienvenido. La ventana de LOG quedó abierta para ver el progreso en vivo."

while true; do
  ACTION=$(yad --title="$APP_TITLE" --width=610 --height=420         --button="Ejecutar:0" --button="Salir:1"         --form --separator="|"         --field="Estado:LBL" "$(status_html)"         --field="Acción:CB" "Compilar!Flash IZQ!Flash DER!Ver Log!Salir")

  [ $? -ne 0 ] && break

  # ACTION is "STATE|CHOICE"
  CHOICE="$(echo "$ACTION" | awk -F'|' '{print $2}')"
  # Trim spaces
  CHOICE="$(echo "$CHOICE" | sed 's/^ *//;s/ *$//')"

  case "$CHOICE" in
    "Compilar") do_compile ;;
    "Flash IZQ") do_flash_half "IZQ" ;;
    "Flash DER") do_flash_half "DER" ;;
    "Ver Log")
        if ps -p "${LOG_PID:-0}" >/dev/null 2>&1; then
          say_info "La ventana de LOG ya está abierta."
        else
          start_log_window
        fi
        ;;
    "Salir"|"" ) break ;;
    *) say_err "Selección desconocida: $CHOICE" ;;
  esac
done

exit 0
