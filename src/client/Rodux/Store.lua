--[=[
	Owner: JustStop__
	Version: 0.0.1
	Contact owner if any question, concern or feedback
]=]

-- Game Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

-- Packages
local Rodux = require(ReplicatedStorage.Packages.rodux)

-- Variables
local Reducers = StarterPlayer.StarterPlayerScripts.Client.Rodux.Reducers

-- Reducers
local PlayerReducer = require(Reducers.PlayerReducer)
local UIReducer = require(Reducers.UIReducer)
local AreaReducer = require(Reducers.AreaReducer)
local InventoryReducer = require(Reducers.InventoryReducer)
local PetsReducer = require(Reducers.PetsReducer)
local FruitsReducer = require(Reducers.FruitsReducer)
local FriendsReducer = require(Reducers.FriendsReducer)
local SettingsReducer = require(Reducers.SettingsReducer)
local RewardsReducer = require(Reducers.RewardsReducer)
local DailyRewardsReducer = require(Reducers.DailyRewardsReducer)
local StarterPacksReducer = require(Reducers.StarterPacksReducer)
local RejoinReducer = require(Reducers.RejoinReducer)
local QuestsReducer = require(Reducers.QuestsReducer)
local TradeReducer = require(Reducers.TradeReducer)
local SeasonReducer = require(Reducers.SeasonReducer)
local BoostsReducer = require(Reducers.BoostsReducer)
local GoldPetsReducer = require(Reducers.GoldPetsReducer)
local RainbowPetsReducer = require(Reducers.RainbowPetsReducer)
local UpdateReducer = require(Reducers.UpdateReducer)
local NotificationReducer = require(Reducers.NotificationReducer)
local ClicksReducer = require(Reducers.ClicksReducer)
local GroupReducer = require(Reducers.GroupReducer)
local TutorialReducer = require(Reducers.TutorialReducer)
local SpinsReducer = require(Reducers.SpinsReducer)
local MonetizationReducer = require(Reducers.MonetizationReducer)
local ChestsReducer = require(Reducers.ChestsReducer)
local AuraReducer = require(Reducers.AuraReducer)
local SniperReducer = require(Reducers.SniperReducer)
local AutoReducer = require(Reducers.AutoReducer)
local ExclusivePackReducer = require(Reducers.ExclusivePackReducer)
local BossFightReducer = require(Reducers.BossFightReducer)
local OfflineFarmReducer = require(Reducers.OfflineFarmReducer)

-- Store
local StoreReducer = Rodux.combineReducers({
	PlayerReducer = PlayerReducer,
	UIReducer = UIReducer,
	AreaReducer = AreaReducer,
	InventoryReducer = InventoryReducer,
	PetsReducer = PetsReducer,
	FruitsReducer = FruitsReducer,
	FriendsReducer = FriendsReducer,
	SettingsReducer = SettingsReducer,
	RewardsReducer = RewardsReducer,
	DailyRewardsReducer = DailyRewardsReducer,
	StarterPacksReducer = StarterPacksReducer,
	RejoinReducer = RejoinReducer,
	QuestsReducer = QuestsReducer,
	TradeReducer = TradeReducer,
	SeasonReducer = SeasonReducer,
	BoostsReducer = BoostsReducer,
	GoldPetsReducer = GoldPetsReducer,
	UpdateReducer = UpdateReducer,
	NotificationReducer = NotificationReducer,
	ClicksReducer = ClicksReducer,
	GroupReducer = GroupReducer,
	TutorialReducer = TutorialReducer,
	SpinsReducer = SpinsReducer,
	MonetizationReducer = MonetizationReducer,
	ChestsReducer = ChestsReducer,
	AuraReducer = AuraReducer,
	SniperReducer = SniperReducer,
	AutoReducer = AutoReducer,
	ExclusivePackReducer = ExclusivePackReducer,
	RainbowPetsReducer = RainbowPetsReducer,
	BossFightReducer = BossFightReducer,
	OfflineFarmReducer = OfflineFarmReducer,
})

local Store = Rodux.Store.new(StoreReducer, nil, {})

return Store
