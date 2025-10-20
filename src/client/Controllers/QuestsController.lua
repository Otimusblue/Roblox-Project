--[=[
	Owner: JustStop__
	Version: 0.0.1
	Contact owner if any question, concern or feedback
]=]

-- Game Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

-- Services
local QuestsService = nil

-- QuestsController
local QuestsController = Knit.CreateController({
    Name = "QuestsController"
})

--|| Functions ||--
function QuestsController:ClicksCount()
    task.spawn(function()
        local Mouse = Players.LocalPlayer:GetMouse()
        Mouse.Button1Up:Connect(function()
            QuestsService:AddClick()
        end)
    end)
end

--|| Knit Lifecycle ||--
function QuestsController:KnitInit()
    QuestsService = Knit.GetService("QuestsService")

    self:ClicksCount()

    print("[QUESTS CONTROLLER] Controller loaded successfully.")
end

return QuestsController