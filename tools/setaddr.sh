#!/bin/sh
# Rewrite module paths, imports and directory names to another deployer address.
# Usage: tools/setaddr.sh <newaddr>   (safe to rerun; no-op if already set)
# POSIX sh and perl only (no GNU sed -i), so it runs the same on macOS and Linux.
set -eu
new=${1:?usage: setaddr.sh <newaddr>}
case $new in g1[0-9a-z]*) ;; *) echo "not a bech32 address: $new" >&2; exit 1 ;; esac
cd "$(dirname "$0")/.."

old=$(ls gno.land/p)
[ "$(echo "$old" | wc -w | tr -d " ")" = 1 ] || { echo "expected one address under gno.land/p" >&2; exit 1; }
[ "$old" = "$new" ] && exit 0

grep -rl --include='*.gno' --include='gnomod.toml' "$old" gno.land |
	OLD=$old NEW=$new xargs perl -pi -e 's/\Q$ENV{OLD}\E/$ENV{NEW}/g'
for kind in p r; do
	[ -d "gno.land/$kind/$old" ] && mv "gno.land/$kind/$old" "gno.land/$kind/$new"
done
echo "$old -> $new"
