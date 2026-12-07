<!-- @format -->

# Operating procedures

Status: **Unverified**. Procedures already documented elsewhere are linked, not copied.

- Validate: `npx prettier --write` on changed `.md`/`.yml`/`.json`; commits follow Conventional Commits + devmoji (`.agents/instructions/commit.instructions.md`).
- Releases: `.github/workflows/release-prod.yml` (develop to main); see `docs/` and the shared `UPGRADING.md` in `tomgrv/devcontainer-features`.
- Workflow files copied from `tomgrv/devcontainer-features` arrive through its `update-features` sync PRs; edit them upstream, not here.
- Daily cycle, blockers and reporting format: master prompt sections 8, 12, 13; policies in `.governance/`.
