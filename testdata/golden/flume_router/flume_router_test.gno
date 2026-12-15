package flume_router

import (
	"strings"
	"testing"

	"gno.land/p/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/togokit/v0"
	"gno.land/p/nt/testutils/v0"
	"gno.land/p/nt/uassert/v0"
)

var (
	caller   = testutils.TestAddress("caller")
	stranger = testutils.TestAddress("stranger")
)

func resetStores() {
	flumeConfigs = togokit.NewStore()
	flumePasses = togokit.NewStore()
	flumeTelemetries = togokit.NewStore()
	lpShieldClaimeds = togokit.NewStore()
}

func TestClaimLpShield(cur realm, t *testing.T) {
	resetStores()
	collateralMint := testutils.TestAddress("user1").String()
	market := testutils.TestAddress("user2").String()
	lpPosition := testutils.TestAddress("user3").String()
	lpOwnerUsdc := testutils.TestAddress("user4").String()
	lpOwner := caller

	// The accounts the instruction expects to find.
	collateralMintAddress := address(collateralMint)
	marketAddress := address(market)
	flumeConfigKey := togokit.Seeds("flume_config", marketAddress)
	flumeConfig := &FlumeConfig{}
	flumeConfigs.Set(flumeConfigKey, flumeConfig)
	flumeConfig.CollateralMint = collateralMintAddress
	authoritySignerKey := togokit.Seeds("authority", flumeConfigKey)
	lpPositionAddress := address(lpPosition)
	claimedKey := togokit.Seeds("claimed", marketAddress, lpOwner)
	lpOwnerUsdcAddress := address(lpOwnerUsdc)
	_ = authoritySignerKey
	_ = lpPositionAddress
	_ = claimedKey
	_ = lpOwnerUsdcAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	ClaimLpShield(cross(cur), collateralMint, market, lpPosition, lpOwnerUsdc)
	uassert.True(t, flumeConfigs.Has(flumeConfigKey))
}

func TestCreateFlumeMarket(cur realm, t *testing.T) {
	resetStores()
	marketId := uint64(1)
	endTs := int64(2)
	name := "s3"
	initialPriceBps := uint16(4)
	verifierPubkey := [32]uint8{}
	seedRentLamports := uint64(5)
	market := testutils.TestAddress("user6").String()
	collateralMint := testutils.TestAddress("user7").String()
	yesMint := testutils.TestAddress("user8").String()
	noMint := testutils.TestAddress("user9").String()
	marketVault := testutils.TestAddress("user10").String()
	yesMetadata := testutils.TestAddress("user11").String()
	noMetadata := testutils.TestAddress("user12").String()
	admin := caller

	// The accounts the instruction expects to find.
	marketAddress := address(market)
	flumeConfigKey := togokit.Seeds("flume_config", marketAddress)
	authoritySignerKey := togokit.Seeds("authority", flumeConfigKey)
	telemetryKey := togokit.Seeds("telemetry", marketAddress)
	collateralMintAddress := address(collateralMint)
	yesMintAddress := address(yesMint)
	noMintAddress := address(noMint)
	marketVaultAddress := address(marketVault)
	yesMetadataAddress := address(yesMetadata)
	noMetadataAddress := address(noMetadata)
	_ = admin
	_ = authoritySignerKey
	_ = telemetryKey
	_ = collateralMintAddress
	_ = yesMintAddress
	_ = noMintAddress
	_ = marketVaultAddress
	_ = yesMetadataAddress
	_ = noMetadataAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	CreateFlumeMarket(cross(cur), marketId, endTs, name, initialPriceBps, verifierPubkey, seedRentLamports, market, collateralMint, yesMint, noMint, marketVault, yesMetadata, noMetadata)
	uassert.True(t, flumeConfigs.Has(flumeConfigKey))

	// The same account cannot be created twice.
	uassert.AbortsContains(t, cur, "AccountExists (101)", func() {
		CreateFlumeMarket(cross(cur), marketId, endTs, name, initialPriceBps, verifierPubkey, seedRentLamports, market, collateralMint, yesMint, noMint, marketVault, yesMetadata, noMetadata)
	})
}

