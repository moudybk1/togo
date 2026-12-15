package amm_v3

import (
	"strings"
	"testing"

	"gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0"
	"gno.land/p/nt/testutils/v0"
	"gno.land/p/nt/uassert/v0"
)

var (
	caller   = testutils.TestAddress("caller")
	stranger = testutils.TestAddress("stranger")
)

func resetStores() {
	ammConfigs = togokit.NewStore()
	observationStates = togokit.NewStore()
	operationStates = togokit.NewStore()
	personalPositionStates = togokit.NewStore()
	poolStates = togokit.NewStore()
	protocolPositionStates = togokit.NewStore()
	supportMintAssociateds = togokit.NewStore()
	tickArrayBitmapExtensions = togokit.NewStore()
	tickArrayStates = togokit.NewStore()
}

func TestClosePosition(cur realm, t *testing.T) {
	resetStores()
	positionNftMint := testutils.TestAddress("user1").String()
	positionNftAccount := testutils.TestAddress("user2").String()
	nftOwner := caller

	// The accounts the instruction expects to find.
	positionNftMintAddress := address(positionNftMint)
	positionNftAccountAddress := address(positionNftAccount)
	personalPositionKey := togokit.Seeds("position", positionNftMintAddress)
	_ = nftOwner
	_ = positionNftAccountAddress
	_ = personalPositionKey

	testing.SetRealm(testing.NewUserRealm(caller))
	ClosePosition(cross(cur), positionNftMint, positionNftAccount)
}

func TestCollectFundFee(cur realm, t *testing.T) {
	resetStores()
	amount0Requested := uint64(1)
	amount1Requested := uint64(2)
	poolStateKey := "s3"
	ammConfigKey := "s4"
	tokenVault0 := testutils.TestAddress("user5").String()
	tokenVault1 := testutils.TestAddress("user6").String()
	vault0Mint := testutils.TestAddress("user7").String()
	vault1Mint := testutils.TestAddress("user8").String()
	recipientTokenAccount0 := testutils.TestAddress("user9").String()
	recipientTokenAccount1 := testutils.TestAddress("user10").String()
	owner := caller

	// The accounts the instruction expects to find.
	poolState := &PoolState{}
	poolStates.Set(poolStateKey, poolState)
	ammConfig := &AmmConfig{}
	ammConfigs.Set(ammConfigKey, ammConfig)
	tokenVault0Address := address(tokenVault0)
	tokenVault1Address := address(tokenVault1)
	vault0MintAddress := address(vault0Mint)
	vault1MintAddress := address(vault1Mint)
	recipientTokenAccount0Address := address(recipientTokenAccount0)
	recipientTokenAccount1Address := address(recipientTokenAccount1)
	_ = owner
	_ = tokenVault0Address
	_ = tokenVault1Address
	_ = vault0MintAddress
	_ = vault1MintAddress
	_ = recipientTokenAccount0Address
	_ = recipientTokenAccount1Address

	testing.SetRealm(testing.NewUserRealm(caller))
	CollectFundFee(cross(cur), amount0Requested, amount1Requested, poolStateKey, ammConfigKey, tokenVault0, tokenVault1, vault0Mint, vault1Mint, recipientTokenAccount0, recipientTokenAccount1)
	uassert.True(t, poolStates.Has(poolStateKey))
}

func TestCollectProtocolFee(cur realm, t *testing.T) {
	resetStores()
	amount0Requested := uint64(1)
	amount1Requested := uint64(2)
	poolStateKey := "s3"
	ammConfigKey := "s4"
	tokenVault0 := testutils.TestAddress("user5").String()
	tokenVault1 := testutils.TestAddress("user6").String()
	vault0Mint := testutils.TestAddress("user7").String()
	vault1Mint := testutils.TestAddress("user8").String()
	recipientTokenAccount0 := testutils.TestAddress("user9").String()
	recipientTokenAccount1 := testutils.TestAddress("user10").String()
	owner := caller

	// The accounts the instruction expects to find.
	poolState := &PoolState{}
	poolStates.Set(poolStateKey, poolState)
	ammConfig := &AmmConfig{}
	ammConfigs.Set(ammConfigKey, ammConfig)
	tokenVault0Address := address(tokenVault0)
	tokenVault1Address := address(tokenVault1)
	vault0MintAddress := address(vault0Mint)
	vault1MintAddress := address(vault1Mint)
	recipientTokenAccount0Address := address(recipientTokenAccount0)
	recipientTokenAccount1Address := address(recipientTokenAccount1)
	_ = owner
	_ = tokenVault0Address
	_ = tokenVault1Address
	_ = vault0MintAddress
	_ = vault1MintAddress
	_ = recipientTokenAccount0Address
	_ = recipientTokenAccount1Address

	testing.SetRealm(testing.NewUserRealm(caller))
	CollectProtocolFee(cross(cur), amount0Requested, amount1Requested, poolStateKey, ammConfigKey, tokenVault0, tokenVault1, vault0Mint, vault1Mint, recipientTokenAccount0, recipientTokenAccount1)
	uassert.True(t, poolStates.Has(poolStateKey))
}

