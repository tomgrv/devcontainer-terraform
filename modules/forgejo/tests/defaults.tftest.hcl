mock_provider "forgejo" {
  mock_resource "forgejo_repository" {
    defaults = {
      id    = 1
      owner = "tomgrv"
    }
  }
}

mock_provider "restapi" {}

variables {
  name = "demo"
}

run "defaults" {
  command = plan

  assert {
    condition     = forgejo_repository.this.clone_addr == "https://github.com/tomgrv/devcontainer-template.git" && forgejo_repository.this.service == "git"
    error_message = "the repository must be migrated from devcontainer-template"
  }

  assert {
    condition     = forgejo_branch_protection.this["develop"].enable_status_check && forgejo_branch_protection.this["develop"].enable_push
    error_message = "develop must require its check without blocking pushes"
  }

  assert {
    condition     = jsondecode(restapi_object.label["10 must"].data).color == "#b60205"
    error_message = "labels must be posted with a leading #"
  }

  assert {
    condition     = forgejo_repository.this.private && !forgejo_repository.this.has_wiki
    error_message = "visibility and feature flags must reach the repository"
  }
}

run "extra_branch" {
  command = plan

  variables {
    branches = ["staging"]
  }

  assert {
    condition     = jsondecode(restapi_object.branch["staging"].data).old_branch_name == "main"
    error_message = "extra branches must be created from main"
  }
}
