package flume_router

import (
	"encoding/hex"
	"strconv"
	"strings"

	"gno.land/p/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/togokit/v0"
)

const (
	pkgPath  = "gno.land/r/golden/flume_router/v1"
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
	s := "# FlumeRouter\n\n"
	if togoUnfinished {
		s += "> **Incomplete logic:** some instructions of this realm have no logic yet.\n\n"
	}
	s += "Flume: dual-channel router in front of PREDICT pm-AMM markets\n\n"
	s += "## Accounts\n\n" + togokit.Table([]string{"Store", "Entries"}, [][]string{
		{"[FlumeConfig](" + togokit.PageLink(pkgPath, "flumeConfigs") + ")", strconv.Itoa(flumeConfigs.Size())},
		{"[FlumePass](" + togokit.PageLink(pkgPath, "flumePasses") + ")", strconv.Itoa(flumePasses.Size())},
		{"[FlumeTelemetry](" + togokit.PageLink(pkgPath, "flumeTelemetries") + ")", strconv.Itoa(flumeTelemetries.Size())},
		{"[LpShieldClaimed](" + togokit.PageLink(pkgPath, "lpShieldClaimeds") + ")", strconv.Itoa(lpShieldClaimeds.Size())},
	}) + "\n"
	s += "## Instructions\n\n" + togokit.Table([]string{"Function", "Parameters", ""}, [][]string{
		{"ClaimLpShield", "collateralMint, market, lpPosition, lpOwnerUsdc", "[Call](" + togokit.TxLink(pkgPath, "ClaimLpShield") + ")"},
		{"CreateFlumeMarket", "marketId, endTs, name, initialPriceBps, verifierPubkey, seedRentLamports, market, collateralMint, yesMint, noMint, marketVault, yesMetadata, noMetadata", "maketx run only"},
		{"FinalizeRebind", "flumePassKey", "[Call](" + togokit.TxLink(pkgPath, "FinalizeRebind") + ")"},
		{"FundRebateSurplus", "amount, collateralMint, flumeConfigKey, funderUsdc", "[Call](" + togokit.TxLink(pkgPath, "FundRebateSurplus") + ")"},
		{"RegisterFlumePass", "nullifierHash, expiryTs, flumeConfigKey", "maketx run only"},
		{"RequestRebind", "expiryTs, flumeConfigKey, flumePassKey", "[Call](" + togokit.TxLink(pkgPath, "RequestRebind") + ")"},
		{"ResolveMarketAdmin", "winningSide, collateralMint, market", "[Call](" + togokit.TxLink(pkgPath, "ResolveMarketAdmin") + ")"},
		{"SwapPublic", "direction, amountIn, minOutput, currentYesBps, collateralMint, market, yesMint, noMint, marketVault, traderUsdc, traderYes, traderNo, daoUsdc", "[Call](" + togokit.TxLink(pkgPath, "SwapPublic") + ")"},
		{"SwapVerified", "direction, amountIn, minOutput, collateralMint, market, flumePassKey, yesMint, noMint, marketVault, traderUsdc, traderYes, traderNo, daoUsdc", "[Call](" + togokit.TxLink(pkgPath, "SwapVerified") + ")"},
		{"WithdrawTreasury", "collateralMint, flumeConfigKey, destinationUsdc", "[Call](" + togokit.TxLink(pkgPath, "WithdrawTreasury") + ")"},
	}) + "\n"
	return s + "[About](" + togokit.PageLink(pkgPath, "about") + ")\n"
}

// entry is what every account type offers to Render.
type entry interface {
	rows() [][]string
}

func storeByRoute(route string) *togokit.Store {
	switch route {
	case "flumeConfigs":
		return flumeConfigs
	case "flumePasses":
		return flumePasses
	case "flumeTelemetries":
		return flumeTelemetries
	case "lpShieldClaimeds":
		return lpShieldClaimeds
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
	case "flumeConfigs":
		s += "- [ClaimLpShield](" + togokit.TxLink(pkgPath, "ClaimLpShield") + ")\n"
		s += "- [FundRebateSurplus](" + togokit.TxLink(pkgPath, "FundRebateSurplus", "flumeConfigKey", key) + ")\n"
		s += "- [RequestRebind](" + togokit.TxLink(pkgPath, "RequestRebind", "flumeConfigKey", key) + ")\n"
		s += "- [ResolveMarketAdmin](" + togokit.TxLink(pkgPath, "ResolveMarketAdmin") + ")\n"
		s += "- [SwapPublic](" + togokit.TxLink(pkgPath, "SwapPublic") + ")\n"
		s += "- [SwapVerified](" + togokit.TxLink(pkgPath, "SwapVerified") + ")\n"
		s += "- [WithdrawTreasury](" + togokit.TxLink(pkgPath, "WithdrawTreasury", "flumeConfigKey", key) + ")\n"
	case "flumePasses":
		s += "- [FinalizeRebind](" + togokit.TxLink(pkgPath, "FinalizeRebind", "flumePassKey", key) + ")\n"
		s += "- [RequestRebind](" + togokit.TxLink(pkgPath, "RequestRebind", "flumePassKey", key) + ")\n"
		s += "- [SwapVerified](" + togokit.TxLink(pkgPath, "SwapVerified", "flumePassKey", key) + ")\n"
	}
	return s + "\n[All " + route + "](" + togokit.PageLink(pkgPath, route) + ")\n"
}

