--[=[
	Owner: JustStop__
	Version: 0.0.1
	Contact owner if any question, concern or feedback
]=]

-- Game Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Rodux = require(ReplicatedStorage.Packages.rodux)

local BossFightActions = {
    setCurrentHealth = Rodux.makeActionCreator("setCurrentHealth", function(value)
        return { value = value }
    end),

    setInitialHealth = Rodux.makeActionCreator("setInitialHealth", function(value)
        return { value = value }
    end),
}

return BossFightActions