--[=[
	Owner: JustStop__
	Version: v.0.0.1
	Contact owner if any question, concern or feedback
]=]

-- Game Service
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

local NewDailyRewardsTemplate = require(ReplicatedStorage.Shared.Data.Player.NewDailyRewardsTemplate)

-- Services
local DataService = nil
local PetsService = nil
local DataCacheService = nil
local GunsService = nil
local BoostService = nil
local FruitService = nil
local EggsService = nil

-- DailyRewardsService
local DailyRewardsService = Knit.CreateService({
	Name = "DailyRewardsService",

	Template = {},

	Client = {
		DailyRewardsUpdated = Knit.CreateSignal(),
		UpgradeClaimed = Knit.CreateSignal(),
		EggHatched = Knit.CreateSignal(),
	},
})

local function GetSniperIdFromName(sniperName, sniperTable)
	local sniperId = 0
	for id, sniper in pairs(sniperTable) do
		if sniper.Name == sniperName then
			sniperId = id
			break
		end
	end
	print(`Snipername {sniperName}, sniperid {sniperId}`)
	return sniperId
end

local function FormatTime(seconds)
	local hours = math.floor(seconds / 3600)
	local minutes = math.floor((seconds % 3600) / 60)
	local secs = seconds % 60

	local parts = {}
	if hours > 0 then
		table.insert(parts, hours .. " hour" .. (hours > 1 and "s" or ""))
	end
	if minutes > 0 then
		table.insert(parts, minutes .. " minute" .. (minutes > 1 and "s" or ""))
	end
	if hours == 0 and minutes == 0 then
		table.insert(parts, secs .. " second" .. (secs > 1 and "s" or ""))
	end

	return table.concat(parts, ", ")
end

--|| Client Functions ||--
function DailyRewardsService.Client:ClaimReward(player: Player, id: number)
	return self.Server:ClaimReward(player, id)
end

function DailyRewardsService.Client:InjectNewDailyRewards(player: Player)
	return self.Server:InjectNewDailyRewards(player)
end

--|| Functions ||--
function DailyRewardsService:ClaimReward(player: Player, id: number, bypassTime: boolean?)
	local data = DataService:GetData(player)
	if data == nil then
		return warn("[DAILY REWARD SERVICE] Player has no data: " .. player.Name)
	end

	-- local Reward = data.DailyRewards[id]
	local Reward = data.NewDailyRewards[id]
	if Reward == nil then
		return { text = self.Template.Messages.Notifications.Reward_Not_Exists(id), type = "ERROR" }
	end

	if Reward.Claimed == true then
		return { text = self.Template.Messages.Notifications.Reward_Already_Claimed, type = "ERROR" }
	end
	-- local time = os.time() - data.LastDailyRewarded
	local time = os.time() - data.LastNewDailyRewarded
	if time < 86400 and (bypassTime == nil or bypassTime == false) then
		return {
			text = "Come back in " .. FormatTime(86400 - time),
			type = "ERROR",
		}
	end

	if id == 1 then
		pcall(function()
			return HttpService:PostAsync(
				"https://rivrs.juststop.dev/api/users",
				HttpService:JSONEncode({
					["user_id"] = player.UserId,
					["universe_id"] = game.GameId,
				}),
				Enum.HttpContentType.ApplicationJson,
				false,
				{
					["x-api-key"] = "532NZEF3LyVGhSQN8GhebSmpRNHq7xNjHNcUv3v5dLhtTGCBzoCkktIDm0iKeabIDXvAqbx4iUSdt5qwsRWY9H7Ihtt0Z4eHs19foDteaKyRXVyXM7RtF4xh68ampuZm",
				}
			)
		end)
	end

	-- data.DailyRewards[id].Claimed = true
	-- data.LastDailyRewarded = os.time()
	-- data.LastRedeemedId = id

	data.NewDailyRewards[id].Claimed = true
	data.LastNewDailyRewarded = os.time()
	data.LastNewRedeemedId = id

	if Reward.Reward == "Currency" and table.find({ "Money1", "Money2", "Wins", "Rebirth" }, Reward.Currency) then
		DataService:ChangeValue(player, Reward.Currency, Reward.Amount, true)
	elseif Reward.Reward == "Pets" then
		for i = 1, Reward.Amount do
			PetsService:AddPet(player, Reward.Pet)
		end
	elseif Reward.Reward == "Upgrade" and table.find({ "+1PetEquip" }, Reward.Upgrade) then
		for i = 1, Reward.Amount do
			if Reward.Upgrade == "+1PetEquip" then
				data.Inventory.Storage.Equipped += 1
			end
		end
		self.Client.UpgradeClaimed:Fire(player, data.Inventory.Storage.Equipped)
	elseif Reward.Reward == "Sniper" and string.find(Reward.Sniper, "Reward") then
		local sniperId = GetSniperIdFromName(Reward.Sniper, self.Template.Guns)
		if sniperId == 0 then
			return { text = "This sniper doesn't exist", type = "ERROR" }
		end

		GunsService:Buy(player, sniperId, true)
	elseif
		Reward.Reward == "Boost" and table.find({ "x2_Money1_Boost", "x2_Money2_Boost", "x2_Wins_Boost" }, Reward.Boost)
	then
		for index, boost in data.Inventory.Boosts do
			if boost.Name == Reward.Boost then
				BoostService:AddBoost(player, index, Reward.Amount)
				break
			end
		end
	elseif Reward.Reward == "Fruit" then
		FruitService:AddFruit(player, Reward.Fruit, Reward.Amount)
	elseif Reward.Reward == "Egg" then
		local _, pet = EggsService:Hatch(player, 1, "DragonBatEgg", {}, true)
		self.Client.EggHatched:Fire(player, pet, "DragonBatEgg")
	end

	self.Client.DailyRewardsUpdated:Fire(player, {
		-- lastRedeemedTimestamp = data.LastDailyRewarded,
		-- rewards = data.DailyRewards,
		-- lastRedeemedId = data.LastRedeemedId,
		lastRedeemedTimestamp = data.LastNewDailyRewarded,
		rewards = data.NewDailyRewards,
		lastRedeemedId = data.LastNewRedeemedId,
	})

	return { text = self.Template.Messages.Notifications.Reward_Claimed_Success, type = "SUCCESS" }
end

function DailyRewardsService:InjectNewDailyRewards(player: Player)
	local data = DataService:GetData(player)
	if data == nil then
		return warn("[DAILY REWARD SERVICE] Player has no data: " .. player.Name)
	end
	if data.NewDailyRewards == nil or data.LastNewDailyRewarded == nil or data.LastNewRedeemedId == nil then
		data.NewDailyRewards = table.clone(NewDailyRewardsTemplate)
		data.LastNewDailyRewarded = 0
		data.LastNewRedeemedId = 0
	else
		print("[DAILY REWARDS SERVICE] Player has data of new daily rewards.")
	end
end

--|| Knit Lifecycle ||--
function DailyRewardsService:KnitInit()
	DataService = Knit.GetService("DataService")
	PetsService = Knit.GetService("PetsService")
	DataCacheService = Knit.GetService("DataCacheService")
	GunsService = Knit.GetService("GunsService")
	BoostService = Knit.GetService("BoostService")
	FruitService = Knit.GetService("FruitService")
	EggsService = Knit.GetService("EggsService")
	self.Template = DataCacheService:GetFile("Template")

	print("[DAILY REWARDS SERVICE] Service started successfully.")
end

return DailyRewardsService