func TestCollectRemainingRewards(cur realm, t *testing.T) {
	resetStores()
	rewardIndex := uint8(1)
	funderTokenAccount := testutils.TestAddress("user2").String()
	poolStateKey := "s3"
	rewardTokenVault := testutils.TestAddress("user4").String()
	rewardVaultMint := testutils.TestAddress("user5").String()
	rewardFunder := caller

	// The accounts the instruction expects to find.
	funderTokenAccountAddress := address(funderTokenAccount)
	poolState := &PoolState{}
	poolStates.Set(poolStateKey, poolState)
	rewardTokenVaultAddress := address(rewardTokenVault)
	rewardVaultMintAddress := address(rewardVaultMint)
	_ = rewardFunder
	_ = funderTokenAccountAddress
	_ = rewardTokenVaultAddress
	_ = rewardVaultMintAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	CollectRemainingRewards(cross(cur), rewardIndex, funderTokenAccount, poolStateKey, rewardTokenVault, rewardVaultMint)
	uassert.True(t, poolStates.Has(poolStateKey))
}

func TestCreateAmmConfig(cur realm, t *testing.T) {
	resetStores()
	index := uint16(1)
	tickSpacing := uint16(2)
	tradeFeeRate := uint32(3)
	protocolFeeRate := uint32(4)
	fundFeeRate := uint32(5)

	// Refused for everyone until the g1 address of the signer is set.
	testing.SetRealm(testing.NewUserRealm(caller))
	uassert.AbortsContains(t, cur, "Unauthorized (100)", func() { CreateAmmConfig(cross(cur), index, tickSpacing, tradeFeeRate, protocolFeeRate, fundFeeRate) })
}

func TestCreateOperationAccount(cur realm, t *testing.T) {
	resetStores()

	// Refused for everyone until the g1 address of the signer is set.
	testing.SetRealm(testing.NewUserRealm(caller))
	uassert.AbortsContains(t, cur, "Unauthorized (100)", func() { CreateOperationAccount(cross(cur)) })
}

func TestCreatePool(cur realm, t *testing.T) {
	resetStores()
	openTime := uint64(1)
	ammConfigKey := "s2"
	tokenMint0 := testutils.TestAddress("user3").String()
	tokenMint1 := testutils.TestAddress("user4").String()
	tokenProgram0 := testutils.TestAddress("user5").String()
	tokenProgram1 := testutils.TestAddress("user6").String()
	poolCreator := caller

	// The accounts the instruction expects to find.
	ammConfig := &AmmConfig{}
	ammConfigs.Set(ammConfigKey, ammConfig)
	tokenMint0Address := address(tokenMint0)
	tokenMint1Address := address(tokenMint1)
	poolStateKey := togokit.Seeds("pool", ammConfigKey, tokenMint0Address, tokenMint1Address)
	tokenVault0Key := togokit.Seeds("pool_vault", poolStateKey, tokenMint0Address)
	tokenVault1Key := togokit.Seeds("pool_vault", poolStateKey, tokenMint1Address)
	observationStateKey := togokit.Seeds("observation", poolStateKey)
	tickArrayBitmapKey := togokit.Seeds("pool_tick_array_bitmap_extension", poolStateKey)
	tokenProgram0Address := address(tokenProgram0)
	tokenProgram1Address := address(tokenProgram1)
	_ = poolCreator
	_ = tokenVault0Key
	_ = tokenVault1Key
	_ = tickArrayBitmapKey
	_ = tokenProgram0Address
	_ = tokenProgram1Address

	testing.SetRealm(testing.NewUserRealm(caller))
	CreatePool(cross(cur), openTime, ammConfigKey, tokenMint0, tokenMint1, tokenProgram0, tokenProgram1)
	uassert.True(t, poolStates.Has(poolStateKey))
	uassert.True(t, observationStates.Has(observationStateKey))

	// The same account cannot be created twice.
	uassert.AbortsContains(t, cur, "AccountExists (101)", func() {
		CreatePool(cross(cur), openTime, ammConfigKey, tokenMint0, tokenMint1, tokenProgram0, tokenProgram1)
	})
}

func TestCreateSupportMintAssociated(cur realm, t *testing.T) {
	resetStores()
	tokenMint := testutils.TestAddress("user1").String()

	// Refused for everyone until the g1 address of the signer is set.
	testing.SetRealm(testing.NewUserRealm(caller))
	uassert.AbortsContains(t, cur, "Unauthorized (100)", func() { CreateSupportMintAssociated(cross(cur), tokenMint) })
}

