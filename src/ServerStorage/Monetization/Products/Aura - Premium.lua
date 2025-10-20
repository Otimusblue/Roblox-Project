local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
--local DataCacheController = Knit.GetController("DataCacheController")
local DataService = Knit.GetService("DataService")
local AurasService = Knit.GetService("AurasService")

return table.freeze({
	[3393020063] = {
		["Name"] = "Aura - Premium",
		["BeforeCheck"] = function(self, userId)
			local Player = Players:GetPlayerByUserId(userId)
			local data = DataService:GetData(Player)

			-- Vérifier si le joueur a déjà l'aura VIP
			for _, id in data.Auras.Unlocked do
				if id == 1 then -- ID de votre Nature Aura (VIP)
					return { status = false, message = "You already owned this aura." }
				end
			end

			return { status = true, message = "" }
		end,
		["Purchased"] = function(self, userId)
			local Player = Players:GetPlayerByUserId(userId)
			-- Donner l'aura VIP (Nature)
			AurasService:Buy(Player, 1, true) -- ID 1 = Nature Aura
		end,
	},
})
