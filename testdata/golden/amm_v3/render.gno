package amm_v3

import (
	"encoding/hex"
	"strconv"
	"strings"

	"gno.land/p/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/togokit/v0"
)

const (
	pkgPath  = "gno.land/r/golden/amm_v3/v1"
	pageSize = 20
)

// Render serves the gnoweb pages: "" is the index, "<store>" lists entries,
// "<store>/<key>" shows one, and "about" tells where the realm comes from.
func Render(path string) string {
	route, page := togokit.SplitPage(path)
	switch route {
	case "":
		return renderIndex()
	case "about":
		return renderAbout()
	}
	// A key may contain any character, so it is cut from the whole path.
	if i := strings.Index(path, "/"); i >= 0 {
		if store := storeByRoute(path[:i]); store != nil {
			return renderEntry(path[:i], togokit.UnescapePath(path[i+1:]), store)
		}
	} else if store := storeByRoute(route); store != nil {
		return renderStore(route, page, store)
	}
	return "# Not found\n\n[Back to the index](" + togokit.PageLink(pkgPath, "") + ")\n"
}

func renderIndex() string {
	s := "# AmmV3\n\n"
	if togoUnfinished {
		s += "> **Incomplete logic:** some instructions of this realm have no logic yet.\n\n"
	}
	s += "Anchor client and source for Raydium concentrated liquidity AMM\n\n"
	s += "## Accounts\n\n" + togokit.Table([]string{"Store", "Entries"}, [][]string{
		{"[AmmConfig](" + togokit.PageLink(pkgPath, "ammConfigs") + ")", strconv.Itoa(ammConfigs.Size())},
		{"[ObservationState](" + togokit.PageLink(pkgPath, "observationStates") + ")", strconv.Itoa(observationStates.Size())},
		{"[OperationState](" + togokit.PageLink(pkgPath, "operationStates") + ")", strconv.Itoa(operationStates.Size())},
		{"[PersonalPositionState](" + togokit.PageLink(pkgPath, "personalPositionStates") + ")", strconv.Itoa(personalPositionStates.Size())},
		{"[PoolState](" + togokit.PageLink(pkgPath, "poolStates") + ")", strconv.Itoa(poolStates.Size())},
		{"[ProtocolPositionState](" + togokit.PageLink(pkgPath, "protocolPositionStates") + ")", strconv.Itoa(protocolPositionStates.Size())},
		{"[SupportMintAssociated](" + togokit.PageLink(pkgPath, "supportMintAssociateds") + ")", strconv.Itoa(supportMintAssociateds.Size())},
		{"[TickArrayBitmapExtension](" + togokit.PageLink(pkgPath, "tickArrayBitmapExtensions") + ")", strconv.Itoa(tickArrayBitmapExtensions.Size())},
		{"[TickArrayState](" + togokit.PageLink(pkgPath, "tickArrayStates") + ")", strconv.Itoa(tickArrayStates.Size())},
	}) + "\n"
	s += "## Instructions\n\n" + togokit.Table([]string{"Function", "Parameters", ""}, [][]string{
		{"ClosePosition", "positionNftMint, positionNftAccount", "[Call](" + togokit.TxLink(pkgPath, "ClosePosition") + ")"},
		{"CollectFundFee", "amount0Requested, amount1Requested, poolStateKey, ammConfigKey, tokenVault0, tokenVault1, vault0Mint, vault1Mint, recipientTokenAccount0, recipientTokenAccount1", "[Call](" + togokit.TxLink(pkgPath, "CollectFundFee") + ")"},
		{"CollectProtocolFee", "amount0Requested, amount1Requested, poolStateKey, ammConfigKey, tokenVault0, tokenVault1, vault0Mint, vault1Mint, recipientTokenAccount0, recipientTokenAccount1", "[Call](" + togokit.TxLink(pkgPath, "CollectProtocolFee") + ")"},
		{"CollectRemainingRewards", "rewardIndex, funderTokenAccount, poolStateKey, rewardTokenVault, rewardVaultMint", "[Call](" + togokit.TxLink(pkgPath, "CollectRemainingRewards") + ")"},
		{"CreateAmmConfig", "index, tickSpacing, tradeFeeRate, protocolFeeRate, fundFeeRate", "[Call](" + togokit.TxLink(pkgPath, "CreateAmmConfig") + ")"},
		{"CreateOperationAccount", "", "[Call](" + togokit.TxLink(pkgPath, "CreateOperationAccount") + ")"},
		{"CreatePool", "openTime, ammConfigKey, tokenMint0, tokenMint1, tokenProgram0, tokenProgram1", "[Call](" + togokit.TxLink(pkgPath, "CreatePool") + ")"},
		{"CreateSupportMintAssociated", "tokenMint", "[Call](" + togokit.TxLink(pkgPath, "CreateSupportMintAssociated") + ")"},
		{"DecreaseLiquidity", "amount0Min, amount1Min, nftAccount, personalPositionKey, poolStateKey, tokenVault0, tokenVault1, tickArrayLower, tickArrayUpper, recipientTokenAccount0, recipientTokenAccount1", "[Call](" + togokit.TxLink(pkgPath, "DecreaseLiquidity") + ")"},
		{"DecreaseLiquidityV2", "amount0Min, amount1Min, nftAccount, personalPositionKey, poolStateKey, tokenVault0, tokenVault1, tickArrayLower, tickArrayUpper, recipientTokenAccount0, recipientTokenAccount1, vault0Mint, vault1Mint", "[Call](" + togokit.TxLink(pkgPath, "DecreaseLiquidityV2") + ")"},
		{"IncreaseLiquidity", "amount0Max, amount1Max, nftAccount, poolStateKey, personalPositionKey, tickArrayLower, tickArrayUpper, tokenAccount0, tokenAccount1, tokenVault0, tokenVault1", "[Call](" + togokit.TxLink(pkgPath, "IncreaseLiquidity") + ")"},
		{"IncreaseLiquidityV2", "amount0Max, amount1Max, baseFlagSet, baseFlag, nftAccount, poolStateKey, personalPositionKey, tickArrayLower, tickArrayUpper, tokenAccount0, tokenAccount1, tokenVault0, tokenVault1, vault0Mint, vault1Mint", "[Call](" + togokit.TxLink(pkgPath, "IncreaseLiquidityV2") + ")"},
		{"InitializeReward", "paramOpenTime, paramEndTime, funderTokenAccount, ammConfigKey, poolStateKey, rewardTokenMint", "[Call](" + togokit.TxLink(pkgPath, "InitializeReward") + ")"},
		{"OpenPosition", "tickLowerIndex, tickUpperIndex, tickArrayLowerStartIndex, tickArrayUpperStartIndex, amount0Max, amount1Max, positionNftOwner, metadataAccount, poolStateKey, tokenAccount0, tokenAccount1, tokenVault0, tokenVault1", "[Call](" + togokit.TxLink(pkgPath, "OpenPosition") + ")"},
		{"OpenPositionV2", "tickLowerIndex, tickUpperIndex, tickArrayLowerStartIndex, tickArrayUpperStartIndex, amount0Max, amount1Max, withMetadata, baseFlagSet, baseFlag, positionNftOwner, metadataAccount, poolStateKey, tokenAccount0, tokenAccount1, tokenVault0, tokenVault1, vault0Mint, vault1Mint", "[Call](" + togokit.TxLink(pkgPath, "OpenPositionV2") + ")"},
		{"OpenPositionWithToken22Nft", "tickLowerIndex, tickUpperIndex, tickArrayLowerStartIndex, tickArrayUpperStartIndex, amount0Max, amount1Max, withMetadata, baseFlagSet, baseFlag, positionNftOwner, positionNftAccount, poolStateKey, tokenAccount0, tokenAccount1, tokenVault0, tokenVault1, vault0Mint, vault1Mint", "[Call](" + togokit.TxLink(pkgPath, "OpenPositionWithToken22Nft") + ")"},
		{"SetRewardParams", "rewardIndex, openTime, endTime, ammConfigKey, poolStateKey", "[Call](" + togokit.TxLink(pkgPath, "SetRewardParams") + ")"},
		{"Swap", "amount, otherAmountThreshold, isBaseInput, ammConfigKey, poolStateKey, inputTokenAccount, outputTokenAccount, inputVault, outputVault, observationStateKey, tickArray", "[Call](" + togokit.TxLink(pkgPath, "Swap") + ")"},
		{"SwapRouterBaseIn", "amountIn, amountOutMinimum, inputTokenAccount, inputTokenMint", "[Call](" + togokit.TxLink(pkgPath, "SwapRouterBaseIn") + ")"},
		{"SwapV2", "amount, otherAmountThreshold, isBaseInput, ammConfigKey, poolStateKey, inputTokenAccount, outputTokenAccount, inputVault, outputVault, observationStateKey, inputVaultMint, outputVaultMint", "[Call](" + togokit.TxLink(pkgPath, "SwapV2") + ")"},
		{"TransferRewardOwner", "newOwner, poolStateKey", "[Call](" + togokit.TxLink(pkgPath, "TransferRewardOwner") + ")"},
		{"UpdateAmmConfig", "param, value, ammConfigKey", "[Call](" + togokit.TxLink(pkgPath, "UpdateAmmConfig") + ")"},
		{"UpdateOperationAccount", "param, keys", "[Call](" + togokit.TxLink(pkgPath, "UpdateOperationAccount") + ")"},
		{"UpdatePoolStatus", "status, poolStateKey", "[Call](" + togokit.TxLink(pkgPath, "UpdatePoolStatus") + ")"},
		{"UpdateRewardInfos", "poolStateKey", "[Call](" + togokit.TxLink(pkgPath, "UpdateRewardInfos") + ")"},
	}) + "\n"
	return s + "[About](" + togokit.PageLink(pkgPath, "about") + ")\n"
}

