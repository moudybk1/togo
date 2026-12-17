# Solana to Gno cheat sheet

For Anchor developers, written against Gno v1.9.0 (chain `gnoland-1`).

## The one big difference

A Solana program has no state. Data lives in accounts that every transaction passes in, and the program must check each of them.

A Gno realm **is** its state. Its package variables persist between transactions, and only its own code can change them. So there is no account to pass, no owner to check and no data to deserialize.

## Concepts

| Solana / Anchor | Gno |
| --- | --- |
| Program | Realm, at `gno.land/r/...` |
| Library crate | Pure package, at `gno.land/p/...` |
| Account data | Package variables |
| Many accounts of one type | One tree (a `togokit.Store`, which wraps `p/nt/bptree`) |
| PDA | A key in that tree. It has no address and no bump |
| `invoke_signed` | Nothing to do: a realm always acts as its own address |
| `Signer` | `cur.Previous().Address()`, the direct caller |
| `#[derive(Accounts)]` checks | Plain `if` and `panic` |
| `require!(ok, MyError::X)` | `if !ok { panic(ErrX) }` |
| Returning `Err` | `panic`, which reverts the whole transaction |
| CPI | Import the realm, call `other.Do(cross(cur), ...)` |
| `emit!` | `chain.Emit("Name", "key", "value")` |
| `Clock::get()?.unix_timestamp` | `time.Now().Unix()`, the block time |
| `Clock::get()?.slot` | `runtime.ChainHeight()` |
| Lamports | `ugnot`; 1 GNOT = 1,000,000 ugnot |
| SPL token | GRC20 |
| Rent | Storage deposit, 100 ugnot per byte, paid by whoever adds data |
| IDL and client | gnoweb builds a form for every function |
| Upgradeable program | Not possible: deploy `/v2` next to `/v1` |

## Who is calling

```go
func AddCandidate(cur realm, pollId uint64, name string) {
	caller := togokit.Caller(0, cur) // cur.Previous().Address(), after a safety check
```

`cur realm` as first parameter makes a function callable by transactions and by other realms. If another realm calls yours, the caller is that realm, not the user behind it. Never authorize with `OriginCaller`: any realm the user touches could then act for them.

## A check, side by side

```rust
#[account(mut, has_one = authority, seeds = [b"poll", poll_id.to_le_bytes().as_ref()], bump)]
pub poll: Account<'info, Poll>,
```

```go
poll := polls.MustGet(togokit.Seeds("poll", pollId)).(*Poll)
togokit.RequireEq(string(poll.Authority), string(caller), "has_one: authority")
```

## Things that surprise Anchor developers

- **Arguments are simple values.** A transaction passes strings, numbers and bools. TOGO flattens structs for this reason. For anything richer, users send a script with `gnokey maketx run`.
- **Integers wrap silently.** As in Rust release builds without `overflow-checks`. Use `togokit.AddU64` for counters and balances.
- **Returning a pointer gives away control.** A caller that gets a pointer to your state can call its methods. Return copies or strings.
- **Everyone can read everything.** There is no private state.
- **Iteration costs gas.** Page through trees; never loop over data users can grow without a bound.
- **Storage adds up.** In our measurements a small struct costs about 0.18 GNOT of deposit per entry in a `togokit.Store` and 0.31 in an `avl.Tree`, the first entry of a store about 0.45, and each top-level function of a package about 0.08.
- **Deployment is in two steps.** A new package is stored first, and becomes usable when the network's approver has checked and enabled it: within seconds on testnet, an hour or more on mainnet.

## Commands

| Solana | Gno |
| --- | --- |
| `anchor build` | `gno lint .` |
| `anchor test` | `gno test .` |
| `solana-test-validator` and a web client | `gnodev .`, then open `http://localhost:8888` |
| `anchor deploy` | `gnokey maketx addpkg` |
| `solana airdrop` | https://faucet.gno.land (testnet only) |
