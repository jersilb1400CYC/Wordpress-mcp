# CLAUDE.md — AI Engine / WordPress MCP

WordPress plugin (**AI Engine**) that exposes 30+ Model-Context-Protocol tools
so MCP clients can read/write posts, media, users, taxonomies, themes and
plugins on a WordPress site. MCP code lives under `labs/`.

## Build / verify commands

- **Verify (the loop gate):** `./scripts/verify.sh` — PHP lint on all
  non-vendor PHP + JS syntax check. Must exit 0.
- **Lint one file:** `php -l path/to/file.php`
- **Dependencies are vendored** in `vendor/` (no `composer install` needed,
  no `composer.json` at root). Do not edit anything under `vendor/`.
- There is **no test suite yet**. If you add PHPUnit, wire it into
  `scripts/verify.sh` and make it part of the gate.

## Layout

- `ai-engine.php` — plugin entry point.
- `classes/` — core plugin (engines, modules, REST, query, services).
- `labs/` — MCP server: `mcp-core.php` (the 30+ tools), `mcp-rest.php`
  (REST/JSON-RPC endpoints), `mcp-oauth.php`, `mcp.js` (Node relay), `mcp.md`.
- `constants/`, `common/`, `app/` (frontend JS), `themes/`, `images/`.

## Conventions

- Match the surrounding code: this codebase uses spaces inside parens
  `foo( $bar )`, `snake_case` functions, and WordPress core APIs.
- **Always sanitize input** (`sanitize_text_field`, `sanitize_key`,
  `sanitize_email`, `absint`, etc.) and **escape output** (`esc_html`,
  `esc_attr`, `esc_url`).
- Every REST route needs a real `permission_callback` — never
  `__return_true` on a route that mutates data.
- This plugin can run unauthenticated via the **No-Auth URL** feature; treat
  any tool reachable that way as internet-facing and capability-gated.

## Loop contract (read this before working unattended)

1. **Gather → act → verify → repeat.** After any change, run
   `./scripts/verify.sh`. Do not declare work done until it exits 0.
2. **Fresh-context review.** Before finishing a unit of work, dispatch the
   `reviewer` subagent (`.claude/agents/reviewer.md`). It runs in a clean
   context so it cannot defend code it just wrote. Resolve every numbered
   issue or record why it's out of scope. The worker never grades its own work.
3. **Two-correction rule.** If corrected twice on the same issue, stop:
   `/clear`, bank the lesson below, and restart with a better prompt.
4. **End-of-session learning pass.** Before ending a session:
   - Append any repeatable lesson here as a short imperative rule.
   - Delete rules this session proved unnecessary.
   - Update `PROGRESS.md`: what's done, what failed **and why**, what's next.

## Permissions / safety

`.claude/settings.json` gates autonomous actions. `git push`, `rm`, and
network calls are denied — surface them to the human instead of acting.

## Lessons (append below; keep each to one imperative line)

<!-- e.g. "Run scripts/verify.sh, not php -l alone — it also checks JS." -->
