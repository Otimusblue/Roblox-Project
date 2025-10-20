--[=[
	Owner: JustStop__
	Version: v0.0.1
	Contact owner if any question, concern or feedback
]=]

-- Game Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local GetTableLength = require(Helpers.GetTableLength)

-- Services
local DataCacheService = nil
local DataService = nil

-- PetsService
local PetsService = Knit.CreateService({
	Name = "PetsService",

	Pets = {},
	Template = {},

	Client = {
		PetsUpdated = Knit.CreateSignal(),
		PlayerPetsUpdated = Knit.CreateSignal(),
	},
})

--|| Client Functions ||--
function PetsService.Client:EquipPet(player: Player, params: table, fromEquipBest: boolean?)
	return self.Server:EquipPet(player, params, fromEquipBest)
end

function PetsService.Client:UnequipPet(player: Player, params: table, fromEquipBest: boolean?)
	return self.Server:UnequipPet(player, params, fromEquipBest)
end

function PetsService.Client:DeletePet(player: Player, id: number)
	return self.Server:DeletePet(player, id)
end

function PetsService.Client:EquipBest(player: Player)
	return self.Server:EquipBest(player)
end

function PetsService.Client:GetPets(player: Player, requestedPlayer: Player)
	return self.Server:GetPets(player, requestedPlayer)
end

--|| Functions ||--

-- Add a new pet to the player's inventory
function PetsService:AddPet(player: Player, name: string)
	if player == nil or name == nil then
		return
	end

	local petData = self.Pets[name]
	if petData == nil then
		return { text = self.Template.Messages.Notifications.Pet_Not_Exists(name), type = "ERROR" }
	end

	local data = DataService:GetData(player)
	if not data then
		return warn("[PETS SERVICE] Player has no data: " .. player.Name)
	end

	if GetTableLength(data.Inventory.Pets) >= data.Inventory.Storage.Stored then
		return {
			text = self.Template.Messages.Notifications.Max_Pet_Stored(data.Inventory.Storage.Stored),
			type = "ERROR",
		}
	end

	data.Inventory.Pets[tostring(data.Inventory.Last_Stored_Pet_Id)] = petData
	data.Inventory.Last_Stored_Pet_Id += 1

	self.Client.PetsUpdated:Fire(player, { pets = data.Inventory.Pets, equippedPets = data.Inventory.EquippedPets })
	self.Client.PlayerPetsUpdated:FireAll(player, data.Inventory.EquippedPets)

	-- task.delay(1, function()
	-- 	self:EquipBest(player)
	-- end)
	return true
end

-- Delete a pet from the player's inventory
function PetsService:DeletePet(player: Player, id: number)
	if player == nil or id == nil then
		return
	end

	local data = DataService:GetData(player)
	if not data then
		return warn("[PETS SERVICE] Player has no data: " .. player.Name)
	end

	local pet = data.Inventory.Pets[tostring(id)]
	if pet == nil then
		return
	end

	data.Inventory.Pets[tostring(id)] = nil
	data.Inventory.EquippedPets[tostring(id)] = nil

	self.Client.PetsUpdated:Fire(player, { pets = data.Inventory.Pets, equippedPets = data.Inventory.EquippedPets })
	self.Client.PlayerPetsUpdated:FireAll(player, data.Inventory.EquippedPets)

	return { text = self.Template.Messages.Notifications.Pet_Deleted(pet.Name), type = "SUCCESS" }
end

function PetsService:EquipPet(player: Player, params: table, fromEquipBests: boolean?)
	local petData = self.Pets[params.name]
	if petData == nil then
		return { text = self.Template.Messages.Notifications.Pet_Not_Exists(params.name), type = "ERROR" }
	end

	local data = DataService:GetData(player)
	if not data then
		return warn("[PETS SERVICE] Player has no data: " .. player.Name)
	end

	if data.Inventory.Pets[tostring(params.id)] == nil then
		return { text = self.Template.Messages.Notifications.Pet_Not_Yours(params.name), type = "ERROR" }
	end
	if GetTableLength(data.Inventory.EquippedPets) >= data.Inventory.Storage.Equipped then
		return {
			text = self.Template.Messages.Notifications.Max_Pet_Equipped(data.Inventory.Storage.Equipped),
			type = "ERROR",
		}
	end

	data.Inventory.EquippedPets[tostring(params.id)] = petData

	self.Client.PetsUpdated:Fire(player, { pets = data.Inventory.Pets, equippedPets = data.Inventory.EquippedPets })
	self.Client.PlayerPetsUpdated:FireAll(player, data.Inventory.EquippedPets)

	if not fromEquipBests then
		return {
			text = self.Template.Messages.Notifications.Pet_Equipped(data.Inventory.Pets[tostring(params.id)].Name),
			type = "SUCCESS",
		}
	end

	return {}
