-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local CollectionService = game:GetService("CollectionService")

-- Knit packages
local Packages = ReplicatedStorage.Packages
local Knit = require(Packages.Knit)
local VFX = require(ReplicatedStorage.Packages.VFX)
local AurasService
local DataService
local Store = require(StarterPlayer.StarterPlayerScripts.Client.Rodux.Store)
local Actions = StarterPlayer.StarterPlayerScripts.Client.Rodux.Actions
local AuraActions = require(Actions.AuraActions)
local Zone = require(ReplicatedStorage.Shared.ZonePlus)

-- Controllers
local NotificationController
local UIController

-- Constants
local FramesConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

local blockBuyAura = false

local AurasFolder = ReplicatedStorage.Assets.Auras

local auraAreas

-- TemplateController
local AurasController = Knit.CreateController({
	Name = "AurasController",
})

--|| Local Functions ||--

function AurasController:PlayAura(auraName, index)
	local auraFolder = AurasFolder:FindFirstChild(auraName)

	if auraFolder then
		VFX:PlayServerAura(auraFolder, Players.LocalPlayer.Character)
			:andThen(function()
				Store:dispatch(AuraActions.setAura(index))
			end)
			:catch(warn)
	end
end

function AurasController:PlayServer(auraName, index)
	local auraFolder = AurasFolder:FindFirstChild(auraName)
	if auraFolder then
		AurasService:Equip(index)
			:andThen(function(result)
				if result.type == "SUCCESS" then
					VFX:PlayServerAura(auraFolder, Players.LocalPlayer.Character)
				end
			end)
			:catch(warn)
	end
end

function AurasController:DestroyAura()
	AurasService:Equip(0)
		:andThen(function(result)
			if result.type == "SUCCESS" then
				VFX:DestroyServerAura()
			end
		end)
		:catch(warn)
end

function AurasController:BuyAura(id: number)
	print("aura window")

	if blockBuyAura then
		NotificationController:Notify({
			tag = "Aura",
			text = "Please wait while your purchase is being processed",
			type = "ERROR",
		})
		return
	end

	blockBuyAura = true

	return AurasService:Buy(id):andThen(function(result)
		if result.type == "SUCCESS" then
			local auraFolder = AurasFolder:FindFirstChild(self.Template.Auras[id].Name)
			if auraFolder then
				VFX:PlayServerAura(auraFolder, Players.LocalPlayer.Character)
			end
			blockBuyAura = false
		else
			NotificationController:Notify({
				tag = "Aura",
				text = result.text,
				type = result.type,
			})
			blockBuyAura = false
		end
		return result
	end)
end

function AurasController:UpdateMoveSpeed()
	return AurasService:GetPlayerSpeedFromCurrentAura():andThen(function(moveSpeed)
		local character = Players.LocalPlayer.Character
		local humanoid = character:FindFirstChild("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = moveSpeed
		end
	end)
end

function AurasController:SyncAura()
	DataService:GetData(Players.LocalPlayer):andThen(function(playerData)
		if playerData.Auras.Current > 0 then
			local auraName = self.Template.Auras[playerData.Auras.Current].Name
			self:PlayServer(auraName, playerData.Auras.Current)
		end
	end)
end

--|| Functions ||--

function AurasController:KnitStart()
	local DataCacheController = Knit.GetController("DataCacheController")
	self.Template = DataCacheController:GetFile("Template")

	NotificationController = Knit.GetController("NotificationController")

	UIController = Knit.GetController("UIController")

	DataService = Knit.GetService("DataService")

	AurasService = Knit.GetService("AurasService")
	AurasService.AurasUpdated:Connect(function(auraData)
		self:UpdateMoveSpeed()

		if auraData.Current ~= 0 then
			local auraFolder = AurasFolder:FindFirstChild(self.Template.Auras[auraData.Current].Name)
			if auraFolder then
				VFX:PlayServerAura(auraFolder, Players.LocalPlayer.Character)
			end
		end
	end)

	local _, Data = DataService:GetData(Players.LocalPlayer):await()
	task.wait(1)
	if Data.Auras.Current > 0 then
		local auraName = self.Template.Auras[Data.Auras.Current].Name
		self:PlayServer(auraName, Data.Auras.Current)
	end

	Players.LocalPlayer.CharacterAdded:Connect(function()
		self:SyncAura()
	end)

	task.delay(3, function()
		auraAreas = CollectionService:GetTagged("AuraArea")

		for _, auraArea in pairs(auraAreas) do
			local zone = Zone.new(auraArea)
			zone:setDetection("Centre")

			-- Handle player entering the zone
			zone.playerEntered:Connect(function(player)
				if player == Players.LocalPlayer then
					UIController:ShowFrame({ frame = FramesConstants.Aura })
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

	-- Optionnel : Écouter les changements d'état des VFX
end

return AurasController
