#!/usr/bin/env python3
"""Counts transactions and unique callers of a realm, from the Gno.land indexer.

Only direct calls count (maketx call and gnoweb), not maketx run scripts.

    scripts/metrics.py gno.land/r/<ns>/voting/v1 [--testnet] [--since-height N]
"""
import argparse
import collections
import json
import urllib.request

QUERY = """query($p: String!, $h: Int!) {
  getTransactions(where: {
    success: {eq: true}
    block_height: {gt: $h}
    messages: {value: {MsgCall: {pkg_path: {eq: $p}}}}
  }) { hash block_height messages { value { ... on MsgCall { caller func pkg_path } } } }
}"""

parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
parser.add_argument("pkgpath")
parser.add_argument("--testnet", action="store_true")
parser.add_argument("--since-height", type=int, default=0, help="only count later blocks")
args = parser.parse_args()

host = "indexer.onyx.testnets.gno.land" if args.testnet else "indexer.gno.land"
request = urllib.request.Request(
    f"https://{host}/graphql/query",
    data=json.dumps({"query": QUERY, "variables": {"p": args.pkgpath, "h": args.since_height}}).encode(),
    headers={"Content-Type": "application/json", "User-Agent": "togo-metrics"},
)
with urllib.request.urlopen(request, timeout=60) as response:
    result = json.load(response)
if result.get("errors"):
    raise SystemExit(f"indexer error: {result['errors']}")

# The indexer also returns transactions without any call to the realm, so every
# message is checked again here.
transactions, callers, functions = 0, set(), collections.Counter()
for tx in result["data"]["getTransactions"] or []:
    calls = [m["value"] for m in tx["messages"] if m["value"].get("pkg_path") == args.pkgpath]
    transactions += bool(calls)
    for call in calls:
        callers.add(call["caller"])
        functions[call["func"]] += 1

print(f"{args.pkgpath} on {'testnet' if args.testnet else 'mainnet'}")
print(f"  direct transactions  {transactions}")
print(f"  unique addresses     {len(callers)}")
for name, count in functions.most_common():
    print(f"  {name:<20} {count}")
