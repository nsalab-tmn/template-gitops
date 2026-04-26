# Technical Reference

## What this repo manages

Terraform-managed GitHub resources for this project:

- **Repositories** — creation, description, visibility, merge settings
- **Labels** — standard set + repo-specific labels

All changes are version-controlled: edit YAML configs, open PR, review plan, merge, apply.

## Documentation map

| Document | Read when... |
|----------|-------------|
| [README.md](../README.md) | First time here |
| [CONTRIBUTING.md](../CONTRIBUTING.md) | About to make changes |
| This file | Need technical details on config formats |

## Technology stack

| Layer | Implementation |
|-------|---------------|
| Infrastructure as Code | Terraform |
| GitHub provider | [integrations/github](https://registry.terraform.io/providers/integrations/github/latest) |
| State backend | Azure Blob Storage |
| Modules | Sourced from [github-automation](https://github.com/nsalab-tmn/github-automation) |
| CI/CD | GitHub Actions (plan on PR, apply on merge) |

## Config file reference

### `terraform/configs/repos.yaml`

```yaml
repos:
  - name: project-service
    description: "Service description"
    visibility: private          # private, internal, or public
```

Each entry creates a `github_repository` resource with org-standard defaults (squash-only merge, auto-delete branches, wiki/projects disabled).

### `terraform/configs/labels.yaml`

```yaml
default_labels:
  - { name: bug, color: "d73a4a", description: "Something isn't working" }
  # ...applied to ALL repos in this config

repo_specific_labels:
  project-service:
    - { name: api, color: "5319e7", description: "API changes" }
```

Default labels are applied to every repo. Repo-specific labels are merged on top.

## Modules

Sourced from `github.com/nsalab-tmn/github-automation//terraform/modules/`:

| Module | What it manages |
|--------|----------------|
| `github_repository` | Repo settings: merge strategy, branch deletion, feature toggles, template |
| `github_issue_labels` | Labels: standard set + per-repo overrides |

## Backend

State key is derived from the repo name at init time via `-backend-config`. No hardcoded keys in `backend.tf`.

```
Azure Blob Storage → stsndbxghtfstate01/tfstate/<repo-name>.tfstate
```

## Known gotchas

- Modules are sourced from `github-automation` at a fixed ref — update the ref in `main.tf` when pulling upstream module changes.
- State key is set at `terraform init` time; renaming the repo requires manual state migration.
- Consuming repos should add project-specific gotchas here.

### `project-number: 0` in `housekeeping.yaml` is a placeholder

`.github/workflows/housekeeping.yaml` contains `project-number: 0` in three jobs (`auto-project`, `issue-defaults`, `project-sync`). This is an **intentional template placeholder** — the value `0` is not a valid GitHub Projects board number and the project-board jobs will silently no-op until it is replaced.

**Action required during Phase 4 adoption:** replace all three occurrences with the actual GitHub Projects board number for this repo's project board. The board number appears in the project board URL: `https://github.com/orgs/<org>/projects/<N>` — `<N>` is the value to set.
