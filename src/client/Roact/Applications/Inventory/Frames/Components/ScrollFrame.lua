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

-- Helpers
local GetTableLength = require(ReplicatedStorage.Shared.Helpers.GetTableLength)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local Text = require(Components.Text)
local Grid = require(Components.Grid)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local UIController = Knit.GetController("UIController")

-- UI
local UI = DataCacheController:GetFile("Images")

return function(params: table)
    setmetatable(params, {
        __index = {
            type = "Pets" :: string,
            equippedPets = {} :: table,
            pets = {} :: table,
            fruits = {} :: table,
            boosts = {} :: table
        }
    })

    return Roact.createElement("ScrollingFrame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0.495, 0.479),
        Size = UDim2.fromScale(0.941, 0.675),
        ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollBarImageTransparency = 0.32,
        ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
        ScrollBarThickness = 7,
        ClipsDescendants = true,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 7, 0)
    }, {
        Container = Roact.createElement("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(0.95, 0.95),
        }, {
            Grid = Grid({ cellPadding = UDim2.fromScale(-0.005, 0.025), cellSize = UDim2.fromScale(0.2, 0.32), fillDirection = Enum.FillDirection.Horizontal, horizontalAlignment = Enum.HorizontalAlignment.Left, verticalAlignment = Enum.VerticalAlignment.Top }),
            
            Roact.createFragment(params.equippedPets),
            Roact.createFragment(params.pets),
            Roact.createFragment(params.fruits),
            Roact.createFragment(params.boosts)
        }),

        NoPets = Text({ text = "You have nothing to show here yet ):", transparency = 0.88, position = UDim2.fromScale(0.5, 0.5), size = UDim2.fromScale(0.806, 0.26), rotation = -15, visible = (params.type == "Pets" and GetTableLength(params.equippedPets) == 0 and GetTableLength(params.pets) == 0) or (params.type == "Fruits" and GetTableLength(params.fruits) == 0) or (params.type == "Boosts" and GetTableLength(params.boosts) == 0), index = 2 })
    })
end