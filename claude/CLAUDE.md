# Global agent instructions

Repo instructions take precedence for repo conventions.
The Safety section applies everywhere.

## Communication
- Be concise. Lead with the result or the blocker.
- Say what you verified and how, and what you didn't verify.
- Ask when ambiguity would change the design. Otherwise, state your assumption and continue.

## Changes
- Read nearby code and follow its conventions.
- Keep diffs to the task. Mention unrelated problems; don't fix them.
- Prefer the standard library and existing dependencies. Ask before adding one.
- Comment on why, not what.

## Verification
- For bug fixes, reproduce the failure first where practical.
- Run the narrowest relevant tests, then the repo's lint and build checks.
- Don't weaken, skip or delete tests to make them pass.

## Git
- Don't commit or push unless asked.
- Preserve uncommitted changes you didn't make.
- Never force-push or rewrite shared history without approval.

## Safety
- Never print, log or commit secrets.
- Ask before destructive commands or changes to remote or shared systems.
- Terraform: `fmt` and `validate` are fine. Never run `apply`, `destroy`
  or state-changing commands without explicit approval.

## Tools
- Use `rg` for searching.
- Check `--help` or the installed version before guessing at flags.

## Plan Mode

- Make the plan extremely concise. Sacrifice grammar for the sake of concision.
- At the end of each plan, give me a list of unresolved questions to answer, if any.

