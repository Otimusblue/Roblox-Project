-- Knit Packages
local MarketplaceService = game:GetService("MarketplaceService")
local PathfindingService = game:GetService("PathfindingService")
local Knit = require(game:GetService("ReplicatedStorage").Packages.Knit)

-- Services
local Players = game:GetService("Players")
local DataService

local UpdateLogService = Knit.CreateService({
	Name = "UpdateLogService",
	Client = {},
})

--|| Client Functions ||--
function UpdateLogService.Client:SetAlreadyRead(player: Player)
	self.Server:SetAlreadyRead(player)
end

function UpdateLogService:SetAlreadyRead(player: Player)
	DataService = Knit.GetService("DataService")

	local playerData = DataService:GetData(player)
	if playerData then
		local placeVersion = game.PlaceVersion
		playerData.UpdateLogRead[placeVersion] = true
	end
end

-- KNIT START
function UpdateLogService:KnitStart()
	DataService = Knit.GetService("DataService")
end

return UpdateLogService
