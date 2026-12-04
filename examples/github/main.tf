# GITHUB_TOKEN must hold a token allowed to create repositories for the owner.
provider "github" {
  owner = var.owner
}

variable "owner" {
  description = "GitHub user or organization owning the new repository."
  type        = string
}

module "repository" {
  source = "../../modules/github"

  name        = "my-project"
  description = "Created from tomgrv/devcontainer-template"
  features    = { wiki = false, projects = false }
}

output "web_url" {
  value = module.repository.web_url
}
