# GITLAB_TOKEN must hold a token with the api scope (GITLAB_BASE_URL for self-hosted).
provider "gitlab" {}

module "repository" {
  source = "../../modules/gitlab"

  name        = "my-project"
  description = "Imported from tomgrv/devcontainer-template"
}

output "web_url" {
  value = module.repository.web_url
}
