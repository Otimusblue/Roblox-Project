--[=[
	Owner: JustStop__
	Version: v0.0.1
	Contact owner if any question, concern or feedback
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SettingsTemplate = require(ReplicatedStorage.Shared.Data.Player.SettingsTemplate)
local FruitsTemplate = require(ReplicatedStorage.Shared.Data.Player.FruitsTemplate)
local BoostsTemplate = require(ReplicatedStorage.Shared.Data.Player.BoostsTemplate)
local DailyRewardsTemplate = require(ReplicatedStorage.Shared.Data.Player.DailyRewardsTemplate)
local ExclusivePackTemplate = require(ReplicatedStorage.Shared.Data.Player.ExclusivePackTemplate)
local NewDailyRewardsTemplate = require(ReplicatedStorage.Shared.Data.Player.NewDailyRewardsTemplate)

return table.freeze({
	["Money1"] = 0, -- DO NOT CHANGE THIS, WILL BE CALLED IN GAME TEMPLATE CONFIG
	["Money2"] = 0, -- DO NOT CHANGE THIS, WILL BE CALLED IN GAME TEMPLATE CONFIG
	["Rebirth"] = 0,
	["Wins"] = 0,
	["RobuxSpent"] = 0,
	
	["Spins"] = {
		["Free"] = 1,
		["Premium"] = 0,
	},

	["Settings"] = table.clone(SettingsTemplate),

	["Areas"] = {
		["Unlocked"] = { "Zone1" },
		["Current"] = "Zone1",
	},

	["Chests"] = {
		["Group Chest"] = 0,
	},

	["Snipers"] = {
		["Unlocked"] = { [1] = 1 },
		["Current"] = 1,
	},

	["Auras"] = {
		["Unlocked"] = {},
		["Current"] = 0,
	},

	["Invites"] = {
		["Stars"] = 0,
		["Invited_Friends"] = {},
	},

	["Codes"] = {
		["Redeemed"] = {},
		["Verified"] = false,
	},

	["BoughtStarterPacks"] = 0,
	["FirstConnection"] = os.time(),
	["ClaimedRejoinPet"] = false,
	["DailyRewards"] = table.clone(DailyRewardsTemplate),
	["LastDailyRewarded"] = 0,
	["LastRedeemedId"] = 0,

	--new daily rewards
	["NewDailyRewards"] = table.clone(NewDailyRewardsTemplate),
	["LastNewDailyRewarded"] = 0,
	["LastNewRedeemedId"] = 0,

	["Inventory"] = {
		["Last_Stored_Pet_Id"] = 0,
		["Pets"] = {},
		["EquippedPets"] = {},
		["Storage"] = {
			["Equipped"] = 4,
			["Stored"] = 75,
		},

		["Fruits"] = table.clone(FruitsTemplate),
		["ActiveFruits"] = {},

		["Boosts"] = table.clone(BoostsTemplate),
		["ActiveBoosts"] = {},
	},

	["Season"] = {
		["Quests"] = {},
	},

	["Gamepasses"] = {},

	["TutorialComplete"] = false,
	["FirstPetSelected"] = false,

	["GroupRewardClaimed"] = false,

	["HasReceivedDiscordReward"] = false,

	["ExclusivePack"] = table.clone(ExclusivePackTemplate),
	["ExclusivePackCurrentIndex"] = 1,

	["UpdateLogRead"] = {},

	["LastConnection"] = os.time(),
})
