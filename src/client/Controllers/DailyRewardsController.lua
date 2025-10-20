--[=[
	Owner: JustStop__
	Version: v.0.0.1
	Contact owner if any question, concern or feedback
]=]

-- Game Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

local NewDailyRewardsTemplate = require(ReplicatedStorage.Shared.Data.Player.NewDailyRewardsTemplate)

-- Services
local DataService = nil
local DailyRewardsService = nil

-- Controllers
local NotificationController = nil
local DataCacheController = nil
local StoreController = nil

-- DailyRewardsController
local DailyRewardsController = Knit.CreateController({
	Name = "DailyRewardsController",
	Template = {},
})

--|| Functions ||--
function DailyRewardsController:ClaimReward(id: number)
	local promise, res = DailyRewardsService:ClaimReward(id):await()
	if promise == false then
		return warn("[DAILY REWARDS CONTROLLER] An internal error occurred while claming reward.")
	end
	if res ~= nil and res ~= {} then
		NotificationController:Notify({ tag = "DailyRewards", text = res.text, type = res.type })
	end
end

function DailyRewardsController:Skip()
	DataService:GetData(Players.LocalPlayer):andThen(function(data)
		local dailyRewards = data.NewDailyRewards
		local lastRewardId = data.LastNewRedeemedId
		local nextRewardId = lastRewardId + 1
		if lastRewardId == 0 and dailyRewards[nextRewardId].Claimed == false then
			NotificationController:Notify({
					tag = "DailyRewards",
					text = "You need to claim the previous rewards first!",
					type = "ERROR",
				})
			return
		end

		StoreController:BuyItem({ name = "Daily Rewards - Skip 1" })
	end)
end

function DailyRewardsController:BuyAll()
	StoreController:BuyItem({ name = "Daily Rewards - Buy All" })
end

--|| Knit Lifecycle ||--
function DailyRewardsController:KnitInit()
	DailyRewardsService = Knit.GetService("DailyRewardsService")
	DataService = Knit.GetService("DataService")
	NotificationController = Knit.GetController("NotificationController")
	DataCacheController = Knit.GetController("DataCacheController")
	StoreController = Knit.GetController("StoreController")

	self.Template = DataCacheController:GetFile("Template")

	-- Cek apakah data new daily rewards sudah ada, jika belum, buat data baru
	DailyRewardsService:InjectNewDailyRewards()

	print("[DAILY REWARDS CONTROLLER] Controller started successfully.")
end

return DailyRewardsController