// entry is what every account type offers to Render.
type entry interface {
	rows() [][]string
}

func storeByRoute(route string) *togokit.Store {
	switch route {
	case "ammConfigs":
		return ammConfigs
	case "observationStates":
		return observationStates
	case "operationStates":
		return operationStates
	case "personalPositionStates":
		return personalPositionStates
	case "poolStates":
		return poolStates
	case "protocolPositionStates":
		return protocolPositionStates
	case "supportMintAssociateds":
		return supportMintAssociateds
	case "tickArrayBitmapExtensions":
		return tickArrayBitmapExtensions
	case "tickArrayStates":
		return tickArrayStates
	}
	return nil
}

func renderStore(route string, page int, store *togokit.Store) string {
	s := "# " + route + "\n\n"
	store.Page((page-1)*pageSize, pageSize, func(key string, v any) bool {
		s += "- [" + togokit.Escape(key) + "](" + togokit.PageLink(pkgPath, route+"/"+togokit.EscapePath(key)) + ")\n"
		return false
	})
	if store.Size() == 0 {
		s += "No entries yet.\n"
	}
	s += "\n" + togokit.Pager(pkgPath, route, page, pageSize, store.Size())
	return s + "\n[Back to the index](" + togokit.PageLink(pkgPath, "") + ")\n"
}

