# Rules for this memory

This folder is Claude's long-term memory. At the start of every Claude Code chat, this file, `Overview.md` and the latest session notes are loaded automatically.

## Structure
- `Overview.md` – active projects, key decisions, open items, latest sessions
- `Sessions/` – one log per working session: `YYYY-MM-DD – Short topic.md`

## Session note
For every session with real work (not a quick one-off question), create a note in `Sessions/` and keep it current:

```markdown
---
date: YYYY-MM-DD
tags: [session]
---
# Topic
## Goal
## Decisions
(each with a short reason)
## Result
## Open items
```

## At the end of every session
- Update `Overview.md`: link the new session, update open items, remove finished ones

## Style
- Concise, bullet points over prose
- Never write passwords, keys or other secrets into notes
