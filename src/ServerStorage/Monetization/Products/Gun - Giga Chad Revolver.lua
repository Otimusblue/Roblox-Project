local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
--local DataCacheController = Knit.GetController("DataCacheController")
local DataService = Knit.GetService("DataService")
local GunsService = Knit.GetService("GunsService")

return table.freeze({
	[3399002161] = {
		["Name"] = "Gun - Giga Chad Revolver",
		["BeforeCheck"] = function(self, userId)
			local Player = Players:GetPlayerByUserId(userId)
			local data = DataService:GetData(Player)

			-- Vérifier si le joueur a déjà l'aura VIP
			for _, id in data.Snipers.Unlocked do
				if id == 62 then -- ID de votre Nature Aura (VIP)
					return { status = false, message = "You already own this Gun." }
				end
			end

			return { status = true, message = "" }
		end,
		["Purchased"] = function(self, userId)
			local Player = Players:GetPlayerByUserId(userId)
			-- Donner l'aura VIP (Nature)
			GunsService:Buy(Player, 62, true) -- ID 1 = Nature Aura
		end,
	},
})
