# Contributing

## Set up

You need Go and the Gno toolchain, at the release that runs on mainnet:

```bash
git clone --depth 1 --branch v1.9.0 https://github.com/gnolang/gno ~/gno
```
```bash
make -C ~/gno install
```

## Test

```bash
go test ./...
```
```bash
gno lint ./... && gno test ./...
```

`gno test` covers togokit, the voting realm and every realm in `testdata/golden`.

## Where things are

| Folder | Contents |
| --- | --- |
| `cmd/togo` | the command, its flags and exit codes |
| `internal/idl` | IDL parser and validator |
| `internal/mapping` | conversion rules: types, arguments, accounts, seeds, checks |
| `internal/ir` | the model the rules produce |
| `internal/codegen` | prints the model as Gno files |
| `internal/report` | MIGRATION.md, terminal summary, JSON |
| `internal/safety` | names, comments and paths made safe |
| `internal/seeds` | Go mirror of `togokit.Seeds`, for fuzzing |
| `gno/p/togokit` | the on-chain helper package |
| `gno/r/voting/v1` | the example realm |
| `examples/voting-anchor` | the Anchor program the example realm was ported from |
| `testdata` | the IDL corpus, the golden realms generated from it, and invalid IDLs |
| `docs` | the Solana to Gno cheat sheet |
| `scripts` | deployment, namespace and metrics helpers |
| `site` | the landing page, published to GitHub Pages by `.github/workflows/pages.yml` |

## Add an IDL to the corpus

1. Put it in `testdata/idl/<name>.json`. Its license must allow it; add it to `NOTICE`.
2. Run `go test ./cmd/togo -run TestGolden -update`.
3. Read the new files in `testdata/golden/<name>` as if you had to sign them off:
   does every signer, PDA and `has_one` of the program have its check?
4. Run `gno test ./testdata/golden/<name>`.

## Pull requests

Keep them small. Anything that changes generated code must include the updated
golden files. What TOGO cannot convert must become a `TODO(togo)` and a line in
MIGRATION.md, never a silent guess.
