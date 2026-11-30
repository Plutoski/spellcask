#!/bin/sh
# Deploy wordlist, hive and spellcask, in that order, under <keyname>'s address.
# Usage: tools/deploy.sh <keyname> <remote> <chainid>
# Env:   GNOKEY_HOME (keyring dir), GNOKEY_PASSWORD (else gnokey prompts).
# Gas wanted is the measured gas used (docs/design.md) times 1.5. The gas fee is
# 2 ugnot per 1000 gas wanted. max-deposit is the measured storage fee times 1.5.
#
# Local gnodev note: addpkg of the realm imports test-only packages. Start gnodev
# with them preloaded, or its lazy loader resets the node mid-transaction and the
# first realm upload fails with "signature verification failed":
#   gnodev local -no-watch -paths gno.land/p/moul/txlink/v0,gno.land/p/nt/svg/v0,\
#     gno.land/p/nt/ufmt/v0,gno.land/p/nt/avl/v0,gno.land/p/nt/uassert/v0,gno.land/p/nt/testutils/v0
set -eu
key=${1:?usage: deploy.sh <keyname> <remote> <chainid>}
remote=${2:?remote, e.g. 127.0.0.1:26657}
chain=${3:?chain id, e.g. dev}
cd "$(dirname "$0")/.."

home=${GNOKEY_HOME:+-home $GNOKEY_HOME}
addr=$(gnokey list $home | sed -n "s/^[0-9]*\. $key (.*addr: \(g1[0-9a-z]*\) .*/\1/p")
[ -n "$addr" ] || { echo "no key named $key" >&2; exit 1; }
tools/setaddr.sh "$addr"

pw=
[ -n "${GNOKEY_PASSWORD:-}" ] && pw=-insecure-password-stdin

# addpkg <path> <gas wanted> <max deposit in ugnot>
addpkg() {
	echo "== $1"
	if [ -n "$pw" ]; then printf '%s\n' "$GNOKEY_PASSWORD"; fi |
		gnokey maketx addpkg $home $pw -remote "$remote" -chainid "$chain" \
			-gas-wanted "$2" -gas-fee "$(($2 / 500))ugnot" -max-deposit "$3ugnot" \
			-pkgpath "gno.land/$1" -pkgdir "gno.land/$1" "$key"
	# the next transaction signs with a fresh sequence only once this one is visible
	for _ in 1 2 3 4 5 6 7 8 9 10; do
		gnokey query -remote "$remote" vm/qfile -data "gno.land/$1" >/dev/null 2>&1 && return
		sleep 1
	done
	echo "package gno.land/$1 not visible after deploy" >&2
	exit 1
}

addpkg "p/$addr/wordlist" 165000000 12000000
addpkg "p/$addr/hive" 45000000 5000000
addpkg "r/$addr/spellcask" 60000000 4000000
echo "deployed: /r/$addr/spellcask"
