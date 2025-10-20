--[=[
	Owner: JustStop__
	Version: 0.0.1
	Contact owner if any question, concern or feedback
]=]

-- Game Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Rodux = require(ReplicatedStorage.Packages.rodux)

-- TrailReducer
local AuraReducer = Rodux.createReducer({
    Auras = {},
    CurrentAura = 0
}, {
    setAuras = function(state, action)
        local newState = table.clone(state)
        newState.Auras = action.value
        return newState
    end,

    setAura = function(state, action)
        local newState = table.clone(state)
        newState.CurrentAura = action.value
        return newState
    end
})

return AuraReducer