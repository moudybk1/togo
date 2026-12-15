package amm_v3

import (
	"chain"
	"strconv"

	"gno.land/p/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/togokit/v0"
)

// emitCollectPersonalFeeEvent emits the event "CollectPersonalFeeEvent".
func emitCollectPersonalFeeEvent(positionNftMint address, recipientTokenAccount0 address, recipientTokenAccount1 address, amount0 uint64, amount1 uint64) {
	chain.Emit("CollectPersonalFeeEvent",
		"position_nft_mint", string(positionNftMint),
		"recipient_token_account_0", string(recipientTokenAccount0),
		"recipient_token_account_1", string(recipientTokenAccount1),
		"amount_0", strconv.FormatUint(amount0, 10),
		"amount_1", strconv.FormatUint(amount1, 10),
	)
}

// emitCollectProtocolFeeEvent emits the event "CollectProtocolFeeEvent".
func emitCollectProtocolFeeEvent(poolState address, recipientTokenAccount0 address, recipientTokenAccount1 address, amount0 uint64, amount1 uint64) {
	chain.Emit("CollectProtocolFeeEvent",
		"pool_state", string(poolState),
		"recipient_token_account_0", string(recipientTokenAccount0),
		"recipient_token_account_1", string(recipientTokenAccount1),
		"amount_0", strconv.FormatUint(amount0, 10),
		"amount_1", strconv.FormatUint(amount1, 10),
	)
}

// emitConfigChangeEvent emits the event "ConfigChangeEvent".
func emitConfigChangeEvent(index uint16, owner address, protocolFeeRate uint32, tradeFeeRate uint32, tickSpacing uint16, fundFeeRate uint32, fundOwner address) {
	chain.Emit("ConfigChangeEvent",
		"index", strconv.FormatUint(uint64(index), 10),
		"owner", string(owner),
		"protocol_fee_rate", strconv.FormatUint(uint64(protocolFeeRate), 10),
		"trade_fee_rate", strconv.FormatUint(uint64(tradeFeeRate), 10),
		"tick_spacing", strconv.FormatUint(uint64(tickSpacing), 10),
		"fund_fee_rate", strconv.FormatUint(uint64(fundFeeRate), 10),
		"fund_owner", string(fundOwner),
	)
}

// emitCreatePersonalPositionEvent emits the event "CreatePersonalPositionEvent".
func emitCreatePersonalPositionEvent(poolState address, minter address, nftOwner address, tickLowerIndex int32, tickUpperIndex int32, depositAmount0 uint64, depositAmount1 uint64, depositAmount0TransferFee uint64, depositAmount1TransferFee uint64) {
	// TODO(togo): field liquidity of type u128 is not supported in v0.1
	chain.Emit("CreatePersonalPositionEvent",
		"pool_state", string(poolState),
		"minter", string(minter),
		"nft_owner", string(nftOwner),
		"tick_lower_index", strconv.FormatInt(int64(tickLowerIndex), 10),
		"tick_upper_index", strconv.FormatInt(int64(tickUpperIndex), 10),
		"deposit_amount_0", strconv.FormatUint(depositAmount0, 10),
		"deposit_amount_1", strconv.FormatUint(depositAmount1, 10),
		"deposit_amount_0_transfer_fee", strconv.FormatUint(depositAmount0TransferFee, 10),
		"deposit_amount_1_transfer_fee", strconv.FormatUint(depositAmount1TransferFee, 10),
	)
}

// emitDecreaseLiquidityEvent emits the event "DecreaseLiquidityEvent".
func emitDecreaseLiquidityEvent(positionNftMint address, decreaseAmount0 uint64, decreaseAmount1 uint64, feeAmount0 uint64, feeAmount1 uint64, rewardAmounts [3]uint64, transferFee0 uint64, transferFee1 uint64) {
	// TODO(togo): field liquidity of type u128 is not supported in v0.1
	rewardAmountsJSON := func() string {
		s := ""
		s += "["
		for i1, v1 := range rewardAmounts {
			if i1 > 0 {
				s += ","
			}
			s += togokit.JSONString(strconv.FormatUint(v1, 10))
		}
		s += "]"
		return s
	}()
	chain.Emit("DecreaseLiquidityEvent",
		"position_nft_mint", string(positionNftMint),
		"decrease_amount_0", strconv.FormatUint(decreaseAmount0, 10),
		"decrease_amount_1", strconv.FormatUint(decreaseAmount1, 10),
		"fee_amount_0", strconv.FormatUint(feeAmount0, 10),
		"fee_amount_1", strconv.FormatUint(feeAmount1, 10),
		"reward_amounts", rewardAmountsJSON,
		"transfer_fee_0", strconv.FormatUint(transferFee0, 10),
		"transfer_fee_1", strconv.FormatUint(transferFee1, 10),
	)
}

