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

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local FormatNumber = require(Helpers.Numbers.FormatNumber)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local Image = require(Components.Image)
local Text = require(Components.Text)
local AspectRatio = require(Components.AspectRatio)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")

-- UI
local UI = DataCacheController:GetFile("Images")

-- Row
return function(params: {})
    setmetatable(params, {
        __index = {
            name = "" :: string,
            currentValue = 0,
            nextValue = 0,
            pos = UDim2.fromScale(0.5, 0.5),
            size = UDim2.fromScale(0.5, 0.5)
        }
    })

    return Roact.createElement("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = params.pos,
        Size = params.size
    }, {
        CurrentIcon = Image({
            image = UI[params.name],
            backgroundTransparency = 1,
            position = UDim2.fromScale(0, 0.5),
            size = UDim2.fromScale(0.2, 0.9),
            children = { AspectRatio = AspectRatio({ ratio = 1 }) }
        }),

        CurrentText = Text({
            text = if type(params.currentValue) == "number" then FormatNumber(params.currentValue) else params.currentValue,
            backgroundTransparency = 1,
            color = Color3.fromRGB(255, 255, 255),
            position = UDim2.fromScale(0.2, 0.5),
            size = UDim2.fromScale(0.2, 0.6),
            stroke = 2,
        }),

        Arrow = Image({
            image = UI.Arrow_Up,
            backgroundTransparency = 1,
            position = UDim2.fromScale(0.5, 0.5),
            size = UDim2.fromScale(0.2, 0.7),
            rotation = 90,
            children = { AspectRatio = AspectRatio({ ratio = 1 }) }
        }),

        NextIcon = Image({
            image = UI[params.name],
            backgroundTransparency = 1,
            position = UDim2.fromScale(0.8, 0.5),
            size = UDim2.fromScale(0.2, 0.9),
            children = { AspectRatio = AspectRatio({ ratio = 1 }) }
        }),

        NextText = Text({
            text = if type(params.nextValue) == "number" then FormatNumber(params.nextValue) else params.nextValue,
            backgroundTransparency = 1,
            color = Color3.fromRGB(255, 255, 255),
            position = UDim2.fromScale(1, 0.5),
            size = UDim2.fromScale(0.2, 0.6),
            stroke = 2,
        }),
    })
end