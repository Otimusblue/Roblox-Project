local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local VFX = require(ReplicatedStorage.Packages.VFX)
local FunnelsModule = require(ReplicatedStorage.Packages.funnelsModule)

local DataService = nil
local DataCacheService = nil


local AurasService = Knit.CreateService({
	Name = "AurasService",
	Client = {
		AurasUpdated = Knit.CreateSignal(),
	},

	Template = {} :: table,
})

local DEFAULT_WALK_SPEED = game.StarterPlayer.CharacterWalkSpeed

function AurasService.Client:Buy(player: Player, id: number)
	return self.Server:Buy(player, id)
end

function AurasService.Client:Equip(player: Player, id: number)
	return self.Server:Equip(player, id)
end

function AurasService:Buy(player: Player, id: number, bypassPrice: boolean?)
	local data = DataService:GetData(player)
	if data == nil then
		return warn("[AURA SERVICE] Player has no data: " .. player.Name)
	end

	local aura = self.Template.Auras[id]
	if aura == nil then
		return { text = "This aura doesn't exist", type = "ERROR" }
	end

	local price = aura.Price

	if data.Wins < price and not bypassPrice then
		return { text = "Not enough money", type = "ERROR" }
	end

	if not bypassPrice then
		FunnelsModule:LogIGPEconomyEvent(player, "Wins", price, data.Wins - price, aura.Name)
		DataService:ChangeValue(player, "Wins", -price, true)
	end

	table.insert(data.Auras.Unlocked, id)
	data.Auras.Current = id
	self:Equip(player, id)
	self.Client.AurasUpdated:Fire(player, {
		Unlocked = data.Auras.Unlocked,
		Current = data.Auras.Current,
	})

	return { text = `Successfully bought ${aura.DisplayName} aura!`, type = "SUCCESS" }
end

function AurasService:Equip(player: Player, id: number)
	local data = DataService:GetData(player)
	if data == nil then
		return warn("[AURA SERVICE] Player has no data: " .. player.Name)
	end

	local aura

	if id ~= 0 then
		aura = self.Template.Auras[id]
		if aura == nil then
			return { text = "This aura doesn't exist", type = "ERROR" }
		end

		if not table.find(data.Auras.Unlocked, id) then
			return { text = "You don't own this aura", type = "ERROR" }
		end
	end

	data.Auras.Current = id

	-- Forcer la sauvegarde
	--[[if DataService.SaveData then
		DataService:SaveData(player)
	end]]

	self.Client.AurasUpdated:Fire(player, {
		Unlocked = data.Auras.Unlocked,
		Current = data.Auras.Current,
	})

	return {
		text = if data.Auras.Current == 0
			then `Unequipped aura`
			else `Equipped ${aura.DisplayName} aura`,
		type = "SUCCESS",
	}
end

function AurasService.Client:GetPlayerSpeedFromCurrentAura(player: Player)
	return self.Server:GetPlayerSpeedFromCurrentAura(player)
end

--|| Functions ||--

function AurasService:GetPlayerSpeedFromCurrentAura(player: Player)
	local data = DataService:GetData(player)
	local aura = self.Template.Auras[data.Auras.Current]

	if aura == nil then
		return DEFAULT_WALK_SPEED
	end

	return DEFAULT_WALK_SPEED * aura.Speed
end

function AurasService:KnitInit()
	DataCacheService = Knit.GetService("DataCacheService")
	DataService = Knit.GetService("DataService")
	self.Template = DataCacheService:GetFile("Template")

	-- Réinitialiser l'aura au spawn du joueur

	print("[AURA SERVICE] Service successfully loaded.")
end

return AurasService