func TestDecreaseLiquidity(cur realm, t *testing.T) {
	resetStores()
	amount0Min := uint64(1)
	amount1Min := uint64(2)
	nftAccount := testutils.TestAddress("user3").String()
	personalPositionKey := "s4"
	poolStateKey := "s5"
	tokenVault0 := testutils.TestAddress("user6").String()
	tokenVault1 := testutils.TestAddress("user7").String()
	tickArrayLower := testutils.TestAddress("user8").String()
	tickArrayUpper := testutils.TestAddress("user9").String()
	recipientTokenAccount0 := testutils.TestAddress("user10").String()
	recipientTokenAccount1 := testutils.TestAddress("user11").String()
	nftOwner := caller

	// The accounts the instruction expects to find.
	nftAccountAddress := address(nftAccount)
	personalPosition := &PersonalPositionState{}
	personalPositionStates.Set(personalPositionKey, personalPosition)
	poolState := &PoolState{}
	poolStates.Set(poolStateKey, poolState)
	protocolPositionKey := togokit.Seeds("position", poolStateKey, personalPosition.TickLowerIndex, personalPosition.TickUpperIndex)
	tokenVault0Address := address(tokenVault0)
	tokenVault1Address := address(tokenVault1)
	tickArrayLowerAddress := address(tickArrayLower)
	tickArrayUpperAddress := address(tickArrayUpper)
	recipientTokenAccount0Address := address(recipientTokenAccount0)
	recipientTokenAccount1Address := address(recipientTokenAccount1)
	_ = nftOwner
	_ = nftAccountAddress
	_ = protocolPositionKey
	_ = tokenVault0Address
	_ = tokenVault1Address
	_ = tickArrayLowerAddress
	_ = tickArrayUpperAddress
	_ = recipientTokenAccount0Address
	_ = recipientTokenAccount1Address

	testing.SetRealm(testing.NewUserRealm(caller))
	DecreaseLiquidity(cross(cur), amount0Min, amount1Min, nftAccount, personalPositionKey, poolStateKey, tokenVault0, tokenVault1, tickArrayLower, tickArrayUpper, recipientTokenAccount0, recipientTokenAccount1)
	uassert.True(t, personalPositionStates.Has(personalPositionKey))
	uassert.True(t, poolStates.Has(poolStateKey))
}

func TestDecreaseLiquidityV2(cur realm, t *testing.T) {
	resetStores()
	amount0Min := uint64(1)
	amount1Min := uint64(2)
	nftAccount := testutils.TestAddress("user3").String()
	personalPositionKey := "s4"
	poolStateKey := "s5"
	tokenVault0 := testutils.TestAddress("user6").String()
	tokenVault1 := testutils.TestAddress("user7").String()
	tickArrayLower := testutils.TestAddress("user8").String()
	tickArrayUpper := testutils.TestAddress("user9").String()
	recipientTokenAccount0 := testutils.TestAddress("user10").String()
	recipientTokenAccount1 := testutils.TestAddress("user11").String()
	vault0Mint := testutils.TestAddress("user12").String()
	vault1Mint := testutils.TestAddress("user13").String()
	nftOwner := caller

	// The accounts the instruction expects to find.
	nftAccountAddress := address(nftAccount)
	personalPosition := &PersonalPositionState{}
	personalPositionStates.Set(personalPositionKey, personalPosition)
	poolState := &PoolState{}
	poolStates.Set(poolStateKey, poolState)
	protocolPositionKey := togokit.Seeds("position", poolStateKey, personalPosition.TickLowerIndex, personalPosition.TickUpperIndex)
	tokenVault0Address := address(tokenVault0)
	tokenVault1Address := address(tokenVault1)
	tickArrayLowerAddress := address(tickArrayLower)
	tickArrayUpperAddress := address(tickArrayUpper)
	recipientTokenAccount0Address := address(recipientTokenAccount0)
	recipientTokenAccount1Address := address(recipientTokenAccount1)
	vault0MintAddress := address(vault0Mint)
	vault1MintAddress := address(vault1Mint)
	_ = nftOwner
	_ = nftAccountAddress
	_ = protocolPositionKey
	_ = tokenVault0Address
	_ = tokenVault1Address
	_ = tickArrayLowerAddress
	_ = tickArrayUpperAddress
	_ = recipientTokenAccount0Address
	_ = recipientTokenAccount1Address
	_ = vault0MintAddress
	_ = vault1MintAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	DecreaseLiquidityV2(cross(cur), amount0Min, amount1Min, nftAccount, personalPositionKey, poolStateKey, tokenVault0, tokenVault1, tickArrayLower, tickArrayUpper, recipientTokenAccount0, recipientTokenAccount1, vault0Mint, vault1Mint)
	uassert.True(t, personalPositionStates.Has(personalPositionKey))
	uassert.True(t, poolStates.Has(poolStateKey))
}

