package flume_router

import (
	"gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0"
)

// Errors of the program, with their Anchor codes. Use them with panic.
var (
	ErrInvalidEd25519Ix        = togokit.NewError(6000, "InvalidEd25519Ix", "Invalid or malformed Ed25519 verification instruction")
	ErrInvalidAttestation      = togokit.NewError(6001, "InvalidAttestation", "World ID attestation signature or payload mismatch")
	ErrAttestationExpired      = togokit.NewError(6002, "AttestationExpired", "World ID attestation has expired")
	ErrNullifierCooldownActive = togokit.NewError(6003, "NullifierCooldownActive", "Flume rate-limit active: wait 20s between trades")
	ErrWalletMismatch          = togokit.NewError(6004, "WalletMismatch", "Signer does not match wallet bound to this World ID nullifier")
	ErrHumanSizeCapExceeded    = togokit.NewError(6005, "HumanSizeCapExceeded", "Order exceeds $250 Flume retail size cap")
	ErrHourlyCapExceeded       = togokit.NewError(6006, "HourlyCapExceeded", "Order exceeds $1,000 Flume rolling hourly volume cap")
	ErrMarketNotResolved       = togokit.NewError(6007, "MarketNotResolved", "Market is not yet resolved on PREDICT pm-AMM")
	ErrInvalidPredictAccount   = togokit.NewError(6008, "InvalidPredictAccount", "Invalid PREDICT pm-AMM account owner or PDA derivation")
	ErrZeroLpShares            = togokit.NewError(6009, "ZeroLpShares", "LP holds zero shares in this market")
	ErrMathOverflow            = togokit.NewError(6010, "MathOverflow", "Arithmetic overflow")
	ErrRebindTimelockActive    = togokit.NewError(6011, "RebindTimelockActive", "Rebind timelock (24h) has not elapsed")
	ErrUnauthorizedAdmin       = togokit.NewError(6012, "UnauthorizedAdmin", "Unauthorized admin caller")
)
