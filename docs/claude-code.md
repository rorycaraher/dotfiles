# Claude and agents

## Global instructions

`claude/CLAUDE.md` is symlinked to `~/.claude/CLAUDE.md`, Claude Code's
global instructions file. It covers communication, scope of changes,
verification, git, safety (including Terraform: `fmt` and `validate` only
without approval), tools and plan mode.

Code style and build commands belong in each repo's own `AGENTS.md`.
`templates/AGENTS.md` is a skeleton to copy into other repos, with a
`CLAUDE.md` containing `@AGENTS.md`.

## settings.json

`~/.claude/settings.json` is merged, not linked, because Claude Code writes to
it. `install.sh` deep-merges the repo's `claude/settings.json` over the live
file: repo wins on shared keys, host-only keys (e.g. `autoMode`) are kept, one
rolling `settings.json.bak` is written, and only on drift.

Change managed settings in `claude/settings.json` and re-run `./install.sh`.
A `/config` change to a managed key is reverted on the next install.

Currently managed: `permissions.defaultMode: auto`, a `Stop` hook that renders
the `dumb` skill's context gauge if installed, the `frontend-design` plugin,
`theme: dark`.

## MCP

No global MCP servers: they cost context every session. Add at project scope.
