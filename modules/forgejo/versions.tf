terraform {
  required_version = ">= 1.6"
  required_providers {
    forgejo = {
      source  = "svalabs/forgejo"
      version = "~> 1.7"
    }
    # The forgejo provider has no label or branch resource: those go through the
    # Forgejo REST API. Configure it with uri = "<host>/api/v1" and an
    # Authorization: token <token> header (see examples/forgejo).
    restapi = {
      source  = "Mastercard/restapi"
      version = "~> 3.0"
    }
  }
}
