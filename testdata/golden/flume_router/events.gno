package flume_router

import (
	"chain"
	"encoding/hex"
	"strconv"
)

// emitBypassFeesSyncedEvent emits the event "BypassFeesSyncedEvent".
func emitBypassFeesSyncedEvent(market address, amount uint64, lpShieldAdded uint64, surplusAdded uint64) {
	chain.Emit("BypassFeesSyncedEvent",
		"market", string(market),
		"amount", strconv.FormatUint(amount, 10),
		"lp_shield_added", strconv.FormatUint(lpShieldAdded, 10),
		"surplus_added", strconv.FormatUint(surplusAdded, 10),
	)
}

// emitHumanRegisteredEvent emits the event "HumanRegisteredEvent".
func emitHumanRegisteredEvent(nullifierHash [32]uint8, boundWallet address) {
	chain.Emit("HumanRegisteredEvent",
		"nullifier_hash", hex.EncodeToString(nullifierHash[:]),
		"bound_wallet", string(boundWallet),
	)
}

// emitHumanSwapEvent emits the event "HumanSwapEvent".
func emitHumanSwapEvent(market address, trader address, direction uint8, amountIn uint64, volumeUsdc uint64, rebate uint64, boost uint64, yesPriceAfterBps uint16) {
	chain.Emit("HumanSwapEvent",
		"market", string(market),
		"trader", string(trader),
		"direction", strconv.FormatUint(uint64(direction), 10),
		"amount_in", strconv.FormatUint(amountIn, 10),
		"volume_usdc", strconv.FormatUint(volumeUsdc, 10),
		"rebate", strconv.FormatUint(rebate, 10),
		"boost", strconv.FormatUint(boost, 10),
		"yes_price_after_bps", strconv.FormatUint(uint64(yesPriceAfterBps), 10),
	)
}

// emitLpShieldClaimedEvent emits the event "LpShieldClaimedEvent".
func emitLpShieldClaimedEvent(market address, lpOwner address, payout uint64) {
	chain.Emit("LpShieldClaimedEvent",
		"market", string(market),
		"lp_owner", string(lpOwner),
		"payout", strconv.FormatUint(payout, 10),
	)
}

// emitPublicSwapEvent emits the event "PublicSwapEvent".
func emitPublicSwapEvent(market address, trader address, direction uint8, amountIn uint64, volumeUsdc uint64, surchargeBps uint16, surcharge uint64, lpShieldAdded uint64, yesPriceAfterBps uint16) {
	chain.Emit("PublicSwapEvent",
		"market", string(market),
		"trader", string(trader),
		"direction", strconv.FormatUint(uint64(direction), 10),
		"amount_in", strconv.FormatUint(amountIn, 10),
		"volume_usdc", strconv.FormatUint(volumeUsdc, 10),
		"surcharge_bps", strconv.FormatUint(uint64(surchargeBps), 10),
		"surcharge", strconv.FormatUint(surcharge, 10),
		"lp_shield_added", strconv.FormatUint(lpShieldAdded, 10),
		"yes_price_after_bps", strconv.FormatUint(uint64(yesPriceAfterBps), 10),
	)
}

// emitTreasuryWithdrawnEvent emits the event "TreasuryWithdrawnEvent".
func emitTreasuryWithdrawnEvent(market address, destination address, amount uint64) {
	chain.Emit("TreasuryWithdrawnEvent",
		"market", string(market),
		"destination", string(destination),
		"amount", strconv.FormatUint(amount, 10),
	)
}