func TestIncreaseLiquidity(cur realm, t *testing.T) {
	resetStores()
	amount0Max := uint64(1)
	amount1Max := uint64(2)
	nftAccount := testutils.TestAddress("user3").String()
	poolStateKey := "s4"
	personalPositionKey := "s5"
	tickArrayLower := testutils.TestAddress("user6").String()
	tickArrayUpper := testutils.TestAddress("user7").String()
	tokenAccount0 := testutils.TestAddress("user8").String()
	tokenAccount1 := testutils.TestAddress("user9").String()
	tokenVault0 := testutils.TestAddress("user10").String()
	tokenVault1 := testutils.TestAddress("user11").String()
	nftOwner := caller

	// The accounts the instruction expects to find.
	nftAccountAddress := address(nftAccount)
	poolState := &PoolState{}
	poolStates.Set(poolStateKey, poolState)
	personalPosition := &PersonalPositionState{}
	personalPositionStates.Set(personalPositionKey, personalPosition)
	protocolPositionKey := togokit.Seeds("position", poolStateKey, personalPosition.TickLowerIndex, personalPosition.TickUpperIndex)
	tickArrayLowerAddress := address(tickArrayLower)
	tickArrayUpperAddress := address(tickArrayUpper)
	tokenAccount0Address := address(tokenAccount0)
	tokenAccount1Address := address(tokenAccount1)
	tokenVault0Address := address(tokenVault0)
	tokenVault1Address := address(tokenVault1)
	_ = nftOwner
	_ = nftAccountAddress
	_ = protocolPositionKey
	_ = tickArrayLowerAddress
	_ = tickArrayUpperAddress
	_ = tokenAccount0Address
	_ = tokenAccount1Address
	_ = tokenVault0Address
	_ = tokenVault1Address

	testing.SetRealm(testing.NewUserRealm(caller))
	IncreaseLiquidity(cross(cur), amount0Max, amount1Max, nftAccount, poolStateKey, personalPositionKey, tickArrayLower, tickArrayUpper, tokenAccount0, tokenAccount1, tokenVault0, tokenVault1)
	uassert.True(t, poolStates.Has(poolStateKey))
	uassert.True(t, personalPositionStates.Has(personalPositionKey))
}

func TestIncreaseLiquidityV2(cur realm, t *testing.T) {
	resetStores()
	amount0Max := uint64(1)
	amount1Max := uint64(2)
	baseFlagSet := true
	baseFlag := true
	nftAccount := testutils.TestAddress("user3").String()
	poolStateKey := "s4"
	personalPositionKey := "s5"
	tickArrayLower := testutils.TestAddress("user6").String()
	tickArrayUpper := testutils.TestAddress("user7").String()
	tokenAccount0 := testutils.TestAddress("user8").String()
	tokenAccount1 := testutils.TestAddress("user9").String()
	tokenVault0 := testutils.TestAddress("user10").String()
	tokenVault1 := testutils.TestAddress("user11").String()
	vault0Mint := testutils.TestAddress("user12").String()
	vault1Mint := testutils.TestAddress("user13").String()
	nftOwner := caller
	var baseFlagOpt *bool // nil unless baseFlagSet
	if baseFlagSet {
		v := baseFlag
		baseFlagOpt = &v
	}

	// The accounts the instruction expects to find.
	nftAccountAddress := address(nftAccount)
	poolState := &PoolState{}
	poolStates.Set(poolStateKey, poolState)
	personalPosition := &PersonalPositionState{}
	personalPositionStates.Set(personalPositionKey, personalPosition)
	protocolPositionKey := togokit.Seeds("position", poolStateKey, personalPosition.TickLowerIndex, personalPosition.TickUpperIndex)
	tickArrayLowerAddress := address(tickArrayLower)
	tickArrayUpperAddress := address(tickArrayUpper)
	tokenAccount0Address := address(tokenAccount0)
	tokenAccount1Address := address(tokenAccount1)
	tokenVault0Address := address(tokenVault0)
	tokenVault1Address := address(tokenVault1)
	vault0MintAddress := address(vault0Mint)
	vault1MintAddress := address(vault1Mint)
	_ = nftOwner
	_ = baseFlagOpt
	_ = nftAccountAddress
	_ = protocolPositionKey
	_ = tickArrayLowerAddress
	_ = tickArrayUpperAddress
	_ = tokenAccount0Address
	_ = tokenAccount1Address
	_ = tokenVault0Address
	_ = tokenVault1Address
	_ = vault0MintAddress
	_ = vault1MintAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	IncreaseLiquidityV2(cross(cur), amount0Max, amount1Max, baseFlagSet, baseFlag, nftAccount, poolStateKey, personalPositionKey, tickArrayLower, tickArrayUpper, tokenAccount0, tokenAccount1, tokenVault0, tokenVault1, vault0Mint, vault1Mint)
	uassert.True(t, poolStates.Has(poolStateKey))
	uassert.True(t, personalPositionStates.Has(personalPositionKey))
}

