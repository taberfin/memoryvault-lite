---
description: Tidy the memory vault – shorten Overview.md, add summaries, archive old sessions
---
Tidy up the MemoryVault Lite vault so the start context stays small. The vault is `$MEMORYVAULT_DIR` if set, otherwise `~/Documents/Claude-Memory`. Never delete anything – only move, summarize or split out.

1. **Measure:** run `echo '{}' | bash "${CLAUDE_PLUGIN_ROOT}/memoryvault-lite.sh" | wc -c` and count the characters of `Overview.md` and `CLAUDE.md`.
2. **Sessions:** give every note in `Sessions/` without a `summary:` line in its frontmatter a one-sentence summary of what came out of it. Move sessions older than 21 days to `Sessions/Archive/`.
3. **Overview.md** (target < 2,300 characters): keep only active projects and open items. Move finished items and old decisions to `Decisions.md` (newest first).
4. **Check:** measure again – target < 9,600 bytes and no "Context truncated". Report briefly what changed.
