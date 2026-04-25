#!/usr/bin/env bash
set -euo pipefail

# delete-repo.sh — Remove a repo entry from Terraform config and create a PR
# Called by delete-repo.yaml workflow
#
# Required environment variables:
#   REPO_NAME, JUSTIFICATION, ISSUE_NUMBER, ORG

log() { echo "::group::$1"; }
endlog() { echo "::endgroup::"; }

# --- Validation ---

log "Validating inputs"

if [[ ! "${REPO_NAME}" =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
  echo "::error::Invalid repo name: ${REPO_NAME} (must be lowercase alphanumeric with hyphens)"
  exit 1
fi

endlog

# --- Check if repo is in config ---

log "Checking if repo is in config"

export CONFIG_FILE="terraform/configs/repos.yaml"

if ! grep -v '^\s*#' "${CONFIG_FILE}" | grep -q "name: ${REPO_NAME}$"; then
  echo "::error::Repository ${REPO_NAME} not found in ${CONFIG_FILE}"
  exit 1
fi

endlog

# --- Remove repo from config ---

log "Removing repo from config"

python3 << 'PYEOF'
import yaml, os

repo_name = os.environ["REPO_NAME"]

with open(os.environ["CONFIG_FILE"]) as f:
    config = yaml.safe_load(f)

config["repos"] = [
    r for r in config.get("repos", [])
    if r["name"] != repo_name
]

with open(os.environ["CONFIG_FILE"], "w") as f:
    yaml.dump(config, f, default_flow_style=False, sort_keys=False)
PYEOF

endlog

# --- Create branch and PR ---

log "Creating branch and PR"

BRANCH="infra/${ISSUE_NUMBER}-delete-${REPO_NAME}"

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git checkout -b "${BRANCH}"
git add "${CONFIG_FILE}"
git commit -m "Remove ${REPO_NAME} from Terraform config

Closes #${ISSUE_NUMBER}"
git push origin "${BRANCH}"

PR_URL=$(gh pr create \
  --title "Delete repo: ${REPO_NAME}" \
  --body "$(cat <<EOF
## Summary

Delete \`${ORG}/${REPO_NAME}\` by removing it from Terraform config.

**WARNING**: Merging this PR will permanently delete the repository and all its contents.

## Justification

${JUSTIFICATION}

Closes #${ISSUE_NUMBER}
EOF
)")

echo "pr-url=${PR_URL}" >> "$GITHUB_OUTPUT"

endlog

echo "::notice::PR created: ${PR_URL}"
