# AGENTS.md

`devin-harness` is the Devin side of the personal agent harness. It owns Devin-only pieces:
Devin's default settings and the one-line setup for a new machine.

- Devin reads the Claude rules and skills, so global instructions, skills (`/consult`, `/push`)
  and the shared cloud components live in
  [claude-code-harness](https://github.com/Screddyice/claude-code-harness).
- Codex lives in [codex-harness](https://github.com/Screddyice/codex-harness), Cursor in
  [cursor-harness](https://github.com/Screddyice/cursor-harness).
- Review hooks, the `consult_peer` server and JEV live in [llm-jury](https://github.com/Screddyice/llm-jury).

Don't copy instruction text or skills into this repo; link or reuse claude-code-harness.

## Checks

```bash
bash scripts/verify.sh            # every script parses, then the tests run
shellcheck -S warning scripts/*.sh
```

Never commit secrets, tokens, account identifiers, client names or `/Users/<name>/...` paths.
Every change goes through a pull request; CI is GitHub Actions (`.github/workflows/ci.yml`).
