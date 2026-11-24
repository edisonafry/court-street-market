#!/bin/sh
# Raises the prototype version by 0.1 (1.1 -> 1.2 ... 1.9 -> 1.10) and stages the change.
# Run it once before every push to main; the pre-push hook checks that you did.
set -e
cd "$(git rev-parse --show-toplevel)"
f=CourtStreet/App/AppVersion.swift
old=$(sed -n 's/.*prototype = "\([0-9]*\.[0-9]*\)".*/\1/p' "$f")
[ -n "$old" ] || { echo "bump-version: couldn't read the version in $f" >&2; exit 1; }
new="${old%%.*}.$(( ${old#*.} + 1 ))"
sed -i '' "s/prototype = \"$old\"/prototype = \"$new\"/" "$f"
git add "$f"
echo "Prototype version $old -> $new (staged; commit it with your change)"