func renderAbout() string {
	return "# About\n\nThis realm was generated from the IDL of the Anchor (Solana) program `flume_router` by [TOGO](https://github.com/moudybk1/togo) v0.1.0.\n\n- Solana program: `12Q5BmY9RvjdQ7ujFV6z3i5tH7GJHpjp4Wf8rC4oy8se`\n- IDL version: `0.1.0`\n- IDL sha256: `b5065893bf81f47a6816db4ee8d6c0441740f97e14fb47755cffd91b2838acb5`\n- Everything stored here is public, and the code is unaudited\n\n" + "[Back to the index](" + togokit.PageLink(pkgPath, "") + ")\n"
}

// rows lists the fields of the entry for its Render page.
func (a *FlumeConfig) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"admin", string(a.Admin)})
	rows = append(rows, []string{"market", string(a.Market)})
	rows = append(rows, []string{"collateral\\_mint", string(a.CollateralMint)})
	rows = append(rows, []string{"verifier\\_pubkey", hex.EncodeToString(a.VerifierPubkey[:])})
	rows = append(rows, []string{"human\\_size\\_cap", strconv.FormatUint(a.HumanSizeCap, 10)})
	rows = append(rows, []string{"human\\_hourly\\_cap", strconv.FormatUint(a.HumanHourlyCap, 10)})
	rows = append(rows, []string{"human\\_daily\\_bonus\\_cap", strconv.FormatUint(a.HumanDailyBonusCap, 10)})
	rows = append(rows, []string{"human\\_cooldown\\_secs", strconv.FormatInt(a.HumanCooldownSecs, 10)})
	rows = append(rows, []string{"tracked\\_vault\\_balance", strconv.FormatUint(a.TrackedVaultBalance, 10)})
	rows = append(rows, []string{"lp\\_shield\\_pool", strconv.FormatUint(a.LpShieldPool, 10)})
	rows = append(rows, []string{"human\\_rebate\\_surplus", strconv.FormatUint(a.HumanRebateSurplus, 10)})
	rows = append(rows, []string{"protocol\\_treasury\\_accrued", strconv.FormatUint(a.ProtocolTreasuryAccrued, 10)})
	rows = append(rows, []string{"authority\\_bump", strconv.FormatUint(uint64(a.AuthorityBump), 10)})
	rows = append(rows, []string{"bump", strconv.FormatUint(uint64(a.Bump), 10)})
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *FlumePass) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"nullifier\\_hash", hex.EncodeToString(a.NullifierHash[:])})
	rows = append(rows, []string{"bound\\_wallet", string(a.BoundWallet)})
	rows = append(rows, []string{"pending\\_wallet", string(a.PendingWallet)})
	rows = append(rows, []string{"rebind\\_unlock\\_ts", strconv.FormatInt(a.RebindUnlockTs, 10)})
	rows = append(rows, []string{"last\\_trade\\_ts", strconv.FormatInt(a.LastTradeTs, 10)})
	rows = append(rows, []string{"hour\\_window\\_start", strconv.FormatInt(a.HourWindowStart, 10)})
	rows = append(rows, []string{"hour\\_window\\_volume", strconv.FormatUint(a.HourWindowVolume, 10)})
	rows = append(rows, []string{"day\\_window\\_start", strconv.FormatInt(a.DayWindowStart, 10)})
	rows = append(rows, []string{"day\\_bonus\\_claimed", strconv.FormatUint(a.DayBonusClaimed, 10)})
	rows = append(rows, []string{"total\\_trades", strconv.FormatUint(uint64(a.TotalTrades), 10)})
	rows = append(rows, []string{"total\\_fees\\_saved", strconv.FormatUint(a.TotalFeesSaved, 10)})
	rows = append(rows, []string{"bump", strconv.FormatUint(uint64(a.Bump), 10)})
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *FlumeTelemetry) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"market", string(a.Market)})
	rows = append(rows, []string{"human\\_volume\\_usdc", strconv.FormatUint(a.HumanVolumeUsdc, 10)})
	rows = append(rows, []string{"public\\_volume\\_usdc", strconv.FormatUint(a.PublicVolumeUsdc, 10)})
	rows = append(rows, []string{"human\\_tx\\_count", strconv.FormatUint(a.HumanTxCount, 10)})
	rows = append(rows, []string{"public\\_tx\\_count", strconv.FormatUint(a.PublicTxCount, 10)})
	rows = append(rows, []string{"bypass\\_bot\\_fees\\_captured", strconv.FormatUint(a.BypassBotFeesCaptured, 10)})
	rows = append(rows, []string{"total\\_human\\_rebates\\_paid", strconv.FormatUint(a.TotalHumanRebatesPaid, 10)})
	rows = append(rows, []string{"last\\_yes\\_price\\_bps", strconv.FormatUint(uint64(a.LastYesPriceBps), 10)})
	rows = append(rows, []string{"last\\_update\\_slot", strconv.FormatUint(a.LastUpdateSlot, 10)})
	rows = append(rows, []string{"bump", strconv.FormatUint(uint64(a.Bump), 10)})
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *LpShieldClaimed) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"claimed", strconv.FormatBool(a.Claimed)})
	return rows
}