end

function PetsService:UnequipPet(player: Player, params: table, fromEquipBests: boolean?)
	local petData = self.Pets[params.name]
	if petData == nil then
		return { text = self.Template.Messages.Notifications.Pet_Not_Exists(params.name), type = "ERROR" }
	end

	local data = DataService:GetData(player)
	if not data then
		return warn("[PETS SERVICE] Player has no data: " .. player.Name)
	end

	local Pet = data.Inventory.EquippedPets[tostring(params.id)]
	if not Pet then
		return { text = self.Template.Messages.Notifications.Pet_Not_Equipped(params.name), type = "ERROR" }
	end

	data.Inventory.EquippedPets[tostring(params.id)] = nil

	self.Client.PetsUpdated:Fire(player, { pets = data.Inventory.Pets, equippedPets = data.Inventory.EquippedPets })
	self.Client.PlayerPetsUpdated:FireAll(player, data.Inventory.EquippedPets)

	if not fromEquipBests then
		return { text = self.Template.Messages.Notifications.Pet_Unequipped(Pet.Name), type = "SUCCESS" }
	end

	return nil
end

function PetsService:EquipBest(player: Player)
	local data = DataService:GetData(player)
	if not data then
		return warn("[PETS SERVICE] Player has no data: " .. player.Name)
	end

	for id, _ in pairs(data.Inventory.Pets) do
		self:UnequipPet(player, { id = id, name = _.Name }, true)
	end

	for i = 1, data.Inventory.Storage.Equipped do
		local bestPet = {}
		local bestPower = 0

		for id, pet in pairs(data.Inventory.Pets) do
			if data.Inventory.EquippedPets[id] == nil then
				if self.Pets[pet.Name].Power > bestPower then
					bestPet = { id = id, name = pet.Name }
					bestPower = self.Pets[pet.Name].Power
				end
			end
		end

		if bestPet then
			self:EquipPet(player, bestPet, true)
		else
			break
		end
	end

	return {
		text = self.Template.Messages.Notifications.Pets_Best_Equipeed(data.Inventory.Storage.Equipped),
		type = "SUCCESS",
	}
end

function PetsService:GetPets(player: Player, requestedPlayer: Player)
	local data = DataService:GetData(requestedPlayer)
	if not data then
		return {}
	end

	return data.Inventory.EquippedPets
end

--|| Knit Lifecycle ||--
function PetsService:KnitInit()
	DataCacheService = Knit.GetService("DataCacheService")
	DataService = Knit.GetService("DataService")

	self.Pets = DataCacheService:GetFile("Pets")
	self.Template = DataCacheService:GetFile("Template")

	-- Add Rainbow Pets to the player for testing purposes
	-- local PetsTEST = require(ReplicatedStorage.Shared.Data.Images.Pets)
	-- local function characterAdded(player: Player, character: Instance) end

	-- local function playerAdded(player: Player)
	-- 	player.CharacterAdded:Connect(function(character)
	-- 		characterAdded(player, character)
	-- 	end)

	-- 	-- code playeradded

	-- 	for id, pet in pairs(PetsTEST) do
	-- 		if string.find(id, "Rainbow ") then
	-- 			self:AddPet(player, id)
	-- 		end
	-- 	end
	-- end

	-- Players.PlayerAdded:Connect(playerAdded)
	-- for _, player in pairs(Players:GetChildren()) do
	-- 	playerAdded(player)
	-- end

	print("[PETS SERVICE] Service loaded successfully.")
end

return PetsService
