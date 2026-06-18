# PROGRESS.md — loop working memory

The loop's durable memory across sessions. Keep it short and current.
Order "Next" by priority; the loop always takes the top item.

## Done

- Agentic loop scaffolding created: `scripts/verify.sh` (gate), `CLAUDE.md`,
  `LOOP.md`, `.claude/agents/reviewer.md`, `.claude/settings.json`.
- `verify.sh` confirmed PASS on the current tree (80 PHP files, JS clean).
- Supervised dry run completed (2026-06-18): reviewer subagent ran in a fresh
  context and produced a 10-item security backlog (see Next). Loop verified
  end-to-end (gate green + adversarial review functional).

## Failed (and why) — don't repeat these

- _(nothing yet)_

## Next

Backlog below was produced by the dry-run security audit (reviewer subagent,
fresh context, 2026-06-18). Ordered by severity. Each is a loop work item;
take the top one, fix, run `./scripts/verify.sh`, re-run the reviewer, repeat.
**Do not start fixing until a human confirms scope** — this is third-party
AI Engine plugin code.

1. **`labs/mcp.php` `/upload` route is `__return_true` + hardcoded `wp_set_current_user(1)`**
   — move the transient-token check into `permission_callback`; replace UID-1
   with `$this->core->get_admin_user()`.
2. **No-Auth path grants full admin-tool access (`handle_noauth_access`)** —
   every `accessLevel=admin` tool (create_user, update_option, delete_post…)
   is reachable by anyone with the URL token. Restrict the no-auth path to
   read-only tools, or complete the documented legacy removal (deadline
   2026-07-01).
3. **`wp_update_option` (mcp-core.php ~970)** writes any key with `autoload=yes`
   and no value sanitization → `active_plugins`/`siteurl` poisoning = RCE.
   Add a sensitive-key denylist; gate behind the read-only restriction above.
4. **Token verification uses `strpos`, not `hash_equals`** (mcp.php ~302); token
   stored plaintext in options. Use `hash_equals` on the extracted segment.
5. **`/oauth/register` `__return_true`** (mcp-oauth.php ~200) — unlimited
   unauthenticated client registration → DB-bloat DoS. Add cap/rate-limit.
6. **Token leaks**: route at mcp.php ~168 missing `show_in_index => false`;
   `?token=` query-param fallback (~278) exposes token in logs/referrer.
7. **`/oauth/revoke` `__return_true`** (mcp-oauth.php ~625) — require owning
   `client_id` per RFC 7009. (Low severity given 48-byte tokens.)
8. **Correctness bugs (data silently mangled, not security):**
   `wp_update_user` runs `user_pass` through `sanitize_text_field`;
   `wp_update_post` runs array field `post_category` through
   `sanitize_text_field` (becomes `"Array"`, silently dropped).
9. Consider adding a PHPUnit harness so the gate checks behavior, not just
   syntax; wire it into `scripts/verify.sh`. Several findings above are
   regression-test candidates.

## Notes

- No test framework yet; the gate is syntax-only. Reviewer subagent covers
  correctness/security until tests exist.
- `vendor/` is committed — never edit it, never run `composer install`.
