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

-- Services
local InventoryService = Knit.GetService("InventoryService")

-- Constants
local InventoryConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.InventoryConstants)

-- UI
local DataCacheController = Knit.GetController("DataCacheController")
local UI = DataCacheController:GetFile("Images")
local Items = DataCacheController:GetFile("Items")

return function(hooks)
    local InventoryReducer = RoduxHooks.useSelector(hooks, function(state) return state.InventoryReducer end)
    local FruitsReducer = RoduxHooks.useSelector(hooks, function(state) return state.FruitsReducer end)

    local Fruits = {}

    for id, Fruit in pairs(FruitsReducer.Fruits) do
        if Fruit.Number > 0 then
            local FruitItem = Item(InventoryReducer, {
                id = id,
                icon = UI[Fruit.Name],
                name = Fruit.Name,
                power = `x{Fruit.Number}`,
                bg_color = Items[Fruit.Name].Color,
                type = "Fruit",
                hover = Items[Fruit.Name].Description
            })

            Fruits[id] = FruitItem
        end
    end

    return Roact.createElement("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.95, 0.95),
        Visible = InventoryReducer.Inventory == InventoryConstants.Fruits
    }, {
        ScrollFrame = ScrollFrame({ type = "Fruits", fruits = Fruits })
    })
end