func TestInitializeReward(cur realm, t *testing.T) {
	resetStores()
	paramOpenTime := uint64(1)
	paramEndTime := uint64(2)
	funderTokenAccount := testutils.TestAddress("user3").String()
	ammConfigKey := "s4"
	poolStateKey := "s5"
	rewardTokenMint := testutils.TestAddress("user6").String()
	rewardFunder := caller
	param := InitializeRewardParam{
		OpenTime: paramOpenTime,
		EndTime:  paramEndTime,
	}

	// The accounts the instruction expects to find.
	funderTokenAccountAddress := address(funderTokenAccount)
	ammConfig := &AmmConfig{}
	ammConfigs.Set(ammConfigKey, ammConfig)
	poolState := &PoolState{}
	poolStates.Set(poolStateKey, poolState)
	operationStateKey := togokit.Seeds("operation")
	operationState := &OperationState{}
	operationStates.Set(operationStateKey, operationState)
	rewardTokenMintAddress := address(rewardTokenMint)
	rewardTokenVaultKey := togokit.Seeds("pool_reward_vault", poolStateKey, rewardTokenMintAddress)
	_ = rewardFunder
	_ = param
	_ = funderTokenAccountAddress
	_ = rewardTokenVaultKey

	testing.SetRealm(testing.NewUserRealm(caller))
	InitializeReward(cross(cur), paramOpenTime, paramEndTime, funderTokenAccount, ammConfigKey, poolStateKey, rewardTokenMint)
	uassert.True(t, poolStates.Has(poolStateKey))
}

func TestOpenPosition(cur realm, t *testing.T) {
	resetStores()
	tickLowerIndex := int32(1)
	tickUpperIndex := int32(2)
	tickArrayLowerStartIndex := int32(3)
	tickArrayUpperStartIndex := int32(4)
	amount0Max := uint64(5)
	amount1Max := uint64(6)
	positionNftOwner := testutils.TestAddress("user7").String()
	metadataAccount := testutils.TestAddress("user8").String()
	poolStateKey := "s9"
	tokenAccount0 := testutils.TestAddress("user10").String()
	tokenAccount1 := testutils.TestAddress("user11").String()
	tokenVault0 := testutils.TestAddress("user12").String()
	tokenVault1 := testutils.TestAddress("user13").String()
	payer := caller
	positionNftMint := caller

	// The accounts the instruction expects to find.
	positionNftOwnerAddress := address(positionNftOwner)
	metadataAccountAddress := address(metadataAccount)
	poolState := &PoolState{}
	poolStates.Set(poolStateKey, poolState)
	protocolPositionKey := togokit.Seeds("position", poolStateKey, tickLowerIndex, tickUpperIndex)
	tickArrayLowerKey := togokit.Seeds("tick_array", poolStateKey, tickArrayLowerStartIndex)
	tickArrayUpperKey := togokit.Seeds("tick_array", poolStateKey, tickArrayUpperStartIndex)
	personalPositionKey := togokit.Seeds("position", positionNftMint)
	tokenAccount0Address := address(tokenAccount0)
	tokenAccount1Address := address(tokenAccount1)
	tokenVault0Address := address(tokenVault0)
	tokenVault1Address := address(tokenVault1)
	_ = payer
	_ = positionNftOwnerAddress
	_ = metadataAccountAddress
	_ = protocolPositionKey
	_ = tickArrayLowerKey
	_ = tickArrayUpperKey
	_ = personalPositionKey
	_ = tokenAccount0Address
	_ = tokenAccount1Address
	_ = tokenVault0Address
	_ = tokenVault1Address

	testing.SetRealm(testing.NewUserRealm(caller))
	OpenPosition(cross(cur), tickLowerIndex, tickUpperIndex, tickArrayLowerStartIndex, tickArrayUpperStartIndex, amount0Max, amount1Max, positionNftOwner, metadataAccount, poolStateKey, tokenAccount0, tokenAccount1, tokenVault0, tokenVault1)
	uassert.True(t, poolStates.Has(poolStateKey))
}

