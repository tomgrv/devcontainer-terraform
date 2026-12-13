<!-- @format -->

# Architecture

Status: **Unverified**. Authoritative detail lives in the README and the module code.

- Three modules share `shared/variables.tf` and `shared/locals.tf`, kept as real copies in each module (CI compares them; Trivy skips symlinks).
- Providers: `integrations/github` ~> 6.13, `gitlabhq/gitlab` ~> 19.6, `svalabs/forgejo` ~> 1.7 plus `Mastercard/restapi` ~> 3.0 for Forgejo labels and extra branches.
- GitHub initialises from the template's default branch and creates `main` and `develop` from it, because template generation squashes branches into unrelated histories.
- Tokens come only from the environment (`GITHUB_TOKEN`, `GITLAB_TOKEN`, `TF_VAR_forgejo_token`).
- Tests: `modules/*/tests/*.tftest.hcl` with `mock_provider`; CI `test-terraform.yaml` on PRs.
