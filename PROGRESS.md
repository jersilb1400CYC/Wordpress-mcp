# PROGRESS.md — loop working memory

The loop's durable memory across sessions. Keep it short and current.
Order "Next" by priority; the loop always takes the top item.

## Done

- Agentic loop scaffolding created: `scripts/verify.sh` (gate), `CLAUDE.md`,
  `LOOP.md`, `.claude/agents/reviewer.md`, `.claude/settings.json`.
- `verify.sh` confirmed PASS on the current tree (80 PHP files, JS clean).

## Failed (and why) — don't repeat these

- _(nothing yet)_

## Next

1. Define the first real work item for the loop (the goal is currently
   "mixed / general development" — narrow it to a concrete first task, e.g.
   "audit every No-Auth-reachable MCP tool for a capability check").
2. Consider adding a PHPUnit harness so the gate checks behavior, not just
   syntax; wire it into `scripts/verify.sh`.

## Notes

- No test framework yet; the gate is syntax-only. Reviewer subagent covers
  correctness/security until tests exist.
- `vendor/` is committed — never edit it, never run `composer install`.
