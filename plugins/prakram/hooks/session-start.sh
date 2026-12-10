#!/bin/sh
# Prakram's SessionStart hook (code loop spec §10).
#
# If the folder Claude Code starts in, or a folder above it up to the repository root, has a
# .prakram.json, say in one line which Prakram project this code belongs to. It reads only that file,
# never runs or prints anything from it but a strictly checked project id, uses no network, and always
# exits 0: a hook that fails must never get in the way of a session.

dir=${CLAUDE_PROJECT_DIR:-$PWD}
file=""
i=0
while [ "$i" -lt 25 ]; do
  if [ -f "$dir/.prakram.json" ] && [ ! -L "$dir/.prakram.json" ]; then
    file="$dir/.prakram.json"
    break
  fi
  # The repository root is as far up as it looks.
  if [ -e "$dir/.git" ]; then break; fi
  parent=$(dirname -- "$dir" 2>/dev/null) || break
  if [ -z "$parent" ] || [ "$parent" = "$dir" ]; then break; fi
  dir=$parent
  i=$((i + 1))
done

[ -n "$file" ] || exit 0

# A real .prakram.json is a few dozen bytes; anything large is not one.
size=""
if [ -r "$file" ]; then size=$(wc -c 2>/dev/null < "$file" | tr -d ' '); fi
case "$size" in
  '' | *[!0-9]*) size=0 ;;
esac

id=""
if [ "$size" -gt 0 ] && [ "$size" -le 4096 ]; then
  # Only an id made of letters, digits and dashes is ever echoed, so the file cannot add words of its own.
  id=$(sed -n 's/.*"project"[[:space:]]*:[[:space:]]*"\([A-Za-z0-9-]\{1,64\}\)".*/\1/p' "$file" 2>/dev/null | head -n 1)
fi

if [ -n "$id" ]; then
  printf '%s\n' "This repository is the code of the Prakram project ${id} (named in .prakram.json). Before changing its code, follow the prakram-coding skill: call get_change_context with projectId ${id} and the paths you will change, then read the code itself."
else
  printf '%s\n' "This repository has a .prakram.json, but it does not name a valid Prakram project id, so which project it belongs to is unknown. If you change its code, ask the person which Prakram project it is (list_projects)."
fi
exit 0
