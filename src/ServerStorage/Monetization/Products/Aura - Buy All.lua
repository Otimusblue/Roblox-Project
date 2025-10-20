local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
--local DataCacheController = Knit.GetController("DataCacheController")
local DataService = Knit.GetService("DataService")
local AurasService = Knit.GetService("AurasService")

return table.freeze({
	[3393019768] = {
		["Name"] = "Aura - Buy All",
		["BeforeCheck"] = function(self, userId)
			local Player = Players:GetPlayerByUserId(userId)
			local data = DataService:GetData(Player)
			local Template = require(script.Parent.Parent.Parent.Template.Auras)

			-- Compter le nombre total d'auras non-VIP
			local totalNonVIPAuras = 0
			local unlockedNonVIPAuras = 0

			for id, aura in pairs(Template) do
				if not aura.VIP then
					totalNonVIPAuras += 1
					if table.find(data.Auras.Unlocked, id) then
						unlockedNonVIPAuras += 1
					end
				end
			end

			-- Vérifier si le joueur a déjà toutes les auras non-VIP
			if unlockedNonVIPAuras >= totalNonVIPAuras then
				return { status = false, message = "You've already unlocked all non-VIP auras." }
			end

			return { status = true, message = "" }
		end,

		["Purchased"] = function(self, userId)
			local Player = Players:GetPlayerByUserId(userId)
			local Template = require(script.Parent.Parent.Parent.Template.Auras)

			-- Donner toutes les auras non-VIP
			for id, aura in pairs(Template) do
				if not aura.VIP then
					AurasService:Buy(Player, id, true)
				end
			end
		end,
	},
})
