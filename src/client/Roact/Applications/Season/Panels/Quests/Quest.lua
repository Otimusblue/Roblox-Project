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

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local AspectRatio = require(Components.AspectRatio)
local Text = require(Components.Text)
local ProgressBar = require(Components.ProgressBar)
local Gradient = require(Components.Gradient)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local SeasonController = Knit.GetController("SeasonController")

-- Datas
local Template = DataCacheController:GetFile("Template")
local UI = DataCacheController:GetFile("Images")
local Colors = DataCacheController:GetFile("Colors")

-- Quests
return function(params: table)
    setmetatable(params, {
        __index = {
            id = "" :: string,
            title = "" :: string,
            description = "" :: string,
            amount = 0 :: number,
            current = 0 :: number,
            hooks = nil
        }
    })

    return Roact.createElement("ImageLabel", {
        Image = UI.Vertical_Background,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromScale(0.3, 0.8),
        BackgroundTransparency = 1
    }, {
        Title = Text({ text = params.title:gsub("MONEY_1", Template.Economy.Money1):gsub("MONEY_2", Template.Economy.Money2), color = Color3.fromRGB(255, 255, 255), backgroundTransparency = 1, position = UDim2.fromScale(0.5, 0.125), size = UDim2.fromScale(0.9, 0.12), stroke = 2, children = {
            Gradient = Gradient({ startColor = Colors.Gradients.Blue.startColor, endColor = Colors.Gradients.Blue.endColor, rotation = 90 })
        }}),

        Description = Text({ text = params.description:gsub("MONEY_2", Template.Economy.Money2), color = Color3.fromRGB(255, 255, 255), backgroundTransparency = 1, position = UDim2.fromScale(0.5, 0.35), size = UDim2.fromScale(0.75, 0.25), stroke = 2 }),

        Progress = ProgressBar({ current = params.current, total = params.amount, backgroundTransparency = 0, pos = UDim2.fromScale(0.5, 0.625), size = UDim2.fromScale(0.75, 0.12), gradientColor = "Blue" }),

        Claim = Roact.createElement("ImageButton", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.825),
            Size = UDim2.fromScale(0.9, 0.185),
            Image = UI.Button,
            ImageColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 1,

            [Roact.Event.MouseButton1Click] = function()
                SeasonController:ClaimQuest(params.id)
            end,
        }, {
            AspectRatio = AspectRatio({ ratio = 3 }),
            Price = Text({ text = "Claim", color = Color3.fromRGB(255, 255, 255), size = UDim2.fromScale(0.5, 0.5), stroke = 2, order = 2})
        })
    })
end