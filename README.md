# {{PROJECT_NAME}} GitOps

Terraform-managed GitHub resources for the {{PROJECT_NAME}} project.

## What this repo manages

- Project repositories (creation, settings, visibility)
- Repository labels (standard + project-specific)

All changes are version-controlled: edit YAML configs → PR → plan → merge → apply.

## Quick start

1. Add repos to `terraform/configs/repos.yaml`
2. Add project-specific labels to `terraform/configs/labels.yaml`
3. Create PR → Terraform plan runs automatically
4. Merge → Terraform apply creates the resources

## Modules

Modules are sourced from [github-automation](https://github.com/nsalab-tmn/github-automation):
- `github_repository` — repo settings with org-standard defaults
- `github_issue_labels` — standard label set
