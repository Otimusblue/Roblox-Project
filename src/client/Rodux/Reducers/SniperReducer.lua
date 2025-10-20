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
local SniperReducer = Rodux.createReducer({
    Snipers = {},
    CurrentSniper = 0
}, {
    setSnipers = function(state, action)
        local newState = table.clone(state)
        newState.Snipers = action.value
        return newState
    end,

    setSniper = function(state, action)
        local newState = table.clone(state)
        newState.CurrentSniper = action.value
        return newState
    end
})

return SniperReducer