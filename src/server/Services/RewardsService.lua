--[=[
	Owner: JustStop__
	Version: v.0.0.1
	Contact owner if any question, concern or feedback
]=]

-- Game Service
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local SetInterval = require(Helpers.SetInterval)
local DeepCopy = require(Helpers.Table.DeepCopy)

-- Services
local DataService = nil
local PetsService = nil
local DataCacheService = nil
local FruitService = nil
local EggsService = nil

-- RewardsService
local RewardsService = Knit.CreateService({
	Name = "RewardsService",

    Template = {},

    Rewards = {},
    Timers = {},

    TimersThreads = {},

    Client = {
        RewardsUpdated = Knit.CreateSignal(),
        EggHatched = Knit.CreateSignal()
    }
})

--|| Client Functions ||--
function RewardsService.Client:ClaimReward(player: Player, id: number)
	return self.Server:ClaimReward(player, id)
end

function RewardsService.Client:ResetGifts(player: Player)
    return self.Server:ResetGifts(player)
end

--|| Functions ||--
function RewardsService:ClaimReward(player: Player, id: number, bypassTimer: boolean?)
    local Reward = self.Rewards[player][id]
    if Reward == nil then return { text = self.Template.Messages.Notifications.Reward_Not_Exists(id), type = "ERROR" } end

    local data = DataService:GetData(player);
    if data == nil then return warn("[REWARDS SERVICE] Player has no data: " .. player.Name) end

    if Reward.Claimed == true then return { text = self.Template.Messages.Notifications.Reward_Already_Claimed, type = "ERROR" } end
    if self.Timers[player] < Reward.Time and not bypassTimer then return { text = self.Template.Messages.Notifications.Reward_Not_Ready, type = "ERROR" } end

    self.Rewards[player][id].Claimed = true
    if Reward.Reward == "Currency" and table.find({ "Money1", "Money2", "Wins", "Rebirth" }, Reward.Currency) then
        DataService:ChangeValue(player, Reward.Currency, Reward.Areas[data.Areas.Unlocked[table.maxn(data.Areas.Unlocked)]][2], true)
    elseif Reward.Reward == "Pets" then
        for i = 1, Reward.Amount do
            PetsService:AddPet(player, Reward.Areas[data.Areas.Unlocked[table.maxn(data.Areas.Unlocked)]][2])
        end
    elseif Reward.Reward == "Fruit" then
        FruitService:AddFruit(player, Reward.Areas[data.Areas.Unlocked[table.maxn(data.Areas.Unlocked)]][2], Reward.Amount)
    elseif Reward.Reward == "Egg" then
        local _, Pets = EggsService:Hatch(player, 1, Reward.Areas[data.Areas.Unlocked[table.maxn(data.Areas.Unlocked)]][2], {}, true)
        self.Client.EggHatched:Fire(player, Pets, Reward.Areas[data.Areas.Unlocked[table.maxn(data.Areas.Unlocked)]][2])
    end

    self.Client.RewardsUpdated:Fire(player, { rewards = self.Rewards[player] })

    return { text = self.Template.Messages.Notifications.Reward_Claimed_Success, type = "SUCCESS" }
end

function RewardsService:ResetGifts(player: Player)
    self.Timers[player] = 0

    local newRewards = DeepCopy(self.Template.Rewards)
    self.Rewards[player] = newRewards

    self.Client.RewardsUpdated:Fire(player, { rewards = self.Rewards[player] })

    return { text = self.Template.Messages.Notifications.Reward_Reseted, type = "SUCCESS" }
end

function RewardsService:UpdateTimer(player: Player)
    self.TimersThreads[player] = SetInterval(function()
        if self.Timers[player] == nil then self.Timers[player] = 0 end
        self.Timers[player] += 1
    end, 1)
end

function RewardsService:GetTimer(player: Player)
    return self.Timers[player]
end

function RewardsService:SetTimer(player: Player, value: number)
    self.Timers[player] = value
end

--|| Knit Lifecycle ||--
function RewardsService:KnitInit()
	DataService = Knit.GetService("DataService")
    PetsService = Knit.GetService("PetsService")
    DataCacheService = Knit.GetService("DataCacheService")
    FruitService = Knit.GetService("FruitService")
    EggsService = Knit.GetService("EggsService")

    self.Template = DataCacheService:GetFile("Template")

    Players.PlayerAdded:Connect(function(player: Player)
        self.Rewards[player] = DeepCopy(self.Template.Rewards)
        self:UpdateTimer(player)

        self.Client.RewardsUpdated:Fire(player, { rewards = self.Rewards[player] })
    end)

    Players.PlayerRemoving:Connect(function(player: Player)
        task.cancel(self.TimersThreads[player])

        self.TimersThreads[player] = nil
        self.Rewards[player] = nil
        self.Timers[player] = nil
    end)

	print("[REWARDS SERVICE] Service started successfully.")
end

return RewardsService