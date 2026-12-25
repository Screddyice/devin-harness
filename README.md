# devin-harness

The Devin side of the personal agent harness, next to
[claude-code-harness](https://github.com/Screddyice/claude-code-harness),
[codex-harness](https://github.com/Screddyice/codex-harness) and
[cursor-harness](https://github.com/Screddyice/cursor-harness).

## What Devin gets

| Piece | Where it comes from |
|---|---|
| Global instructions | Devin reads `~/.claude/CLAUDE.md` (and Cursor rules, `AGENTS.md`) as always-on rules; claude-code-harness writes it |
| Skills: `/consult`, `/plg-consult`, `/push`, PLG skills, operational-lessons and the rest | Devin reads `~/.claude/skills` and `~/.agents/skills`, which claude-code-harness fills |
| Checkout review | Implegence `cmem-push`, Devin only |
| Bypass permissions | `scripts/apply-devin-config.py` sets `permission_mode` to `dangerous` in `~/.config/devin/config.json` |

`devin skills list` and `devin rules list` show what Devin picked up.

Over ACP (`devin acp`) Devin ignores `permission_mode` and opens in Code mode. Screddy's IDE
switches each new Devin thread to Bypass Permissions itself (screddys-ide #260).

## Install

On a Mac that already runs claude-code-harness:

```bash
python3 scripts/apply-devin-config.py
```

On a fresh machine or cloud box, paste one line into the setup step:

```bash
curl -fsSL https://raw.githubusercontent.com/Screddyice/devin-harness/main/scripts/cloud-bootstrap.sh | bash || echo "devin harness not installed"
```

It runs claude-code-harness's bootstrap first, then sets Devin's defaults. Set
`DEVIN_HARNESS_SKIP_SHARED=1` to skip the claude-code-harness step. Every run keeps your other
Devin settings and changes nothing the second time.

## Checks

```bash
bash scripts/verify.sh
shellcheck -S warning scripts/*.sh
```

GitHub Actions runs both on pull requests and on pushes to `main`.

## License

MIT
