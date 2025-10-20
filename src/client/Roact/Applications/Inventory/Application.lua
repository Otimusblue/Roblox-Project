--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local StarterPlayerScripts = game:GetService("StarterPlayer").StarterPlayerScripts
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local RoactHooks = require(ReplicatedStorage.Packages.hooks)
local RoduxHooks = require(ReplicatedStorage.Packages.roduxhooks)

-- Components
local Components = StarterPlayerScripts.Client.Roact.Components
local White_Background = require(Components.Main.White_Background)
local Text = require(Components.Text)

-- Constants
local FramesConstants = require(StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

-- Frames
local Frames = script.Parent.Frames
local LeftPanel = require(Frames.LeftPanel.LeftPanel)
local Pets = require(Frames.Pets.Pets)
local Fruits = require(Frames.Fruits.Fruits)
local Boosts = require(Frames.Boosts.Boosts)

-- UI
local DataCacheController = Knit.GetController("DataCacheController")
local UI = DataCacheController:GetFile("Images")

-- Inventory
function Inventory(_, hooks)
    local UIReducer = RoduxHooks.useSelector(hooks, function(state) return state.UIReducer end)

    return Roact.createElement("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1
    }, {
        Content = White_Background({
            title = "Inventory",
            size = UDim2.fromScale(0.5, 0.5),
            pos = UDim2.fromScale(0.5, 0.5),
            ratio = 1.5,
            condition = UIReducer.CurrentUI == FramesConstants.Inventory,
            align = Enum.TextXAlignment.Left,
            hooks = hooks
        }, {
            LeftPanel = LeftPanel(),
            Pets = Pets(hooks),
            Fruits = Fruits(hooks),
            Boosts = Boosts(hooks)
        })
    })
end

Inventory = RoactHooks.new(Roact)(Inventory)
return Inventory