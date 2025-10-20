--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local RoduxHooks = require(ReplicatedStorage.Packages.roduxhooks)

-- Constants
local SeasonConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.SeasonConstants)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local List = require(Components.List)

-- Frames
local Quest = require(script.Parent.Quest)

-- Quests
return function(hooks)
    local SeasonReducer = RoduxHooks.useSelector(hooks, function(state) return state.SeasonReducer end)
    local UIReducer = RoduxHooks.useSelector(hooks, function(state) return state.UIReducer end)

    local Quests = {}
    for id, Data in pairs(SeasonReducer.Quests) do
        Quests[id] = Quest({
            id = id,
            title = Data.Title,
            description = Data.Description,
            amount = Data.Amount,
            current = Data.Current,
            hooks = hooks
        })
    end

    return Roact.createElement("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.95, 0.8),
        BackgroundTransparency = 1,
        Visible = UIReducer.CurrentSeasonPassUI == SeasonConstants.Quests
    }, {
        List = List({ padding = UDim.new(0.02, 0), fillDirection = Enum.FillDirection.Horizontal, horizontalAlignment = Enum.HorizontalAlignment.Center, verticalAlignment = Enum.VerticalAlignment.Center }),
        Roact.createFragment(Quests)
    })
end