func TestOpenPositionV2(cur realm, t *testing.T) {
	resetStores()
	tickLowerIndex := int32(1)
	tickUpperIndex := int32(2)
	tickArrayLowerStartIndex := int32(3)
	tickArrayUpperStartIndex := int32(4)
	amount0Max := uint64(5)
	amount1Max := uint64(6)
	withMetadata := true
	baseFlagSet := true
	baseFlag := true
	positionNftOwner := testutils.TestAddress("user7").String()
	metadataAccount := testutils.TestAddress("user8").String()
	poolStateKey := "s9"
	tokenAccount0 := testutils.TestAddress("user10").String()
	tokenAccount1 := testutils.TestAddress("user11").String()
	tokenVault0 := testutils.TestAddress("user12").String()
	tokenVault1 := testutils.TestAddress("user13").String()
	vault0Mint := testutils.TestAddress("user14").String()
	vault1Mint := testutils.TestAddress("user15").String()
	payer := caller
	positionNftMint := caller
	var baseFlagOpt *bool // nil unless baseFlagSet
	if baseFlagSet {
		v := baseFlag
		baseFlagOpt = &v
	}

	// The accounts the instruction expects to find.
	positionNftOwnerAddress := address(positionNftOwner)
	metadataAccountAddress := address(metadataAccount)
	poolState := &PoolState{}
	poolStates.Set(poolStateKey, poolState)
	protocolPositionKey := togokit.Seeds("position", poolStateKey, tickLowerIndex, tickUpperIndex)
	tickArrayLowerKey := togokit.Seeds("tick_array", poolStateKey, tickArrayLowerStartIndex)
	tickArrayUpperKey := togokit.Seeds("tick_array", poolStateKey, tickArrayUpperStartIndex)
	personalPositionKey := togokit.Seeds("position", positionNftMint)
	tokenAccount0Address := address(tokenAccount0)
	tokenAccount1Address := address(tokenAccount1)
	tokenVault0Address := address(tokenVault0)
	tokenVault1Address := address(tokenVault1)
	vault0MintAddress := address(vault0Mint)
	vault1MintAddress := address(vault1Mint)
	_ = payer
	_ = baseFlagOpt
	_ = positionNftOwnerAddress
	_ = metadataAccountAddress
	_ = protocolPositionKey
	_ = tickArrayLowerKey
	_ = tickArrayUpperKey
	_ = personalPositionKey
	_ = tokenAccount0Address
	_ = tokenAccount1Address
	_ = tokenVault0Address
	_ = tokenVault1Address
	_ = vault0MintAddress
	_ = vault1MintAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	OpenPositionV2(cross(cur), tickLowerIndex, tickUpperIndex, tickArrayLowerStartIndex, tickArrayUpperStartIndex, amount0Max, amount1Max, withMetadata, baseFlagSet, baseFlag, positionNftOwner, metadataAccount, poolStateKey, tokenAccount0, tokenAccount1, tokenVault0, tokenVault1, vault0Mint, vault1Mint)
	uassert.True(t, poolStates.Has(poolStateKey))
}

func TestOpenPositionWithToken22Nft(cur realm, t *testing.T) {
	resetStores()
	tickLowerIndex := int32(1)
	tickUpperIndex := int32(2)
	tickArrayLowerStartIndex := int32(3)
	tickArrayUpperStartIndex := int32(4)
	amount0Max := uint64(5)
	amount1Max := uint64(6)
	withMetadata := true
	baseFlagSet := true
	baseFlag := true
	positionNftOwner := testutils.TestAddress("user7").String()
	positionNftAccount := testutils.TestAddress("user8").String()
	poolStateKey := "s9"
	tokenAccount0 := testutils.TestAddress("user10").String()
	tokenAccount1 := testutils.TestAddress("user11").String()
	tokenVault0 := testutils.TestAddress("user12").String()
	tokenVault1 := testutils.TestAddress("user13").String()
	vault0Mint := testutils.TestAddress("user14").String()
	vault1Mint := testutils.TestAddress("user15").String()
	payer := caller
	positionNftMint := caller
	var baseFlagOpt *bool // nil unless baseFlagSet
	if baseFlagSet {
		v := baseFlag
		baseFlagOpt = &v
	}

	// The accounts the instruction expects to find.
	positionNftOwnerAddress := address(positionNftOwner)
	positionNftAccountAddress := address(positionNftAccount)
	poolState := &PoolState{}
	poolStates.Set(poolStateKey, poolState)
	protocolPositionKey := togokit.Seeds("position", poolStateKey, tickLowerIndex, tickUpperIndex)
	tickArrayLowerKey := togokit.Seeds("tick_array", poolStateKey, tickArrayLowerStartIndex)
	tickArrayUpperKey := togokit.Seeds("tick_array", poolStateKey, tickArrayUpperStartIndex)
	personalPositionKey := togokit.Seeds("position", positionNftMint)
	tokenAccount0Address := address(tokenAccount0)
	tokenAccount1Address := address(tokenAccount1)
	tokenVault0Address := address(tokenVault0)
	tokenVault1Address := address(tokenVault1)
	vault0MintAddress := address(vault0Mint)
	vault1MintAddress := address(vault1Mint)
	_ = payer
	_ = baseFlagOpt
	_ = positionNftOwnerAddress
	_ = positionNftAccountAddress
	_ = protocolPositionKey
	_ = tickArrayLowerKey
	_ = tickArrayUpperKey
	_ = personalPositionKey
	_ = tokenAccount0Address
	_ = tokenAccount1Address
	_ = tokenVault0Address
	_ = tokenVault1Address
	_ = vault0MintAddress
	_ = vault1MintAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	OpenPositionWithToken22Nft(cross(cur), tickLowerIndex, tickUpperIndex, tickArrayLowerStartIndex, tickArrayUpperStartIndex, amount0Max, amount1Max, withMetadata, baseFlagSet, baseFlag, positionNftOwner, positionNftAccount, poolStateKey, tokenAccount0, tokenAccount1, tokenVault0, tokenVault1, vault0Mint, vault1Mint)
	uassert.True(t, poolStates.Has(poolStateKey))
}

