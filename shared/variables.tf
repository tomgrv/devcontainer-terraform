# Forge-agnostic input schema, shared by every module under modules/ (copied
# as variables.tf). Forge-specific inputs live in each module's variables-<forge>.tf.

variable "name" {
  description = "Repository name (also its path/slug)."
  type        = string
}

variable "description" {
  description = "Repository description."
  type        = string
  default     = ""
}

variable "visibility" {
  description = "private, public or internal (internal: GitHub org/enterprise and GitLab only; Forgejo maps it to private)."
  type        = string
  default     = "private"

  validation {
    condition     = contains(["private", "public", "internal"], var.visibility)
    error_message = "visibility must be private, public or internal."
  }
}

variable "topics" {
  description = "Repository topics."
  type        = list(string)
  default     = []
}

variable "template" {
  description = <<-EOT
    Repository the new one is initialised from; null creates an empty repository with a README.
    GitHub uses owner/repository (a template repository, native "generate"). It squashes each
    copied branch into one unrelated commit, so by default only the template's default branch
    is copied and main and default_branch are created from it, keeping one history.
    GitLab and Forgejo import the clone URL `url` at creation (defaults to the GitHub one of owner/repository).
  EOT
  type = object({
    owner                = optional(string, "tomgrv")
    repository           = optional(string, "devcontainer-template")
    url                  = optional(string)
    include_all_branches = optional(bool, false)
  })
  default = {}
}

variable "default_branch" {
  description = "Default branch, set once the repository exists."
  type        = string
  default     = "develop"
}

variable "branches" {
  description = "Extra branches to create. main and default_branch always exist: the modules create whichever the template (or an empty repository) does not bring."
  type        = list(string)
  default     = []
}

variable "branch_protections" {
  description = "Branch (or pattern on GitHub) => protection rule. Defaults mirror tomgrv/devcontainer-features: main locked to its release flow, develop gated by the 'Tests green' check."
  type = map(object({
    required_status_checks = optional(list(string), [])
    require_pull_request   = optional(bool, false)
    required_approvals     = optional(number, 0)
    enforce_admins         = optional(bool, false)
    allow_force_push       = optional(bool, false)
    allow_deletion         = optional(bool, false)
    require_signed_commits = optional(bool, false)
  }))
  default = {
    main    = { enforce_admins = true }
    develop = { required_status_checks = ["Tests green"] }
  }
}

variable "labels" {
  description = "Issue labels (color as 6 hex digits, no #). null uses .github/labels.json of this repository, the same set as devcontainer-template."
  type = list(object({
    name        = string
    color       = string
    description = optional(string, "")
  }))
  default = null
}

variable "features" {
  description = "Forge modules to enable or disable. A forge without the module ignores the flag (see README)."
  type = object({
    issues      = optional(bool, true)
    wiki        = optional(bool, false)
    projects    = optional(bool, false)
    actions     = optional(bool, true)
    packages    = optional(bool, false)
    discussions = optional(bool, false)
  })
  default = {}
}

variable "merge" {
  description = "Allowed merge strategies for pull/merge requests. Default: squash only."
  type = object({
    merge_commit           = optional(bool, false)
    squash                 = optional(bool, true)
    rebase                 = optional(bool, false)
    delete_branch_on_merge = optional(bool, true)
    auto_merge             = optional(bool, true)
    suggest_update_branch  = optional(bool, true)
  })
  default = {}
}
