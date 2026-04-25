#!/usr/bin/env bash
set -euo pipefail

# bootstrap-repos.sh — Create pinned context issues for newly provisioned repos
# Called by terraform-apply.yaml after successful apply
#
# Required environment variables:
#   ORG, GH_TOKEN
#
# Reads repos from terraform/configs/repos.yaml and creates pinned context
# issues for any repo that doesn't have one yet. Idempotent — safe to run
# on every apply.

log() { echo "::group::$1"; }
endlog() { echo "::endgroup::"; }

CONFIG_FILE="terraform/configs/repos.yaml"
GITOPS_REPO="${GITHUB_REPOSITORY:-unknown}"

# Parse repo names from config
REPOS=$(python3 -c "
import yaml
with open('${CONFIG_FILE}') as f:
    config = yaml.safe_load(f)
for r in config.get('repos', []):
    print(r['name'])
")

if [[ -z "${REPOS}" ]]; then
  echo "::notice::No repos in config — nothing to bootstrap"
  exit 0
fi

BOOTSTRAPPED=0

for REPO_NAME in ${REPOS}; do
  log "Checking ${ORG}/${REPO_NAME}"

  # Skip if repo doesn't exist yet (TF apply may have failed for this one)
  if ! gh repo view "${ORG}/${REPO_NAME}" &>/dev/null; then
    echo "::warning::Repo ${ORG}/${REPO_NAME} does not exist — skipping"
    endlog
    continue
  fi

  # Skip if pinned issue already exists
  EXISTING=$(gh issue list --repo "${ORG}/${REPO_NAME}" --label "pinned" --json number --jq '.[0].number' 2>/dev/null || echo "")
  if [[ -n "${EXISTING}" ]]; then
    echo "Pinned issue #${EXISTING} already exists — skipping"
    endlog
    continue
  fi

  # Get repo description
  DESCRIPTION=$(gh repo view "${ORG}/${REPO_NAME}" --json description --jq '.description // "No description"')

  # Create pinned context issue
  ISSUE_URL=$(gh issue create \
    --repo "${ORG}/${REPO_NAME}" \
    --title "Context: ${REPO_NAME}" \
    --body "$(cat <<EOF
## What this repo manages

${DESCRIPTION}

## Context

Provisioned via [${GITOPS_REPO}](https://github.com/${GITOPS_REPO}). See the PR that added this repo for justification and upstream references.

## Key docs

- [CONTRIBUTING.md](../blob/main/CONTRIBUTING.md) — how to make changes
- [docs/conventions.md](../blob/main/docs/conventions.md) — technical reference

## Current state

- [x] Repo provisioned via Terraform
- [ ] Documentation populated by agents
- [ ] Initial implementation
EOF
    )" \
    --label "pinned")

  # Pin the issue (issue number is always 1 for new repos)
  ISSUE_NUMBER=$(echo "${ISSUE_URL}" | grep -oE '[0-9]+$')
  gh issue pin "${ISSUE_NUMBER}" --repo "${ORG}/${REPO_NAME}" 2>/dev/null || true

  echo "::notice::Created and pinned context issue: ${ISSUE_URL}"
  BOOTSTRAPPED=$((BOOTSTRAPPED + 1))

  endlog
done

echo "::notice::Bootstrapped ${BOOTSTRAPPED} repo(s)"