func TestFinalizeRebind(cur realm, t *testing.T) {
	resetStores()
	flumePassKey := "s1"
	newWallet := caller

	// The accounts the instruction expects to find.
	flumePass := &FlumePass{}
	flumePasses.Set(flumePassKey, flumePass)
	_ = newWallet

	testing.SetRealm(testing.NewUserRealm(caller))
	FinalizeRebind(cross(cur), flumePassKey)
	uassert.True(t, flumePasses.Has(flumePassKey))
}

func TestFundRebateSurplus(cur realm, t *testing.T) {
	resetStores()
	amount := uint64(1)
	collateralMint := testutils.TestAddress("user2").String()
	flumeConfigKey := "s3"
	funderUsdc := testutils.TestAddress("user4").String()
	funder := caller

	// The accounts the instruction expects to find.
	collateralMintAddress := address(collateralMint)
	flumeConfig := &FlumeConfig{}
	flumeConfigs.Set(flumeConfigKey, flumeConfig)
	flumeConfig.CollateralMint = collateralMintAddress
	authoritySignerKey := togokit.Seeds("authority", flumeConfigKey)
	telemetryKey := togokit.Seeds("telemetry", flumeConfig.Market)
	funderUsdcAddress := address(funderUsdc)
	_ = funder
	_ = authoritySignerKey
	_ = telemetryKey
	_ = funderUsdcAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	FundRebateSurplus(cross(cur), amount, collateralMint, flumeConfigKey, funderUsdc)
	uassert.True(t, flumeConfigs.Has(flumeConfigKey))
}

func TestRegisterFlumePass(cur realm, t *testing.T) {
	resetStores()
	nullifierHash := [32]uint8{}
	expiryTs := int64(1)
	flumeConfigKey := "s2"
	payer := caller
	trader := caller

	// The accounts the instruction expects to find.
	flumeConfig := &FlumeConfig{}
	flumeConfigs.Set(flumeConfigKey, flumeConfig)
	flumePassKey := togokit.Seeds("flume_pass", nullifierHash[:])
	_ = payer
	_ = trader

	testing.SetRealm(testing.NewUserRealm(caller))
	RegisterFlumePass(cross(cur), nullifierHash, expiryTs, flumeConfigKey)
	uassert.True(t, flumePasses.Has(flumePassKey))

	// The same account cannot be created twice.
	uassert.AbortsContains(t, cur, "AccountExists (101)", func() { RegisterFlumePass(cross(cur), nullifierHash, expiryTs, flumeConfigKey) })
}

func TestRequestRebind(cur realm, t *testing.T) {
	resetStores()
	expiryTs := int64(1)
	flumeConfigKey := "s2"
	flumePassKey := "s3"
	newWallet := caller

	// The accounts the instruction expects to find.
	flumeConfig := &FlumeConfig{}
	flumeConfigs.Set(flumeConfigKey, flumeConfig)
	flumePass := &FlumePass{}
	flumePasses.Set(flumePassKey, flumePass)
	_ = newWallet

	testing.SetRealm(testing.NewUserRealm(caller))
	RequestRebind(cross(cur), expiryTs, flumeConfigKey, flumePassKey)
	uassert.True(t, flumePasses.Has(flumePassKey))
}

func TestResolveMarketAdmin(cur realm, t *testing.T) {
	resetStores()
	winningSide := uint8(1)
	collateralMint := testutils.TestAddress("user2").String()
	market := testutils.TestAddress("user3").String()
	admin := caller

	// The accounts the instruction expects to find.
	collateralMintAddress := address(collateralMint)
	marketAddress := address(market)
	flumeConfigKey := togokit.Seeds("flume_config", marketAddress)
	flumeConfig := &FlumeConfig{}
	flumeConfigs.Set(flumeConfigKey, flumeConfig)
	flumeConfig.Admin = admin
	flumeConfig.CollateralMint = collateralMintAddress
	authoritySignerKey := togokit.Seeds("authority", flumeConfigKey)
	telemetryKey := togokit.Seeds("telemetry", marketAddress)
	_ = authoritySignerKey
	_ = telemetryKey

	// Another address is refused.
	testing.SetRealm(testing.NewUserRealm(stranger))
	uassert.AbortsContains(t, cur, "Unauthorized (100)", func() { ResolveMarketAdmin(cross(cur), winningSide, collateralMint, market) })

	testing.SetRealm(testing.NewUserRealm(caller))
	ResolveMarketAdmin(cross(cur), winningSide, collateralMint, market)
	uassert.True(t, flumeConfigs.Has(flumeConfigKey))
}

