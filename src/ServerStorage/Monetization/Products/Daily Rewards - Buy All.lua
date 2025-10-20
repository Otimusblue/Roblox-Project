local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)

local DataService = Knit.GetService("DataService")
local DailyRewardsService = Knit.GetService("DailyRewardsService")

return table.freeze({
	[3393045442] = {
		["Name"] = "Daily Rewards - Buy All",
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

			-- for i = (data.LastRedeemedId == 0 and 1 or data.LastRedeemedId), 12 do
			-- 	DailyRewardsService:ClaimReward(Player, i, true)
			-- end
			for i = (data.LastNewRedeemedId == 0 and 1 or data.LastNewRedeemedId), 28 do
				DailyRewardsService:ClaimReward(Player, i, true)
			end
		end,
		["RestrictedRegionCanBuy"] = true,
	},
})
