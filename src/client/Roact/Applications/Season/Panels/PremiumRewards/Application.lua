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

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local FindValue = require(Helpers.Table.FindValue)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local Grid = require(Components.Grid)

-- Frames
local Item = require(script.Parent.Parent.Components.Item)

-- PremiumRewards
return function(hooks)
    local SeasonReducer = RoduxHooks.useSelector(hooks, function(state) return state.SeasonReducer end)
    local MonetizationReducer = RoduxHooks.useSelector(hooks, function(state) return state.MonetizationReducer end)
    local UIReducer = RoduxHooks.useSelector(hooks, function(state) return state.UIReducer end)
    local Items = {}
    for id, Data in SeasonReducer.Premium_Rewards do
        Items[id] = Item({
            id = id,
            title = Data.Title,
            image = Data.Image,
            locked = if SeasonReducer.Season then id > SeasonReducer.Season or not FindValue(MonetizationReducer.Gamepasses, "Season Pass - Premium") else false,
            premium = if MonetizationReducer.Gamepasses then  FindValue(MonetizationReducer.Gamepasses, "Season Pass - Premium") else false,
            claimed = if SeasonReducer.Claimed_Premium_Rewards then FindValue(SeasonReducer.Claimed_Premium_Rewards, id) else false,
            type = "Premium",
            hooks = hooks
        })
    end

    return Roact.createElement("ScrollingFrame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.95, 0.8),
        BackgroundTransparency = 1,
        Visible = UIReducer.CurrentSeasonPassUI == SeasonConstants.PremiumRewards,
        ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollBarImageTransparency = 0.32,
        ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
        ScrollBarThickness = 7,
        ClipsDescendants = true,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 1.3, 0)
    }, {
        Grid = Grid({ cellPadding = UDim2.new(0.01, 0.02), cellSize = UDim2.fromScale(0.23, 0.47), fillDirection = Enum.FillDirection.Horizontal, horizontalAlignment = Enum.HorizontalAlignment.Left, verticalAlignment = Enum.VerticalAlignment.Top }),
        Roact.createFragment(Items)
    })
end