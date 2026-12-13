<!-- @format -->

# Dependencies and interfaces

Status: **Unverified**.

| Dependency                     | Direction | Interface                                                               | Evidence                |
| ------------------------------ | --------- | ----------------------------------------------------------------------- | ----------------------- |
| `tomgrv/devcontainer-template` | upstream  | default `template` input; imported or generated at repository creation  | README                  |
| `tomgrv/devcontainer-features` | upstream  | synced workflows (open PR 4); `update-features` workflow is GitHub-only | PR 4, README            |
| Terraform providers            | upstream  | GitHub, GitLab, Forgejo, restapi (versions in Architecture)             | `modules/*/versions.tf` |
| `registry.terraform.io`        | platform  | blocked in the cloud sandbox; use a provider mirror for local runs      | project notes           |
