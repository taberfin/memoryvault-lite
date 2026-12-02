# MemoryVault Lite

**Long-term memory for Claude Code – in an Obsidian vault you own.**

<p align="center"><img src="assets/demo.svg" alt="Illustration: a new Claude Code chat that already knows the project" width="760"></p>

Claude Code starts every chat from zero. MemoryVault Lite fixes that with one small `SessionStart` hook: at the start of every chat, Claude reads your rules, your project overview and your latest session notes from a plain Markdown folder. Claude then logs each working session there itself.

No database, no server, no dependencies: just `bash` and Markdown files you can read and edit in Obsidian (or any editor).

```
Claude-Memory/
├── CLAUDE.md      rules Claude follows (log sessions, update overview)
├── Overview.md    projects, decisions, open items
└── Sessions/      one note per working session
```

## How it works

| When | What happens |
|---|---|
| Chat starts | The hook prints `CLAUDE.md`, `Overview.md` and the last 3 session notes. Claude Code adds that to the context. |
| While working | Following `CLAUDE.md`, Claude creates a session note and keeps `Overview.md` up to date. |
| Next chat | Claude already knows what happened last time. |

## Quick install as a Claude Code plugin

**1. Add the plugin** (inside Claude Code):
```
/plugin marketplace add taberfin/memoryvault-lite
/plugin install memoryvault-lite@taberfin
```

**2. Create your vault** from the template:
```bash
git clone --depth 1 https://github.com/taberfin/memoryvault-lite /tmp/mvl && cp -R /tmp/mvl/vault ~/Documents/Claude-Memory
```
Vault somewhere else? Set `export MEMORYVAULT_DIR=/path/to/vault` in your shell profile.

**3. Start a new chat** and ask: *"What do you know about my projects?"*

Prefer to install by hand? Follow the manual setup below.

## Manual setup (macOS / Linux, about 2 minutes)

**1. Copy the vault template** wherever you like:
```bash
cp -R vault ~/Documents/Claude-Memory
```

**2. Install the hook:**
```bash
mkdir -p ~/.claude/hooks
cp memoryvault-lite.sh ~/.claude/hooks/
chmod +x ~/.claude/hooks/memoryvault-lite.sh
```
If your vault is not at `~/Documents/Claude-Memory`, edit the `VAULT=` line at the top of the script.

**3. Register it** in `~/.claude/settings.json` (merge with existing `hooks` if you have some):
```json
{
  "hooks": {
    "SessionStart": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash ~/.claude/hooks/memoryvault-lite.sh 2>/dev/null || true",
            "timeout": 15
          }
        ]
      }
    ]
  }
}
```

**4. Start a new chat** in Claude Code and ask: *"What do you know about my projects?"*

Optional: open the folder in [Obsidian](https://obsidian.md) as a vault to browse and link your notes.

## Tips
- Only the overview and the latest sessions are loaded, so the context stays small. Change the number with `MEMORYVAULT_SESSIONS=5`.
- Vault on an external drive? If it's not connected, the hook does nothing.
- **Don't put secrets in the vault.** Whatever the hook prints is sent to the model like any chat message.

## Example prompts

Once the hook is running, try these in a new chat:
1. *"What do you know about my projects?"* – Claude summarizes `Overview.md`.
2. *"What did we do last session, and what's still open?"* – Claude reads the latest session note.
3. *"Log this session and update the overview."* – Claude writes a note to `Sessions/` and updates `Overview.md`.

## What it does on your machine

- Runs one local `bash` script at the start of each chat. It only **reads** `CLAUDE.md`, `Overview.md` and the newest files in `Sessions/` from the folder you choose, and prints them.
- No network access, no telemetry, no data collection. Nothing leaves your computer except what Claude Code itself sends to the model as part of the chat.
- Notes are only written by Claude, following the rules in your `CLAUDE.md` – you can read and edit every file.

## Troubleshooting

| Problem | Fix |
|---|---|
| Claude doesn't know anything at chat start | Check that the vault exists at `~/Documents/Claude-Memory` or that `MEMORYVAULT_DIR` points to it. Start a **new** chat after installing. |
| Hook runs but no session notes appear | Make sure `Sessions/` exists and contains `.md` files. Ask Claude to *"log this session"*. |
| Too much context loaded | Lower `MEMORYVAULT_SESSIONS` (default 3). |
| Test the hook by hand | `MEMORYVAULT_DIR=~/Documents/Claude-Memory bash memoryvault-lite.sh` should print your notes. |

## Support

Questions or bugs: please open a [GitHub issue](https://github.com/taberfin/memoryvault-lite/issues).

## Want Claude to actually get to know you?

Lite remembers your **projects**. The full version also learns **how you work**:

| | Lite (free) | [MemoryVault](https://gum.co/u/oqfdogoi) |
|---|:---:|:---:|
| Loads overview + latest sessions at startup | ✅ | ✅ |
| **Profile `About me.md`**: Claude records your preferences, corrections and working style and follows them in every chat | – | ✅ |
| Reminder hook if Claude forgets to log a session | – | ✅ |
| One-command installer (backs up settings, never overwrites notes) + uninstaller | – | ✅ |
| Templates for sessions, projects, knowledge notes | – | ✅ |
| PDF guide with troubleshooting | – | ✅ |
| English **and** German version | – | ✅ |

👉 **[Get MemoryVault](https://taberfin.gumroad.com/l/memoryvault/LAUNCH?utm_source=github&utm_medium=readme&utm_campaign=fokus-dez)** – 30% off for the first 20 buyers (code `LAUNCH`, applied via the link)

📄 Bonus: free **[Claude Code cheat sheet](https://gum.co/u/fiwki3md)** (PDF, 2 pages) · [Deutsch](https://taberfin.gumroad.com/l/claude-code-spickzettel?utm_source=github&utm_medium=readme&utm_campaign=fokus-dez)

---

### Deutsch (kurz)
Claude Code vergisst nach jedem Chat alles. MemoryVault Lite lädt beim Start deine Regeln, die Projektübersicht und die letzten Sessions aus einem Obsidian-Vault. Die Einrichtung steht oben. Die **Vollversion auf Deutsch**, mit Profil „Über mich“, Installer und Anleitung, gibt es [hier](https://gum.co/u/oqfdogoi).

---

MIT License · MemoryVault is an independent project and is not affiliated with Anthropic. "Claude" and "Claude Code" are trademarks of Anthropic.
