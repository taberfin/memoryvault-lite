#!/bin/bash
# MemoryVault Lite – SessionStart hook for Claude Code (v1.1, compact) – same core as the full MemoryVault
# Loads rules, profile, overview and the last session's result in full; every other note only
# as a one-line index entry that Claude opens on demand. Output never exceeds BUDGET bytes
# (Claude Code shows hook output above ~10,000 characters only as a short preview).
# Config: ~/.claude/memoryvault/config (full version) or env MEMORYVAULT_DIR / MEMORYVAULT_LANG (Lite).
CONFIG="$HOME/.claude/memoryvault/config"
# shellcheck disable=SC1090
[ -f "$CONFIG" ] && . "$CONFIG"
VAULT="${MEMORYVAULT_DIR:-${VAULT:-$HOME/Documents/Claude-Memory}}"
LANGUAGE="${MEMORYVAULT_LANG:-${LANGUAGE:-en}}"
BUDGET="${MEMORYVAULT_BUDGET:-${BUDGET:-9600}}"
INDEX_SESSIONS="${MEMORYVAULT_INDEX_SESSIONS:-${INDEX_SESSIONS:-6}}"

[ -d "$VAULT" ] || exit 0          # vault missing (e.g. external drive unplugged) -> do nothing
INPUT=$(cat 2>/dev/null)

if [ "$LANGUAGE" = "de" ]; then
  PROFILE="Über mich.md"; OVERVIEW="Übersicht.md"; PROJ="Projekte"; KNOW="Wissen"
  RES="Ergebnis|Offene Punkte"
  T_HEAD="=== Claude-Gedächtnis (Vault: $VAULT) ==="
  T_INTRO="Regeln, Profil und Übersicht stehen unten vollständig, alle anderen Notizen nur als Inhaltsverzeichnis. Öffne eine Notiz mit Read ($VAULT/<Pfad>.md), sobald sie für die Aufgabe wichtig ist. Halte dich an CLAUDE.md und protokolliere diese Session im Vault."
  T_RULES="Regeln"; T_PROFILE="Profil des Nutzers – danach richten"; T_OVER="Übersicht"
  T_LAST="Letzte Session (Ergebnis + Offene Punkte)"; T_MATCH="Passend zum Ordner"; T_INDEX="Inhaltsverzeichnis (bei Bedarf öffnen)"
  T_OLDER="ältere Sessions in Sessions/ und Sessions/Archiv/"; T_CUT="gekürzt – vollständig in"; T_BUDGET="Kontext gekürzt (Budget %s Bytes) – Rest im Vault, aufräumen mit /memoryvault-tidy"
else
  PROFILE="About me.md"; OVERVIEW="Overview.md"; PROJ="Projects"; KNOW="Knowledge"
  RES="Result|Open items|Ergebnis|Offene Punkte"
  T_HEAD="=== Claude memory (vault: $VAULT) ==="
  T_INTRO="Rules, profile and overview are shown in full below; every other note only as an index line. Open a note with Read ($VAULT/<path>.md) as soon as it matters for the task. Follow CLAUDE.md and log this session in the vault."
  T_RULES="rules"; T_PROFILE="user profile – adapt to it"; T_OVER="overview"
  T_LAST="Last session (result + open items)"; T_MATCH="Matching the folder"; T_INDEX="Index (open when needed)"
  T_OLDER="older sessions in Sessions/ and Sessions/Archive/"; T_CUT="truncated – full text in"; T_BUDGET="Context truncated (budget %s bytes) – rest is in the vault, tidy up with /memoryvault-tidy"
fi

# Remember session start (used by the reminder hook of the full version)
SID=$(printf '%s' "$INPUT" | perl -ne 'print $1 if /"session_id"\s*:\s*"([^"]+)"/')
if [ -n "$SID" ] && [ -f "$CONFIG" ]; then   # full version only; Lite writes nothing
  STATE="$HOME/.claude/memoryvault/state"; mkdir -p "$STATE" 2>/dev/null && touch "$STATE/$SID.start"
  find "$STATE" -type f -mtime +14 -delete 2>/dev/null
fi
CWD=$(printf '%s' "$INPUT" | perl -ne 'print $1 if /"cwd"\s*:\s*"([^"]+)"/')

