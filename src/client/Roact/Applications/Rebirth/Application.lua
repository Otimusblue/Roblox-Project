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

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local White_Background = require(Components.Main.White_Background)
local ImageButton = require(Components.ImageButton)
local Text = require(Components.Text)
local AspectRatio = require(Components.AspectRatio)
local ProgressBar = require(Components.ProgressBar)
local GreenButton = require(Components.Buttons.GreenButton)

-- Frames
local Frames = script.Parent.Frames
local Row = require(Frames.Row)

-- Constants
local FramesConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local MonetizationController = Knit.GetController("MonetizationController")
local StoreController = Knit.GetController("StoreController")
local RebirthController = Knit.GetController("RebirthController")

-- UI
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")
local RebirthTable = DataCacheController:GetFile("RebirthTable")

-- Rebirth
function Rebirth(_, hooks)
    local UIReducer = RoduxHooks.useSelector(hooks, function(state) return state.UIReducer end)
    local PlayerReducer = RoduxHooks.useSelector(hooks, function(state) return state.PlayerReducer end)

    return Roact.createElement("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1
    }, {
        Content = White_Background({
            title = "Rebirthing",
            size = UDim2.fromScale(0.5, 0.5),
            pos = UDim2.fromScale(0.5, 0.5),
            ratio = 1.7,
            condition = UIReducer.CurrentUI == FramesConstants.Rebirth,
            align = Enum.TextXAlignment.Left,
            hooks = hooks
        }, {

            Skip1 = ImageButton({
                image = UI.Yellow_Button,
                backgroundTransparency = 1,
                size = UDim2.fromScale(0.242, 0.118),
                position = UDim2.fromScale(0.544, -0.003),
                action = function()
                    StoreController:BuyItem({ name = "Rebirth - Skip 1" })
                end,
                children = {
                    AspectRatio = AspectRatio({ ratio = 3 }),
                    Title = Text({ text = "Skip 1", backgroundTransparency = 1, color = Color3.fromRGB(255, 255, 255), position = UDim2.fromScale(0.5, 0.5), size = UDim2.fromScale(0.83, 0.597), stroke = 2 }),
                    Price = Text({ text = `{Template.Messages.Robux_Icon} {MonetizationController:GetPrice("Rebirth - Skip 1")}`, backgroundTransparency = 1, color = Color3.fromRGB(255, 255, 255), position = UDim2.fromScale(0.5, -0.304), size = UDim2.fromScale(0.83, 0.597), stroke = 2 }),
                },
                hooks = hooks
            }),

            Skip5 = ImageButton({
                image = UI.Button,
                backgroundTransparency = 1,
                size = UDim2.fromScale(0.242, 0.118),
                position = UDim2.fromScale(0.78, -0.003),
                action = function()
                    StoreController:BuyItem({ name = "Rebirth - Skip 5" })
                end,
                children = {
                    AspectRatio = AspectRatio({ ratio = 3 }),
                    Title = Text({ text = "Skip 5", backgroundTransparency = 1, color = Color3.fromRGB(255, 255, 255), position = UDim2.fromScale(0.5, 0.5), size = UDim2.fromScale(0.83, 0.597), stroke = 2 }),
                    Price = Text({ text = `{Template.Messages.Robux_Icon} {MonetizationController:GetPrice("Rebirth - Skip 5")}`, backgroundTransparency = 1, color = Color3.fromRGB(255, 255, 255), position = UDim2.fromScale(0.5, -0.304), size = UDim2.fromScale(0.83, 0.597), stroke = 2 }),
                },
                hooks = hooks
            }),

            Description = Text({
                text = "Rebirthing will reset your currency & in exchange give you a multiplier increase!",
                backgroundTransparency = 1,
                color = Color3.fromRGB(255, 255, 255),
                position = UDim2.fromScale(0.5, 0.166),
                size = UDim2.fromScale(0.9, 0.14),
                stroke = 2
            }),

            RebirthRow = Row({ name = "Rebirth", currentValue = PlayerReducer.Rebirth, nextValue = PlayerReducer.Rebirth + 1, pos = UDim2.fromScale(0.5, 0.3), size = UDim2.fromScale(0.7, 0.11) }),
            -- WinsRow = Row({ name = "Wins", currentValue = PlayerReducer.Wins, nextValue = 0, pos = UDim2.fromScale(0.5, 0.41), size = UDim2.fromScale(0.7, 0.11) }),
            --Money1Row = Row({ name = "Money1", currentValue = PlayerReducer.Money1, nextValue = 0, pos = UDim2.fromScale(0.5, 0.52), size = UDim2.fromScale(0.7, 0.11) }),
            Money2Row = Row({ name = "Money2", currentValue = PlayerReducer.Money2, nextValue = 0, pos = UDim2.fromScale(0.5, 0.41), size = UDim2.fromScale(0.7, 0.11) }),
            MultiplierRow = Row({ name = "Multiplier", currentValue = "+" .. tostring(PlayerReducer.Rebirth * 20) .. "%", nextValue = "+" .. tostring((PlayerReducer.Rebirth + 1) * 20) .. "%", pos = UDim2.fromScale(0.5, 0.52), size = UDim2.fromScale(0.7, 0.11) }),

            ProgressBar = ProgressBar({ 
                text = PlayerReducer.Rebirth + 1>2000 == nil and "You've reached the max rebirth!" or "", 
                current = PlayerReducer.Wins,
                total = if PlayerReducer.Rebirth + 1<#RebirthTable then RebirthTable[PlayerReducer.Rebirth + 1] else RebirthTable[#RebirthTable] * math.pow(1.3, ((PlayerReducer.Rebirth + 1) -#RebirthTable)) ,
                pos = UDim2.fromScale(0.363, 0.902), size = UDim2.fromScale(0.645, 0.089) 
            }),
            RebirthButton = GreenButton({ 
                text = "Rebirth",
                pos = UDim2.fromScale(0.83, 0.899),
                size = UDim2.fromScale(0.242, 0.118),
                action = function()
                    RebirthController:Rebirth()
                end,
                hooks = hooks})
        })
    })
end

Rebirth = RoactHooks.new(Roact)(Rebirth)
return Rebirth