terraform {
  required_version = ">= 1.6"
  required_providers {
    forgejo = {
      source  = "svalabs/forgejo"
      version = "~> 1.7"
    }
    restapi = {
      source  = "Mastercard/restapi"
      version = "~> 3.0"
    }
  }
}
