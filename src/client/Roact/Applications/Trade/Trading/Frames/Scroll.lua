--[=[
	Owner: JustStop__
	Version: v0.0.1
	Contact owner if any question, concern or feedback
]=]

-- Game Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

-- Packages
local Roact = require(ReplicatedStorage.Packages.roact)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local Grid = require(Components.Grid)

-- Scroll
return function(params: table)
    setmetatable(params, {
        __index = {
            pets = {} :: table,
            pos = UDim2.fromScale(0.244, 0.479)
        }
    })

    return Roact.createElement("ScrollingFrame", {
        AnchorPoint =  Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = params.pos,
        Size = UDim2.fromScale(0.441, 0.675),
        ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollBarImageTransparency = 0.32,
        ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
        ScrollBarThickness = 4,
        ClipsDescendants = true,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 10.7, 0),
    }, {
        Container = Roact.createElement("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(0.95, 0.95),
            BackgroundTransparency = 1,
        }, {
            Grid = Grid({ cellPadding = UDim2.fromScale(0.01, 0), cellSize  = UDim2.fromScale(0.32, 0.33), fillDirection = Enum.FillDirection.Horizontal, fillDirectionMaxCells = 0, horizontalAlignment = Enum.HorizontalAlignment.Left, verticalAlignment = Enum.VerticalAlignment.Top }),

            Roact.createFragment(params.pets)
        }),
    })
end