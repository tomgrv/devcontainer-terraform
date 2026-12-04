<!-- @format -->

# devcontainer-template

[Dev Container template](https://containers.dev/implementors/templates/) built on
[tomgrv/devcontainer-features](https://github.com/tomgrv/devcontainer-features).

| Template                   | Description                                            |
| -------------------------- | ------------------------------------------------------ |
| [`default`](./src/default) | Base image + ai-coding, githooks, gitutils, gitversion |

```sh
devcontainer templates apply -t ghcr.io/tomgrv/devcontainer-template/default
```

Published to GHCR by `.github/workflows/publish-templates.yml` on pushes to `main`.
The root `.devcontainer/` is this repo's own dev environment (same features).
