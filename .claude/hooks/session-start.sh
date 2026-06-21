#!/bin/bash
set -euo pipefail

# SessionStart hook: install the bundled Recon Magic skills into the user-global
# skills directory so /recon-magic-framework and the recon-* skills are available
# in every Claude Code on the web session (containers are ephemeral, so they must
# be reinstalled each session). Idempotent and non-interactive.

# Only needed in the remote (web) environment; local ~/.claude/skills persists.
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

SRC="${CLAUDE_PROJECT_DIR:-$(pwd)}/.claude/skills-bundle"
DST="$HOME/.claude/skills"

if [ ! -d "$SRC" ]; then
  echo "Recon Magic skills bundle not found at $SRC; skipping skill install." >&2
  exit 0
fi

mkdir -p "$DST"
count=0
for d in "$SRC"/*/; do
  [ -d "$d" ] || continue
  name="$(basename "$d")"
  rm -rf "${DST:?}/$name"
  cp -r "$d" "$DST/$name"
  count=$((count + 1))
done

echo "Recon Magic: installed $count skill(s) into $DST (run /recon-magic-framework)."
