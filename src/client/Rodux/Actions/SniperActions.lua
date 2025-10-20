--[=[
	Owner: JustStop__
	Version: 0.0.1
	Contact owner if any question, concern or feedback
]=]

-- Game Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Rodux = require(ReplicatedStorage.Packages.rodux)

local SniperActions = {
	setSnipers = Rodux.makeActionCreator("setSnipers", function(value)
		return { value = value }
	end),

	setSniper = Rodux.makeActionCreator("setSniper", function(value)
		return { value = value }
	end),
}

return SniperActions
