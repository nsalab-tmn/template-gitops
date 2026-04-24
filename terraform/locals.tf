locals {
  repos  = yamldecode(file("${path.module}/configs/repos.yaml"))
  labels = yamldecode(file("${path.module}/configs/labels.yaml"))
}
