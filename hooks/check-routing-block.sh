#!/usr/bin/env bash
# SessionStart hook: reports when the routing block /arknet:init wrote into
# the project's CLAUDE.md no longer matches skills/init/routing-block.md of
# the installed plugin. The block belongs to the plugin; after a plugin
# update nobody re-runs /arknet:init, so without this notice the block stays
# on an old wording for good.
#
# Compared is everything from the opening marker line to the closing marker
# line, both included, against the whole block file -- after dropping
# carriage returns and trailing whitespace on each line, so a CRLF checkout
# or an editor that strips trailing blanks does not count as a change. Any
# other difference, a hand edit included, counts as out of date.
#
# Silent when the two match, when the project has no CLAUDE.md or no block,
# and when the opening marker carries an edition attribute
# (<!-- arknet:init edition=... -->): such a block is written and kept
# current by another edition's setup, not by this plugin.
#
# Needs no arknet server, so it is separate from hooks/check-arknet-compat.sh
# and hooks/report-project-anchor.sh. Never the reason a session fails to
# start -- any failure here exits silently.
set -u

PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
BLOCK_FILE="$PLUGIN_ROOT/skills/init/routing-block.md"

command -v jq >/dev/null 2>&1 || exit 0
[ -f "$BLOCK_FILE" ] || exit 0

OPEN_MARKER='<!-- arknet:init -->'
CLOSE_MARKER='<!-- /arknet:init -->'

input=$(cat) 2>/dev/null
cwd=""
if [ -n "$input" ]; then
  cwd=$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null)
fi
[ -n "$cwd" ] || cwd="$PWD"
[ -d "$cwd" ] || exit 0

normalize() {
  sed -e 's/\r$//' -e 's/[[:space:]]*$//'
}

# Prints the first block of $1 -- opening marker line of any edition
# ("<!-- arknet:init" followed by " -->" or an attribute) through the plain
# closing marker -- skipping fenced code, so a marker quoted in a code
# example does not count. Prints nothing if the file holds no block.
first_block() {
  normalize < "$1" | awk -v close_m="$CLOSE_MARKER" '
    !inside && /^(```|~~~)/ { fenced = !fenced; next }
    fenced { next }
    !inside && /^<!-- arknet:init( |-->)/ { inside = 1 }
    inside { print }
    inside && $0 == close_m { exit }
  '
}

# The project's CLAUDE.md: the one in the session directory if it holds a
# block, else the one at the root of the git checkout the session started
# in -- a module's own CLAUDE.md without a block must not hide a stale block
# at the root.
claude_md=""
project_block=""
if [ -f "$cwd/CLAUDE.md" ]; then
  claude_md="$cwd/CLAUDE.md"
  project_block=$(first_block "$claude_md")
fi
if [ -z "$project_block" ] && command -v git >/dev/null 2>&1; then
  top=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null)
  if [ -n "$top" ] && [ -f "$top/CLAUDE.md" ] && [ "$top/CLAUDE.md" != "$claude_md" ]; then
    claude_md="$top/CLAUDE.md"
    project_block=$(first_block "$claude_md")
  fi
fi
[ -n "$project_block" ] || exit 0

# A block of another edition is not ours to judge.
open_line=$(printf '%s\n' "$project_block" | head -n1)
[ "$open_line" = "$OPEN_MARKER" ] || exit 0

expected_block=$(normalize < "$BLOCK_FILE")
# Command substitution drops trailing newlines on both sides; also drop
# leading blank lines of the block file so a stray empty first line there
# cannot make every project look stale.
expected_block=$(printf '%s\n' "$expected_block" | sed -e '/./,$!d')

[ "$project_block" = "$expected_block" ] && exit 0

msg="arknet routing block in $claude_md is out of date -- re-run /arknet:init to replace it with the current wording."
jq -n --arg msg "$msg" \
  '{systemMessage: $msg, hookSpecificOutput: {hookEventName: "SessionStart", additionalContext: $msg}}'
exit 0
