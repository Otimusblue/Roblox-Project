--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local StarterPlayer = game:GetService("StarterPlayer")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local RoduxHooks = require(ReplicatedStorage.Packages.roduxhooks)

-- Store
local Store = require(StarterPlayer.StarterPlayerScripts.Client.Rodux.Store)
local InventoryActions = require(StarterPlayer.StarterPlayerScripts.Client.Rodux.Actions.InventoryActions)

-- Inventory Components
local InventoryComponents = script.Parent.Parent.Components
local Item = require(InventoryComponents.Item)
local ScrollFrame = require(InventoryComponents.ScrollFrame)

-- Constants
local InventoryConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.InventoryConstants)

-- UI
local DataCacheController = Knit.GetController("DataCacheController")
local UI = DataCacheController:GetFile("Images")
local Items = DataCacheController:GetFile("Items")
local Template = DataCacheController:GetFile("Template")

return function(hooks)
    local InventoryReducer = RoduxHooks.useSelector(hooks, function(state) return state.InventoryReducer end)
    local BoostsReducer = RoduxHooks.useSelector(hooks, function(state) return state.BoostsReducer end)

    local Boosts = {}

    for id, Boost in pairs(BoostsReducer.Boosts) do
        if Boost.Number > 0 then
            local BoostItem = Item(InventoryReducer, {
                id = id,
                icon = UI[Boost.Name],
                name = Boost.Name:gsub("Money1", Template.Economy.Money1):gsub("Money2", Template.Economy.Money2):gsub("_", " "):gsub("Boost", ""),
                power = `x{Boost.Number}`,
                bg_color = Items[Boost.Name].Color,
                type = "Boost"
            })

            Boosts[id] = BoostItem
        end
    end

    return Roact.createElement("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.95, 0.95),
        Visible = InventoryReducer.Inventory == InventoryConstants.Boosts
    }, {
        ScrollFrame = ScrollFrame({ type = "Boosts", boosts = Boosts })
    })
end