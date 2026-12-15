# Security

## Report a problem

Please report vulnerabilities privately: on the repository page, open
**Security > Report a vulnerability**. Do not open a public issue. You get an
answer within 72 hours.

Two kinds of report matter most:

- **Wrong checks.** TOGO generates a signer, PDA or `has_one` check that is
  missing, weaker than in the Anchor program, or on the wrong account.
- **Unsafe input.** An IDL that injects code into the output, or makes TOGO
  write outside the project folder.

## What TOGO does and does not promise

- Generated code and `togokit` are **unaudited**. Review them before a realm
  holds anything of value.
- TOGO only sees the IDL. Checks that exist only in Rust, such as
  `constraint = ...`, are not converted. MIGRATION.md lists them for every realm.
- Everything a realm stores is public.
- TOGO works offline and sends no data anywhere.

## Before you sign

Check that the path in your wallet is one of those listed in the README.

## Keys

Deployments are made by hand with `gnokey`. No key is stored in this repository
or in CI.
