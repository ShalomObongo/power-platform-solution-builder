#!/usr/bin/env bash
set -euo pipefail

DIA_APP="${DIA_APP:-/Applications/Dia.app}"
CDP_PORT="${POWERAPP_CDP_PORT:-9223}"
PROFILE_DIR="${POWERAPP_DIA_PROFILE:-Default}"

pkill -f '/Applications/Dia.app/Contents/MacOS/Dia' || true
open -na "$DIA_APP" --args \
  --remote-debugging-port="$CDP_PORT" \
  --enable-applescript-javascript \
  --profile-directory="$PROFILE_DIR"

echo "Dia relaunched on CDP port $CDP_PORT using profile $PROFILE_DIR"