func TestSwapPublic(cur realm, t *testing.T) {
	resetStores()
	direction := uint8(1)
	amountIn := uint64(2)
	minOutput := uint64(3)
	currentYesBps := uint16(4)
	collateralMint := testutils.TestAddress("user5").String()
	market := testutils.TestAddress("user6").String()
	yesMint := testutils.TestAddress("user7").String()
	noMint := testutils.TestAddress("user8").String()
	marketVault := testutils.TestAddress("user9").String()
	traderUsdc := testutils.TestAddress("user10").String()
	traderYes := testutils.TestAddress("user11").String()
	traderNo := testutils.TestAddress("user12").String()
	daoUsdc := testutils.TestAddress("user13").String()
	trader := caller

	// The accounts the instruction expects to find.
	collateralMintAddress := address(collateralMint)
	marketAddress := address(market)
	flumeConfigKey := togokit.Seeds("flume_config", marketAddress)
	flumeConfig := &FlumeConfig{}
	flumeConfigs.Set(flumeConfigKey, flumeConfig)
	flumeConfig.CollateralMint = collateralMintAddress
	authoritySignerKey := togokit.Seeds("authority", flumeConfigKey)
	telemetryKey := togokit.Seeds("telemetry", marketAddress)
	yesMintAddress := address(yesMint)
	noMintAddress := address(noMint)
	marketVaultAddress := address(marketVault)
	traderUsdcAddress := address(traderUsdc)
	traderYesAddress := address(traderYes)
	traderNoAddress := address(traderNo)
	daoUsdcAddress := address(daoUsdc)
	_ = trader
	_ = authoritySignerKey
	_ = telemetryKey
	_ = yesMintAddress
	_ = noMintAddress
	_ = marketVaultAddress
	_ = traderUsdcAddress
	_ = traderYesAddress
	_ = traderNoAddress
	_ = daoUsdcAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	SwapPublic(cross(cur), direction, amountIn, minOutput, currentYesBps, collateralMint, market, yesMint, noMint, marketVault, traderUsdc, traderYes, traderNo, daoUsdc)
	uassert.True(t, flumeConfigs.Has(flumeConfigKey))
}

func TestSwapVerified(cur realm, t *testing.T) {
	resetStores()
	direction := uint8(1)
	amountIn := uint64(2)
	minOutput := uint64(3)
	collateralMint := testutils.TestAddress("user4").String()
	market := testutils.TestAddress("user5").String()
	flumePassKey := "s6"
	yesMint := testutils.TestAddress("user7").String()
	noMint := testutils.TestAddress("user8").String()
	marketVault := testutils.TestAddress("user9").String()
	traderUsdc := testutils.TestAddress("user10").String()
	traderYes := testutils.TestAddress("user11").String()
	traderNo := testutils.TestAddress("user12").String()
	daoUsdc := testutils.TestAddress("user13").String()
	trader := caller

	// The accounts the instruction expects to find.
	collateralMintAddress := address(collateralMint)
	marketAddress := address(market)
	flumeConfigKey := togokit.Seeds("flume_config", marketAddress)
	flumeConfig := &FlumeConfig{}
	flumeConfigs.Set(flumeConfigKey, flumeConfig)
	flumeConfig.CollateralMint = collateralMintAddress
	authoritySignerKey := togokit.Seeds("authority", flumeConfigKey)
	telemetryKey := togokit.Seeds("telemetry", marketAddress)
	flumePass := &FlumePass{}
	flumePasses.Set(flumePassKey, flumePass)
	yesMintAddress := address(yesMint)
	noMintAddress := address(noMint)
	marketVaultAddress := address(marketVault)
	traderUsdcAddress := address(traderUsdc)
	traderYesAddress := address(traderYes)
	traderNoAddress := address(traderNo)
	daoUsdcAddress := address(daoUsdc)
	_ = trader
	_ = authoritySignerKey
	_ = telemetryKey
	_ = yesMintAddress
	_ = noMintAddress
	_ = marketVaultAddress
	_ = traderUsdcAddress
	_ = traderYesAddress
	_ = traderNoAddress
	_ = daoUsdcAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	SwapVerified(cross(cur), direction, amountIn, minOutput, collateralMint, market, flumePassKey, yesMint, noMint, marketVault, traderUsdc, traderYes, traderNo, daoUsdc)
	uassert.True(t, flumeConfigs.Has(flumeConfigKey))
	uassert.True(t, flumePasses.Has(flumePassKey))
}

