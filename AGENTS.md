# AGENTS.md

This file provides guidance to Claude Code (claude.ai/code) and other agents
when working with code in this repository. `CLAUDE.md` is a one-line
`@AGENTS.md` shim so Claude Code reads it too.

A macOS dotfiles repo: Homebrew bundle and symlinked configs. No build, no
test suite, no linter. CI (`.github/workflows/ci.yml`) only runs the checks
below.

## Commands

| | |
|---|---|
| `./bootstrap.sh [-n]` | install Homebrew if missing, then `brew bundle` the `Brewfile` |
| `./install.sh [-n]` | symlink managed paths, merge `~/.claude/settings.json` and Karabiner rules, make runtime dirs, `mise install` |
| `./macos.sh [-n]` | apply macOS `defaults` (see the script for the set); writes only on drift, then restarts affected UI. Opt-in, never called by `install.sh` |
| `./docs.sh [-n]` | regenerate the tables in `docs/` between `<!-- BEGIN/END generated: … -->` markers; writes only on drift |
| `brew bundle check` | verify Brewfile deps are satisfied |

- Every script takes `--dry-run`/`-n`. **Dry-run first** whenever you change
  script logic — it's the only safety net.
- Pre-handoff check: `bash -n *.sh lib/*.sh` and `zsh -n zsh/config/*.zsh`.
  CI adds two more: `install.sh` run twice against a throwaway `HOME` (the
  second run must change nothing), and `./docs.sh` leaving `docs/` clean.

## Architecture

**`lib/paths.sh` `PAIRS` is the single source of truth for managed
symlinks.** Each entry is `"<repo-relative source>::<absolute dest>"`.
`install.sh` iterates it — adding a managed dotfile means adding one line
here, nothing else.

**Two files are deliberate exceptions** — not in `PAIRS`, because the app
that owns each one writes to it. `install.sh` merges into them with `jq`,
keeps one rolling `.bak`, and writes only on drift.

- `~/.claude/settings.json`: `merge_claude_settings()` deep-merges the repo's
  `claude/settings.json` (portable keys only) *over* the live file (the
  `autoMode` block, `/config` changes). Repo wins on shared keys; host-only
  keys are preserved. Change those settings in `claude/settings.json` and
  re-run `install.sh`, never via `/config`.
- `~/.config/karabiner/karabiner.json`: `merge_karabiner_rules()` upserts the
  rules in `karabiner/capslock-nav.json` into the selected profile, matched by
  rule `description`. Other rules are kept. Karabiner hot-reloads the file, so
  there is no manual import. Renaming a rule's `description` leaves the old
  one behind as an orphan.

**`install.sh` is idempotent.** `link()` handles three cases: already-correct
symlink (noop), any other symlink (silent relink), real file/dir (timestamped
`.bak.<stamp>` then link). That `.bak` is the whole safety net — no prompts,
no snapshots, no restore script. The `settings.json` merge keeps one rolling
`settings.json.bak`.

**zsh config is numbered fragments.** `zsh/zshrc` sources
`~/.config/zsh/*.zsh` in lexical order, then `~/.config/zsh-private/*.zsh`
(host-specific, never committed, loaded if present). `zsh/config/` is
symlinked as a whole directory. Numbering: `00` PATH, `10` shell core, `20`
per-tool config, `40` shell hooks that must run after tools exist
(`mise activate`, `direnv hook`), `90+` prompt and plugins last. New topic =
new numbered file. `00-path.zsh` sets `typeset -U path`, so prepends never
duplicate; add directories as `path=(~/dir(N/) $path)` (skipped if missing).

**Two host-specific escape hatches, same shape:**
`~/.config/zsh-private/*.zsh` (shell) and `~/.config/mise/conf.d/*.toml`
(mise tools) — both auto-loaded by their tool, both unmanaged, both gitignored.

**Standalone scripts don't live here.** They belong in a separate repo
(`~/tools/bin`), which this repo does not put on `PATH`; a host that wants it
adds it in `zsh-private/`. Config goes in this repo, programs in that one.

**`nvim/` is symlinked whole to `~/.config/nvim`.** `init.lua` sets the
leader, then loads `lua/config/{options,keymaps,lsp,lazy}`. lazy.nvim loads
one plugin spec per file in `lua/plugins/`; `lazy-lock.json` is committed.
LSP uses native `vim.lsp.enable()` — one `lsp/<server>.lua` per server,
enabled in `config/lsp.lua`. Language servers come from the `Brewfile`
(npm-distributed ones from `mise/config.toml`), not Mason. Per-filetype options go in `after/ftplugin/<ft>.lua`.

**Tool ownership boundaries:** `mise` = language runtimes + version-sensitive
tools (pinned per-repo in `mise.toml`; global `mise/config.toml` stays thin).
npm-distributed tools are `npm:` entries in global `mise/config.toml`, so
Homebrew never pulls in Node. `direnv` = env vars. Homebrew = leaf CLI tools +
all casks. `tf` (in `zsh/config/20-terraform.zsh`) runs `${TF_BINARY:-tofu}`; a host needing
Terraform sets `TF_BINARY=terraform` in `zsh-private/`.

**`claude/` and `templates/` are deployed payloads, not repo meta.**
`claude/CLAUDE.md` holds the *global* agent instructions this repo installs to
`~/.claude/CLAUDE.md` — unrelated to this file. `claude/settings.json` is
merged (above). `templates/AGENTS.md` is a skeleton to copy into *other*
projects.

## Docs

`README.md` stays a few lines; reference lives in `docs/`, one page per topic
(index in `docs/README.md`). **When a change alters behaviour a doc describes,
update that doc in the same change.** Aliases, key bindings, managed symlinks,
macOS defaults, LSP servers, Brewfile tools, Caps Lock rules and the `claude/`
settings each have a page.

- Tables between `<!-- BEGIN generated: … -->` markers (aliases, symlinks,
  macOS defaults) are generated. Run `./docs.sh`; never hand-edit them.
- Everything else in `docs/` is hand-written: edit it directly.
- A new topic gets a new page linked from `docs/README.md`. A new generated
  table needs a generator in `docs.sh` plus its marker pair.

## Comments

Default to none. Comment only what the code can't say: a non-obvious *why*,
a gotcha, a constraint, a reference.

- Never restate the next line.
- No banner/divider comments.
- One line. A paragraph belongs in the commit message or a doc.
- File-top line only if the filename doesn't already say it.

e.g. `# syntax-highlighting cat, no pager`
not  `# cat replacement — syntax highlighting, no line numbers or paging by
default, so it behaves like plain cat unless you ask for more`

## Conventions

- Every script: `set -euo pipefail`, then
  `DOTFILES="$(cd "$(dirname "$0")" && pwd)"`, then source `lib/ui.sh`
  (+ `lib/paths.sh` where needed). Output only through `lib/ui.sh` helpers
  (`step`, `tag`, `dry`, `warn`, `err`) — they handle `NO_COLOR` / non-TTY.
- Host-neutral language only. Never "personal" / "work" machine — say "a host
  that …".
- Don't add `jq` to the `Brewfile`; macOS ships `/usr/bin/jq` and the scripts
  rely on it.
