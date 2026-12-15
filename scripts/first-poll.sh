#!/usr/bin/env bash
# Opens the first community poll in the voting realm, votes once, then tries to
# vote again to show that the second vote is refused.
#
#   scripts/first-poll.sh <local|testnet|mainnet> <gnokey key name>
#
# The password is asked once, passed to gnokey through a pipe and never stored.
set -euo pipefail
PATH=$PATH:$HOME/go/bin
die() { echo "error: $*" >&2; exit 1; }

[ $# -eq 2 ] || { sed -n '2,7s/^# \{0,1\}//p' "$0"; exit 1; }
case $1 in
  local)   chain=dev       rpc=http://127.0.0.1:26657 web=http://127.0.0.1:8888 ;;
  testnet) chain=onyx-1    rpc=https://rpc.onyx.testnets.gno.land:443 web=https://onyx.testnets.gno.land ;;
  mainnet) chain=gnoland-1 rpc=https://rpc.gno.land:443 web=https://gno.land ;;
  *) die "unknown network '$1'" ;;
esac
key=$2
GNOKEY=(gnokey)
[ -n "${GNOKEY_HOME:-}" ] && GNOKEY+=(-home "$GNOKEY_HOME")
realm=$(sed -n 's/^module = "\(.*\)"$/\1/p' "$(dirname "$0")/../gno/r/voting/v1/gnomod.toml")
id=${POLL_ID:-1}
question="Which Anchor program should TOGO port next?"
options=("Escrow" "Staking" "Token vesting")
start=$(date +%s)
end=$((start + 14 * 24 * 3600))

call() { # function, arguments...
  local fn=$1 args=() out
  shift
  for a in "$@"; do args+=(-args "$a"); done
  echo "> $fn $*"
  out=$(printf '%s\n' "$password" | "${GNOKEY[@]}" maketx call -pkgpath "$realm" -func "$fn" "${args[@]}" \
    -gas-fee 15000ugnot -gas-wanted 15000000 -max-deposit 1000000ugnot \
    -chainid "$chain" -remote "$rpc" -insecure-password-stdin "$key" 2>&1) && { echo "  OK"; return 0; }
  echo "  refused: $(sed -n 's/^Data: //p' <<<"$out" | head -1)"
  [ -n "$(sed -n 's/^Data: //p' <<<"$out")" ] || echo "$out" | tail -3
  return 1
}

echo "realm     $realm on $1"
echo "poll $id    $question"
echo "options   ${options[0]}, ${options[1]}, ${options[2]}"
echo "open for  14 days. It locks about 2 GNOT as storage deposit."
echo
read -r -p "Your own vote (1 = ${options[0]}, 2 = ${options[1]}, 3 = ${options[2]}): " choice
[[ $choice =~ ^[123]$ ]] || die "choose 1, 2 or 3; nothing was sent"
read -r -s -p "Password of the key $key: " password
echo
echo
call InitializePoll "$id" "$question" "$start" "$end" || die "stopped"
for option in "${options[@]}"; do call AddCandidate "$id" "$option" || die "stopped"; done
sleep 2
call Vote "$id" "${options[choice - 1]}" || die "stopped"
echo
echo "Voting a second time must fail:"
if call Vote "$id" "${options[choice % 3]}"; then die "the second vote was accepted"; fi
echo
echo "Done: $web/${realm#gno.land/}:polls/$id"
