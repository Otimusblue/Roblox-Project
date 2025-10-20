--[=[
	Owner: JustStop__
	Version: v0.0.1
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
local Title = require(Components.Main.Title)
local GreenButton = require(Components.Buttons.GreenButton)
local RedButton = require(Components.Buttons.RedButton)
local AspectRatio = require(Components.AspectRatio)
local Corner = require(Components.Corner)
local Stroke = require(Components.Stroke)
local Text = require(Components.Text)

-- Controllers
local TradeController = Knit.GetController("TradeController")

-- Trading
function Trading(_, hooks)
    local TradeReducer = RoduxHooks.useSelector(hooks, function(state) return state.TradeReducer end)

    return Roact.createElement("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1
    }, {
        Content = Roact.createElement("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromScale(0.475, 0.252),
            Position = UDim2.fromScale(0.5, 0.5),
            Visible = TradeReducer.IncomingRequest ~= nil and TradeReducer.Trading == false,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        }, {
            AspectRatio = AspectRatio({ ratio = 3 }),
            Corner = Corner({ radius = 0.03 }),
            Stroke = Stroke({ thick = 3.5 }),

            TitleShadow = Title({ title = "Hey!", shadow = true, align = Enum.TextXAlignment.Left, size = UDim2.fromScale(0.5, 0.25) }),
            TextTitle = Title({ title = "Hey!", align = Enum.TextXAlignment.Left, size = UDim2.fromScale(0.5, 0.25) }),

            Container = Roact.createElement("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromScale(0.95, 0.95),
                BackgroundTransparency = 1
            }, {
                Text = Text({ text = `{if TradeReducer.IncomingRequest then TradeReducer.IncomingRequest.Name else "JusteStop"} would like to trade with you!`, color = Color3.fromRGB(255, 255, 255), backgroundTransparency = 1, position = UDim2.fromScale(0.5, 0.354), size = UDim2.fromScale(0.6, 0.3), stroke = 3 }),

                Accept = GreenButton({ text = "Accept Trade", pos = UDim2.fromScale(0.302, 0.817), size = UDim2.fromScale(0.403, 0.349), action = function() TradeController:AcceptRequest() end, hooks = hooks }),
                Decline = RedButton({ text = "Decline Trade", pos = UDim2.fromScale(0.723, 0.817), size = UDim2.fromScale(0.403, 0.349), action = function() TradeController:DeclineRequest() end, hooks = hooks })
            })
        })
    })
end

Trading = RoactHooks.new(Roact)(Trading)
return Trading