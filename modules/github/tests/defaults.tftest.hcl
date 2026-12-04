mock_provider "github" {
  mock_data "github_repository" {
    defaults = {
      default_branch = "develop"
    }
  }
}

variables {
  name = "demo"
}

run "defaults" {
  command = apply

  assert {
    condition     = github_repository.this.template[0].repository == "devcontainer-template" && !github_repository.this.template[0].include_all_branches
    error_message = "the repository must be generated from the default branch of tomgrv/devcontainer-template only"
  }

  assert {
    condition     = github_repository.this.allow_squash_merge && !github_repository.this.allow_merge_commit && !github_repository.this.allow_rebase_merge
    error_message = "only squash merges must be allowed by default"
  }

  assert {
    condition     = github_repository.this.allow_auto_merge && github_repository.this.allow_update_branch && github_repository.this.delete_branch_on_merge
    error_message = "auto-merge, update-branch suggestions and head branch deletion must be on by default"
  }

  assert {
    condition     = keys(github_branch.extra) == ["main"] && github_branch.extra["main"].source_branch == "develop"
    error_message = "main must be created from develop so both share one history"
  }

  assert {
    condition     = github_branch_default.this.branch == "develop"
    error_message = "develop must be the default branch"
  }

  assert {
    condition     = github_branch_protection.this["develop"].required_status_checks[0].contexts == toset(["Tests green"])
    error_message = "develop must require the Tests green check"
  }

  assert {
    condition     = github_branch_protection.this["main"].enforce_admins && !github_branch_protection.this["main"].allows_force_pushes
    error_message = "main must be locked for admins too"
  }

  assert {
    condition     = length(github_issue_labels.this.label) == length(jsondecode(file("${path.module}/../../.github/labels.json")))
    error_message = "every label of .github/labels.json must be managed"
  }
}

run "empty_repository" {
  # Separate state: on the repository of the first run, ignore_changes keeps the template.
  state_key = "empty"

  command = plan

  variables {
    template = null
    features = { actions = false, wiki = true }
  }

  assert {
    condition     = github_repository.this.auto_init && length(github_repository.this.template) == 0
    error_message = "a null template must create an initialised empty repository"
  }

  assert {
    condition     = keys(github_branch.extra) == ["develop"] && github_branch.extra["develop"].source_branch == "main"
    error_message = "an empty repository must get develop from main"
  }

  assert {
    condition     = !github_actions_repository_permissions.this.enabled && github_repository.this.has_wiki
    error_message = "feature flags must reach the repository settings"
  }
}

run "template_default_is_main" {
  command   = plan
  state_key = "main_template"

  override_data {
    target = data.github_repository.template[0]
    values = { default_branch = "main" }
  }

  assert {
    condition     = keys(github_branch.extra) == ["develop"] && github_branch.extra["develop"].source_branch == "main"
    error_message = "develop must be created from the template's default branch when it is missing"
  }
}