// emitIncreaseLiquidityEvent emits the event "IncreaseLiquidityEvent".
func emitIncreaseLiquidityEvent(positionNftMint address, amount0 uint64, amount1 uint64, amount0TransferFee uint64, amount1TransferFee uint64) {
	// TODO(togo): field liquidity of type u128 is not supported in v0.1
	chain.Emit("IncreaseLiquidityEvent",
		"position_nft_mint", string(positionNftMint),
		"amount_0", strconv.FormatUint(amount0, 10),
		"amount_1", strconv.FormatUint(amount1, 10),
		"amount_0_transfer_fee", strconv.FormatUint(amount0TransferFee, 10),
		"amount_1_transfer_fee", strconv.FormatUint(amount1TransferFee, 10),
	)
}

// emitLiquidityCalculateEvent emits the event "LiquidityCalculateEvent".
func emitLiquidityCalculateEvent(poolTick int32, calcAmount0 uint64, calcAmount1 uint64, tradeFeeOwed0 uint64, tradeFeeOwed1 uint64, transferFee0 uint64, transferFee1 uint64) {
	// TODO(togo): field pool_liquidity of type u128 is not supported in v0.1
	// TODO(togo): field pool_sqrt_price_x64 of type u128 is not supported in v0.1
	chain.Emit("LiquidityCalculateEvent",
		"pool_tick", strconv.FormatInt(int64(poolTick), 10),
		"calc_amount_0", strconv.FormatUint(calcAmount0, 10),
		"calc_amount_1", strconv.FormatUint(calcAmount1, 10),
		"trade_fee_owed_0", strconv.FormatUint(tradeFeeOwed0, 10),
		"trade_fee_owed_1", strconv.FormatUint(tradeFeeOwed1, 10),
		"transfer_fee_0", strconv.FormatUint(transferFee0, 10),
		"transfer_fee_1", strconv.FormatUint(transferFee1, 10),
	)
}

// emitLiquidityChangeEvent emits the event "LiquidityChangeEvent".
func emitLiquidityChangeEvent(poolState address, tick int32, tickLower int32, tickUpper int32) {
	// TODO(togo): field liquidity_before of type u128 is not supported in v0.1
	// TODO(togo): field liquidity_after of type u128 is not supported in v0.1
	chain.Emit("LiquidityChangeEvent",
		"pool_state", string(poolState),
		"tick", strconv.FormatInt(int64(tick), 10),
		"tick_lower", strconv.FormatInt(int64(tickLower), 10),
		"tick_upper", strconv.FormatInt(int64(tickUpper), 10),
	)
}

// emitPoolCreatedEvent emits the event "PoolCreatedEvent".
func emitPoolCreatedEvent(tokenMint0 address, tokenMint1 address, tickSpacing uint16, poolState address, tick int32, tokenVault0 address, tokenVault1 address) {
	// TODO(togo): field sqrt_price_x64 of type u128 is not supported in v0.1
	chain.Emit("PoolCreatedEvent",
		"token_mint_0", string(tokenMint0),
		"token_mint_1", string(tokenMint1),
		"tick_spacing", strconv.FormatUint(uint64(tickSpacing), 10),
		"pool_state", string(poolState),
		"tick", strconv.FormatInt(int64(tick), 10),
		"token_vault_0", string(tokenVault0),
		"token_vault_1", string(tokenVault1),
	)
}

// emitSwapEvent emits the event "SwapEvent".
func emitSwapEvent(poolState address, sender address, tokenAccount0 address, tokenAccount1 address, amount0 uint64, transferFee0 uint64, amount1 uint64, transferFee1 uint64, zeroForOne bool, tick int32) {
	// TODO(togo): field sqrt_price_x64 of type u128 is not supported in v0.1
	// TODO(togo): field liquidity of type u128 is not supported in v0.1
	chain.Emit("SwapEvent",
		"pool_state", string(poolState),
		"sender", string(sender),
		"token_account_0", string(tokenAccount0),
		"token_account_1", string(tokenAccount1),
		"amount_0", strconv.FormatUint(amount0, 10),
		"transfer_fee_0", strconv.FormatUint(transferFee0, 10),
		"amount_1", strconv.FormatUint(amount1, 10),
		"transfer_fee_1", strconv.FormatUint(transferFee1, 10),
		"zero_for_one", strconv.FormatBool(zeroForOne),
		"tick", strconv.FormatInt(int64(tick), 10),
	)
}

// emitUpdateRewardInfosEvent emits the event "UpdateRewardInfosEvent".
func emitUpdateRewardInfosEvent() {
	// TODO(togo): field reward_growth_global_x64 of type [u128; 3] is not supported in v0.1
	chain.Emit("UpdateRewardInfosEvent")
}
