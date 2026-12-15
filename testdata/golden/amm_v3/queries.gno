package amm_v3

import (
	"encoding/hex"
	"strconv"

	"gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0"
)

// GetAmmConfig returns the AmmConfig stored under key as JSON, or "null" when there is none.
func GetAmmConfig(key string) string {
	v, ok := ammConfigs.Get(key)
	if !ok {
		return "null"
	}
	return v.(*AmmConfig).json()
}

// GetObservationState returns the ObservationState stored under key as JSON, or "null" when there is none.
func GetObservationState(key string) string {
	v, ok := observationStates.Get(key)
	if !ok {
		return "null"
	}
	return v.(*ObservationState).json()
}

// GetOperationState returns the OperationState stored under key as JSON, or "null" when there is none.
func GetOperationState(key string) string {
	v, ok := operationStates.Get(key)
	if !ok {
		return "null"
	}
	return v.(*OperationState).json()
}

// GetPersonalPositionState returns the PersonalPositionState stored under key as JSON, or "null" when there is none.
func GetPersonalPositionState(key string) string {
	v, ok := personalPositionStates.Get(key)
	if !ok {
		return "null"
	}
	return v.(*PersonalPositionState).json()
}

// GetPoolState returns the PoolState stored under key as JSON, or "null" when there is none.
func GetPoolState(key string) string {
	v, ok := poolStates.Get(key)
	if !ok {
		return "null"
	}
	return v.(*PoolState).json()
}

// GetProtocolPositionState returns the ProtocolPositionState stored under key as JSON, or "null" when there is none.
func GetProtocolPositionState(key string) string {
	v, ok := protocolPositionStates.Get(key)
	if !ok {
		return "null"
	}
	return v.(*ProtocolPositionState).json()
}

// GetSupportMintAssociated returns the SupportMintAssociated stored under key as JSON, or "null" when there is none.
func GetSupportMintAssociated(key string) string {
	v, ok := supportMintAssociateds.Get(key)
	if !ok {
		return "null"
	}
	return v.(*SupportMintAssociated).json()
}

// GetTickArrayBitmapExtension returns the TickArrayBitmapExtension stored under key as JSON, or "null" when there is none.
func GetTickArrayBitmapExtension(key string) string {
	v, ok := tickArrayBitmapExtensions.Get(key)
	if !ok {
		return "null"
	}
	return v.(*TickArrayBitmapExtension).json()
}

// GetTickArrayState returns the TickArrayState stored under key as JSON, or "null" when there is none.
func GetTickArrayState(key string) string {
	v, ok := tickArrayStates.Get(key)
	if !ok {
		return "null"
	}
	return v.(*TickArrayState).json()
}

func (a *AmmConfig) json() string {
	s := "{"
	s += "\"bump\":"
	s += strconv.FormatUint(uint64(a.Bump), 10)
	s += ",\"index\":"
	s += strconv.FormatUint(uint64(a.Index), 10)
	s += ",\"owner\":"
	s += togokit.JSONString(string(a.Owner))
	s += ",\"protocol_fee_rate\":"
	s += strconv.FormatUint(uint64(a.ProtocolFeeRate), 10)
	s += ",\"trade_fee_rate\":"
	s += strconv.FormatUint(uint64(a.TradeFeeRate), 10)
	s += ",\"tick_spacing\":"
	s += strconv.FormatUint(uint64(a.TickSpacing), 10)
	s += ",\"fund_fee_rate\":"
	s += strconv.FormatUint(uint64(a.FundFeeRate), 10)
	s += ",\"padding_u32\":"
	s += strconv.FormatUint(uint64(a.PaddingU32), 10)
	s += ",\"fund_owner\":"
	s += togokit.JSONString(string(a.FundOwner))
	s += ",\"padding\":"
	s += "["
	for i1, v1 := range a.Padding {
		if i1 > 0 {
			s += ","
		}
		s += togokit.JSONString(strconv.FormatUint(v1, 10))
	}
	s += "]"
	return s + "}"
}

