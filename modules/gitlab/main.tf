locals {
  access = { true = "enabled", false = "disabled" }
  # GitLab has no named required checks outside Ultimate: any required check means "pipeline must succeed".
  require_pipeline = anytrue([for p in values(var.branch_protections) : length(p.required_status_checks) > 0])
}

resource "gitlab_project" "this" {
  name                   = var.name
  path                   = var.name
  namespace_id           = var.namespace_id
  description            = var.description
  visibility_level       = var.visibility
  topics                 = var.topics
  import_url             = local.template_url
  initialize_with_readme = var.template == null ? true : null
  default_branch         = var.default_branch
  archive_on_destroy     = true

  issues_access_level           = local.access[var.features.issues]
  wiki_access_level             = local.access[var.features.wiki]
  builds_access_level           = local.access[var.features.actions]
  package_registry_access_level = local.access[var.features.packages]
  merge_requests_access_level   = "enabled"

  merge_method                          = var.merge.merge_commit ? "merge" : (var.merge.rebase ? "rebase_merge" : "ff")
  squash_option                         = !var.merge.squash ? "never" : (var.merge.merge_commit || var.merge.rebase ? "default_off" : "always")
  remove_source_branch_after_merge      = var.merge.delete_branch_on_merge
  only_allow_merge_if_pipeline_succeeds = local.require_pipeline

  lifecycle {
    ignore_changes = [import_url, initialize_with_readme]
  }
}

# The template import brings main and develop; an empty project starts on default_branch.
locals {
  source_branch  = var.template == null ? var.default_branch : "main"
  extra_branches = setsubtract(toset(concat(var.branches, var.template == null ? ["main"] : [])), [local.source_branch])
}

resource "gitlab_branch" "extra" {
  for_each = local.extra_branches
  project  = gitlab_project.this.id
  name     = each.key
  ref      = local.source_branch
}

# Protected branches cannot be deleted on GitLab, so allow_deletion is ignored;
# required_approvals needs Premium (gitlab_project_approval_rule) and enforce_admins has no
# equivalent (maintainers push unless require_pull_request); signed commits are a
# project-wide Premium push rule. All three are ignored.
resource "gitlab_branch_protection" "this" {
  for_each           = var.branch_protections
  project            = gitlab_project.this.id
  branch             = each.key
  push_access_level  = each.value.require_pull_request ? "no one" : "maintainer"
  merge_access_level = "maintainer"
  allow_force_push   = each.value.allow_force_push
  depends_on         = [gitlab_branch.extra]
}

resource "gitlab_project_label" "this" {
  for_each    = { for l in local.labels : l.name => l }
  project     = gitlab_project.this.id
  name        = each.key
  color       = "#${each.value.color}"
  description = lookup(each.value, "description", "")
}
