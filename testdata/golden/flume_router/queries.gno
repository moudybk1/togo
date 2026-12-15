package flume_router

import (
	"encoding/hex"
	"strconv"

	"gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0"
)

// GetFlumeConfig returns the FlumeConfig stored under key as JSON, or "null" when there is none.
func GetFlumeConfig(key string) string {
	v, ok := flumeConfigs.Get(key)
	if !ok {
		return "null"
	}
	return v.(*FlumeConfig).json()
}

// GetFlumePass returns the FlumePass stored under key as JSON, or "null" when there is none.
func GetFlumePass(key string) string {
	v, ok := flumePasses.Get(key)
	if !ok {
		return "null"
	}
	return v.(*FlumePass).json()
}

// GetFlumeTelemetry returns the FlumeTelemetry stored under key as JSON, or "null" when there is none.
func GetFlumeTelemetry(key string) string {
	v, ok := flumeTelemetries.Get(key)
	if !ok {
		return "null"
	}
	return v.(*FlumeTelemetry).json()
}

// GetLpShieldClaimed returns the LpShieldClaimed stored under key as JSON, or "null" when there is none.
func GetLpShieldClaimed(key string) string {
	v, ok := lpShieldClaimeds.Get(key)
	if !ok {
		return "null"
	}
	return v.(*LpShieldClaimed).json()
}

func (a *FlumeConfig) json() string {
	s := "{"
	s += "\"admin\":"
	s += togokit.JSONString(string(a.Admin))
	s += ",\"market\":"
	s += togokit.JSONString(string(a.Market))
	s += ",\"collateral_mint\":"
	s += togokit.JSONString(string(a.CollateralMint))
	s += ",\"verifier_pubkey\":"
	s += togokit.JSONString(hex.EncodeToString(a.VerifierPubkey[:]))
	s += ",\"human_size_cap\":"
	s += togokit.JSONString(strconv.FormatUint(a.HumanSizeCap, 10))
	s += ",\"human_hourly_cap\":"
	s += togokit.JSONString(strconv.FormatUint(a.HumanHourlyCap, 10))
	s += ",\"human_daily_bonus_cap\":"
	s += togokit.JSONString(strconv.FormatUint(a.HumanDailyBonusCap, 10))
	s += ",\"human_cooldown_secs\":"
	s += togokit.JSONString(strconv.FormatInt(a.HumanCooldownSecs, 10))
	s += ",\"tracked_vault_balance\":"
	s += togokit.JSONString(strconv.FormatUint(a.TrackedVaultBalance, 10))
	s += ",\"lp_shield_pool\":"
	s += togokit.JSONString(strconv.FormatUint(a.LpShieldPool, 10))
	s += ",\"human_rebate_surplus\":"
	s += togokit.JSONString(strconv.FormatUint(a.HumanRebateSurplus, 10))
	s += ",\"protocol_treasury_accrued\":"
	s += togokit.JSONString(strconv.FormatUint(a.ProtocolTreasuryAccrued, 10))
	s += ",\"authority_bump\":"
	s += strconv.FormatUint(uint64(a.AuthorityBump), 10)
	s += ",\"bump\":"
	s += strconv.FormatUint(uint64(a.Bump), 10)
	return s + "}"
}

func (a *FlumePass) json() string {
	s := "{"
	s += "\"nullifier_hash\":"
	s += togokit.JSONString(hex.EncodeToString(a.NullifierHash[:]))
	s += ",\"bound_wallet\":"
	s += togokit.JSONString(string(a.BoundWallet))
	s += ",\"pending_wallet\":"
	s += togokit.JSONString(string(a.PendingWallet))
	s += ",\"rebind_unlock_ts\":"
	s += togokit.JSONString(strconv.FormatInt(a.RebindUnlockTs, 10))
	s += ",\"last_trade_ts\":"
	s += togokit.JSONString(strconv.FormatInt(a.LastTradeTs, 10))
	s += ",\"hour_window_start\":"
	s += togokit.JSONString(strconv.FormatInt(a.HourWindowStart, 10))
	s += ",\"hour_window_volume\":"
	s += togokit.JSONString(strconv.FormatUint(a.HourWindowVolume, 10))
	s += ",\"day_window_start\":"
	s += togokit.JSONString(strconv.FormatInt(a.DayWindowStart, 10))
	s += ",\"day_bonus_claimed\":"
	s += togokit.JSONString(strconv.FormatUint(a.DayBonusClaimed, 10))
	s += ",\"total_trades\":"
	s += strconv.FormatUint(uint64(a.TotalTrades), 10)
	s += ",\"total_fees_saved\":"
	s += togokit.JSONString(strconv.FormatUint(a.TotalFeesSaved, 10))
	s += ",\"bump\":"
	s += strconv.FormatUint(uint64(a.Bump), 10)
	return s + "}"
}

func (a *FlumeTelemetry) json() string {
	s := "{"
	s += "\"market\":"
	s += togokit.JSONString(string(a.Market))
	s += ",\"human_volume_usdc\":"
	s += togokit.JSONString(strconv.FormatUint(a.HumanVolumeUsdc, 10))
	s += ",\"public_volume_usdc\":"
	s += togokit.JSONString(strconv.FormatUint(a.PublicVolumeUsdc, 10))
	s += ",\"human_tx_count\":"
	s += togokit.JSONString(strconv.FormatUint(a.HumanTxCount, 10))
	s += ",\"public_tx_count\":"
	s += togokit.JSONString(strconv.FormatUint(a.PublicTxCount, 10))
	s += ",\"bypass_bot_fees_captured\":"
	s += togokit.JSONString(strconv.FormatUint(a.BypassBotFeesCaptured, 10))
	s += ",\"total_human_rebates_paid\":"
	s += togokit.JSONString(strconv.FormatUint(a.TotalHumanRebatesPaid, 10))
	s += ",\"last_yes_price_bps\":"
	s += strconv.FormatUint(uint64(a.LastYesPriceBps), 10)
	s += ",\"last_update_slot\":"
	s += togokit.JSONString(strconv.FormatUint(a.LastUpdateSlot, 10))
	s += ",\"bump\":"
	s += strconv.FormatUint(uint64(a.Bump), 10)
	return s + "}"
}

func (a *LpShieldClaimed) json() string {
	s := "{"
	s += "\"claimed\":"
	s += strconv.FormatBool(a.Claimed)
	return s + "}"
}
