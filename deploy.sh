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
  -H "Authorization: Bearer ${GH_TOKEN}" \
  -H "Accept: application/vnd.github+json" \
  "${API_URL}")"

echo "Finding release asset..."

asset_id="$(python3 -c '
import json, sys
d = json.load(sys.stdin)
matches = [a["id"] for a in d["assets"] if a["name"] == sys.argv[1]]
if not matches:
    raise SystemExit("Asset not found in release")
print(matches[0])
' "${ASSET_NAME}" <<< "${release_json}")"

echo "Downloading asset ${asset_id}..."

ASSET_URL="https://api.github.com/repos/${REPO}/releases/assets/${asset_id}"

curl --fail --location --retry 3 \
  -H "Authorization: Bearer ${GH_TOKEN}" \
  -H "Accept: application/octet-stream" \
  "${ASSET_URL}" \
  -o public/index.html

test -s public/index.html
echo "Downloaded game HTML successfully."
