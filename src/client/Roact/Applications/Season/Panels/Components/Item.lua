--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local RoactSpring = require(ReplicatedStorage.Packages.RoactSpring)
local RoduxHooks = require(ReplicatedStorage.Packages.roduxhooks)

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local FormatDuration = require(Helpers.FormatDuration)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local Text = require(Components.Text)
local AspectRatio = require(Components.AspectRatio)
local Image = require(Components.Image)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local SeasonController = Knit.GetController("SeasonController")
local StoreController = Knit.GetController("StoreController")

-- UI
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")

-- Item
return function(params: table)
    local ButtonText = "Claim"
    if params.claimed then ButtonText = "Claimed" end

    local ButtonColor = Color3.fromRGB(255, 255, 255)
    if params.claimed then ButtonColor = Color3.fromRGB(180, 180, 180) end

    return Roact.createElement("ImageLabel", {
        Image = UI.Vertical_Background,
        BackgroundTransparency = 1,
        LayoutOrder = params.id,
    }, {
        Text = Text({ text = params.title:gsub("MONEY_1", Template.Economy.Money1):gsub("MONEY_2", Template.Economy.Money2), color = Color3.fromRGB(255, 255, 0), stroke = 1.8, backgroundTransparency = 1, position = UDim2.fromScale(0.5, 0.125), size = UDim2.fromScale(0.609, 0.147) }),
        Icon = Image({ image = UI[params.image], backgroundTransparency = 1, position = UDim2.fromScale(0.5, 0.45), size = UDim2.fromScale(0.5, 0.5), order = 1, children = { AspectRatio = AspectRatio({ ratio = 1 }) } }),

        Lock = Image({ image = UI.Lock, backgroundTransparency = 1, position = UDim2.fromScale(0.5, 0.5), size = UDim2.fromScale(1, 1), index = 100, visible = params.locked, children = { AspectRatio = AspectRatio({ ratio = 1}) } }),

        Buy = Roact.createElement("ImageButton", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.83),
            Size = UDim2.fromScale(0.825, 0.222),
            Image = UI.Button,
            ImageColor3 = ButtonColor,
            BackgroundTransparency = 1,

            [Roact.Event.MouseButton1Click] = function()
                if not params.premium and params.type == "Premium" then
                    return StoreController:BuyItem({ name = "Season Pass - Premium" })
                end
                if not params.claimed then
                    if params.type == "Free" then
                        SeasonController:ClaimReward(params.id)
                    else
                        SeasonController:PremiumClaimReward(params.id)
                    end
                end
            end,
        }, {
            AspectRatio = AspectRatio({ ratio = 3 }),
            Price = Text({ text = ButtonText, color = Color3.fromRGB(255, 255, 255), size = UDim2.fromScale(0.5, 0.5), stroke = 2, order = 2})
        })
    })
end