--[=[
	Owner: JustStop__
	Version: 0.0.1
	Contact owner if any question, concern or feedback
]=]

-- Game Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Rodux = require(ReplicatedStorage.Packages.rodux)

-- BossFightReducer
local BossFightReducer = Rodux.createReducer({
    CurrentHealth = 0,
    InitialHealth = 0,
}, {
    setCurrentHealth = function(state, action)
        local newState = table.clone(state)
        newState.CurrentHealth = action.value
        return newState
    end,

    setInitialHealth = function(state, action)
        local newState = table.clone(state)
        newState.InitialHealth = action.value
        return newState
    end,
})

return BossFightReducer