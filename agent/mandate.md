<!-- @format -->

# Mandate: devcontainer-terraform

Status: **Unverified**. Drafted from repository evidence (README, modules, workflows). Items marked **Missing** are not to be filled in by an agent.

| Section             | Content                                                                                                                                                                            |
| ------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Mission             | Terraform modules that create a repository on GitHub, GitLab or Forgejo, initialise it from `tomgrv/devcontainer-template` and pre-configure the forge (README). Source: evidence. |
| Functional scope    | `modules/{github,gitlab,forgejo}`, the shared input schema in `shared/`, `examples/`, and the `terraform test` suites.                                                             |
| Responsibilities    | Keep the three modules on one input schema (CI `cmp` check); keep tests green offline with mocked providers.                                                                       |
| Explicit exclusions | **Missing**. Template content belongs to `tomgrv/devcontainer-template`; the `terraform` feature (sops workflow) belongs to `devcontainer-features`.                               |
| Decision authority  | **Missing**. Working assumption: the human owner; the Chief of Staff is the coordinating agent role in `.governance/prompts/chief-of-staff.md`.                                                                                                                                |
| Reporting           | **Missing**. Working assumption: the human owner, via the project chat, in the master-prompt format.                                                                                        |
| Owned repositories  | `tomgrv/devcontainer-terraform`.                                                                                                                                                   |
| Expected outcomes   | **Missing**. See [roadmap](./roadmap.md).                                                                                                                                          |
