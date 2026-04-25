#!/usr/bin/env bash
set -euo pipefail

# scaffold-repo.sh — Add a repo entry to Terraform config and create a PR
# Called by create-repo.yaml workflow
#
# Required environment variables:
#   REPO_NAME, DESCRIPTION, VISIBILITY, JUSTIFICATION, ISSUE_NUMBER, ORG
# Optional:
#   UPSTREAM_ISSUE

log() { echo "::group::$1"; }
endlog() { echo "::endgroup::"; }

# --- Validation ---

log "Validating inputs"

if [[ ! "${REPO_NAME}" =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
  echo "::error::Invalid repo name: ${REPO_NAME} (must be lowercase alphanumeric with hyphens)"
  exit 1
fi

UPSTREAM_ISSUE="${UPSTREAM_ISSUE:-}"

endlog

# --- Check if repo already in config ---

log "Checking if repo is already in config"

export CONFIG_FILE="terraform/configs/repos.yaml"

if grep -v '^\s*#' "${CONFIG_FILE}" | grep -q "name: ${REPO_NAME}$"; then
  echo "::error::Repository ${REPO_NAME} already exists in ${CONFIG_FILE}"
  exit 1
fi

endlog

# --- Add repo to config ---

log "Adding repo to config"

python3 << 'PYEOF'
import yaml, os

repo_name = os.environ["REPO_NAME"]
description = os.environ["DESCRIPTION"]
visibility = os.environ["VISIBILITY"]

with open(os.environ["CONFIG_FILE"]) as f:
    config = yaml.safe_load(f)

if config.get("repos") is None:
    config["repos"] = []

config["repos"].append({
    "name": repo_name,
    "description": description,
    "visibility": visibility,
    "template": "template-generic"
})

with open(os.environ["CONFIG_FILE"], "w") as f:
    yaml.dump(config, f, default_flow_style=False, sort_keys=False)
PYEOF

endlog

# --- Create branch and PR ---

log "Creating branch and PR"

BRANCH="infra/${ISSUE_NUMBER}-add-${REPO_NAME}"

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git checkout -b "${BRANCH}"
git add "${CONFIG_FILE}"
git commit -m "Add ${REPO_NAME} to Terraform config

Closes #${ISSUE_NUMBER}"
git push origin "${BRANCH}"

UPSTREAM_LINE=""
if [ -n "${UPSTREAM_ISSUE}" ]; then
  UPSTREAM_LINE="**Upstream**: ${UPSTREAM_ISSUE}"
fi

PR_URL=$(gh pr create \
  --title "Add repo: ${REPO_NAME}" \
  --body "$(cat <<EOF
## Summary

Create \`${ORG}/${REPO_NAME}\` (${VISIBILITY}) from \`template-generic\`.

${UPSTREAM_LINE}

## Justification

${JUSTIFICATION}

Closes #${ISSUE_NUMBER}
EOF
)")

echo "pr-url=${PR_URL}" >> "$GITHUB_OUTPUT"

endlog

echo "::notice::PR created: ${PR_URL}"
