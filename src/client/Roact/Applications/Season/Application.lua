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
local ColorableButton = require(Components.Buttons.ColorableButton)

-- Constants
local FramesConstants = require(StarterPlayerScripts.Client.Roact.Constants.FramesConstants)
local SeasonConstants = require(StarterPlayerScripts.Client.Roact.Constants.SeasonConstants)

-- Store
local Store = require(StarterPlayerScripts.Client.Rodux.Store)
local UIActions = require(StarterPlayerScripts.Client.Rodux.Actions.UIActions)

-- Panels
local Panels = script.Parent.Panels
local Quests = require(Panels.Quests.Application)
local Rewards = require(Panels.Rewards.Application)
local PremiumRewards = require(Panels.PremiumRewards.Application)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")

-- UI
local UI = DataCacheController:GetFile("Images")

-- Contstants
local Colors = {
    Quests = Color3.fromRGB(172, 215, 255),
    Rewards = Color3.fromRGB(197, 252, 179),
    PremiumRewards = Color3.fromRGB(249, 234, 185)
}

-- Season
function Season(_, hooks)
    local UIReducer = RoduxHooks.useSelector(hooks, function(state) return state.UIReducer end)

    return Roact.createElement("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1
    }, {
        Content = White_Background({
            title = "Season Pass",
            size = UDim2.fromScale(0.5, 0.5),
            pos = UDim2.fromScale(0.5, 0.5),
            ratio = 1.5,
            condition = UIReducer.CurrentUI == FramesConstants.Season,
            color = Colors[UIReducer.CurrentSeasonPassUI],
            align = Enum.TextXAlignment.Left,
            hooks = hooks
        }, {
            PremiumButton = ColorableButton({ text = `Premium`, position = UDim2.fromScale(0.525, 0), size = UDim2.fromScale(0.13, 0.1), image = UI.Yellow_Button, hooks = hooks, action = function() Store:dispatch(UIActions.setCurrentSeasonPassUI(SeasonConstants.PremiumRewards)) end, closeOnClick = false }),
            RewardsButton = ColorableButton({ text = `Rewards`, position = UDim2.fromScale(0.675, 0), size = UDim2.fromScale(0.13, 0.1), color = Color3.fromRGB(111, 255, 0), hooks = hooks, action = function() Store:dispatch(UIActions.setCurrentSeasonPassUI(SeasonConstants.Rewards)) end, closeOnClick = false }),
            QuestsButton = ColorableButton({ text = `Quests`, position = UDim2.fromScale(0.825, 0), size = UDim2.fromScale(0.13, 0.1), image = UI.Blue_Button, hooks = hooks, action = function() Store:dispatch(UIActions.setCurrentSeasonPassUI(SeasonConstants.Quests)) end, closeOnClick = false }),

            Quests = Quests(hooks),
            Rewards = Rewards(hooks),
            PremiumRewards = PremiumRewards(hooks)
        })
    })
end

Season = RoactHooks.new(Roact)(Season)
return Season