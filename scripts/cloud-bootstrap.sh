#!/usr/bin/env bash
# Put the current Devin harness on a machine (a cloud box or a new Mac). Paste one line into
# the environment's setup step:
#
#   curl -fsSL https://raw.githubusercontent.com/Screddyice/devin-harness/main/scripts/cloud-bootstrap.sh | bash || echo "devin harness not installed"
#
# Devin reads the Claude rules (~/.claude/CLAUDE.md) and skills (~/.claude/skills,
# ~/.agents/skills), so the shared pieces come from claude-code-harness's own bootstrap:
# the global instructions, /consult, /push, operational-lessons and token tracking. This script
# then sets Devin's own default with scripts/apply-devin-config.py: bypass permissions.
#
# DEVIN_HARNESS_REPO / DEVIN_HARNESS_REF and CLOUD_SKILLS_REPO / CLOUD_SKILLS_REF override where
# this repo and claude-code-harness come from (default: GitHub, main). DEVIN_HARNESS_SKIP_SHARED=1
# skips the claude-code-harness step (for a Mac that already runs it).
set -euo pipefail

src="${DEVIN_HARNESS_REPO:-https://github.com/Screddyice/devin-harness.git}"
ref="${DEVIN_HARNESS_REF:-main}"
dest="$HOME/.local/share/devin-harness"
if [ -d "$dest/.git" ] && git -C "$dest" fetch -q --depth 1 origin "$ref" 2>/dev/null \
    && git -C "$dest" checkout -q --detach FETCH_HEAD 2>/dev/null; then
  :
else
  rm -rf "$dest"
  mkdir -p "$(dirname "$dest")"
  git clone -q --depth 1 --branch "$ref" "$src" "$dest"
fi

if [ -z "${DEVIN_HARNESS_SKIP_SHARED:-}" ]; then
  shared_src="${CLOUD_SKILLS_REPO:-https://github.com/Screddyice/claude-code-harness.git}"
  shared_ref="${CLOUD_SKILLS_REF:-main}"
  shared_tmp="$(mktemp -d)"
  trap 'rm -rf "$shared_tmp"' EXIT
  git clone -q --depth 1 --branch "$shared_ref" "$shared_src" "$shared_tmp/cch"
  CLOUD_SKILLS_REPO="$shared_src" CLOUD_SKILLS_REF="$shared_ref" \
    bash "$shared_tmp/cch/scripts/cloud-bootstrap.sh" "$@"
fi

python3 "$dest/scripts/apply-devin-config.py"
echo "cloud-bootstrap: Devin harness $(git -C "$dest" rev-parse --short HEAD) installed"
