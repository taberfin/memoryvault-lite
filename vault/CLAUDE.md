# Rules for this memory

This folder is Claude's long-term memory. At the start of every Claude Code chat, this file, `Overview.md` and the result of the last session are loaded automatically; all other notes appear as a one-line index and are opened on demand. The whole start context stays under ~9,600 bytes.

## Structure
- `Overview.md` – active projects and open items only (keep it under ~2,300 characters)
- `Sessions/` – one log per working session: `YYYY-MM-DD – Short topic.md`

## Session note
For every session with real work (not a quick one-off question), create a note in `Sessions/` and keep it current:

```markdown
---
date: YYYY-MM-DD
tags: [session]
summary: One sentence on what came out of it (shown in the index)
---
# Topic
## Goal
## Decisions
(each with a short reason)
## Result
## Open items
```

## At the end of every session
- Set `summary:` in the session note
- Update `Overview.md`: update open items, remove finished ones. No session lists – the index does that

## Keep it compact
- If the start context says "truncated", or once a week: run `/memoryvault-lite:tidy`

## Style
- Concise, bullet points over prose
- Never write passwords, keys or other secrets into notes
