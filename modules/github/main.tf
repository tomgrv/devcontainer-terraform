resource "github_repository" "this" {
  name                   = var.name
  description            = var.description
  visibility             = var.visibility
  topics                 = var.topics
  auto_init              = var.template == null
  has_issues             = var.features.issues
  has_wiki               = var.features.wiki
  has_projects           = var.features.projects
  has_discussions        = var.features.discussions
  allow_merge_commit     = var.merge.merge_commit
  allow_squash_merge     = var.merge.squash
  allow_rebase_merge     = var.merge.rebase
  delete_branch_on_merge = var.merge.delete_branch_on_merge
  # Squash commits take the PR title, which check-pr-format keeps conventional.
  squash_merge_commit_title   = var.merge.squash ? "PR_TITLE" : null
  squash_merge_commit_message = var.merge.squash ? "COMMIT_MESSAGES" : null
  vulnerability_alerts        = true
  archive_on_destroy          = true

  dynamic "template" {
    for_each = var.template == null ? [] : [var.template]
    content {
      owner                = template.value.owner
      repository           = template.value.repository
      include_all_branches = template.value.include_all_branches
    }
  }

  lifecycle {
    # The template only matters at creation; changing it must never recreate the repository.
    ignore_changes = [template, auto_init]
  }
}

# The template's default branch is the one a single-branch copy brings.
data "github_repository" "template" {
  count     = var.template == null ? 0 : 1
  full_name = "${var.template.owner}/${var.template.repository}"
}

locals {
  # Branch present right after creation: auto_init makes main, a single-branch copy the template's default.
  initial_branch = var.template == null ? "main" : data.github_repository.template[0].default_branch
  all_copied     = var.template != null && try(var.template.include_all_branches, false)
  # main and default_branch (develop) always exist, created from the initial branch when missing.
  extra_branches = setsubtract(
    toset(local.all_copied ? var.branches : concat(var.branches, ["main", var.default_branch])),
    local.all_copied ? [] : [local.initial_branch]
  )
}

resource "github_branch" "extra" {
  for_each      = local.extra_branches
  repository    = github_repository.this.name
  branch        = each.key
  source_branch = local.initial_branch
}

resource "github_branch_default" "this" {
  repository = github_repository.this.name
  branch     = var.default_branch
  depends_on = [github_branch.extra]
}

resource "github_branch_protection" "this" {
  for_each            = var.branch_protections
  repository_id       = github_repository.this.node_id
  pattern             = each.key
  enforce_admins      = each.value.enforce_admins
  allows_force_pushes = each.value.allow_force_push
  allows_deletions    = each.value.allow_deletion
  # Off by default: the release workflow pushes to main and develop.
  require_signed_commits = each.value.require_signed_commits

  dynamic "required_status_checks" {
    for_each = length(each.value.required_status_checks) > 0 ? [1] : []
    content {
      contexts = each.value.required_status_checks
    }
  }

  dynamic "required_pull_request_reviews" {
    for_each = each.value.require_pull_request ? [1] : []
    content {
      required_approving_review_count = each.value.required_approvals
    }
  }

  depends_on = [github_branch_default.this]
}

# Authoritative: labels not listed here (GitHub's defaults included) are removed.
resource "github_issue_labels" "this" {
  repository = github_repository.this.name

  dynamic "label" {
    for_each = local.labels
    content {
      name        = label.value.name
      color       = label.value.color
      description = lookup(label.value, "description", "")
    }
  }
}

resource "github_actions_repository_permissions" "this" {
  repository = github_repository.this.name
  enabled    = var.features.actions
}
