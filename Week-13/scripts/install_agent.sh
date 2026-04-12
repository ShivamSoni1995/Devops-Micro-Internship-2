#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -eq 0 ]]; then
  echo "Run this script as the normal VM user, not as root."
  exit 1
fi

: "${AZDO_URL:?Set AZDO_URL, for example https://dev.azure.com/your-org}"
: "${AZDO_PAT:?Set AZDO_PAT to a Personal Access Token with Agent Pools and Build scopes}"
: "${AZDO_POOL:?Set AZDO_POOL, for example SelfHosted}"

AGENT_DIR="${AGENT_DIR:-$HOME/azdo-agent}"
AGENT_NAME="${AZDO_AGENT_NAME:-$(hostname)}"
AGENT_WORK="${AZDO_AGENT_WORK:-_work}"

sudo apt-get update
sudo apt-get install -y curl git ca-certificates libicu70 tar

mkdir -p "$AGENT_DIR"
cd "$AGENT_DIR"

# Azure DevOps publishes the supported agent package metadata from the org API.
package_json="$(curl -fsSL -u ":$AZDO_PAT" "${AZDO_URL%/}/_apis/distributedtask/packages/agent?platform=linux-x64&top=1")"
asset_url="$(python3 - <<'PY' "$package_json"
import json
import sys
packages = json.loads(sys.argv[1]).get("value", [])
if not packages:
    raise SystemExit("Could not find a linux-x64 agent package from the Azure DevOps package API.")
url = packages[0].get("downloadUrl")
if not url:
    raise SystemExit("Agent package response did not include a downloadUrl.")
print(url)
PY
)"

archive_name="$(basename "$asset_url")"
rm -f "$archive_name"
curl -fsSL "$asset_url" -o "$archive_name"
tar zxvf "$archive_name"

sudo ./bin/installdependencies.sh

./config.sh \
  --unattended \
  --url "$AZDO_URL" \
  --auth pat \
  --token "$AZDO_PAT" \
  --pool "$AZDO_POOL" \
  --agent "$AGENT_NAME" \
  --work "$AGENT_WORK" \
  --replace \
  --acceptTeeEula

sudo ./svc.sh install "$USER"
sudo ./svc.sh start
sudo ./svc.sh status

echo
echo "Agent registration completed for pool '$AZDO_POOL'."
echo "Verify the agent is Online in Azure DevOps before running the pipeline."