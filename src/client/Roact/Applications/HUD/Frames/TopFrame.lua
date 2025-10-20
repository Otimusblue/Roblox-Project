--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local Players = game:GetService("Players")
local StarterPlayerScripts = game:GetService("StarterPlayer").StarterPlayerScripts
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local RoactHooks = require(ReplicatedStorage.Packages.hooks)
local RoduxHooks = require(ReplicatedStorage.Packages.roduxhooks)
local Sound = require(ReplicatedStorage.Packages.Sound)

-- Constants
local FramesConstants = require(StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local FormatNumber = require(Helpers.Numbers.FormatNumber)

-- Components
local Components = StarterPlayerScripts.Client.Roact.Components
local TopLargeDisplay = require(Components.TopLargeDisplay)
local TextButton = require(Components.TextButton)
local Corner = require(Components.Corner)
local Text = require(Components.Text)
local Image = require(Components.Image)
local Gradient = require(Components.Gradient)
local AspectRatio = require(Components.AspectRatio)
local Stroke = require(Components.Stroke)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local UIController = Knit.GetController("UIController")

-- Datas
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")

-- TopFrame
function TopFrame(_, hooks)
    local playerReducer = RoduxHooks.useSelector(hooks, function(state) return state.PlayerReducer end)
    local SpinsReducer = RoduxHooks.useSelector(hooks, function(state) return state.SpinsReducer end)

    local function IsPlayerOnMobile()
        return UserInputService.TouchEnabled
    end

    return Roact.createElement("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = if IsPlayerOnMobile() then UDim2.fromScale(0.55, 0.049) else UDim2.fromScale(0.5, 0.049),
        Size = UDim2.fromScale(0.22, 0.08),
        ZIndex = 1
    }, {
        UIListLayout = Roact.createElement("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0.07, 0)
        }),

        Rebirths =  Roact.createElement(TopLargeDisplay, { image = UI.Rebirths, mainText = playerReducer.Rebirth, bottomText = "Rebirths", order = 1}),
        --Money1 = TopLargeDisplay({ image = UI.Money1, mainText = FormatNumber(playerReducer.Money1), bottomText = Template.Economy.Money1, order = 2 }),
        Money2 = Roact.createElement(TopLargeDisplay,{ image = UI.Money2, mainText = playerReducer.Money2, bottomText = Template.Economy.Money2, order = 3 , numScrollAdjust = 0}),
        Wins = Roact.createElement(TopLargeDisplay,{ image = UI.Wins, mainText = playerReducer.Wins, bottomText = "Wins", order = 4 , numScrollAdjust = 8.27}),

        SpinWheel = Roact.createElement("Frame", {
            Position = UDim2.fromScale(1.67, 0),
            Size = UDim2.fromScale(0.476, 1),
            LayoutOrder = 5,
            BackgroundTransparency = 1
        }, {
            UIAspectRatioConstraint = Roact.createElement("UIAspectRatioConstraint", {
                AspectRatio = if IsPlayerOnMobile() then 5 else 4
            }),

            Spin = TextButton({ pos = UDim2.fromScale(0.5, -0.3), size = UDim2.fromScale(0.435, 3), backgroundTransparency = 0, stroke = 3, strokeMode = Enum.ApplyStrokeMode.Border, children = {
                UICorner = Corner({ radius = 0.35 }),
                UIScale = Roact.createElement("UIScale", {
                    Scale = 1
                }),

                -- Amount = Image({ image = "", position = UDim2.fromScale(0.9, 0.601), size = UDim2.fromScale(0.519, 0.188), stroke = 2.5, index = 10, children = {
                --     UICorner = Corner({ radius = 0.21 }),
                --     UIGradient = Gradient({ startColor = Color3.fromRGB(0, 199, 0), endColor = Color3.fromRGB(85, 255, 0), rotation = 90 }),
                --     Text = Text({ text = tostring(SpinsReducer.Spins.Free + SpinsReducer.Spins.Premium), color = Color3.fromRGB(255, 255, 255), position = UDim2.fromScale(0.524, 0.501), size = UDim2.fromScale(0.952, 0.952), stroke = 2, index = 11 })
                -- }}),
                Notification = Roact.createElement("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.95, 0.6),
                    Size = UDim2.fromScale(0.3, 0.3),
                    BackgroundColor3 = Color3.fromRGB(255, 0, 0),
                    Visible = if SpinsReducer.Spins.Free + SpinsReducer.Spins.Premium >= 1 then true else false,
                    ZIndex = 10000,
                }, {
                    AspectRatio = AspectRatio({ radio = 1 }),
                    Corner = Corner({ radius = 1 }),
                    Stroke = Stroke({ thick = 1.5 })
                }),
    
                Arrow = Image({ image = UI.Arrow_Up, position = UDim2.fromScale(0.493, 1.092), size = UDim2.fromScale(0.52, 0.3), backgroundTransparency = 1, index = 4, children = {
                    UIAspectRatioConstraint = Roact.createElement("UIAspectRatioConstraint", {
                        AspectRatio = 1
                    }),
                }}),
    
                Icon = Image({ image = UI.Spin_Wheel, backgroundTransparency = 1, position = UDim2.fromScale(0.506, 0.841), size = UDim2.fromScale(1.011, 0.582), index = 3, children = {
                    UIAspectRatioConstraint = Roact.createElement("UIAspectRatioConstraint", {
                        AspectRatio = 1
                    }),
    
                    UIScale = Roact.createElement("UIScale", {
                        Scale = 1
                    })
                }})
            }, action = function()
                UIController:ShowFrame({ frame = FramesConstants.Spins })
                Sound:PlaySound("UI_Open")
            end})
        })
    })
end

TopFrame = RoactHooks.new(Roact)(TopFrame)
return TopFrame