func renderEntry(route, key string, store *togokit.Store) string {
	v, ok := store.Get(key)
	if !ok {
		return "# Not found\n\n[All " + route + "](" + togokit.PageLink(pkgPath, route) + ")\n"
	}
	s := "# " + togokit.Escape(key) + "\n\n"
	s += togokit.Table([]string{"Field", "Value"}, v.(entry).rows()) + "\n"
	switch route {
	case "ammConfigs":
		s += "- [CollectFundFee](" + togokit.TxLink(pkgPath, "CollectFundFee", "ammConfigKey", key) + ")\n"
		s += "- [CollectProtocolFee](" + togokit.TxLink(pkgPath, "CollectProtocolFee", "ammConfigKey", key) + ")\n"
		s += "- [CreatePool](" + togokit.TxLink(pkgPath, "CreatePool", "ammConfigKey", key) + ")\n"
		s += "- [InitializeReward](" + togokit.TxLink(pkgPath, "InitializeReward", "ammConfigKey", key) + ")\n"
		s += "- [SetRewardParams](" + togokit.TxLink(pkgPath, "SetRewardParams", "ammConfigKey", key) + ")\n"
		s += "- [Swap](" + togokit.TxLink(pkgPath, "Swap", "ammConfigKey", key) + ")\n"
		s += "- [SwapV2](" + togokit.TxLink(pkgPath, "SwapV2", "ammConfigKey", key) + ")\n"
		s += "- [UpdateAmmConfig](" + togokit.TxLink(pkgPath, "UpdateAmmConfig", "ammConfigKey", key) + ")\n"
	case "observationStates":
		s += "- [Swap](" + togokit.TxLink(pkgPath, "Swap", "observationStateKey", key) + ")\n"
		s += "- [SwapV2](" + togokit.TxLink(pkgPath, "SwapV2", "observationStateKey", key) + ")\n"
	case "operationStates":
		s += "- [InitializeReward](" + togokit.TxLink(pkgPath, "InitializeReward") + ")\n"
		s += "- [SetRewardParams](" + togokit.TxLink(pkgPath, "SetRewardParams") + ")\n"
		s += "- [UpdateOperationAccount](" + togokit.TxLink(pkgPath, "UpdateOperationAccount") + ")\n"
	case "personalPositionStates":
		s += "- [DecreaseLiquidity](" + togokit.TxLink(pkgPath, "DecreaseLiquidity", "personalPositionKey", key) + ")\n"
		s += "- [DecreaseLiquidityV2](" + togokit.TxLink(pkgPath, "DecreaseLiquidityV2", "personalPositionKey", key) + ")\n"
		s += "- [IncreaseLiquidity](" + togokit.TxLink(pkgPath, "IncreaseLiquidity", "personalPositionKey", key) + ")\n"
		s += "- [IncreaseLiquidityV2](" + togokit.TxLink(pkgPath, "IncreaseLiquidityV2", "personalPositionKey", key) + ")\n"
	case "poolStates":
		s += "- [CollectFundFee](" + togokit.TxLink(pkgPath, "CollectFundFee", "poolStateKey", key) + ")\n"
		s += "- [CollectProtocolFee](" + togokit.TxLink(pkgPath, "CollectProtocolFee", "poolStateKey", key) + ")\n"
		s += "- [CollectRemainingRewards](" + togokit.TxLink(pkgPath, "CollectRemainingRewards", "poolStateKey", key) + ")\n"
		s += "- [DecreaseLiquidity](" + togokit.TxLink(pkgPath, "DecreaseLiquidity", "poolStateKey", key) + ")\n"
		s += "- [DecreaseLiquidityV2](" + togokit.TxLink(pkgPath, "DecreaseLiquidityV2", "poolStateKey", key) + ")\n"
		s += "- [IncreaseLiquidity](" + togokit.TxLink(pkgPath, "IncreaseLiquidity", "poolStateKey", key) + ")\n"
		s += "- [IncreaseLiquidityV2](" + togokit.TxLink(pkgPath, "IncreaseLiquidityV2", "poolStateKey", key) + ")\n"
		s += "- [InitializeReward](" + togokit.TxLink(pkgPath, "InitializeReward", "poolStateKey", key) + ")\n"
		s += "- [OpenPosition](" + togokit.TxLink(pkgPath, "OpenPosition", "poolStateKey", key) + ")\n"
		s += "- [OpenPositionV2](" + togokit.TxLink(pkgPath, "OpenPositionV2", "poolStateKey", key) + ")\n"
		s += "- [OpenPositionWithToken22Nft](" + togokit.TxLink(pkgPath, "OpenPositionWithToken22Nft", "poolStateKey", key) + ")\n"
		s += "- [SetRewardParams](" + togokit.TxLink(pkgPath, "SetRewardParams", "poolStateKey", key) + ")\n"
		s += "- [Swap](" + togokit.TxLink(pkgPath, "Swap", "poolStateKey", key) + ")\n"
		s += "- [SwapV2](" + togokit.TxLink(pkgPath, "SwapV2", "poolStateKey", key) + ")\n"
		s += "- [TransferRewardOwner](" + togokit.TxLink(pkgPath, "TransferRewardOwner", "poolStateKey", key) + ")\n"
		s += "- [UpdatePoolStatus](" + togokit.TxLink(pkgPath, "UpdatePoolStatus", "poolStateKey", key) + ")\n"
		s += "- [UpdateRewardInfos](" + togokit.TxLink(pkgPath, "UpdateRewardInfos", "poolStateKey", key) + ")\n"
	}
	return s + "\n[All " + route + "](" + togokit.PageLink(pkgPath, route) + ")\n"
}

