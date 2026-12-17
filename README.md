# TOGO

[![CI](https://github.com/moudybk1/togo/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/moudybk1/togo/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/moudybk1/togo)](https://github.com/moudybk1/togo/releases/latest)
[![License](https://img.shields.io/github/license/moudybk1/togo)](LICENSE)

[![TOGO: port Anchor programs to Gno.land realms in one command](site/og.png)](https://moudybk1.github.io/togo/)

**Bring your Anchor program to Gno.land with one command.**

TOGO (read "to Go") reads the IDL of an Anchor (Solana) program and writes a native [Gno](https://docs.gno.land) realm: account structs and stores, one function per instruction with its signer, PDA and `has_one` checks, tests, a clickable gnoweb page, and a report of everything it could not convert.

It writes the skeleton, not your logic. Instruction bodies are not in an IDL, so you port those yourself.

**[Visit the website](https://moudybk1.github.io/togo/)** and **[watch the demo video](https://youtu.be/KF1ed8zymI8)** (3 minutes)

```text
$ togo gen --idl target/idl/voting.json --ns g1...
IDL voting v0.1.0 (spec 0.1.0)
  ok  3 instructions, 2 account types, 3 events, 1 error
  ok  PDA seeds and signer checks generated for 8 accounts
  !!  3 TODOs: instruction logic and more (see MIGRATION.md)
written: gno/r/voting/v1 (8 files)
next: cd gno/r/voting/v1 && gno test .
```

## On chain

| Package | Path | Testnet (`onyx-1`) | Mainnet (`gnoland-1`) |
| --- | --- | --- | --- |
| togokit, the helper package | `gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0` | [live](https://onyx.testnets.gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0) | [live](https://gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0) |
| voting, the example realm | `gno.land/r/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/voting/v1` | [live](https://onyx.testnets.gno.land/r/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/voting/v1) | [live](https://gno.land/r/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/voting/v1) |

Always check that the path in your wallet matches this table before you sign.

## Install

```bash
go install github.com/moudybk1/togo/cmd/togo@latest
```

Or download a binary for Linux, macOS or Windows from [Releases](https://github.com/moudybk1/togo/releases) and compare it with `checksums.txt`.

To test and deploy the result you also need `gno` and `gnokey`: see [Install Gno](https://docs.gno.land/builders/install).

## Quickstart

In your Anchor project, after `anchor build`:

```bash
togo init
```
```bash
togo gen
```
```bash
cd gno/r/<package>/v1
```
```bash
gno test .
```

The first run downloads togokit from mainnet. The tests pass right away. Then open `MIGRATION.md` in the new folder and fill in each `TODO(togo)`.

Only IDLs in the Anchor 0.30+ format work. Convert an older one first with `anchor idl convert`.

## What becomes what

| Anchor | Gno |
| --- | --- |
| `#[program]`, instruction | a realm, one crossing function per instruction |
| `#[account]` struct | a struct and a `togokit.Store` (a B+ tree) |
| PDA seeds | the store key: `togokit.Seeds("poll", pollId)` |
| `Signer` | the caller: `togokit.Caller(0, cur)` |
| `has_one` | `togokit.RequireEq(...)` |
| `init` | `store.MustNotExist(key)`, then `Set` |
| `mut` | `store.MustGet(key)`, then `Set` unless your logic called `Remove` |
| read-only account | `store.MustGet(key)`, used as a copy |
| struct arguments | flattened into simple parameters, so gnoweb can call the function |
| `#[event]` | an `emit<Name>` function using `chain.Emit` |
| `#[error_code]` | `Err<Name>`, with the same code |
| constants | Gno constants |

The [Solana to Gno cheat sheet](docs/solana-to-gno.md) explains the ideas behind this table.

## Limits

Everything below is marked `TODO(togo)` or listed in MIGRATION.md. Nothing is dropped silently.

- **Inferred.** An IDL does not record account types or `init`. TOGO matches types by name and works out `init` from the other instructions, tells you, and lets you correct it in `togo.toml`.
- **Not in the IDL.** `constraint = ...`, `close`, lamport transfers and CPI have to be ported by hand.
- **Not supported in v0.1.** `u128` and wider integers, enums with data, generics, and SPL tokens (use GRC20).
- **One signer.** A Gno transaction has one caller. Every extra signer is bound to the same address, and an account that signs for itself must be stored under that address.
- **MsgRun-only.** A function that takes a fixed array or a list of structs can only be called with `gnokey maketx run`.

Generated code and togokit are unaudited. Everything a realm stores is public.

## Example: voting

[examples/voting-anchor](examples/voting-anchor) is an Anchor program with three instructions. [gno/r/voting/v1](gno/r/voting/v1) is the finished port, and [testdata/golden/voting](testdata/golden/voting) is what TOGO wrote before the logic was added. Compare the two to see what is left for you.

To try it, run `gnodev .` in this repository and open the voting path from the table above on `http://localhost:8888`.

To deploy your own copy under your address:

```bash
scripts/deploy.sh testnet <key name>
```

## Commands

| Command | What it does |
| --- | --- |
| `togo init` | creates `togo.toml`, asking for what it needs |
| `togo gen` | writes the realm, its tests and the report |
| `togo check` | prints the report and writes nothing |
| `togo version` | prints the version and the Gno release it targets |

Flags of `gen` and `check`, which override `togo.toml`:

| Flag | Default | Meaning |
| --- | --- | --- |
| `--idl <file>` | | the IDL |
| `--ns <namespace>` | | your `g1...` address or registered namespace |
| `--package <name>` | program name | Gno package name |
| `--version <vN>` | `v1` | last segment of the realm path |
| `--out <folder>` | `gno` | output folder, inside the project |
| `--togokit <path>` | official release | import path of togokit |
| `--no-render`, `--no-tests` | | skip `render.gno` or the test file |
| `--force` | | overwrite files you edited |
| `--json` | | print the report as JSON |

Exit codes: 0 success, 1 internal error, 2 invalid input, 3 refused to overwrite edited files, 4 output outside the project.

When TOGO cannot tell the type of an account, or guesses `init` wrong, say so in `togo.toml`:

```toml
[accounts]
telemetry = "FlumeTelemetry"  # account name = account type

[init]
"deposit.vault" = false       # instruction.account
```

A name that matches no account is an error, so a typo cannot go unnoticed.

## togokit

The package works in any realm, not just generated ones.

| Function | Purpose |
| --- | --- |
| `Seeds(parts...)` | collision-free key from strings, numbers, bools, bytes and addresses |
| `NewStore()` | account store: `Has`, `Get`, `MustGet`, `MustNotExist`, `Set`, `Remove`, `Size`, `IterateByPrefix`, `Page` |
| `Caller(0, cur)` | address that called the function |
| `RequireSigner`, `RequireEq` | panic with `Unauthorized` |
| `ParseAddress`, `ParseHex`, `ParseCSV...` | strict parameter parsing |
| `RequireMaxLen` | bounds user text |
| `AddU64`, `SubU64` | panic on overflow |
| `NewError`, `ErrInvalidArg.With(...)` | errors with stable codes |
| `TxLink`, `PageLink`, `Pager`, `SplitPage`, `Table` | build Render pages |
| `Escape`, `EscapePath`, `UnescapePath`, `JSONString` | make user text safe |

Codes 100 to 105 are `Unauthorized`, `AccountExists`, `AccountNotFound`, `InvalidAddress`, `InvalidArg` and `Overflow`. Codes from 6000 up come from your program.

Keep every `*togokit.Store` in an unexported variable and never return it: it gives write access to whoever holds it.

## Security

How to report a problem, and what TOGO does not check: [SECURITY.md](SECURITY.md).

## Roadmap

- **v0.2** `u128` and `i128`, enums with data
- **v0.3** GRC20 and `ugnot` helpers, calls to other realms
- **v0.4** constraints read from the Rust source

## License

[Apache-2.0](LICENSE). Third-party material is listed in [NOTICE](NOTICE). Contributions are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md).

TOGO is an independent project for Anchor and Gno.land developers. It is not affiliated with either.
