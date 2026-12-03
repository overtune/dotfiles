#!/bin/sh
# Dev layout: a main pane on the left, and a right column RIGHT_COLS wide split in two.
# Usage: dev-layout.sh BLOCK_ID SESSION_ID [RIGHT_COLS]
REX="$HOME/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
SRV="unix://$(printf '%s' "$HOME/Library/Application Support/rex/server.sock" | /usr/bin/sed 's/ /%20/g')"
BLOCK="$1"
SESSION="$2"
RIGHT_COLS="${3:-60}"

fail() { echo "dev-layout: $*" >&2; exit 1; }

[ -n "$BLOCK" ] && [ -n "$SESSION" ] || fail "usage: $0 BLOCK_ID SESSION_ID [RIGHT_COLS]"
# Scope every rex call to the pane's session, whatever the environment says.
unset REX_BLOCK
export REX_SESSION="$SESSION"

cols=$("$REX" -S "$SRV" block call -b "$BLOCK" size | /usr/bin/sed -n 's/.*"columns":\([0-9]*\).*/\1/p')
[ -n "$cols" ] || fail "could not read the pane width"

# Start the new panes where the pane's foreground program is (the shell, at a prompt).
proc=$("$REX" -S "$SRV" block call -b "$BLOCK" process)
dir=$(printf '%s' "$proc" | /usr/bin/plutil -extract foreground.cwd raw -o - - 2>/dev/null) \
  || dir=$(printf '%s' "$proc" | /usr/bin/plutil -extract child.cwd raw -o - - 2>/dev/null) \
  || dir=""
[ -d "$dir" ] || dir="$HOME"

right=$("$REX" -S "$SRV" split -b "$BLOCK" --split right --focus=false --cwd "$dir" --json \
  | /usr/bin/tr -d ' \n' | /usr/bin/sed -n 's/.*"block_ids":\["\(block:[0-9a-f-]*\)".*/\1/p')
[ -n "$right" ] || fail "the right split failed"
"$REX" -S "$SRV" split -b "$right" --split below --focus=false --cwd "$dir" >/dev/null || fail "the lower split failed"

# The left pane gets everything but RIGHT_COLS columns of the original width.
ratio=$(/usr/bin/awk -v c="$cols" -v r="$RIGHT_COLS" 'BEGIN { x = 1 - r / c; if (x < 0.05) x = 0.05; if (x > 0.95) x = 0.95; printf "%.4f", x }')
"$REX" -S "$SRV" api call session.resize_pane \
  "{\"session_id\":\"$SESSION\",\"direction\":\"horizontal\",\"before_block_id\":\"$BLOCK\",\"after_block_id\":\"$right\",\"ratio\":$ratio}" >/dev/null \
  || fail "resizing failed"
"$REX" -S "$SRV" focus "$BLOCK" >/dev/null
