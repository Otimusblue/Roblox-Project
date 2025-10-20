local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)

local DataService = Knit.GetService("DataService")
local DailyRewardsService = Knit.GetService("DailyRewardsService")

return table.freeze({
	[3393045818] = {
		["Name"] = "Daily Rewards - Skip 1",
		["BeforeCheck"] = function(self, userId)
			local Player = Players:GetPlayerByUserId(userId)
			local data = DataService:GetData(Player)

			-- return data.LastRedeemedId ~= 12 and (if data.LastRedeemedId == 11 then data.LastDailyRewarded < 86400 else true) == true
			-- return data.LastNewRedeemedId ~= 28 and (if data.LastNewRedeemedId == 27 then data.LastNewDailyRewarded < 86400 else true) == true

			if data.LastNewRedeemedId == 28 then
				return { status = false, message = "You have already collected all daily rewards." }
			end

			return { status = true, message = "" }
		end,
		["Purchased"] = function(self, userId)
			local Player = Players:GetPlayerByUserId(userId)
			local data = DataService:GetData(Player)

			-- DailyRewardsService:ClaimReward(Player, data.LastRedeemedId + 1, true)
			DailyRewardsService:ClaimReward(Player, data.LastNewRedeemedId + 1, true)
		end,
		["RestrictedRegionCanBuy"] = true,
	},
})
