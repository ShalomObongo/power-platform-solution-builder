#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AUTH_FILE="${HOME}/Library/Application Support/Microsoft/PowerAppsCli/authprofiles_v2.json"

check_cmd() {
  local name="$1"
  if command -v "${name}" >/dev/null 2>&1; then
    echo "[OK] ${name}: $(command -v "${name}")"
  else
    echo "[WARN] ${name}: missing"
  fi
}

echo "Workspace: ${ROOT_DIR}"
check_cmd docker
check_cmd python3
check_cmd git
check_cmd rg
check_cmd unzip

if command -v docker >/dev/null 2>&1; then
  if docker version >/dev/null 2>&1; then
    echo "[OK] docker daemon"
  else
    echo "[WARN] docker daemon not running"
  fi
fi

if [[ -f "${AUTH_FILE}" ]]; then
  echo "[OK] PAC auth file: ${AUTH_FILE}"
else
  echo "[WARN] PAC auth file not found: ${AUTH_FILE}"
fi

for path in docs output powerapps_app_src scripts solution_src tmp work .power-platform; do
  if [[ -e "${ROOT_DIR}/${path}" ]]; then
    echo "[OK] ${path}"
  else
    echo "[WARN] ${path} missing"
  fi
done
