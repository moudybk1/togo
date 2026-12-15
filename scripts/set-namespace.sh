#!/usr/bin/env bash
# Points every togokit and voting path in the repository at a namespace, then
# regenerates the golden files. Run it once with the address that deploys:
#
#   scripts/set-namespace.sh g1...
set -euo pipefail
[[ ${1:-} =~ ^g1[02-9ac-hj-np-z]{38}$ ]] || { echo "usage: scripts/set-namespace.sh <g1 address>" >&2; exit 1; }
cd "$(dirname "$0")/.."
git ls-files -z -- gno cmd/togo/main.go README.md docs examples |
  xargs -0 grep -lZE 'gno\.land/[pr]/g1[0-9a-z]{38}/(togokit|voting)' |
  xargs -0 -r sed -i.bak -E "s#gno\.land/(p|r)/g1[0-9a-z]{38}/(togokit|voting)#gno.land/\1/$1/\2#g; s#(/r/)g1[0-9a-z]{38}(/voting/v1)#\1$1\2#g"
find . -name '*.bak' -not -path './.git/*' -delete
go test ./cmd/togo -run TestGolden -update
gno test --update-golden-tests ./gno/...
echo "namespace is now $1"
