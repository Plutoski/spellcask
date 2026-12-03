#!/bin/sh
# Deploy wordlist, hive, spellcask and the brewery (wordlist, hive and brewery v1, spellcask v4), in that order, under <keyname>'s address.
# Usage: tools/deploy.sh <keyname> <remote> <chainid>
# Env:   GNOKEY_HOME (keyring dir), GNOKEY_PASSWORD (else gnokey prompts),
#        POLL_SECS (default 10) and WAIT_SECS (default 300) tune the approval wait.
# Safe to rerun. For each package, in order:
#   live (vm/qfile answers)        -> "already live", skip
#   parked (vm/qinertpaths lists)  -> "waiting for approval", wait
#   neither                        -> check the key can pay, addpkg, then wait
# Onyx runs the "inert" code policy: addpkg parks the package until an off-chain
# approver typechecks it and sends MsgEnablePackage. A parked package is not served
# by vm/qfile. If it is not live after WAIT_SECS, the script says which one is parked
# and exits 1; rerun it later and it carries on from that package.
# Gas wanted is the measured gas used (see README, Measured costs) times 1.5. The gas fee is
# 2 ugnot per 1000 gas wanted (Onyx's floor is 1). max-deposit is the measured storage
# fee times 1.5. Before each addpkg the script stops if the key's balance cannot
# cover that package's max-deposit plus its gas fee.
#
# Local gnodev note: the realm and its tests import packages that gnodev loads
# lazily. Start gnodev with them preloaded, or its lazy loader resets the node
# mid-transaction and the first realm upload fails with "signature verification failed":
#   gnodev local -no-watch -paths gno.land/p/nt/svg/v0,gno.land/p/nt/ufmt/v0,\
#     gno.land/p/nt/avl/v0,gno.land/p/nt/uassert/v0,gno.land/p/nt/testutils/v0,gno.land/r/sys/users
set -eu
key=${1:?usage: deploy.sh <keyname> <remote> <chainid>}
remote=${2:?remote, e.g. 127.0.0.1:26657}
chain=${3:?chain id, e.g. dev}
poll=${POLL_SECS:-10}
wait_max=${WAIT_SECS:-300}
cd "$(dirname "$0")/.."

home=${GNOKEY_HOME:+-home $GNOKEY_HOME}
# `gnokey list` prints "<n>. <name> (<type>) - addr: <g1...> pub: ...". Match the
# name field exactly, so a key named "test1" never picks up "test10".
addr=$(gnokey list $home | KEY=$key awk '
	$2 == ENVIRON["KEY"] { for (i = 1; i < NF; i++) if ($i == "addr:") { print $(i + 1); exit } }')
[ -n "$addr" ] || { echo "no key named $key" >&2; exit 1; }
tools/setaddr.sh "$addr"

pw=
[ -n "${GNOKEY_PASSWORD:-}" ] && pw=-insecure-password-stdin

# live <pkgpath>: vm/qfile only serves enabled packages.
live() {
	gnokey query -remote "$remote" vm/qfile -data "gno.land/$1" >/dev/null 2>&1
}

# parked <pkgpath>: qinertpaths is a prefix match, so compare whole lines.
parked() {
	gnokey query -remote "$remote" vm/qinertpaths -data "gno.land/$1" 2>/dev/null |
		sed 's/^data: //' | grep -Fxq "gno.land/$1"
}

# wait_live <pkgpath>: poll until live, or print what is stuck and exit 1.
wait_live() {
	waited=0
	while :; do
		if live "$1"; then echo "   live: gno.land/$1"; return 0; fi
		if parked "$1"; then state="parked, waiting for approval"; else state="not visible yet"; fi
		[ "$waited" -ge "$wait_max" ] && break
		echo "   [${waited}s] gno.land/$1: $state"
		sleep "$poll"
		waited=$((waited + poll))
	done
	if parked "$1"; then echo "TIMEOUT: gno.land/$1 is still parked after ${wait_max}s." >&2
	else echo "TIMEOUT: gno.land/$1 is neither live nor parked after ${wait_max}s." >&2; fi
	echo "Check it: gnokey query -remote $remote vm/qinertpaths -data gno.land/$1" >&2
	echo "Rerun this script once it is approved; finished packages are skipped." >&2
	exit 1
}

# balance: the key's ugnot balance, 0 when the account does not exist yet.
balance() {
	b=$(gnokey query -remote "$remote" "bank/balances/$addr" 2>/dev/null |
		sed -n 's/^data: "\([0-9]*\)ugnot.*/\1/p')
	echo "${b:-0}"
}

gnot() { awk -v u="$1" 'BEGIN { printf "%.2f", u / 1000000 }'; }

# afford <path> <gas wanted> <max deposit>: stop before an addpkg the key cannot pay for.
afford() {
	need=$(($3 + $2 / 500))
	have=$(balance)
	[ "$have" -ge "$need" ] && return 0
	echo "key $key has $(gnot "$have") GNOT, needs $(gnot "$need") GNOT to deploy gno.land/$1" >&2
	echo "(max deposit $(gnot "$3") + gas fee $(gnot $(($2 / 500)))). Top it up and rerun." >&2
	exit 1
}

# addpkg <path> <gas wanted> <max deposit in ugnot>
addpkg() {
	gnokey maketx addpkg $home $pw -remote "$remote" -chainid "$chain" \
		-gas-wanted "$2" -gas-fee "$(($2 / 500))ugnot" -max-deposit "$3ugnot" \
		-pkgpath "gno.land/$1" -pkgdir "gno.land/$1" "$key"
}

# ensure <path> <gas wanted> <max deposit>
ensure() {
	echo "== $1"
	if live "$1"; then echo "already live: gno.land/$1"; return 0; fi
	if parked "$1"; then
		echo "waiting for approval: gno.land/$1 (already submitted)"
	else
		afford "$@"
		if [ -n "$pw" ]; then printf '%s\n' "$GNOKEY_PASSWORD"; fi | addpkg "$@"
	fi
	wait_live "$1"
}

ensure "p/$addr/wordlist/v1" 165000000 12500000
ensure "p/$addr/hive/v1" 45000000 5000000
ensure "r/$addr/spellcask/v4" 115000000 5900000
# The brewery is smaller than spellcask/v4, so v4's budget is a safe ceiling.
ensure "r/$addr/brewery/v1" 115000000 5900000
echo "deployed: gno.land/r/$addr/spellcask/v4 and gno.land/r/$addr/brewery/v1"
echo "play at:  https://onyx.testnets.gno.land/r/$addr/spellcask/v4"
echo "brew at:  https://onyx.testnets.gno.land/r/$addr/brewery/v1"
