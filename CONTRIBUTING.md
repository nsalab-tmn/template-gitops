# Contributing

> Check the [pinned context issue](../../issues?q=label%3Apinned+is%3Aopen) for current project state.

## Getting started

1. Read this file
2. Read [docs/conventions.md](docs/conventions.md) for config formats and technical details
3. Check the pinned issue for current state and planned work
4. Consuming repos should add a link to their project knowledge base here

## Quick reference

| Task | How |
|------|-----|
| Request a new repo | Use the **Create repository** issue form |
| Request repo deletion | Use the **Delete repository** issue form |
| Add a repo manually | Add entry to `terraform/configs/repos.yaml`, open PR |
| Modify labels | Edit `terraform/configs/labels.yaml`, open PR |
| Change repo settings | Edit the entry in `terraform/configs/repos.yaml`, open PR |

## Issue-first workflow

Every change starts with an issue. Check existing issues before creating a new one.

## Branching

Branch from `main` using the pattern:

```
feature/<N>-<short-description>
fix/<N>-<short-description>
docs/<N>-<short-description>
infra/<N>-<short-description>
cleanup/<N>-<short-description>
```

Where `<N>` is the issue number.

## PR process

1. Branch from `main`
2. Edit YAML configs in `terraform/configs/`
3. PR triggers `terraform plan` — review the plan output in PR comments
4. Merge triggers `terraform apply` — changes are applied automatically
5. PR should reference the tracking issue (`Closes #N`)

## Terraform workflow

All infrastructure changes follow the same flow:

```
Edit YAML config → PR → terraform plan (automatic) → review → merge → terraform apply (automatic)
```

- **Plan output** is posted as a PR comment — review what will change before merging
- **Apply** runs automatically on merge to `main` — no manual steps
- **State** is stored in Azure Blob Storage (remote backend)

## What NOT to do

- Don't run `terraform apply` manually — always go through PR
- Don't edit `.tf` files unless changing module behavior — use YAML configs
- Don't delete repos without going through the delete issue form
