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
local RoactHooks = require(ReplicatedStorage.Packages.hooks)
local RoduxHooks = require(ReplicatedStorage.Packages.roduxhooks)

-- Frames
local Frames = script.Parent.Frames
local Wheel = require(Frames.Wheel)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local White_Background = require(Components.Main.White_Background)
local AspectRatio = require(Components.AspectRatio)
local List = require(Components.List)

-- Constants
local FramesConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")

-- UI
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")

-- Spins
function Spins(_, hooks)
    local UIReducer = RoduxHooks.useSelector(hooks, function(state) return state.UIReducer end)

    return Roact.createElement("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1
    }, {
        Content = White_Background({
            title = "Wheel Of Fortune",
            size = UDim2.fromScale(1, 0.7),
            pos = UDim2.fromScale(0.5, 0.5),
            ratio = 1.7,
            condition = UIReducer.CurrentUI == FramesConstants.Spins,
            align = Enum.TextXAlignment.Left,
            hooks = hooks
        }, {
            Container = Roact.createElement("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.52),
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1
            }, {
                AspectRatio = AspectRatio({ ratio = 1.65 }),
                List = List({ fillDirection = Enum.FillDirection.Horizontal, horizontalAlignment = Enum.HorizontalAlignment.Center, verticalAlignment = Enum.VerticalAlignment.Center, padding = UDim.new(0.025, 0) }),

                FreeWheel = Wheel({ order = 1, type = "Free", hooks = hooks }),
                PremiumWheel = Wheel({ order = 2, type = "Premium", hooks = hooks }),
            }),
        })
    })
end

Spins = RoactHooks.new(Roact)(Spins)
return Spins