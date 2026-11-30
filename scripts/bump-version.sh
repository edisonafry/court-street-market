#!/bin/sh
# Raises the prototype version by 0.1 (1.1 -> 1.2 ... 1.9 -> 2.0) and stages the change.
# A patch version such as 2.2.1 bumps to the next minor version (2.3).
# Run it once before every push to main; the pre-push hook checks that you did.
set -e
cd "$(git rev-parse --show-toplevel)"
f=CourtStreet/App/AppVersion.swift
old=$(sed -n 's/.*prototype = "\([0-9.]*\)".*/\1/p' "$f")
[ -n "$old" ] || { echo "bump-version: couldn't read the version in $f" >&2; exit 1; }
base=$(echo "$old" | cut -d. -f1,2)
major=${base%%.*}; minor=${base#*.}
# 1.8 -> 1.9 -> 2.0: roll over after .9 so versions never read as "1.10".
if [ "$minor" -ge 9 ]; then new="$((major + 1)).0"; else new="$major.$((minor + 1))"; fi
sed -i '' "s/prototype = \"$old\"/prototype = \"$new\"/" "$f"
git add "$f"
echo "Prototype version $old -> $new (staged; commit it with your change)"
