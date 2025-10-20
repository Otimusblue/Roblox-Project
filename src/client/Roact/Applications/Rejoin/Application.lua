--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local Players = game:GetService("Players")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local RoactHooks = require(ReplicatedStorage.Packages.hooks)
local RoduxHooks = require(ReplicatedStorage.Packages.roduxhooks)

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local NumberWithComma = require(Helpers.Numbers.NumberWithComma)
local FormatNumber = require(Helpers.Numbers.FormatNumber)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local White_Background = require(Components.Main.White_Background)
local GreenButton = require(Components.Buttons.GreenButton)
local ColorableButton = require(Components.Buttons.ColorableButton)
local Image = require(Components.Image)
local Text = require(Components.Text)
local GradientText = require(Components.GradientText)
local Gradient = require(Components.Gradient)
local AspectRatio = require(Components.AspectRatio)
local ProgressBar = require(Components.ProgressBar)
local Gradients = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.GradientsConstants)

-- Constants
local FramesConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.FramesConstants)


-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local CodesController = Knit.GetController("CodesController")
local FreePetController = Knit.GetController("FreePetController")

-- UI
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")
local Pets = DataCacheController:GetFile("Pets")
local Colors = DataCacheController:GetFile("Colors")

local player = Players.LocalPlayer

-- DailyRewards
function Rejoin(_, hooks)
    local UIReducer = RoduxHooks.useSelector(hooks, function(state) return state.UIReducer end)
    local PlayerReducer = RoduxHooks.useSelector(hooks, function(state) return state.PlayerReducer end)
    local QuestsReducer = RoduxHooks.useSelector(hooks, function(state) return state.QuestsReducer end)
    local RejoinReducer = RoduxHooks.useSelector(hooks, function(state) return state.RejoinReducer end)

    if os.time() - RejoinReducer.FirstConnection > 86400 and PlayerReducer.Verified == false then
        CodesController:Verify("Verify")
    end

    local firstConnection = RejoinReducer.FirstConnection or os.time()
    return Roact.createElement("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,

    }, {
        Content = White_Background({
            title = "Rejoin Pet!",
            size = UDim2.fromScale(0.5, 0.5),
            pos = UDim2.fromScale(0.5, 0.5),
            ratio = 1.7,
            condition = UIReducer.CurrentUI == FramesConstants.Rejoin,
            align = Enum.TextXAlignment.Left,
            hooks = hooks
        }, {
            Description = GradientText({ text = "EXCLUSIVE PET", gradientRotation = 170, color = Color3.fromRGB(255, 255, 255),gradient = Gradients.Rainbow, position = UDim2.fromScale(0.5, 0.15), size = UDim2.fromScale(0.95, 0.1), backgroundTransparency = 1, stroke = 2 }),
            QuestsTitle = Text({ text = "~Quests~", color = Color3.fromRGB(0, 0, 0), transparency = 0.6, position = UDim2.fromScale(0.64, 0.25), size = UDim2.fromScale(0.192, 0.085), backgroundTransparency = 1 }),

            PetIcon = Image({ image = UI.Rejoin_Pet_Sideway, backgroundTransparency = 1, position = UDim2.fromScale(0.170, 0.4), size = UDim2.fromScale(0.284, 0.428), children = {
                AspectRatio = AspectRatio({ ratio = 1 }),

                Power = Text({ text = `x{NumberWithComma(Pets[Template.RejoinPet.Name].Power)}`, color = Color3.fromRGB(255, 255, 255), position = UDim2.fromScale(0.7, 0.225), size = UDim2.fromScale(0.5, 0.15), backgroundTransparency = 1, stroke = 2 }),
                OP = Text({ text = `OP!`, color = Color3.fromRGB(255, 255, 255), position = UDim2.fromScale(0.3, 0.8), size = UDim2.fromScale(0.5, 0.175), backgroundTransparency = 1, stroke = 2, children = {
                    Gradient = Gradient({ startColor = Colors.Gradients.Yellow.startColor, endColor = Colors.Gradients.Yellow.endColor, rotation = 90 })
                }}),
            }}),

            Clicks = ProgressBar({ text = `Rejoin 1 day in a row`, current = os.time() - firstConnection, total = 86400, gradientColor = "Blue", pos = UDim2.fromScale(0.64, 0.37), size = UDim2.fromScale(0.613, 0.095), backgroundTransparency = 0 }),
            Follow = ProgressBar({ text = `Follow {Template.FreePet.Tasks.Follow} (ROBLOX)`, current = if player:IsInGroup(Template.Config.Group) then 1 else 0, total = 1, gradientColor = "Pink", pos = UDim2.fromScale(0.64, 0.66), size = UDim2.fromScale(0.613, 0.095), backgroundTransparency = 0 }),

            -- FollowCheckButton = GreenButton({ text = "Check", pos = UDim2.fromScale(0.21, 0.66), size = UDim2.fromScale(0.3, 0.115), action = function()
            --     CodesController:Verify("Verify")
            -- end, hooks = hooks, visible = PlayerReducer.Verified == false }),

            FOMO = Text({ text = "WILL BE GONE FOREVER SOON", color = Color3.fromRGB(255, 0, 0), position = UDim2.fromScale(0.4, 0.9), size = UDim2.fromScale(0.65, 0.1), backgroundTransparency = 1, stroke = 2 }),
            Claim = ColorableButton({ text = `Claim ({if os.time() - RejoinReducer.FirstConnection > 86400 and PlayerReducer.Verified and not RejoinReducer.ClaimedRejoinPet then 1 else 0 })`, position = UDim2.fromScale(0.86, 0.9), size = UDim2.fromScale(0.227, 0.13), image = UI.Blue_Button, hooks = hooks, action = function() FreePetController:ClaimRejoin() end, closeOnClick = false }),
        })
    })
end

Rejoin = RoactHooks.new(Roact)(Rejoin)
return Rejoin