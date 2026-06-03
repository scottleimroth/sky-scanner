#!/usr/bin/env bash
# multi-mode-scheduler.sh — rotate science modes on a single SDR
# Safe state: scheduler stops all rtl_sdr instances before switching.
# Usage: sudo bash multi-mode-scheduler.sh

set -euo pipefail
MODE="${1:-list}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"
LOCKFILE="/var/run/sky-scanner-scheduler.lock"

# Only one instance at a time.
if [ -f "$LOCKFILE" ]; then
  echo "Scheduler already running (PID $(cat $LOCKFILE))."
  exit 1
fi
echo $$ > "$LOCKFILE"
trap 'rm -f "$LOCKFILE"; pkill -f "rtl_sdr" || true' EXIT

# Available modes and their rtl_sdr freq/scripts.
declare -A MODES=(
  [jove]="18000000 $SCRIPT_DIR/radio-jove.py"
  [meteor]="105500000 $SCRIPT_DIR/meteor-scatter.py"
  [solar]="240000000 $SCRIPT_DIR/solar-bursts.py"
  [pager]="152000000 $SCRIPT_DIR/pager-decode.py"
  [numbers]="12000000 $SCRIPT_DIR/numbers-monitor.py"
)

list_modes() {
  echo "Modes and tuned centre frequencies:"
  for k in "${!MODES[@]}"; do
    echo "  $k → ${MODES[$k]}"
  done
}

run_mode() {
  local mode="$1"
  local freq="${MODES[$mode]%% *}"
  local script="${MODES[$mode]#* }"
  echo "[*] Switching to $mode (${freq} Hz) …"
  rtl_sdr -f "$freq" -s 2400000 -g 40 - | python3 "$script"
}

case "$MODE" in
  list) list_modes ;;
  *) run_mode "$MODE" ;;
esac