func TestSetRewardParams(cur realm, t *testing.T) {
	resetStores()
	rewardIndex := uint8(1)
	openTime := uint64(2)
	endTime := uint64(3)
	ammConfigKey := "s4"
	poolStateKey := "s5"
	authority := caller

	// The accounts the instruction expects to find.
	ammConfig := &AmmConfig{}
	ammConfigs.Set(ammConfigKey, ammConfig)
	poolState := &PoolState{}
	poolStates.Set(poolStateKey, poolState)
	operationStateKey := togokit.Seeds("operation")
	operationState := &OperationState{}
	operationStates.Set(operationStateKey, operationState)
	_ = authority

	testing.SetRealm(testing.NewUserRealm(caller))
	SetRewardParams(cross(cur), rewardIndex, openTime, endTime, ammConfigKey, poolStateKey)
	uassert.True(t, poolStates.Has(poolStateKey))
}

func TestSwap(cur realm, t *testing.T) {
	resetStores()
	amount := uint64(1)
	otherAmountThreshold := uint64(2)
	isBaseInput := true
	ammConfigKey := "s3"
	poolStateKey := "s4"
	inputTokenAccount := testutils.TestAddress("user5").String()
	outputTokenAccount := testutils.TestAddress("user6").String()
	inputVault := testutils.TestAddress("user7").String()
	outputVault := testutils.TestAddress("user8").String()
	observationStateKey := "s9"
	tickArray := testutils.TestAddress("user10").String()
	payer := caller

	// The accounts the instruction expects to find.
	ammConfig := &AmmConfig{}
	ammConfigs.Set(ammConfigKey, ammConfig)
	poolState := &PoolState{}
	poolStates.Set(poolStateKey, poolState)
	inputTokenAccountAddress := address(inputTokenAccount)
	outputTokenAccountAddress := address(outputTokenAccount)
	inputVaultAddress := address(inputVault)
	outputVaultAddress := address(outputVault)
	observationState := &ObservationState{}
	observationStates.Set(observationStateKey, observationState)
	tickArrayAddress := address(tickArray)
	_ = payer
	_ = inputTokenAccountAddress
	_ = outputTokenAccountAddress
	_ = inputVaultAddress
	_ = outputVaultAddress
	_ = tickArrayAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	Swap(cross(cur), amount, otherAmountThreshold, isBaseInput, ammConfigKey, poolStateKey, inputTokenAccount, outputTokenAccount, inputVault, outputVault, observationStateKey, tickArray)
	uassert.True(t, poolStates.Has(poolStateKey))
	uassert.True(t, observationStates.Has(observationStateKey))
}

func TestSwapRouterBaseIn(cur realm, t *testing.T) {
	resetStores()
	amountIn := uint64(1)
	amountOutMinimum := uint64(2)
	inputTokenAccount := testutils.TestAddress("user3").String()
	inputTokenMint := testutils.TestAddress("user4").String()
	payer := caller

	// The accounts the instruction expects to find.
	inputTokenAccountAddress := address(inputTokenAccount)
	inputTokenMintAddress := address(inputTokenMint)
	_ = payer
	_ = inputTokenAccountAddress
	_ = inputTokenMintAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	SwapRouterBaseIn(cross(cur), amountIn, amountOutMinimum, inputTokenAccount, inputTokenMint)
}

func TestSwapV2(cur realm, t *testing.T) {
	resetStores()
	amount := uint64(1)
	otherAmountThreshold := uint64(2)
	isBaseInput := true
	ammConfigKey := "s3"
	poolStateKey := "s4"
	inputTokenAccount := testutils.TestAddress("user5").String()
	outputTokenAccount := testutils.TestAddress("user6").String()
	inputVault := testutils.TestAddress("user7").String()
	outputVault := testutils.TestAddress("user8").String()
	observationStateKey := "s9"
	inputVaultMint := testutils.TestAddress("user10").String()
	outputVaultMint := testutils.TestAddress("user11").String()
	payer := caller

	// The accounts the instruction expects to find.
	ammConfig := &AmmConfig{}
	ammConfigs.Set(ammConfigKey, ammConfig)
	poolState := &PoolState{}
	poolStates.Set(poolStateKey, poolState)
	inputTokenAccountAddress := address(inputTokenAccount)
	outputTokenAccountAddress := address(outputTokenAccount)
	inputVaultAddress := address(inputVault)
	outputVaultAddress := address(outputVault)
	observationState := &ObservationState{}
	observationStates.Set(observationStateKey, observationState)
	inputVaultMintAddress := address(inputVaultMint)
	outputVaultMintAddress := address(outputVaultMint)
	_ = payer
	_ = inputTokenAccountAddress
	_ = outputTokenAccountAddress
	_ = inputVaultAddress
	_ = outputVaultAddress
	_ = inputVaultMintAddress
	_ = outputVaultMintAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	SwapV2(cross(cur), amount, otherAmountThreshold, isBaseInput, ammConfigKey, poolStateKey, inputTokenAccount, outputTokenAccount, inputVault, outputVault, observationStateKey, inputVaultMint, outputVaultMint)
	uassert.True(t, poolStates.Has(poolStateKey))
	uassert.True(t, observationStates.Has(observationStateKey))
}

