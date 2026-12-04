resource "forgejo_repository" "this" {
  owner       = var.owner
  name        = var.name
  description = var.description
  private     = var.visibility != "public"
  # Forgejo templates only work within one instance: the template is migrated (cloned) instead.
  clone_addr     = local.template_url
  service        = var.template == null ? null : "git"
  auto_init      = var.template == null ? true : null
  default_branch = var.default_branch

  has_issues        = var.features.issues
  has_wiki          = var.features.wiki
  has_projects      = var.features.projects
  has_actions       = var.features.actions
  has_packages      = var.features.packages
  has_pull_requests = true

  allow_merge_commits               = var.merge.merge_commit
  allow_squash_merge                = var.merge.squash
  allow_rebase                      = var.merge.rebase
  default_delete_branch_after_merge = var.merge.delete_branch_on_merge
  default_merge_style               = var.merge.squash ? "squash" : (var.merge.merge_commit ? "merge" : "rebase")
  archive_on_destroy                = true
}

locals {
  repo_path = "/repos/${forgejo_repository.this.owner}/${forgejo_repository.this.name}"
  # The template migration brings main and develop; an empty repository starts on default_branch.
  source_branch  = var.template == null ? var.default_branch : "main"
  extra_branches = setsubtract(toset(concat(var.branches, var.template == null ? ["main"] : [])), [local.source_branch])
}

resource "restapi_object" "branch" {
  for_each     = local.extra_branches
  path         = "${local.repo_path}/branches"
  id_attribute = "name"
  data         = jsonencode({ new_branch_name = each.key, old_branch_name = local.source_branch })
  # Branches cannot be updated, only recreated.
  force_new = [each.key]
}

# Protected branches cannot be deleted or force-pushed on Forgejo, and admins
# follow the same rules: allow_deletion, allow_force_push and enforce_admins are ignored.
resource "forgejo_branch_protection" "this" {
  for_each               = var.branch_protections
  repository_id          = forgejo_repository.this.id
  branch_name            = each.key
  enable_push            = !each.value.require_pull_request
  enable_status_check    = length(each.value.required_status_checks) > 0
  status_check_contexts  = each.value.required_status_checks
  required_approvals     = each.value.required_approvals
  require_signed_commits = each.value.require_signed_commits
  depends_on             = [restapi_object.branch]
}

resource "restapi_object" "label" {
  for_each      = { for l in local.labels : l.name => l }
  path          = "${local.repo_path}/labels"
  update_method = "PATCH"
  data = jsonencode({
    name        = each.key
    color       = "#${each.value.color}"
    description = lookup(each.value, "description", "")
  })
}
