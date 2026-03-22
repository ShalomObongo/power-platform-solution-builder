#!/usr/bin/env bash
set -euo pipefail

workspace_root="${1:-$(pwd)}"
tooling_dir="${POWERAPPS_TOOLING_DIR:-$workspace_root/tmp/PowerApps-Tooling}"
pasopa_dll="${tooling_dir}/artifacts/bin/PASopa/release/PASopa.dll"
auth_file="${PAC_AUTH_FILE:-$HOME/Library/Application Support/Microsoft/PowerAppsCli/authprofiles_v2.json}"

status_line() {
  printf '%-28s %s\n' "$1" "$2"
}

command_status() {
  local name="$1"
  if command -v "$name" >/dev/null 2>&1; then
    status_line "$name" "OK ($(command -v "$name"))"
  else
    status_line "$name" "MISSING"
  fi
}

echo "Workspace: $workspace_root"

if [[ -d "$workspace_root" ]]; then
  status_line "workspace" "OK"
else
  status_line "workspace" "MISSING"
  exit 1
fi

command_status docker
command_status python3
command_status git
command_status rg
command_status unzip

if command -v docker >/dev/null 2>&1; then
  if docker version >/dev/null 2>&1; then
    status_line "docker daemon" "OK"
  else
    status_line "docker daemon" "NOT RUNNING"
  fi
fi

if [[ -f "$pasopa_dll" ]]; then
  status_line "PASopa" "OK ($pasopa_dll)"
else
  status_line "PASopa" "MISSING ($pasopa_dll)"
fi

if [[ -f "$auth_file" ]]; then
  status_line "PAC auth file" "OK ($auth_file)"
  python3 - "$auth_file" <<'PY'
import json
import sys

path = sys.argv[1]
with open(path) as fh:
    data = json.load(fh)

profiles = data.get("Profiles", [])
if not profiles:
    print("Stored profiles: none")
else:
    print("Stored profiles:")
    for profile in profiles:
        name = profile.get("Name", "<unnamed>")
        user = profile.get("User", "<unknown>")
        env = profile.get("FriendlyName") or profile.get("Resource") or "<unknown>"
        print(f"  - {name}: {user} -> {env}")
PY
else
  status_line "PAC auth file" "NOT FOUND ($auth_file)"
fi

for path in docs powerapps_app_src solution_src output scripts tmp; do
  if [[ -e "$workspace_root/$path" ]]; then
    status_line "path:$path" "present"
  else
    status_line "path:$path" "missing"
  fi
done
