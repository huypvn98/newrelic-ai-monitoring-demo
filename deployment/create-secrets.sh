#!/bin/bash
# Generate the git-ignored files that hold the New Relic license key
# Usage: NEW_RELIC_LICENSE_KEY=xxxx ./create-secrets.sh

set -euo pipefail
cd "$(dirname "$0")"

: "${NEW_RELIC_LICENSE_KEY:?Set NEW_RELIC_LICENSE_KEY first}"

sed "s|^\(\s*NEW_RELIC_LICENSE_KEY:\).*|\1 \"$(printf '%s' "$NEW_RELIC_LICENSE_KEY" | base64 -w 0)\"|" \
  secrets/secrets.yaml.sample > secrets/secrets.yaml

sed "s|^\(\s*licenseKey:\).*|\1 \"$NEW_RELIC_LICENSE_KEY\"|" \
  newrelic/values.yaml.sample > newrelic/values.yaml

echo "Created secrets/secrets.yaml and newrelic/values.yaml"
