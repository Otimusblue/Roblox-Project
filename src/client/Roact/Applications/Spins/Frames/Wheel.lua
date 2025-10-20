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

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local FormatDuration = require(Helpers.FormatDuration)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local Text = require(Components.Text)
local Image = require(Components.Image)
local ImageButton = require(Components.ImageButton)
local AspectRatio = require(Components.AspectRatio)
local List = require(Components.List)
local ColorableButton = require(Components.Buttons.ColorableButton)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local SpinController = Knit.GetController("SpinController")
local MonetizationController = Knit.GetController("MonetizationController")

-- UI
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")

-- Constants
local FREE_SPIN_INTERVAL = 60 * 15

local Color = {
    Free = Color3.fromRGB(0, 255, 0),
    Premium = Color3.fromRGB(236, 120, 85)
}

local Buttons = {
    Spin = {
        Free = UI.Button,
        Premium = UI.Yellow_Button
    },

    Buy = {
        Free = UI.Blue_Button,
        Premium = UI.Red_Button
    },

    Free = {
        First = {
            ItemName = "x10 Free Spins",
            Text = `{Template.Messages.Robux_Icon} {MonetizationController:GetPrice("x10 Free Spins")}`
        },

        Second = {
            ItemName = "x30 Free Spins",
            Text = `{Template.Messages.Robux_Icon} {MonetizationController:GetPrice("x30 Free Spins")}`
        }
    },

    Premium = {
        First = {
            ItemName = "x1 Premium Spins",
            Text = `{Template.Messages.Robux_Icon} {MonetizationController:GetPrice("x1 Premium Spins")}`
        },

        Second = {
            ItemName = "x10 Premium Spins",
            Text = `{Template.Messages.Robux_Icon} {MonetizationController:GetPrice("x10 Premium Spins")}`
        }
    }
}

-- Wheel
return function(params: table)
    setmetatable(params, {
        __index = {
            order = 0 :: number,
            type = "" :: string,
            hooks = nil
        }
    })

    local SpinsReducer = RoduxHooks.useSelector(params.hooks, function(state) return state.SpinsReducer end)
    local _ = RoduxHooks.useSelector(params.hooks, function(state) return state.QuestsReducer end)

    return Roact.createElement("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromScale(0.425, 0.9),
        BackgroundTransparency = 1,
        LayoutOrder = params.order
    },{
        Type = Text({ text = string.upper(params.type) .. "!", color = Color[params.type], backgroundTransparency = 1, position = UDim2.fromScale(0.2, 0.05), size = UDim2.fromScale(0.4, 0.2), stroke = 3, textScaled = false, textSize = 30, align = Enum.TextXAlignment.Left }),
        WheelText = Text({ text = "WHEEL", color = Color3.fromRGB(255, 255, 255), backgroundTransparency = 1, position = UDim2.fromScale(0.2, 0.11), size = UDim2.fromScale(0.4, 0.2), stroke = 3, textScaled = false, textSize = 20, align = Enum.TextXAlignment.Left }),

        LandTriangle = Image({ image = UI.Wheel_Triangle, backgroundTransparency = 1, position = UDim2.fromScale(0.5, 0.2), size = UDim2.fromScale(0.3, 0.125), children = {
            AspectRatio = AspectRatio({ ratio = 1 })
        }}),

        Wheel = Image({ image = UI[`{params.type}_Wheel`], backgroundTransparency = 1, position = UDim2.fromScale(0.5, 0.5), size = UDim2.fromScale(0.9, 1), children = {
            AspectRatio = AspectRatio({ ratio = 1 }),
            SpinLogo = ImageButton({ image = UI[`{params.type}_Wheel_Middle`], backgroundTransparency = 1, position = UDim2.fromScale(0.5, 0.5), size = UDim2.fromScale(0.2, 0.2), children = {
                AspectRatio = AspectRatio({ ratio = 1})
            }, action = function()
                SpinController:Spin(params.type)
            end, hooks = params.hooks }),
        }}),

        Buttons = Roact.createElement("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromScale(1, 0.1),
            Position = UDim2.fromScale(0.5, 0.9),
            BackgroundTransparency = 1
        }, {
            List = List({ fillDirection = Enum.FillDirection.Horizontal, horizontalAlignment = Enum.HorizontalAlignment.Center, verticalAlignment = Enum.VerticalAlignment.Bottom, padding = UDim.new(0.05, 0) }),

            BuyOne = ColorableButton({ text = Buttons[params.type].First.Text, stroke = 3, size = UDim2.fromScale(0.25, 0.7), image = Buttons.Buy[params.type], hooks = params.hooks, action = function() SpinController:Buy(Buttons[params.type].First.ItemName) end, closeOnClick = false, order = 1 }),
            Spin = ColorableButton({ text = `x{SpinsReducer.Spins[params.type]} Spin{if SpinsReducer.Spins[params.type] > 1 then "s" else ""}`, stroke = 3, size = UDim2.fromScale(0.25, 0.8), image = Buttons.Spin[params.type], color = Color[params.type], hooks = params.hooks, action = function() SpinController:Spin(params.type) end, closeOnClick = false, order = 2 }),
            BuyTen = ColorableButton({ text = Buttons[params.type].Second.Text, stroke = 3, size = UDim2.fromScale(0.25, 0.7), image = Buttons.Buy[params.type], hooks = params.hooks, action = function() SpinController:Buy(Buttons[params.type].Second.ItemName) end, closeOnClick = false, order = 3 }),
        }),

        BuyOneText = Text({ text = params.type == "Free" and "+10" or "+1", color = Color3.fromRGB(255, 255, 255), backgroundTransparency = 1, position = UDim2.fromScale(0.2, 0.985), size = UDim2.fromScale(0.2, 0.045), stroke = 2 }),
        BuyTenText = Text({ text = params.type == "Free" and "+30" or "+10", color = Color3.fromRGB(255, 255, 255), backgroundTransparency = 1, position = UDim2.fromScale(0.8, 0.985), size = UDim2.fromScale(0.2, 0.045), stroke = 2 }),

        NextSpin = Text({ text = `+1 Spin in {FormatDuration(FREE_SPIN_INTERVAL - (os.time() - SpinsReducer.Spins.Last_Free_Spin))}`, backgroundTransparency = 1, color = Color3.fromRGB(255, 255, 255), position = UDim2.fromScale(0.5, 0.985), size = UDim2.fromScale(0.8, 0.04), stroke = 2, visible = params.type == "Free" })
    })
end