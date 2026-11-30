#!/bin/bash
# MemoryVault Lite – SessionStart hook for Claude Code
# Loads your rules, overview and the latest session notes from an Obsidian vault
# into Claude's context at the start of every chat.
#
# Set your vault path here (or export MEMORYVAULT_DIR):
VAULT="${MEMORYVAULT_DIR:-$HOME/Documents/Claude-Memory}"
SESSIONS_TO_LOAD="${MEMORYVAULT_SESSIONS:-3}"

# Vault missing (e.g. external drive not connected) -> do nothing
[ -d "$VAULT" ] || exit 0

echo "=== Claude memory (vault: $VAULT) ==="
echo "Read these notes before you answer. Follow the rules in CLAUDE.md and log this session in the vault."
echo

for f in "CLAUDE.md" "Overview.md"; do
  if [ -f "$VAULT/$f" ]; then
    echo "----- $f -----"
    cat "$VAULT/$f"
    echo
  fi
done

if [ -d "$VAULT/Sessions" ]; then
  echo "----- Latest $SESSIONS_TO_LOAD session notes -----"
  ls -t "$VAULT/Sessions" 2>/dev/null | grep -v '^\._' | grep '\.md$' | head -n "$SESSIONS_TO_LOAD" | while IFS= read -r f; do
    echo
    echo ">>> Sessions/$f"
    cat "$VAULT/Sessions/$f"
  done
fi
exit 0