func (a *ObservationState) json() string {
	s := "{"
	s += "\"initialized\":"
	s += strconv.FormatBool(a.Initialized)
	s += ",\"recent_epoch\":"
	s += togokit.JSONString(strconv.FormatUint(a.RecentEpoch, 10))
	s += ",\"observation_index\":"
	s += strconv.FormatUint(uint64(a.ObservationIndex), 10)
	s += ",\"pool_id\":"
	s += togokit.JSONString(string(a.PoolId))
	s += ",\"observations\":"
	s += "["
	for i1, v1 := range a.Observations {
		if i1 > 0 {
			s += ","
		}
		s += v1.json()
	}
	s += "]"
	s += ",\"padding\":"
	s += "["
	for i1, v1 := range a.Padding {
		if i1 > 0 {
			s += ","
		}
		s += togokit.JSONString(strconv.FormatUint(v1, 10))
	}
	s += "]"
	return s + "}"
}

func (a *Observation) json() string {
	s := "{"
	s += "\"block_timestamp\":"
	s += strconv.FormatUint(uint64(a.BlockTimestamp), 10)
	s += ",\"tick_cumulative\":"
	s += togokit.JSONString(strconv.FormatInt(a.TickCumulative, 10))
	s += ",\"padding\":"
	s += "["
	for i1, v1 := range a.Padding {
		if i1 > 0 {
			s += ","
		}
		s += togokit.JSONString(strconv.FormatUint(v1, 10))
	}
	s += "]"
	return s + "}"
}

func (a *OperationState) json() string {
	s := "{"
	s += "\"bump\":"
	s += strconv.FormatUint(uint64(a.Bump), 10)
	s += ",\"operation_owners\":"
	s += "["
	for i1, v1 := range a.OperationOwners {
		if i1 > 0 {
			s += ","
		}
		s += togokit.JSONString(string(v1))
	}
	s += "]"
	s += ",\"whitelist_mints\":"
	s += "["
	for i1, v1 := range a.WhitelistMints {
		if i1 > 0 {
			s += ","
		}
		s += togokit.JSONString(string(v1))
	}
	s += "]"
	return s + "}"
}

func (a *PersonalPositionState) json() string {
	s := "{"
	s += "\"bump\":"
	s += togokit.JSONString(hex.EncodeToString(a.Bump[:]))
	s += ",\"nft_mint\":"
	s += togokit.JSONString(string(a.NftMint))
	s += ",\"pool_id\":"
	s += togokit.JSONString(string(a.PoolId))
	s += ",\"tick_lower_index\":"
	s += strconv.FormatInt(int64(a.TickLowerIndex), 10)
	s += ",\"tick_upper_index\":"
	s += strconv.FormatInt(int64(a.TickUpperIndex), 10)
	s += ",\"token_fees_owed_0\":"
	s += togokit.JSONString(strconv.FormatUint(a.TokenFeesOwed0, 10))
	s += ",\"token_fees_owed_1\":"
	s += togokit.JSONString(strconv.FormatUint(a.TokenFeesOwed1, 10))
	s += ",\"reward_infos\":"
	s += "["
	for i1, v1 := range a.RewardInfos {
		if i1 > 0 {
			s += ","
		}
		s += v1.json()
	}
	s += "]"
	s += ",\"recent_epoch\":"
	s += togokit.JSONString(strconv.FormatUint(a.RecentEpoch, 10))
	s += ",\"padding\":"
	s += "["
	for i1, v1 := range a.Padding {
		if i1 > 0 {
			s += ","
		}
		s += togokit.JSONString(strconv.FormatUint(v1, 10))
	}
	s += "]"
	return s + "}"
}

func (a *PositionRewardInfo) json() string {
	s := "{"
	s += "\"reward_amount_owed\":"
	s += togokit.JSONString(strconv.FormatUint(a.RewardAmountOwed, 10))
	return s + "}"
}

