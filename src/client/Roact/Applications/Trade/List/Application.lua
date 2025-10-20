--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local RoactHooks = require(ReplicatedStorage.Packages.hooks)
local RoduxHooks = require(ReplicatedStorage.Packages.roduxhooks)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local List = require(Components.List)
local White_Background = require(Components.Main.White_Background)

-- Constants
local FramesConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

-- Frames
local Frames = script.Parent.Frames
local Item = require(Frames.Item)

-- Controllers
local TradeController = Knit.GetController("TradeController")
local UIController = Knit.GetController("UIController")

-- Trading
function Trading(_, hooks)
    local UIReducer = RoduxHooks.useSelector(hooks, function(state) return state.UIReducer end)

    local PlayersItems = {}
    for _, Player in Players:GetPlayers() do
        if Player.UserId ~= Players.LocalPlayer.UserId then
            PlayersItems[Player.UserId] = Item({
                Name = Player.Name,
                Value = "Trade",
                Action = function()
                    UIController:HideFrame()
                    TradeController:Request(Player)
                end,
                hooks = hooks
            })
        end
    end

    return Roact.createElement("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.5, 0.6),
        BackgroundTransparency = 1
    }, {
        Content = White_Background({
            title = "Trading",
            size = UDim2.fromScale(0.75, 1),
            pos = UDim2.fromScale(0.5, 0.5),
            ratio = 1.3,
            condition = UIReducer.CurrentUI == FramesConstants.TradeList,
            align = Enum.TextXAlignment.Left,
            hooks = hooks
        }, {
            ScrollingFrame = Roact.createElement("ScrollingFrame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromScale(0.9, 0.9),
                ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
                AutomaticCanvasSize = Enum.AutomaticSize.XY,
                ScrollingDirection = Enum.ScrollingDirection.XY,
                ScrollBarImageTransparency = 0.32,
                ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
                ScrollBarThickness = 0,
                ClipsDescendants = true,
                BorderSizePixel = 0,
                CanvasSize = UDim2.fromScale(0, 1.3)
            }, {
                Container = Roact.createElement("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundTransparency = 1,
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromScale(0.95, 0.95),
                }, {
                    List = List({ padding = UDim.new(0.04, 0), fillDirection = Enum.FillDirection.Vertical, horizontalAlignment = Enum.HorizontalAlignment.Center, verticalAlignment = Enum.VerticalAlignment.Top }),

                    Roact.createFragment(PlayersItems)
                })
            })
        })
    })
end

Trading = RoactHooks.new(Roact)(Trading)
return Trading