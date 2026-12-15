# Voting, from Anchor to Gno

The Anchor program in `programs/voting` is the source of the example realm. `idl/voting.json` is its IDL, as written by `anchor idl build`.

Generate the skeleton from this folder:

```bash
togo gen --idl idl/voting.json --ns <your g1 address>
```

## What was added by hand

[gno/r/voting/v1](../../gno/r/voting/v1) started from that output. The port then changed these things:

| Change | Why |
| --- | --- |
| Logic of the three instructions | An IDL does not contain it |
| `VoteReceipt` and the error `AlreadyVoted` (6001) | The Anchor program lets one wallet vote many times |
| `start` and `end` are `int64` instead of `uint64` | To match `time.Now().Unix()` |
| `end` must be after `start`, and both must be sensible dates | A poll that can never open is useless |
| Descriptions up to 280 characters, names up to 64, neither empty | Bounds what one call can store |
| Candidates cannot be added after a poll ends | It would have no effect |
| `candidate_name` became `candidate` | The clash with the account name only exists in Rust |
| Poll pages instead of raw store pages | Easier to use |

`AddCandidate` keeps its generated `has_one` check, so only the creator of a poll can add candidates.
