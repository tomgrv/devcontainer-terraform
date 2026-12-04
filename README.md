<!-- @format -->

# devcontainer-terraform

Terraform modules that create a repository on **GitHub**, **GitLab** or **Forgejo**,
initialise it from [tomgrv/devcontainer-template](https://github.com/tomgrv/devcontainer-template)
and pre-configure the forge: default branch, extra branches, branch protection, labels,
merge strategies and forge modules (issues, wiki, projects, CI, packages, discussions).

| Module                                 | Provider                                                                        |
| -------------------------------------- | ------------------------------------------------------------------------------- |
| [`modules/github`](./modules/github)   | `integrations/github` ~> 6.13                                                   |
| [`modules/gitlab`](./modules/gitlab)   | `gitlabhq/gitlab` ~> 19.6                                                       |
| [`modules/forgejo`](./modules/forgejo) | `svalabs/forgejo` ~> 1.7 + `Mastercard/restapi` ~> 3.0 (labels, extra branches) |

The three modules share one input schema, [`shared/variables.tf`](./shared/variables.tf)
(copied into each module, kept identical by CI), so moving a repository between forges only changes the
module source and the provider block. Forge-specific inputs: `namespace_id` (GitLab),
`owner` (Forgejo; the GitHub owner comes from the provider).

## Usage

```hcl
provider "github" {
  owner = "tomgrv" # token from GITHUB_TOKEN
}

module "repository" {
  source = "git::https://github.com/tomgrv/devcontainer-terraform.git//modules/github?ref=main"

  name        = "my-project"
  description = "My project"
  visibility  = "private"
  features    = { wiki = false, projects = false, discussions = false }
}
```

Runnable examples per forge are in [`examples/`](./examples). Tokens only ever come
from the environment (`GITHUB_TOKEN`, `GITLAB_TOKEN`, `TF_VAR_forgejo_token`).

## Inputs

| Input                | Default                                                                              | Meaning                                                                     |
| -------------------- | ------------------------------------------------------------------------------------ | --------------------------------------------------------------------------- |
| `name`               | (required)                                                                           | Repository name and path                                                    |
| `description`        | `""`                                                                                 |                                                                             |
| `visibility`         | `private`                                                                            | `private`, `public`, `internal`                                             |
| `topics`             | `[]`                                                                                 |                                                                             |
| `template`           | `{ owner = "tomgrv", repository = "devcontainer-template" }`                         | Source repository; `null` creates an empty repository                       |
| `default_branch`     | `develop`                                                                            | Set once the template branches exist                                        |
| `branches`           | `[]`                                                                                 | Extra branches; `main` and `default_branch` are always created when missing |
| `branch_protections` | `main`: admins included, no force push/deletion; `develop`: `Tests green` required   | Same rules as `configure-github.yml`                                        |
| `labels`             | `null` = [`.github/labels.json`](./.github/labels.json)                              | `{ name, color, description }`, color without `#`                           |
| `features`           | issues and actions on; wiki, projects, packages, discussions off                     | Forge modules to enable or disable                                          |
| `merge`              | squash only, auto-merge allowed, update-branch suggested, branch deleted after merge |                                                                             |

Outputs: `id`, `web_url`, `clone_url`.

## How each forge maps the schema

| Setting                       | GitHub                                                          | GitLab                                                    | Forgejo                                     |
| ----------------------------- | --------------------------------------------------------------- | --------------------------------------------------------- | ------------------------------------------- |
| Initialise from template      | Native template generation of `develop`; `main` created from it | `import_url` (one-time import of the clone URL)           | Migration of the clone URL (`clone_addr`)   |
| History of the template       | One squashed commit, shared by `main` and `develop`             | Full history                                              | Full history                                |
| Required status checks        | Named contexts                                                  | Any check means "pipeline must succeed" (named: Ultimate) | Named contexts                              |
| `require_pull_request`        | PR reviews required                                             | Push level `no one`                                       | Direct push disabled                        |
| `required_approvals`          | Yes                                                             | Ignored (Premium approval rules)                          | Yes                                         |
| `enforce_admins`              | Yes                                                             | Ignored                                                   | Ignored (always enforced)                   |
| `allow_force_push`            | Yes                                                             | Yes                                                       | Ignored (never on protected branches)       |
| `allow_deletion`              | Yes                                                             | Ignored (protected branches can't be deleted)             | Ignored (same)                              |
| `require_signed_commits`      | Yes (off by default)                                            | Ignored (Premium push rule)                               | Yes (off by default)                        |
| Labels                        | Authoritative: other labels are removed                         | Only the listed ones are managed                          | Only the listed ones are managed (REST API) |
| `features.projects`           | Classic projects toggle                                         | Ignored (no equivalent)                                   | Yes                                         |
| `features.actions`            | Actions enabled                                                 | CI/CD (`builds_access_level`)                             | Forgejo Actions                             |
| `features.packages`           | Ignored (no repository toggle)                                  | Package registry                                          | Yes                                         |
| `features.discussions`        | Yes                                                             | Ignored                                                   | Ignored                                     |
| `merge.rebase`                | Yes                                                             | Only when merge commits are off (`rebase_merge`)          | Yes                                         |
| `merge.auto_merge`            | Yes                                                             | Ignored (auto-merge is always available)                  | Ignored (same)                              |
| `merge.suggest_update_branch` | Yes                                                             | Ignored                                                   | Ignored                                     |

Limits worth knowing:

- **Template on GitLab and Forgejo is a copy, not a link.** Neither forge can generate from
  a template hosted elsewhere, so the template is imported once at creation. Later feature
  updates come from the template's `update-features` workflow, which is a GitHub workflow.
- **GitHub template generation squashes every copied branch into its own root commit**, so
  copying `main` and `develop` would leave them with unrelated histories and break the
  `develop` → `main` release. The module copies only the template's default branch (read
  from the template repository) and creates `main` and `develop` from it when missing.
  `include_all_branches = true` copies every branch instead, with that drawback.
- GitLab imports run asynchronously: on a large template, a first `apply` can reach the
  branch protection before `develop` exists. Run `apply` again.
- Branch protection on **private** GitHub repositories needs a paid plan (Pro/Team).
- GitHub's "Allow comments on individual commits" has no Terraform attribute; it stays at
  GitHub's default.
- Every module sets `archive_on_destroy`: `terraform destroy` archives the repository
  instead of deleting it.
- The GitLab/Forgejo copy keeps the template's `.github/workflows`. GitLab ignores them;
  Forgejo Actions may pick them up when no `.forgejo/workflows` exists, but the
  `tomgrv/actions` steps they use target GitHub. CI for those forges is not provided yet.

## Development

This repository is itself built from `devcontainer-template` (Terraform added to
`.devcontainer`). `.github/workflows/test-terraform.yaml` runs, on each pull request,
`terraform fmt -check`, `validate` on every module and example, and the
`modules/*/tests` suites, which use mock providers: no account or token is involved.

```sh
terraform fmt -recursive
for d in modules/*/ examples/*/; do terraform -chdir=$d init -backend=false && terraform -chdir=$d validate; done
for d in modules/*/; do terraform -chdir=$d test; done
```
