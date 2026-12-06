#!/usr/bin/env bash
set -euo pipefail

: "${GH_TOKEN:?Missing GH_TOKEN. Add it in Render Environment Variables.}"

REPO="haruakinahimsigma/mc1.21.11"
TAG="v1.0"
ASSET_NAME="Eaglercraft_1.21_Offline_en_US.1.html"

mkdir -p public

release_json="$(curl -fsSL \
  -H "Authorization: Bearer ${GH_TOKEN}" \
  -H "Accept: application/vnd.github+json" \
  "https://api.github.com/repos/${REPO}/releases/tags/${TAG}")"

asset_id="$(python3 -c 'import json,sys; d=json.load(sys.stdin); print(next(a["id"] for a in d["assets"] if a["name"] == sys.argv[1]))' "${ASSET_NAME}" <<< "${release_json}")"

curl -fL --retry 3 \
  -H "Authorization: Bearer ${GH_TOKEN}" \
  -H "Accept: application/octet-stream" \
  "https://api.github.com/repos/${REPO}/releases/assets/${asset_id}" \
  -o public/index.html

test -s public/index.html
echo "Downloaded game HTML successfully."
