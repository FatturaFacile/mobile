@AGENTS.md

- Follow [AGENTS.md](AGENTS.md) for all architecture, `it`/`de`/`fr`/`en` i18n, quality gates, and PR-based Git rules targeting `dev`.
- Claude-only: `.claudeignore` hides generated (`*.g.dart`, `*.freezed.dart`) and build dirs; read [docs/MAPPING.md](docs/MAPPING.md) instead of `web-api`.
- Run significant edits in a dedicated worktree/branch, open a Pull Request targeting `dev` (signed commits, review required), and clean up branches/worktrees after merge.
