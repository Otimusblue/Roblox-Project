--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local StarterPlayer = game:GetService("StarterPlayer")
local CollectionService = game:GetService("CollectionService")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Sound = require(ReplicatedStorage.Packages.Sound)
local Zone = require(ReplicatedStorage.Shared.ZonePlus)

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local Confetti = require(Helpers.Confetti)

-- Controllers
local DataCacheController = nil
local NotificationController = nil
local StoreController = nil
local UIController = nil

-- Services
local SpinService = nil

-- Constants
local FramesConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

-- Contants
local FullSpins = 4

local spinAreas

-- SpinController
local SpinController = Knit.CreateController({
	Name = "SpinController",

	Template = {},
})

--|| Functions ||--
function SpinController:Spin(wheel: string)
	local Wheel =
		Players.LocalPlayer.PlayerGui:FindFirstChild("GameScreenGui").Spins.Content.Container[`{wheel}Wheel`].Wheel
	if not Wheel then
		return NotificationController:Notify({
			tag = "Spin",
			text = self.Template.Messages.Notifications.Wheel_Not_Found(wheel),
			type = "ERROR",
		})
	end

	local Rewards = self.Template.Spins[wheel]
	if not Rewards then
		return NotificationController:Notify({
			tag = "Spin",
			text = self.Template.Messages.Notifications.Wheel_Not_Found(wheel),
			type = "ERROR",
		})
	end

	Wheel.Rotation = 0

	local promise, res, notif = SpinService:Spin(wheel):await()
	if promise == false then
		return warn("[SPIN CONTROLLER] An internal error occured while performing server side spin.")
	end
	if type(res) == "table" then
		NotificationController:Notify({ tag = "Spin", text = res.text, type = res.type })
		return
	end
	Sound:PlaySound("UI_Wheel_Spin")

	for i = 1, FullSpins do
		local Info = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 0)
		local Tween = TweenService:Create(Wheel, Info, { Rotation = 360 })
		Tween:Play()

		task.wait(0.999)
		Wheel.Rotation = 0
	end

	local Info = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
	local Tween = TweenService:Create(Wheel, Info, { Rotation = res })
	Tween:Play()

	task.wait(1.5)

	Confetti(50)
	NotificationController:Notify({ tag = "Spin", text = notif.text, type = notif.type })
end

function SpinController:Buy(name)
	StoreController:BuyItem({ name = name })
end

--|| Knit Lifecycle ||--
function SpinController:KnitInit()
	DataCacheController = Knit.GetController("DataCacheController")
	StoreController = Knit.GetController("StoreController")
	NotificationController = Knit.GetController("NotificationController")
	UIController = Knit.GetController("UIController")

	SpinService = Knit.GetService("SpinService")

	SpinService.FreeSpin:Connect(function()
		NotificationController:Notify({
			tag = "Spin",
			text = self.Template.Messages.Notifications.Free_Spin(1),
			type = "SUCCESS",
		})
	end)

	self.Template = DataCacheController:GetFile("Template")

	task.delay(3, function()
		spinAreas = CollectionService:GetTagged("SpinArea")

		for _, spinArea in pairs(spinAreas) do
			local zone = Zone.new(spinArea)
			zone:setDetection("Centre")

			-- Handle player entering the zone
			zone.playerEntered:Connect(function(player)
				if player == Players.LocalPlayer then
					UIController:ShowFrame({ frame = FramesConstants.Spins })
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

	print("[SPIN CONTROLLER] Controller loaded successfully.")
end

return SpinController
