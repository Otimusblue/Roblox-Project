local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)

local DataService = Knit.GetService("DataService")
local AurasService = Knit.GetService("AurasService")

return table.freeze({
	[3393044693] = {
		["Name"] = "Aura - Skip 1",
		["BeforeCheck"] = function(self, userId)
			local Player = Players:GetPlayerByUserId(userId)
			local data = DataService:GetData(Player)
			local Template = require(script.Parent.Parent.Parent.Template.Auras)

			local totalAuras = 0
			for _, aura in pairs(Template) do
				if aura.VIP then
					continue
				else
					totalAuras += 1
				end
			end

			-- Vérifier si le joueur a déjà toutes les auras
			if #data.Auras.Unlocked == totalAuras then
				return { status = false, message = "You've already unlocked all non-VIP auras." }
			end

			return { status = true, message = "" }
		end,
		["Purchased"] = function(self, userId)
			local Player = Players:GetPlayerByUserId(userId)
			local data = DataService:GetData(Player)
			
			-- From Products Directory to Auras.lua in Template Folder
			local Template = require(script.Parent.Parent.Parent.Template.Auras)

			-- Trouver le dernier ID non-VIP débloqué
			local lastRedeemed = 0
			for _, ID in data.Auras.Unlocked do
				if ID > lastRedeemed and not Template[ID].VIP then
					lastRedeemed = ID
				end
			end

			-- Trouver le prochain ID non-VIP disponible
			local nextId = lastRedeemed + 1
			while Template[nextId] do
				if not Template[nextId].VIP then
					break
				end
				nextId += 1
			end

			AurasService:Buy(Player, nextId, true)
		end,
	},
})
