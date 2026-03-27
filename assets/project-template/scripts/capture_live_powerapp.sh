#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CODEX_HOME="${CODEX_HOME:-$HOME/.codex}"
PLAN_PATH="${1:-$ROOT_DIR/config/powerapp-capture-plan.example.json}"
RUNNER_PATH="$CODEX_HOME/skills/power-platform-solution-builder/scripts/powerapp_live_capture.js"

if [[ ! -f "$RUNNER_PATH" ]]; then
  echo "Power App live capture runner not found: $RUNNER_PATH" >&2
  exit 1
fi

if [[ ! -f "$PLAN_PATH" ]]; then
  echo "Capture plan not found: $PLAN_PATH" >&2
  exit 1
fi

if [[ -z "${NODE_PATH:-}" ]]; then
  echo "Set NODE_PATH to a playwright-core installation before running this script." >&2
  exit 1
fi

node "$RUNNER_PATH" "$PLAN_PATH"
