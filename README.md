# Project GitOps
<!-- TEMPLATE: Replace heading with your project name, e.g. "# Cheburnet GitOps" -->

Terraform-managed GitHub resources for this project.
<!-- TEMPLATE: Link to your project's knowledge base repo -->

> **Contributors**: see [CONTRIBUTING.md](CONTRIBUTING.md) for workflow and [docs/conventions.md](docs/conventions.md) for technical reference.

## What this repo manages

- Project repositories (creation, settings, visibility)
- Repository labels (standard + project-specific)

All changes are version-controlled: edit YAML configs, open PR, review plan, merge, apply.

## Quick start

1. Add repos to `terraform/configs/repos.yaml`
2. Add project-specific labels to `terraform/configs/labels.yaml`
3. Create PR — Terraform plan runs automatically
4. Merge — Terraform apply creates the resources

Or use the **Create repository** / **Delete repository** issue forms for self-service.

## Repository structure

```
.github/
  ISSUE_TEMPLATE/         Issue forms (create/delete repo, bug, enhancement)
  workflows/              CI/CD (TF plan/apply, housekeeping, scaffold)
  pull_request_template.md
docs/
  conventions.md          Technical reference (config formats, modules)
terraform/
  configs/
    repos.yaml            Repository definitions
    labels.yaml           Label definitions
  modules/                (sourced from github-automation)
  main.tf                 Terraform configuration
  backend.tf              Azure Blob Storage backend
```

## Modules

Modules are sourced from [github-automation](https://github.com/nsalab-tmn/github-automation):
- `github_repository` — repo settings with org-standard defaults
- `github_issue_labels` — standard label set
