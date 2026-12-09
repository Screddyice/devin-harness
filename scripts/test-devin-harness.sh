#!/usr/bin/env bash
# Tests scripts/apply-devin-config.py and scripts/cloud-bootstrap.sh against local repos.
set -eu

repo="$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL $*" >&2; exit 1; }
export HOME="$tmp/home"
mkdir -p "$HOME"

cfg="$tmp/devin/config.json"
mkdir -p "$(dirname "$cfg")"
printf '{"devin":{"org_id":"x"},"hooks":{"Stop":[]}}\n' > "$cfg"
python3 "$repo/scripts/apply-devin-config.py" "$cfg" | grep -q updated || fail "first run did not update"
[ "$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["permission_mode"])' "$cfg")" = dangerous ] \
  || fail "permission_mode not set to dangerous"
python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); assert d["devin"]=={"org_id":"x"} and "Stop" in d["hooks"]' "$cfg" \
  || fail "other settings were not kept"
python3 "$repo/scripts/apply-devin-config.py" "$cfg" | grep -q "already set" || fail "second run changed the file"
[ "$(stat -f %Lp "$cfg" 2>/dev/null || stat -c %a "$cfg")" = 600 ] || fail "config is not owner-only"
python3 "$repo/scripts/apply-devin-config.py" "$tmp/new/config.json" >/dev/null && [ -f "$tmp/new/config.json" ] \
  || fail "missing config was not created"
printf '[]\n' > "$tmp/list.json"
if python3 "$repo/scripts/apply-devin-config.py" "$tmp/list.json" 2>/dev/null; then fail "non-object config accepted"; fi

# Bootstrap from this checkout's committed state, skipping the shared claude-code-harness step.
git -C "$repo" rev-parse HEAD >/dev/null 2>&1 || fail "run from a git checkout"
DEVIN_HARNESS_REPO="$repo" DEVIN_HARNESS_REF="$(git -C "$repo" rev-parse --abbrev-ref HEAD)" \
  DEVIN_HARNESS_SKIP_SHARED=1 bash "$repo/scripts/cloud-bootstrap.sh" >"$tmp/out" 2>&1 \
  || fail "bootstrap failed: $(cat "$tmp/out")"
grep -q dangerous "$HOME/.config/devin/config.json" || fail "bootstrap did not set bypass"
grep -q "Devin harness" "$tmp/out" || fail "bootstrap did not report"

echo "OK test-devin-harness"
