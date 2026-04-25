# Labels for this gitops repo itself
module "self_labels" {
  count      = var.self_repo_name != "" ? 1 : 0
  source     = "github.com/nsalab-tmn/github-automation//terraform/modules/github_issue_labels?ref=main"
  repository = var.self_repo_name
  labels     = lookup(local.labels, "default_labels", [])
}

# Project repositories
module "github_repo" {
  for_each = {
    for r in lookup(local.repos, "repos", []) :
    r.name => r
  }
  source      = "github.com/nsalab-tmn/github-automation//terraform/modules/github_repository?ref=main"
  name        = each.value.name
  description = lookup(each.value, "description", "")
  visibility  = lookup(each.value, "visibility", "private")
  template = lookup(each.value, "template", null) != null ? {
    owner      = "nsalab-tmn"
    repository = each.value.template
  } : null
}

module "github_labels" {
  for_each = {
    for r in lookup(local.repos, "repos", []) :
    r.name => r
  }
  source     = "github.com/nsalab-tmn/github-automation//terraform/modules/github_issue_labels?ref=main"
  repository = each.value.name
  labels = concat(
    lookup(local.labels, "default_labels", []),
    lookup(lookup(local.labels, "repo_specific_labels", {}), each.value.name, [])
  )
  depends_on = [module.github_repo]
}