# One index line per note: frontmatter summary:, else first line under Result/Ergebnis, Goal/Ziel, else first text line
index() { # maxchars, then relative paths on stdin
  tr '\n' '\0' | xargs -0 perl -CSDA -Mutf8 -e '
    my ($v,$max,@f)=@ARGV;
    for my $rel (@f) { open(my $h,"<:encoding(UTF-8)","$v/$rel") or next; my @l=<$h>; close $h; chomp @l;
      my ($s,%sec,$cur,$first)=(""); my $i=0;
      if (@l && $l[0]=~/^---\s*$/) { for ($i=1;$i<@l && $l[$i]!~/^---\s*$/;$i++) {
          $s=$1 if $l[$i]=~/^(?:summary|zusammenfassung)\s*:\s*"?(.*?)"?\s*$/i } $i++ }
      for (;$i<@l;$i++) { my $t=$l[$i];
        if ($t=~/^##\s+(.*)/) { $cur=lc $1; next } next if $t=~/^\s*$/ || $t=~/^#/;
        $t=~s/^\s*[-*]\s+//; $t=~s/\[\[([^\]|]*\|)?([^\]]*)\]\]/$2/g; $t=~s/\*\*//g;
        $first//=$t; $sec{$cur}//=$t if defined $cur }
      unless ($s) { for (keys %sec) { $s=$sec{$_} if /^(result|ergebnis)/ }
        unless ($s) { for (keys %sec) { $s=$sec{$_} if /^(goal|ziel)/ } } $s||=$first//"" }
      $s=substr($s,0,$max-1)."…" if length($s)>$max; (my $n=$rel)=~s/\.md$//;
      print "- $n", ($s ne "" ? " — $s" : ""), "\n" }' "$VAULT" "$1"
}

show() { # label, relative file, maxchars [, awk filter]
  [ -f "$VAULT/$2" ] || return
  echo "----- $1 -----"
  if [ -n "$4" ]; then awk "$4" "$VAULT/$2"; else cat "$VAULT/$2"; fi | perl -CSDA -Mutf8 -e '
    my ($max,$rel,$cut)=@ARGV; local $/; my $t=<STDIN>; $t=~s/^---\n.*?\n---\n//s;
    if (length($t)>$max) { $t=substr($t,0,$max); $t=~s/\n[^\n]*\z//; $t.="\n[… $cut $rel]" }
    print $t,"\n";' "$3" "$2" "$T_CUT"
  echo
}

notes() { # folder -> relative paths, newest first (file names start with YYYY-MM-DD)
  [ -d "$VAULT/$1" ] || return
  ls "$VAULT/$1" 2>/dev/null | sort -r | grep -v '^\._' | grep '\.md$' | sed "s|^|$1/|"
}

output() {
  echo "$T_HEAD"; echo "$T_INTRO"; echo
  show "CLAUDE.md ($T_RULES)" "CLAUDE.md" 2600
  show "$PROFILE ($T_PROFILE)" "$PROFILE" 2400
  show "$OVERVIEW ($T_OVER)" "$OVERVIEW" 2400
  LAST=$(notes Sessions | head -n 1)
  [ -n "$LAST" ] && show "$T_LAST: ${LAST%.md}" "$LAST" 900 "/^## /{z=(\$0 ~ /^## ($RES)/)} z"

  NAME=$(basename "$CWD" 2>/dev/null)
  case "$NAME" in ""|/|scratch-*|"$USER"|Desktop|Documents|Downloads|Dokumente) NAME="";; esac
  if [ -n "$NAME" ] && [ ${#NAME} -ge 4 ]; then
    HITS=$(cd "$VAULT" && grep -ril --include='*.md' -- "$NAME" Sessions "$PROJ" "$KNOW" 2>/dev/null | grep -v '/\._' | head -n 3)
    [ -n "$HITS" ] && { echo "----- $T_MATCH „$NAME“ -----"; printf '%s\n' "$HITS" | index 60; echo; }
  fi

  echo "----- $T_INDEX -----"
  notes Sessions | sed -n "2,$((INDEX_SESSIONS + 1))p" | index 70
  OLDER=$(notes Sessions | sed -n "$((INDEX_SESSIONS + 2)),\$p" | wc -l | tr -d ' ')
  [ "$OLDER" -gt 0 ] && echo "- … $OLDER $T_OLDER"
  { notes "$PROJ"; notes "$KNOW"; } | index 55
}

output | perl -e 'my ($max,$msg)=@ARGV; local $/; my $t=<STDIN>;
  if (length($t)>$max) { $t=substr($t,0,$max); $t=~s/\n[^\n]*\z//; $t.="\n[… ".sprintf($msg,$max)."]\n" }
  print $t;' "$BUDGET" "$T_BUDGET"
exit 0