func TestTransferRewardOwner(cur realm, t *testing.T) {
	resetStores()
	newOwner := testutils.TestAddress("user1").String()
	poolStateKey := "s2"

	// Refused for everyone until the g1 address of the signer is set.
	testing.SetRealm(testing.NewUserRealm(caller))
	uassert.AbortsContains(t, cur, "Unauthorized (100)", func() { TransferRewardOwner(cross(cur), newOwner, poolStateKey) })
}

func TestUpdateAmmConfig(cur realm, t *testing.T) {
	resetStores()
	param := uint8(1)
	value := uint32(2)
	ammConfigKey := "s3"

	// Refused for everyone until the g1 address of the signer is set.
	testing.SetRealm(testing.NewUserRealm(caller))
	uassert.AbortsContains(t, cur, "Unauthorized (100)", func() { UpdateAmmConfig(cross(cur), param, value, ammConfigKey) })
}

func TestUpdateOperationAccount(cur realm, t *testing.T) {
	resetStores()
	param := uint8(1)
	keys := testutils.TestAddress("user2").String()

	// Refused for everyone until the g1 address of the signer is set.
	testing.SetRealm(testing.NewUserRealm(caller))
	uassert.AbortsContains(t, cur, "Unauthorized (100)", func() { UpdateOperationAccount(cross(cur), param, keys) })
}

func TestUpdatePoolStatus(cur realm, t *testing.T) {
	resetStores()
	status := uint8(1)
	poolStateKey := "s2"

	// Refused for everyone until the g1 address of the signer is set.
	testing.SetRealm(testing.NewUserRealm(caller))
	uassert.AbortsContains(t, cur, "Unauthorized (100)", func() { UpdatePoolStatus(cross(cur), status, poolStateKey) })
}

func TestUpdateRewardInfos(cur realm, t *testing.T) {
	resetStores()
	poolStateKey := "s1"

	// The accounts the instruction expects to find.
	poolState := &PoolState{}
	poolStates.Set(poolStateKey, poolState)

	testing.SetRealm(testing.NewUserRealm(caller))
	UpdateRewardInfos(cross(cur), poolStateKey)
	uassert.True(t, poolStates.Has(poolStateKey))
}

func TestRender(t *testing.T) {
	resetStores()
	uassert.True(t, strings.HasPrefix(Render(""), "# AmmV3\n"))
	uassert.True(t, strings.HasPrefix(Render("about"), "# About"))
	uassert.True(t, strings.HasPrefix(Render("no/such/page"), "# Not found"))
	const key = "a/b?c&d$e|f" // keys may hold any character

	ammConfigs.Set(key, &AmmConfig{})
	uassert.True(t, strings.Contains(Render("ammConfigs"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("ammConfigs/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetAmmConfig(key), "{"))
	uassert.Equal(t, "null", GetAmmConfig("missing"))

	observationStates.Set(key, &ObservationState{})
	uassert.True(t, strings.Contains(Render("observationStates"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("observationStates/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetObservationState(key), "{"))
	uassert.Equal(t, "null", GetObservationState("missing"))

	operationStates.Set(key, &OperationState{})
	uassert.True(t, strings.Contains(Render("operationStates"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("operationStates/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetOperationState(key), "{"))
	uassert.Equal(t, "null", GetOperationState("missing"))

	personalPositionStates.Set(key, &PersonalPositionState{})
	uassert.True(t, strings.Contains(Render("personalPositionStates"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("personalPositionStates/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetPersonalPositionState(key), "{"))
	uassert.Equal(t, "null", GetPersonalPositionState("missing"))

	poolStates.Set(key, &PoolState{})
	uassert.True(t, strings.Contains(Render("poolStates"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("poolStates/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetPoolState(key), "{"))
	uassert.Equal(t, "null", GetPoolState("missing"))

	protocolPositionStates.Set(key, &ProtocolPositionState{})
	uassert.True(t, strings.Contains(Render("protocolPositionStates"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("protocolPositionStates/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetProtocolPositionState(key), "{"))
	uassert.Equal(t, "null", GetProtocolPositionState("missing"))

	supportMintAssociateds.Set(key, &SupportMintAssociated{})
	uassert.True(t, strings.Contains(Render("supportMintAssociateds"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("supportMintAssociateds/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetSupportMintAssociated(key), "{"))
	uassert.Equal(t, "null", GetSupportMintAssociated("missing"))

	tickArrayBitmapExtensions.Set(key, &TickArrayBitmapExtension{})
	uassert.True(t, strings.Contains(Render("tickArrayBitmapExtensions"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("tickArrayBitmapExtensions/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetTickArrayBitmapExtension(key), "{"))
	uassert.Equal(t, "null", GetTickArrayBitmapExtension("missing"))

	tickArrayStates.Set(key, &TickArrayState{})
	uassert.True(t, strings.Contains(Render("tickArrayStates"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("tickArrayStates/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetTickArrayState(key), "{"))
	uassert.Equal(t, "null", GetTickArrayState("missing"))
}