func (a *PoolState) json() string {
	s := "{"
	s += "\"bump\":"
	s += togokit.JSONString(hex.EncodeToString(a.Bump[:]))
	s += ",\"amm_config\":"
	s += togokit.JSONString(string(a.AmmConfig))
	s += ",\"owner\":"
	s += togokit.JSONString(string(a.Owner))
	s += ",\"token_mint_0\":"
	s += togokit.JSONString(string(a.TokenMint0))
	s += ",\"token_mint_1\":"
	s += togokit.JSONString(string(a.TokenMint1))
	s += ",\"token_vault_0\":"
	s += togokit.JSONString(string(a.TokenVault0))
	s += ",\"token_vault_1\":"
	s += togokit.JSONString(string(a.TokenVault1))
	s += ",\"observation_key\":"
	s += togokit.JSONString(string(a.ObservationKey))
	s += ",\"mint_decimals_0\":"
	s += strconv.FormatUint(uint64(a.MintDecimals0), 10)
	s += ",\"mint_decimals_1\":"
	s += strconv.FormatUint(uint64(a.MintDecimals1), 10)
	s += ",\"tick_spacing\":"
	s += strconv.FormatUint(uint64(a.TickSpacing), 10)
	s += ",\"tick_current\":"
	s += strconv.FormatInt(int64(a.TickCurrent), 10)
	s += ",\"padding3\":"
	s += strconv.FormatUint(uint64(a.Padding3), 10)
	s += ",\"padding4\":"
	s += strconv.FormatUint(uint64(a.Padding4), 10)
	s += ",\"protocol_fees_token_0\":"
	s += togokit.JSONString(strconv.FormatUint(a.ProtocolFeesToken0, 10))
	s += ",\"protocol_fees_token_1\":"
	s += togokit.JSONString(strconv.FormatUint(a.ProtocolFeesToken1, 10))
	s += ",\"status\":"
	s += strconv.FormatUint(uint64(a.Status), 10)
	s += ",\"padding\":"
	s += togokit.JSONString(hex.EncodeToString(a.Padding[:]))
	s += ",\"reward_infos\":"
	s += "["
	for i1, v1 := range a.RewardInfos {
		if i1 > 0 {
			s += ","
		}
		s += v1.json()
	}
	s += "]"
	s += ",\"tick_array_bitmap\":"
	s += "["
	for i1, v1 := range a.TickArrayBitmap {
		if i1 > 0 {
			s += ","
		}
		s += togokit.JSONString(strconv.FormatUint(v1, 10))
	}
	s += "]"
	s += ",\"total_fees_token_0\":"
	s += togokit.JSONString(strconv.FormatUint(a.TotalFeesToken0, 10))
	s += ",\"total_fees_claimed_token_0\":"
	s += togokit.JSONString(strconv.FormatUint(a.TotalFeesClaimedToken0, 10))
	s += ",\"total_fees_token_1\":"
	s += togokit.JSONString(strconv.FormatUint(a.TotalFeesToken1, 10))
	s += ",\"total_fees_claimed_token_1\":"
	s += togokit.JSONString(strconv.FormatUint(a.TotalFeesClaimedToken1, 10))
	s += ",\"fund_fees_token_0\":"
	s += togokit.JSONString(strconv.FormatUint(a.FundFeesToken0, 10))
	s += ",\"fund_fees_token_1\":"
	s += togokit.JSONString(strconv.FormatUint(a.FundFeesToken1, 10))
	s += ",\"open_time\":"
	s += togokit.JSONString(strconv.FormatUint(a.OpenTime, 10))
	s += ",\"recent_epoch\":"
	s += togokit.JSONString(strconv.FormatUint(a.RecentEpoch, 10))
	s += ",\"padding1\":"
	s += "["
	for i1, v1 := range a.Padding1 {
		if i1 > 0 {
			s += ","
		}
		s += togokit.JSONString(strconv.FormatUint(v1, 10))
	}
	s += "]"
	s += ",\"padding2\":"
	s += "["
	for i1, v1 := range a.Padding2 {
		if i1 > 0 {
			s += ","
		}
		s += togokit.JSONString(strconv.FormatUint(v1, 10))
	}
	s += "]"
	return s + "}"
}

func (a *RewardInfo) json() string {
	s := "{"
	s += "\"reward_state\":"
	s += strconv.FormatUint(uint64(a.RewardState), 10)
	s += ",\"open_time\":"
	s += togokit.JSONString(strconv.FormatUint(a.OpenTime, 10))
	s += ",\"end_time\":"
	s += togokit.JSONString(strconv.FormatUint(a.EndTime, 10))
	s += ",\"last_update_time\":"
	s += togokit.JSONString(strconv.FormatUint(a.LastUpdateTime, 10))
	s += ",\"reward_total_emissioned\":"
	s += togokit.JSONString(strconv.FormatUint(a.RewardTotalEmissioned, 10))
	s += ",\"reward_claimed\":"
	s += togokit.JSONString(strconv.FormatUint(a.RewardClaimed, 10))
	s += ",\"token_mint\":"
	s += togokit.JSONString(string(a.TokenMint))
	s += ",\"token_vault\":"
	s += togokit.JSONString(string(a.TokenVault))
	s += ",\"authority\":"
	s += togokit.JSONString(string(a.Authority))
	return s + "}"
}

