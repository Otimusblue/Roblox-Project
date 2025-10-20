--[=[
	Owner: JustStop__
	Version: 0.0.1
	Contact owner if any question, concern or feedback
]=]

-- Game Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Rodux = require(ReplicatedStorage.Packages.rodux)

local AuraActions = {
	setAuras = Rodux.makeActionCreator("setAuras", function(value)
		return { value = value }
	end),

	setAura = Rodux.makeActionCreator("setAura", function(value)
		return { value = value }
	end),
}

return AuraActions
