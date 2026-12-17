#!/usr/bin/env bash
# Deploys togokit, then the voting realm, under the namespace of your key.
#
#   scripts/deploy.sh <local|testnet|mainnet> <gnokey key name or address>
#
# The paths are gno.land/p/<your g1 address>/togokit/v0 and
# gno.land/r/<your g1 address>/voting/v1. They are permanent.
# gnokey asks for your key password itself; this script never sees it.
set -euo pipefail
PATH=$PATH:$HOME/go/bin

DEV_NS=g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5 # placeholder in unpublished sources
GAS_FEE=${GAS_FEE:-30000ugnot}
GAS_WANTED=${GAS_WANTED:-30000000}
GNOKEY=(gnokey)
[ -n "${GNOKEY_HOME:-}" ] && GNOKEY+=(-home "$GNOKEY_HOME")

die() { echo "error: $*" >&2; exit 1; }

[ $# -eq 2 ] || { sed -n '2,9s/^# \{0,1\}//p' "$0"; exit 1; }
network=$1 key=$2
case $network in
  local)   chain=dev       rpc=${RPC:-http://127.0.0.1:26657} web=http://127.0.0.1:8888 gpas= ;;
  testnet) chain=onyx-1    rpc=https://rpc.onyx.testnets.gno.land:443 web=https://onyx.testnets.gno.land gpas=https://gpas.onyx.testnets.gno.land ;;
  mainnet) chain=gnoland-1 rpc=https://rpc.gno.land:443 web=https://gno.land gpas=https://gpas.gno.land ;;
  *) die "unknown network '$network' (use local, testnet or mainnet)" ;;
esac
command -v gnokey >/dev/null || die "gnokey is not on your PATH (it is usually in ~/go/bin)"

root=$(cd "$(dirname "$0")/.." && pwd)
address=$("${GNOKEY[@]}" list | awk -v k="$key" '$2 == k || index($0, "addr: " k " ") { for (i = 1; i < NF; i++) if ($i == "addr:") print $(i + 1) }' | head -1)
[[ $address =~ ^g1[0-9a-z]{38}$ ]] || die "no key named '$key' (see: gnokey list)"

kit=gno.land/p/$address/togokit/v0
realm=gno.land/r/$address/voting/v1

grep -rq 'TODO(togo)' "$root/gno/r/voting/v1" && die "TODO(togo) left in the voting realm"
grep -q 'togoUnfinished = false' "$root/gno/r/voting/v1/voting.gno" || die "togoUnfinished is not false"

# Stage the sources with your namespace. Tests stay in the repository: on chain
# they would only add to the storage deposit.
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
touch "$stage/gnowork.toml"
stage_pkg() {
  mkdir -p "$stage/$2"
  for f in "$root/$1"/*.gno "$root/$1/gnomod.toml"; do
    case $f in *_test.gno) continue ;; esac
    sed -E "s#gno\.land/(p|r)/g1[0-9a-z]{38}/(togokit|voting)#gno.land/\1/$address/\2#g" "$f" >"$stage/$2/$(basename "$f")"
  done
}
stage_pkg gno/p/togokit togokit
stage_pkg gno/r/voting/v1 voting
if [ "$address" != "$DEV_NS" ] && grep -rq "$DEV_NS" "$stage"; then die "placeholder namespace left in the sources"; fi
grep -qx "module = \"$kit\"" "$stage/togokit/gnomod.toml" || die "togokit module path does not match $kit"
grep -qx "module = \"$realm\"" "$stage/voting/gnomod.toml" || die "voting module path does not match $realm"

query() { "${GNOKEY[@]}" query "$1" ${2:+-data "$2"} -remote "$rpc" 2>&1 || true; }
status() {
  local out
  out=$(query vm/qpkgmeta_json "$1")
  case $out in
    *'"status":"live"'*) echo live ;;
    *'"status":"inert"'*) echo inert ;;
    *'"status":"absent"'*) echo absent ;;
    *) die "could not read the status of $1: $out" ;;
  esac
}
# The approver's verdict for a package, such as "in review queue" or
# "passed, enabling at <time>", read from its status page. Empty if unknown.
verdict() {
  [ -n "$gpas" ] || return 0
  local v t
  v=$(curl -fsS --max-time 15 "$gpas/?path=$1" 2>/dev/null | sed -n "s#.*>$1</a></td><td>\([^<]*\)</td>.*#\1#p" | head -1) || true
  t=$(sed -n 's/.*enabling at \([0-9TZ:-]*\).*/\1/p' <<<"$v")
  [ -n "$t" ] && t=$(date -d "$t" '+%Y-%m-%d %H:%M %Z' 2>/dev/null) && v="$v (your time: $t)"
  echo "$v"
}

echo "network  $network ($chain)"
echo "key      $key"
echo "balance  $(query "bank/balances/$address" | sed -n 's/^data: //p')"
echo "package  $kit  ($(cat "$stage"/togokit/* | wc -c) bytes)"
echo "realm    $realm  ($(cat "$stage"/voting/* | wc -c) bytes)"
echo
echo "Check both paths twice. They can never be changed or deleted."
read -r -p "Deploy? Type yes: " answer
[[ ${answer,,} =~ ^[[:space:]]*y(es)?[[:space:]]*$ ]] || die "cancelled, nothing was sent"

deploy() { # path, folder, maximum storage deposit
  local path=$1 state
  state=$(status "$path")
  if [ "$state" = absent ]; then
    "${GNOKEY[@]}" maketx addpkg -pkgpath "$path" -pkgdir "$2" \
      -gas-fee "$GAS_FEE" -gas-wanted "$GAS_WANTED" -max-deposit "$3" \
      -chainid "$chain" -remote "$rpc" ${GNOKEY_FLAGS:-} "$key"
  else
    echo "already deployed: $path ($state)"
    [ "$state" = inert ] && [ -n "$gpas" ] && echo "approver: $(verdict "$path")"
  fi
  echo -n "waiting for approval of $path "
  for _ in $(seq 60); do
    [ "$(status "$path")" = live ] && { echo " live"; return; }
    echo -n .
    sleep 3
  done
  echo
  local v
  v=$(verdict "$path")
  {
    echo "not live yet: $path"
    echo "The transaction is on chain. The network's approver must enable the package"
    echo "first; on mainnet that takes an hour or more after it passes the checks."
    [ -n "$v" ] && echo "approver: $v"
    [ -n "$gpas" ] && echo "status:   $gpas/?path=$path"
    echo "Once it is live, run this script again: it skips what is already deployed."
  } >&2
  exit 1
}
deploy "$kit" "$stage/togokit" 3000000ugnot
deploy "$realm" "$stage/voting" 4000000ugnot

echo
echo "Done: $web/${realm#gno.land/}"
