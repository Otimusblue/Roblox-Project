--[=[
	Owner: JustStop__
	Version: 0.0.1
	Contact owner if any question, concern or feedback
]=]

-- Game Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Rodux = require(ReplicatedStorage.Packages.rodux)

-- SeasonReducer
local SeasonReducer = Rodux.createReducer({
    Season = 0 :: number,

    Rewards = {},
    Premium_Rewards = {},

    Claimed_Rewards = {},
    Claimed_Premium_Rewards = {},

    Quests = {}
}, {
    setSeason = function(state, action)
        local newState = table.clone(state)
        newState.Season = action.value
        return newState
    end,

    setFreeRewards = function(state, action)
        local newState = table.clone(state)
        newState.Rewards = action.value
        return newState
    end,

    setPremiumRewards = function(state, action)
        local newState = table.clone(state)
        newState.Premium_Rewards = action.value
        return newState
    end,

    setClaimedRewards = function(state, action)
        local newState = table.clone(state)
        newState.Claimed_Rewards = action.value
        return newState
    end,

    setClaimedPremiumRewards = function(state, action)
        local newState = table.clone(state)
        newState.Claimed_Premium_Rewards = action.value
        return newState
    end,

    setSeasonQuests = function(state, action)
        local newState = table.clone(state)
        newState.Quests = action.value
        return newState
    end
})

return SeasonReducer