func (a *ProtocolPositionState) json() string {
	s := "{"
	s += "\"bump\":"
	s += strconv.FormatUint(uint64(a.Bump), 10)
	s += ",\"pool_id\":"
	s += togokit.JSONString(string(a.PoolId))
	s += ",\"tick_lower_index\":"
	s += strconv.FormatInt(int64(a.TickLowerIndex), 10)
	s += ",\"tick_upper_index\":"
	s += strconv.FormatInt(int64(a.TickUpperIndex), 10)
	s += ",\"token_fees_owed_0\":"
	s += togokit.JSONString(strconv.FormatUint(a.TokenFeesOwed0, 10))
	s += ",\"token_fees_owed_1\":"
	s += togokit.JSONString(strconv.FormatUint(a.TokenFeesOwed1, 10))
	s += ",\"recent_epoch\":"
	s += togokit.JSONString(strconv.FormatUint(a.RecentEpoch, 10))
	s += ",\"padding\":"
	s += "["
	for i1, v1 := range a.Padding {
		if i1 > 0 {
			s += ","
		}
		s += togokit.JSONString(strconv.FormatUint(v1, 10))
	}
	s += "]"
	return s + "}"
}

func (a *SupportMintAssociated) json() string {
	s := "{"
	s += "\"bump\":"
	s += strconv.FormatUint(uint64(a.Bump), 10)
	s += ",\"mint\":"
	s += togokit.JSONString(string(a.Mint))
	s += ",\"padding\":"
	s += "["
	for i1, v1 := range a.Padding {
		if i1 > 0 {
			s += ","
		}
		s += togokit.JSONString(strconv.FormatUint(v1, 10))
	}
	s += "]"
	return s + "}"
}

func (a *TickArrayBitmapExtension) json() string {
	s := "{"
	s += "\"pool_id\":"
	s += togokit.JSONString(string(a.PoolId))
	s += ",\"positive_tick_array_bitmap\":"
	s += "["
	for i1, v1 := range a.PositiveTickArrayBitmap {
		if i1 > 0 {
			s += ","
		}
		s += "["
		for i2, v2 := range v1 {
			if i2 > 0 {
				s += ","
			}
			s += togokit.JSONString(strconv.FormatUint(v2, 10))
		}
		s += "]"
	}
	s += "]"
	s += ",\"negative_tick_array_bitmap\":"
	s += "["
	for i1, v1 := range a.NegativeTickArrayBitmap {
		if i1 > 0 {
			s += ","
		}
		s += "["
		for i2, v2 := range v1 {
			if i2 > 0 {
				s += ","
			}
			s += togokit.JSONString(strconv.FormatUint(v2, 10))
		}
		s += "]"
	}
	s += "]"
	return s + "}"
}

func (a *TickArrayState) json() string {
	s := "{"
	s += "\"pool_id\":"
	s += togokit.JSONString(string(a.PoolId))
	s += ",\"start_tick_index\":"
	s += strconv.FormatInt(int64(a.StartTickIndex), 10)
	s += ",\"ticks\":"
	s += "["
	for i1, v1 := range a.Ticks {
		if i1 > 0 {
			s += ","
		}
		s += v1.json()
	}
	s += "]"
	s += ",\"initialized_tick_count\":"
	s += strconv.FormatUint(uint64(a.InitializedTickCount), 10)
	s += ",\"recent_epoch\":"
	s += togokit.JSONString(strconv.FormatUint(a.RecentEpoch, 10))
	s += ",\"padding\":"
	s += togokit.JSONString(hex.EncodeToString(a.Padding[:]))
	return s + "}"
}

func (a *TickState) json() string {
	s := "{"
	s += "\"tick\":"
	s += strconv.FormatInt(int64(a.Tick), 10)
	s += ",\"padding\":"
	s += "["
	for i1, v1 := range a.Padding {
		if i1 > 0 {
			s += ","
		}
		s += strconv.FormatUint(uint64(v1), 10)
	}
	s += "]"
	return s + "}"
}

func (a *InitializeRewardParam) json() string {
	s := "{"
	s += "\"open_time\":"
	s += togokit.JSONString(strconv.FormatUint(a.OpenTime, 10))
	s += ",\"end_time\":"
	s += togokit.JSONString(strconv.FormatUint(a.EndTime, 10))
	return s + "}"
}
