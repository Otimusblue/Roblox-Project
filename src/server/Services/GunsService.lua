local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local FunnelsModule = require(ReplicatedStorage.Packages.funnelsModule)

local DataService = nil
local DataCacheService = nil
local PowerService = nil
local GunWeldService = nil

local GunsService = Knit.CreateService({
	Name = "GunsService",
	Client = {
		GunsUpdated = Knit.CreateSignal(),
	},

	Template = {} :: table,
})

function GunsService.Client:Buy(player: Player, id: number)
	return self.Server:Buy(player, id)
end

function GunsService.Client:Equip(player: Player, id: number)
	return self.Server:Equip(player, id)
end

function GunsService.Client:GetNameFromCurrentGun(player: Player)
	return self.Server:GetNameFromCurrentGun(player)
end

function GunsService.Client:GetPowerMultiplierFromCurrentGun(player: Player)
	return self.Server:GetPowerMultiplierFromCurrentGun(player)
end

--|| Server Functions ||--

function GunsService:Buy(player: Player, id: number, bypassPrice: boolean?)
	local data = DataService:GetData(player)
	if data == nil then
		return warn("[SNIPERS SERVICE] Player has no data: " .. player.Name)
	end

	local Gun = self.Template.Guns[id]
	if Gun == nil then
		return { text = "This sniper doesn't exist", type = "ERROR" }
	end

	local price = Gun.Price

	if data.Money2 < price and not bypassPrice then
		return { text = "Not enough Power!", type = "ERROR" }
	end

	if not bypassPrice then
		FunnelsModule:LogIGPEconomyEvent(player, "Money2", price, data.Money2 - price, Gun.Name)
		PowerService:ChangeValue(player, -price, true)
	end

	table.insert(data.Snipers.Unlocked, id)
	data.Snipers.Current = id
	self:Equip(player, id)
	self.Client.GunsUpdated:Fire(player, {
		Unlocked = data.Snipers.Unlocked,
		Current = data.Snipers.Current,
	})

	return { text = `Successfully bought {Gun.DisplayName}!`, type = "SUCCESS" }
end

function GunsService:Equip(player: Player, id: number)
	local data = DataService:GetData(player)
	if data == nil then
		return warn("[SNIPERS SERVICE] Player has no data: " .. player.Name)
	end

	local gun = self.Template.Guns[id]
	if gun == nil then
		return { text = "This sniper doesn't exist", type = "ERROR" }
	end

	if not table.find(data.Snipers.Unlocked, id) then
		return { text = "You don't own this sniper", type = "ERROR" }
	end

	data.Snipers.Current = id

	local sniperName = self:GetNameFromCurrentGun(player)
	GunWeldService:ReplaceRifle(player, sniperName)

	-- Force save
	--[[if DataService.SaveData then
		DataService:SaveData(player)
	end]]

	self.Client.GunsUpdated:Fire(player, {
		Unlocked = data.Snipers.Unlocked,
		Current = data.Snipers.Current,
	})

	return {
		text = if data.Snipers.Current == 0
			then `Unequipped {gun.DisplayName}`
			else `Equipped {gun.DisplayName}`,
		type = "SUCCESS",
	}
end

function GunsService:GetPowerMultiplierFromCurrentGun(player: Player)
	local data = DataService:GetData(player)
	local sniper = self.Template.Guns[data.Snipers.Current]

	if sniper == nil then
		return 1
	end

	return sniper.Multiplier
end

function GunsService:GetNameFromCurrentGun(player: Player)
	local data = DataService:GetData(player)
	local gun = self.Template.Guns[data.Snipers.Current]

	if gun == nil then
		return "NoobPistol"
	end

	return gun.Name
end

--|| Knit Lifecycle ||--
function GunsService:KnitInit()
	DataCacheService = Knit.GetService("DataCacheService")
	DataService = Knit.GetService("DataService")
	self.Template = DataCacheService:GetFile("Template")

	PowerService = Knit.GetService("PowerService")
	GunWeldService = Knit.GetService("GunWeldService")

	print("[Guns SERVICE] Service successfully loaded.")
end

return GunsService