func renderAbout() string {
	return "# About\n\nThis realm was generated from the IDL of the Anchor (Solana) program `amm_v3` by [TOGO](https://github.com/moudybk1/togo) v0.1.0.\n\n- Solana program: `CAMMCzo5YL8w4VFF8KVHrK22GGUsp5VTaW7grrKgrWqK`\n- IDL version: `0.1.0`\n- IDL sha256: `82ea4d40d6e2165c343b8b7ca539c6cd79782119634d06e29e73a81e066c18d5`\n- Everything stored here is public, and the code is unaudited\n\n" + "[Back to the index](" + togokit.PageLink(pkgPath, "") + ")\n"
}

// rows lists the fields of the entry for its Render page.
func (a *AmmConfig) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"bump", strconv.FormatUint(uint64(a.Bump), 10)})
	rows = append(rows, []string{"index", strconv.FormatUint(uint64(a.Index), 10)})
	rows = append(rows, []string{"owner", string(a.Owner)})
	rows = append(rows, []string{"protocol\\_fee\\_rate", strconv.FormatUint(uint64(a.ProtocolFeeRate), 10)})
	rows = append(rows, []string{"trade\\_fee\\_rate", strconv.FormatUint(uint64(a.TradeFeeRate), 10)})
	rows = append(rows, []string{"tick\\_spacing", strconv.FormatUint(uint64(a.TickSpacing), 10)})
	rows = append(rows, []string{"fund\\_fee\\_rate", strconv.FormatUint(uint64(a.FundFeeRate), 10)})
	rows = append(rows, []string{"padding\\_u32", strconv.FormatUint(uint64(a.PaddingU32), 10)})
	rows = append(rows, []string{"fund\\_owner", string(a.FundOwner)})
	{
		s := ""
		s += "["
		for i1, v1 := range a.Padding {
			if i1 > 0 {
				s += ","
			}
			s += togokit.JSONString(strconv.FormatUint(v1, 10))
		}
		s += "]"
		rows = append(rows, []string{"padding", togokit.Escape(s)})
	}
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *ObservationState) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"initialized", strconv.FormatBool(a.Initialized)})
	rows = append(rows, []string{"recent\\_epoch", strconv.FormatUint(a.RecentEpoch, 10)})
	rows = append(rows, []string{"observation\\_index", strconv.FormatUint(uint64(a.ObservationIndex), 10)})
	rows = append(rows, []string{"pool\\_id", string(a.PoolId)})
	{
		s := ""
		s += "["
		for i1, v1 := range a.Observations {
			if i1 > 0 {
				s += ","
			}
			s += v1.json()
		}
		s += "]"
		rows = append(rows, []string{"observations", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.Padding {
			if i1 > 0 {
				s += ","
			}
			s += togokit.JSONString(strconv.FormatUint(v1, 10))
		}
		s += "]"
		rows = append(rows, []string{"padding", togokit.Escape(s)})
	}
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *OperationState) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"bump", strconv.FormatUint(uint64(a.Bump), 10)})
	{
		s := ""
		s += "["
		for i1, v1 := range a.OperationOwners {
			if i1 > 0 {
				s += ","
			}
			s += togokit.JSONString(string(v1))
		}
		s += "]"
		rows = append(rows, []string{"operation\\_owners", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.WhitelistMints {
			if i1 > 0 {
				s += ","
			}
			s += togokit.JSONString(string(v1))
		}
		s += "]"
		rows = append(rows, []string{"whitelist\\_mints", togokit.Escape(s)})
	}
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *PersonalPositionState) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"bump", hex.EncodeToString(a.Bump[:])})
	rows = append(rows, []string{"nft\\_mint", string(a.NftMint)})
	rows = append(rows, []string{"pool\\_id", string(a.PoolId)})
	rows = append(rows, []string{"tick\\_lower\\_index", strconv.FormatInt(int64(a.TickLowerIndex), 10)})
	rows = append(rows, []string{"tick\\_upper\\_index", strconv.FormatInt(int64(a.TickUpperIndex), 10)})
	rows = append(rows, []string{"token\\_fees\\_owed\\_0", strconv.FormatUint(a.TokenFeesOwed0, 10)})
	rows = append(rows, []string{"token\\_fees\\_owed\\_1", strconv.FormatUint(a.TokenFeesOwed1, 10)})
	{
		s := ""
		s += "["
		for i1, v1 := range a.RewardInfos {
			if i1 > 0 {
				s += ","
			}
			s += v1.json()
		}
		s += "]"
		rows = append(rows, []string{"reward\\_infos", togokit.Escape(s)})
	}
	rows = append(rows, []string{"recent\\_epoch", strconv.FormatUint(a.RecentEpoch, 10)})
	{
		s := ""
		s += "["
		for i1, v1 := range a.Padding {
			if i1 > 0 {
				s += ","
			}
			s += togokit.JSONString(strconv.FormatUint(v1, 10))
		}
		s += "]"
		rows = append(rows, []string{"padding", togokit.Escape(s)})
	}
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *PoolState) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"bump", hex.EncodeToString(a.Bump[:])})
	rows = append(rows, []string{"amm\\_config", string(a.AmmConfig)})
	rows = append(rows, []string{"owner", string(a.Owner)})
	rows = append(rows, []string{"token\\_mint\\_0", string(a.TokenMint0)})
	rows = append(rows, []string{"token\\_mint\\_1", string(a.TokenMint1)})
	rows = append(rows, []string{"token\\_vault\\_0", string(a.TokenVault0)})
	rows = append(rows, []string{"token\\_vault\\_1", string(a.TokenVault1)})
	rows = append(rows, []string{"observation\\_key", string(a.ObservationKey)})
	rows = append(rows, []string{"mint\\_decimals\\_0", strconv.FormatUint(uint64(a.MintDecimals0), 10)})
	rows = append(rows, []string{"mint\\_decimals\\_1", strconv.FormatUint(uint64(a.MintDecimals1), 10)})
	rows = append(rows, []string{"tick\\_spacing", strconv.FormatUint(uint64(a.TickSpacing), 10)})
	rows = append(rows, []string{"tick\\_current", strconv.FormatInt(int64(a.TickCurrent), 10)})
	rows = append(rows, []string{"padding3", strconv.FormatUint(uint64(a.Padding3), 10)})
	rows = append(rows, []string{"padding4", strconv.FormatUint(uint64(a.Padding4), 10)})
	rows = append(rows, []string{"protocol\\_fees\\_token\\_0", strconv.FormatUint(a.ProtocolFeesToken0, 10)})
	rows = append(rows, []string{"protocol\\_fees\\_token\\_1", strconv.FormatUint(a.ProtocolFeesToken1, 10)})
	rows = append(rows, []string{"status", strconv.FormatUint(uint64(a.Status), 10)})
	rows = append(rows, []string{"padding", hex.EncodeToString(a.Padding[:])})
	{
		s := ""
		s += "["
		for i1, v1 := range a.RewardInfos {
			if i1 > 0 {
				s += ","
			}
			s += v1.json()
		}
		s += "]"
		rows = append(rows, []string{"reward\\_infos", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.TickArrayBitmap {
			if i1 > 0 {
				s += ","
			}
			s += togokit.JSONString(strconv.FormatUint(v1, 10))
		}
		s += "]"
		rows = append(rows, []string{"tick\\_array\\_bitmap", togokit.Escape(s)})
	}
	rows = append(rows, []string{"total\\_fees\\_token\\_0", strconv.FormatUint(a.TotalFeesToken0, 10)})
	rows = append(rows, []string{"total\\_fees\\_claimed\\_token\\_0", strconv.FormatUint(a.TotalFeesClaimedToken0, 10)})
	rows = append(rows, []string{"total\\_fees\\_token\\_1", strconv.FormatUint(a.TotalFeesToken1, 10)})
	rows = append(rows, []string{"total\\_fees\\_claimed\\_token\\_1", strconv.FormatUint(a.TotalFeesClaimedToken1, 10)})
	rows = append(rows, []string{"fund\\_fees\\_token\\_0", strconv.FormatUint(a.FundFeesToken0, 10)})
	rows = append(rows, []string{"fund\\_fees\\_token\\_1", strconv.FormatUint(a.FundFeesToken1, 10)})
	rows = append(rows, []string{"open\\_time", strconv.FormatUint(a.OpenTime, 10)})
	rows = append(rows, []string{"recent\\_epoch", strconv.FormatUint(a.RecentEpoch, 10)})
	{
		s := ""
		s += "["
		for i1, v1 := range a.Padding1 {
			if i1 > 0 {
				s += ","
			}
			s += togokit.JSONString(strconv.FormatUint(v1, 10))
		}
		s += "]"
		rows = append(rows, []string{"padding1", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.Padding2 {
			if i1 > 0 {
				s += ","
			}
			s += togokit.JSONString(strconv.FormatUint(v1, 10))
		}
		s += "]"
		rows = append(rows, []string{"padding2", togokit.Escape(s)})
	}
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *ProtocolPositionState) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"bump", strconv.FormatUint(uint64(a.Bump), 10)})
	rows = append(rows, []string{"pool\\_id", string(a.PoolId)})
	rows = append(rows, []string{"tick\\_lower\\_index", strconv.FormatInt(int64(a.TickLowerIndex), 10)})
	rows = append(rows, []string{"tick\\_upper\\_index", strconv.FormatInt(int64(a.TickUpperIndex), 10)})
	rows = append(rows, []string{"token\\_fees\\_owed\\_0", strconv.FormatUint(a.TokenFeesOwed0, 10)})
	rows = append(rows, []string{"token\\_fees\\_owed\\_1", strconv.FormatUint(a.TokenFeesOwed1, 10)})
	rows = append(rows, []string{"recent\\_epoch", strconv.FormatUint(a.RecentEpoch, 10)})
	{
		s := ""
		s += "["
		for i1, v1 := range a.Padding {
			if i1 > 0 {
				s += ","
			}
			s += togokit.JSONString(strconv.FormatUint(v1, 10))
		}
		s += "]"
		rows = append(rows, []string{"padding", togokit.Escape(s)})
	}
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *SupportMintAssociated) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"bump", strconv.FormatUint(uint64(a.Bump), 10)})
	rows = append(rows, []string{"mint", string(a.Mint)})
	{
		s := ""
		s += "["
		for i1, v1 := range a.Padding {
			if i1 > 0 {
				s += ","
			}
			s += togokit.JSONString(strconv.FormatUint(v1, 10))
		}
		s += "]"
		rows = append(rows, []string{"padding", togokit.Escape(s)})
	}
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *TickArrayBitmapExtension) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"pool\\_id", string(a.PoolId)})
	{
		s := ""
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
		rows = append(rows, []string{"positive\\_tick\\_array\\_bitmap", togokit.Escape(s)})
	}
	{
		s := ""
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
		rows = append(rows, []string{"negative\\_tick\\_array\\_bitmap", togokit.Escape(s)})
	}
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *TickArrayState) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"pool\\_id", string(a.PoolId)})
	rows = append(rows, []string{"start\\_tick\\_index", strconv.FormatInt(int64(a.StartTickIndex), 10)})
	{
		s := ""
		s += "["
		for i1, v1 := range a.Ticks {
			if i1 > 0 {
				s += ","
			}
			s += v1.json()
		}
		s += "]"
		rows = append(rows, []string{"ticks", togokit.Escape(s)})
	}
	rows = append(rows, []string{"initialized\\_tick\\_count", strconv.FormatUint(uint64(a.InitializedTickCount), 10)})
	rows = append(rows, []string{"recent\\_epoch", strconv.FormatUint(a.RecentEpoch, 10)})
	rows = append(rows, []string{"padding", hex.EncodeToString(a.Padding[:])})
	return rows
}
