-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

-- Knit packages
local Packages = ReplicatedStorage.Packages
local Knit = require(Packages.Knit)

local Store = require(StarterPlayer.StarterPlayerScripts.Client.Rodux.Store)
local UIActions = require(StarterPlayer.StarterPlayerScripts.Client.Rodux.Actions.UIActions)

-- Player
local player = Players.LocalPlayer

local UpdateLogService = nil
local DataService = nil

local UIController = nil

-- UpdateLogController
local UpdateLogController = Knit.CreateController({
	Name = "UpdateLogController",
})

--|| Local Functions ||--

--|| Functions ||--
function UpdateLogController:SetAlreadyRead()
	UpdateLogService:SetAlreadyRead()
end

function UpdateLogController:KnitStart()
	DataService = Knit.GetService("DataService")
	UpdateLogService = Knit.GetService("UpdateLogService")
	UIController = Knit.GetController("UIController")

	local placeVersion = game.PlaceVersion

	DataService:GetData():andThen(function(data)
		if data == nil then
			return false
		end

		if data.UpdateLogRead[placeVersion] or data.UpdateLogRead[tostring(placeVersion)] then
			Store:dispatch(UIActions.setCurrentUI("DailyRewards"))
		else
			Store:dispatch(UIActions.setCurrentUI("UpdateLog"))
		end
	end)

	return true
end

return UpdateLogController
