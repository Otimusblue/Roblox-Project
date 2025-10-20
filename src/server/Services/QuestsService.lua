--[=[
	Owner: JustStop__
	Version: 0.0.1
	Contact owner if any question, concern or feedback
]=]

-- Game Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

-- QuestsService
local QuestsService = Knit.CreateService({
    Name = "QuestsService",

    Client = {
        SetClicks = Knit.CreateSignal(),
        SetWins = Knit.CreateSignal(),
        SetPlayTime = Knit.CreateSignal(),
    },

    TimeTasks = {},

    Temp_Clicks = {},
    Temp_PlayTime = {},
    Temp_Wins = {},

    Clicks = {},
    PlayTime = {},
    Wins = {}
})

--|| Client Functions ||--
function QuestsService.Client:AddClick(player: Player)
    return self.Server:AddClick(player)
end

--|| Functions ||--
function QuestsService:GetClicks(player: Player)
    return { global = self.Clicks[player], temp = self.Temp_Clicks[player] }
end

function QuestsService:GetPlayTime(player: Player)
    return { global = self.PlayTime[player], temp = self.Temp_PlayTime[player] }
end

function QuestsService:GetWins(player: Player)
    return { global = self.Wins[player], temp = self.Temp_Wins[player] }
end

function QuestsService:ResetClicks(player: Player)
    self.Temp_Clicks[player] = 0
    -- self.Client.SetClicks:Fire(player, self.Temp_Clicks[player])
end

function QuestsService:ResetPlayTime(player: Player)
    self.Temp_PlayTime[player] = 0
    -- self.Client.SetPlayTime:Fire(player, self.Temp_PlayTime[player])
end

function QuestsService:ResetWins(player: Player)
    self.Temp_Wins[player] = 0
    self.Client.SetWins:Fire(player, self.Temp_Wins[player])
end

function QuestsService:PlayTimeCount(player: Player)
    self.TimeTasks[player] = task.spawn(function()
        while task.wait(1) do
            self.PlayTime[player] += 1
            self.Temp_PlayTime[player] += 1
            -- self.Client.SetPlayTime:Fire(player, self.Temp_PlayTime[player])
        end
    end)
end

function QuestsService:AddClick(player: Player)
    self.Clicks[player] += 1
    self.Temp_Clicks[player] += 1
    -- self.Client.SetClicks:Fire(player, self.Temp_Clicks[player])
end

function QuestsService:AddWin(player: Player)
    self.Wins[player] += 1
    self.Temp_Wins[player] += 1
    self.Client.SetWins:Fire(player, self.Temp_Wins[player])
end

--|| Knit Lifecycle ||--
function QuestsService:KnitInit()
    Players.PlayerAdded:Connect(function(player)
        self.Clicks[player] = 0
        self.PlayTime[player] = 0
        self.Wins[player] = 0

        self.Temp_Clicks[player] = 0
        self.Temp_PlayTime[player] = 0
        self.Temp_Wins[player] = 0

        self:PlayTimeCount(player)
    end)

    Players.PlayerRemoving:Connect(function(player)
        task.cancel(self.TimeTasks[player])

        self.TimeTasks[player] = nil

        self.Clicks[player] = nil
        self.PlayTime[player] = nil
        self.Wins[player] = nil

        self.Temp_Clicks[player] = nil
        self.Temp_PlayTime[player] = nil
        self.Temp_Wins[player] = nil
    end)

    print("[QUESTS SERVICE] Service loaded successfully.")
end

return QuestsService