func TestWithdrawTreasury(cur realm, t *testing.T) {
	resetStores()
	collateralMint := testutils.TestAddress("user1").String()
	flumeConfigKey := "s2"
	destinationUsdc := testutils.TestAddress("user3").String()
	admin := caller

	// The accounts the instruction expects to find.
	collateralMintAddress := address(collateralMint)
	flumeConfig := &FlumeConfig{}
	flumeConfigs.Set(flumeConfigKey, flumeConfig)
	flumeConfig.Admin = admin
	flumeConfig.CollateralMint = collateralMintAddress
	authoritySignerKey := togokit.Seeds("authority", flumeConfigKey)
	telemetryKey := togokit.Seeds("telemetry", flumeConfig.Market)
	destinationUsdcAddress := address(destinationUsdc)
	_ = authoritySignerKey
	_ = telemetryKey
	_ = destinationUsdcAddress

	// Another address is refused.
	testing.SetRealm(testing.NewUserRealm(stranger))
	uassert.AbortsContains(t, cur, "Unauthorized (100)", func() { WithdrawTreasury(cross(cur), collateralMint, flumeConfigKey, destinationUsdc) })

	testing.SetRealm(testing.NewUserRealm(caller))
	WithdrawTreasury(cross(cur), collateralMint, flumeConfigKey, destinationUsdc)
	uassert.True(t, flumeConfigs.Has(flumeConfigKey))
}

func TestRender(t *testing.T) {
	resetStores()
	uassert.True(t, strings.HasPrefix(Render(""), "# FlumeRouter\n"))
	uassert.True(t, strings.HasPrefix(Render("about"), "# About"))
	uassert.True(t, strings.HasPrefix(Render("no/such/page"), "# Not found"))
	const key = "a/b?c&d$e|f" // keys may hold any character

	flumeConfigs.Set(key, &FlumeConfig{})
	uassert.True(t, strings.Contains(Render("flumeConfigs"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("flumeConfigs/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetFlumeConfig(key), "{"))
	uassert.Equal(t, "null", GetFlumeConfig("missing"))

	flumePasses.Set(key, &FlumePass{})
	uassert.True(t, strings.Contains(Render("flumePasses"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("flumePasses/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetFlumePass(key), "{"))
	uassert.Equal(t, "null", GetFlumePass("missing"))

	flumeTelemetries.Set(key, &FlumeTelemetry{})
	uassert.True(t, strings.Contains(Render("flumeTelemetries"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("flumeTelemetries/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetFlumeTelemetry(key), "{"))
	uassert.Equal(t, "null", GetFlumeTelemetry("missing"))

	lpShieldClaimeds.Set(key, &LpShieldClaimed{})
	uassert.True(t, strings.Contains(Render("lpShieldClaimeds"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("lpShieldClaimeds/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetLpShieldClaimed(key), "{"))
	uassert.Equal(t, "null", GetLpShieldClaimed("missing"))
}
