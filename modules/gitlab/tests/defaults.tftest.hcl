mock_provider "gitlab" {}

variables {
  name = "demo"
}

run "defaults" {
  command = plan

  assert {
    condition     = gitlab_project.this.import_url == "https://github.com/tomgrv/devcontainer-template.git"
    error_message = "the project must be imported from devcontainer-template"
  }

  assert {
    condition     = gitlab_project.this.default_branch == "develop" && gitlab_project.this.only_allow_merge_if_pipeline_succeeds
    error_message = "develop must be the default branch and the required check must gate merges"
  }

  assert {
    condition     = gitlab_project.this.wiki_access_level == "disabled" && gitlab_project.this.builds_access_level == "enabled"
    error_message = "feature flags must map to access levels"
  }

  assert {
    condition     = gitlab_project.this.merge_method == "ff" && gitlab_project.this.squash_option == "always"
    error_message = "only squash merges must be allowed by default"
  }

  assert {
    condition     = gitlab_project_label.this["10 must"].color == "#b60205"
    error_message = "label colors must get a leading #"
  }
}

run "pull_request_only" {
  command = plan

  variables {
    branch_protections = { develop = { require_pull_request = true } }
  }

  assert {
    condition     = gitlab_branch_protection.this["develop"].push_access_level == "no one" && !gitlab_project.this.only_allow_merge_if_pipeline_succeeds
    error_message = "require_pull_request must block direct pushes"
  }
}

run "empty_project" {
  command = plan

  variables {
    template = null
  }

  assert {
    condition     = keys(gitlab_branch.extra) == ["main"] && gitlab_branch.extra["main"].ref == "develop"
    error_message = "an empty project starts on develop and must get main from it"
  }
}
