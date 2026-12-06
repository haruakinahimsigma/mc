#!/usr/bin/env bash
set -euo pipefail

: "${GH_TOKEN:?Missing GH_TOKEN. Add it in Render Environment Variables.}"

REPO="haruakinahimsigma/mc1.21.11"
TAG="v1.0"
ASSET_NAME="Eaglercraft_1.21_Offline_en_US.1.html"

mkdir -p public

echo "Fetching release metadata..."
API_URL="https://api.github.com/repos/${REPO}/releases/tags/${TAG}"

release_json="$(curl --fail --silent --show-error --location \
  --url "${API_URL}" \
  --header "Authorization: Bearer ${GH_TOKEN}" \
  --header "Accept: application/vnd.github+json")"

echo "Finding release asset..."

# Render's Python shim may print setup messages to stdout on first invocation.
# Keep only the final line, which is the asset ID emitted by our script.
asset_id="$(python3 -c '
import json, sys
data = json.load(sys.stdin)
matches = [str(a["id"]) for a in data.get("assets", []) if a.get("name") == sys.argv[1]]
if len(matches) != 1:
    raise SystemExit(f"Expected exactly one matching asset; found {len(matches)}")
print(matches[0])
' "${ASSET_NAME}" <<< "${release_json}" | tail -n 1)"

if [[ ! "${asset_id}" =~ ^[0-9]+$ ]]; then
  echo "Could not extract a numeric GitHub asset ID."
  exit 1
fi

echo "Resolved asset ID: ${asset_id}"
ASSET_URL="https://api.github.com/repos/${REPO}/releases/assets/${asset_id}"
printf 'Downloading from: %s\n' "${ASSET_URL}"

curl --fail --silent --show-error --location --retry 3 \
  --url "${ASSET_URL}" \
  --header "Authorization: Bearer ${GH_TOKEN}" \
  --header "Accept: application/octet-stream" \
  --output public/index.html

test -s public/index.html
echo "Downloaded game HTML successfully."
