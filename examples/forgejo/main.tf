variable "forgejo_host" {
  description = "Forgejo base URL, e.g. https://codeberg.org."
  type        = string
}

variable "forgejo_token" {
  description = "Forgejo API token (write:repository, write:issue). Pass it as TF_VAR_forgejo_token."
  type        = string
  sensitive   = true
}

provider "forgejo" {
  host      = var.forgejo_host
  api_token = var.forgejo_token
}

provider "restapi" {
  uri                  = "${var.forgejo_host}/api/v1"
  headers              = { Authorization = "token ${var.forgejo_token}" }
  write_returns_object = true
}

module "repository" {
  source = "../../modules/forgejo"

  name        = "my-project"
  description = "Migrated from tomgrv/devcontainer-template"
}

output "web_url" {
  value = module.repository.web_url
}
