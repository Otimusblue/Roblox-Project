--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local RandomTable = require(Helpers.Table.Random)

-- Services
local DataCacheService = nil
local DataService = nil
local PetsService = nil

-- Contants
local RewardDegrees = {
    Free = 72,
    Premium = 45
}

local Signals = {
    Free = "FreeSpinsUpdated",
    Premium = "PremiumSpinsUpdated"
}

-- SpinService
local SpinService = Knit.CreateService({
    Name = "SpinService",

    Template = {},
    Spining = {
        Free = {},
        Premium = {}
    },

    Client = {
        FreeSpinsUpdated = Knit.CreateSignal(),
        PremiumSpinsUpdated = Knit.CreateSignal(),
        LastFreeSpinUpdated = Knit.CreateSignal(),
        FreeSpin = Knit.CreateSignal()
    }
})

--|| Client Functions ||--
function SpinService.Client:Spin(player: Player, wheel: string)
    return self.Server:Spin(player, wheel)
end

--|| Functions ||--
function SpinService:Spin(player: Player, wheel: string)
    if self.Spining[wheel][player] then return { text = self.Template.Messages.Notifications.Already_Spining, type = "ERROR" } end

    local data = DataService:GetData(player)
    if data == nil then return warn("[SPIN SERVICE] Player has no data: " .. player.Name) end

    if data.Spins[wheel] <= 0 then return { text = self.Template.Messages.Notifications.No_More_Spins(wheel), type = "ERROR" } end

    data.Spins[wheel] -= 1
    self.Client[Signals[wheel]]:Fire(player, data.Spins[wheel])

    self.Spining[wheel][player] = true
    local Rewards = self.Template.Spins[wheel]

    local rewardIndex = RandomTable(Rewards)
    local targetRotation = (rewardIndex - 1) * RewardDegrees[wheel] + Random.new():NextInteger(-(RewardDegrees[wheel]/2), RewardDegrees[wheel]/2)

    task.delay(5, function()
        self.Spining[wheel][player] = nil

        local Reward = Rewards[rewardIndex]
        DataService:ChangeValue(player, Reward.Reward, Reward.Amount, true)

        if Reward.Reward == "Pet" then
            for i = 1, Reward.Amount do
                PetsService:AddPet(player, Reward.Pet)
            end
        elseif Reward.Reward == "Premium_Spin" then
            data.Spins["Premium"] += Reward.Amount
            self.Client.PremiumSpinsUpdated:Fire(player, data.Spins.Premium)
        end
    end)

    return targetRotation, { text = self.Template.Messages.Notifications.Wheel_Won(Rewards[rewardIndex].Name:gsub("MONEY_1", self.Template.Economy.Money1):gsub("MONEY_2", self.Template.Economy.Money2)), type = "SUCCESS" }
end

function SpinService:FreeSpin(player: Player)
    task.spawn(function()
        local data = DataService:GetData(player)
        if data == nil then return warn("[SPIN SERVICE] Player has no data: " .. player.Name) end
        self.Client.LastFreeSpinUpdated:Fire(player, os.time())

        while task.wait(300) do
            data.Spins.Free += 1

            self.Client.FreeSpin:Fire(player)
            self.Client.FreeSpinsUpdated:Fire(player, data.Spins.Free)
            self.Client.LastFreeSpinUpdated:Fire(player, os.time())
        end
    end)
end

--|| Knit Lifecycle ||--
function SpinService:KnitInit()
    DataCacheService = Knit.GetService("DataCacheService")
    DataService = Knit.GetService("DataService")
    PetsService = Knit.GetService("PetsService")

    self.Template = DataCacheService:GetFile("Template")

    Players.PlayerAdded:Connect(function(player)
        self:FreeSpin(player)
    end)

    print("[SPIN SERVICE] Service loaded successfully.")
end

return SpinService