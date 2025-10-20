--[=[
	Owner: JustStop__
	Version: v0.0.1
	Contact owner if any question, concern or feedback
]=]

-- Game Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local StarterPlayer = game:GetService("StarterPlayer")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Zone = require(ReplicatedStorage.Shared.ZonePlus)

-- Services
local ExclusivePackService = nil

-- Controllers
local NotificationController = nil
local DataCacheController = nil
local UIController = nil

local FramesConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

local exclusivePackAreas

-- ExclusivePackController
local ExclusivePackController = Knit.CreateController({
	Name = "ExclusivePackController",

	Template = {} :: nil,
})

--|| Functions ||--
function ExclusivePackController:BuyItem(id: number)
	local buyPromise, success, res = ExclusivePackService:BuyItem(id):await()

	if buyPromise == false then
		return
	end

	if typeof(res) == "table" then
		NotificationController:Notify({ tag = "ExclusivePack", text = res.text, type = res.type })

		return
	end
end

function ExclusivePackController:ResetExclusivePack()
	local resetPromise, success, res = ExclusivePackService:ResetExclusivePack():await()
	if resetPromise == false then
		return
	end

	if typeof(res) == "table" then
		NotificationController:Notify({ tag = "ExclusivePack", text = res.text, type = res.type })
		return
	end
end

--|| Knit Lifecycle ||--
function ExclusivePackController:KnitInit()
	ExclusivePackService = Knit.GetService("ExclusivePackService")
	NotificationController = Knit.GetController("NotificationController")
	DataCacheController = Knit.GetController("DataCacheController")
	UIController = Knit.GetController("UIController")

	self.Template = DataCacheController:GetFile("Template")

	ExclusivePackService.ExclusiveChestOpened:Connect(function(petName)
		-- Handle exclusive chest opened event
		NotificationController:Notify({
			tag = "ExclusivePack",
			text = "You got " .. petName .. "!",
			type = "INFO",
		})
	end)

	task.delay(3, function()
		exclusivePackAreas = CollectionService:GetTagged("ExclusivePackArea")

		for _, exclusivePackArea in pairs(exclusivePackAreas) do
			local zone = Zone.new(exclusivePackArea)
			zone:setDetection("Centre")

			-- Handle player entering the zone
			zone.playerEntered:Connect(function(player)
				if player == Players.LocalPlayer then
					UIController:ShowFrame({ frame = FramesConstants.ExclusivePack })
				end
			end)

			-- Handle player exiting the zone
			zone.playerExited:Connect(function(player)
				if player == Players.LocalPlayer then
					UIController:HideFrame()
				end
			end)
		end
	end)

	print("[STORE CONTROLLER] Controller loaded successfully.")
end

return ExclusivePackController
