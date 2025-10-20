-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local CollectionService = game:GetService("CollectionService")

-- Knit packages
local Packages = ReplicatedStorage.Packages
local Knit = require(Packages.Knit)
local NotificationController
local GunsService
local Store = require(StarterPlayer.StarterPlayerScripts.Client.Rodux.Store)
local Actions = StarterPlayer.StarterPlayerScripts.Client.Rodux.Actions
local SniperActions = require(Actions.SniperActions)
local Zone = require(ReplicatedStorage.Shared.ZonePlus)
local UIController
local FramesConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.FramesConstants)
local AutoController
local ShootController

local blockBuySniper = false

local sniperAreas

local SHOPKEEPER_ANIMATION_ID = "rbxassetid://114949638925378"

-- TemplateController
local GunsController = Knit.CreateController({
	Name = "GunsController",
})

--|| Local Functions ||--

function GunsController:EquipGun(id: number)
	if ShootController.IsShooting then
		NotificationController:Notify({
			tag = "Guns",
			text = "You can't change rifle when shooting.",
			type = "ERROR",
		})

		return
	end

	if AutoController.IsAutoWinning or AutoController.BlockAutoWin then
		NotificationController:Notify({
			tag = "Guns",
			text = "You can't change rifle when auto winning.",
			type = "ERROR",
		})

		return
	end

	if AutoController.IsAutoTraining or AutoController.BlockAutoTrain then
		NotificationController:Notify({
			tag = "Guns",
			text = "You can't change rifle when auto training.",
			type = "ERROR",
		})

		return
	end

	return GunsService:Equip(id):andThen(function(result)
		if result.type == "SUCCESS" then
			Store:dispatch(SniperActions.setSniper(id))
		end
		NotificationController:Notify({
			tag = "Guns",
			text = result.text,
			type = result.type,
		})
		return result
	end)
end

function GunsController:BuyGun(id: number)
	if blockBuySniper then
		NotificationController:Notify({
			tag = "Guns",
			text = "Please wait while your purchase is being processed",
			type = "ERROR",
		})
		return
	end

	blockBuySniper = true

	return GunsService:Buy(id):andThen(function(result)
		if result.type == "SUCCESS" then
			Store:dispatch(SniperActions.setSniper(id))
		end
		NotificationController:Notify({
			tag = "Guns",
			text = result.text,
			type = result.type,
		})

		blockBuySniper = false

		return result
	end)
end

function GunsController:GetNameFromCurrentGun()
	return GunsService:GetNameFromCurrentGun():andThen(function(result)
		return result
	end)
end

--|| Functions ||--

function GunsController:KnitStart()
	local DataCacheController = Knit.GetController("DataCacheController")
	self.Template = DataCacheController:GetFile("Template")

	NotificationController = Knit.GetController("NotificationController")
	UIController = Knit.GetController("UIController")
	AutoController = Knit.GetController("AutoController")
	ShootController = Knit.GetController("ShootController")

	GunsService = Knit.GetService("GunsService")

	task.delay(3, function()
		sniperAreas = CollectionService:GetTagged("MemeGunsArea")

		for _, sniperArea in pairs(sniperAreas) do
			-- local shopKeeper = sniperArea.Parent.Model.Shopkeeper
			-- local humanoid = shopKeeper:FindFirstChild("Humanoid")
			-- local animation = Instance.new("Animation")
			-- animation.Name = "ShopkeeperAnimation"
			-- animation.AnimationId = SHOPKEEPER_ANIMATION_ID
			-- animation.Parent = shopKeeper

			-- local shopkeeperAnimationTrack = humanoid:LoadAnimation(animation)
			-- shopkeeperAnimationTrack.Priority = Enum.AnimationPriority.Idle
			-- shopkeeperAnimationTrack:Play()

			local zone = Zone.new(sniperArea)
			zone:setDetection("Centre")

			-- Handle player entering the zone
			zone.playerEntered:Connect(function(player)
				if player == Players.LocalPlayer then
					warn("detected")
					UIController:ShowFrame({ frame = FramesConstants.Sniper })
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
end

return GunsController
