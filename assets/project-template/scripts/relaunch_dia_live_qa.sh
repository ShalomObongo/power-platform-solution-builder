#!/usr/bin/env bash
set -euo pipefail

CODEX_HOME="${CODEX_HOME:-$HOME/.codex}"
LAUNCHER_PATH="$CODEX_HOME/skills/power-platform-solution-builder/scripts/relaunch_dia_for_powerapps.sh"

if [[ ! -f "$LAUNCHER_PATH" ]]; then
  echo "Dia relaunch helper not found: $LAUNCHER_PATH" >&2
  exit 1
fi

"$LAUNCHER_PATH"
