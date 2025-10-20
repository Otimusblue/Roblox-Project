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
local GreenButton = require(Components.Buttons.GreenButton)
local ImageButton = require(Components.ImageButton)
local Text = require(Components.Text)
local AspectRatio = require(Components.AspectRatio)
local List = require(Components.List)
local Grid = require(Components.Grid)

-- Frames
local Frames = script.Parent.Frames
local RewardCard = require(Frames.RewardCard)

-- Constants
local FramesConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local RewardsController = Knit.GetController("RewardsController")

-- UI
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")

-- Rewards
function Rewards(_, hooks)
	local UIReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.UIReducer
	end)
	local RewardsReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.RewardsReducer
	end)
	local AreaReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.AreaReducer
	end)

	local RewardsCards = {}
	for id, reward in pairs(RewardsReducer.rewards) do
		RewardsCards[id] = Roact.createElement(RewardCard, {
			id = id,
			amount = reward.Areas[AreaReducer.Areas[table.maxn(AreaReducer.Areas)] or "Zone1"][2] or 1,
			claimed = reward.Claimed,
			currency = reward.Currency,
			image = reward.Image,
			rewardType = reward.Reward,
			name = "",
			time = reward.Time,
			playerTime = RewardsReducer.time,
		}, hooks)
	end

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, {
		Content = White_Background({
			title = "Time Rewards",
			size = UDim2.fromScale(0.5, 0.5),
			pos = UDim2.fromScale(0.5, 0.5),
			ratio = 1.8,
			condition = UIReducer.CurrentUI == FramesConstants.Rewards,
			align = Enum.TextXAlignment.Left,
			hooks = hooks,
		}, {
			Skip1Trail = ImageButton({
				image = UI.Yellow_Button,
				backgroundTransparency = 1,
				size = UDim2.fromScale(0.242, 0.118),
				position = UDim2.fromScale(0.544, -0.003),
				action = function()
					RewardsController:SkipTwo()
				end,
				children = {
					AspectRatio = AspectRatio({ ratio = 3 }),
					Title = Text({
						text = "Skip 2 Gifts",
						backgroundTransparency = 1,
						color = Color3.fromRGB(255, 255, 255),
						position = UDim2.fromScale(0.5, 0.5),
						size = UDim2.fromScale(0.83, 0.597),
						stroke = 2,
					}),
					Price = Text({
						text = `{Template.Messages.Robux_Icon} 79`,
						backgroundTransparency = 1,
						color = Color3.fromRGB(255, 255, 255),
						position = UDim2.fromScale(0.5, -0.304),
						size = UDim2.fromScale(0.83, 0.597),
						stroke = 2,
					}),
				},
				hooks = hooks,
			}),

			BuyAll = ImageButton({
				image = UI.Button,
				backgroundTransparency = 1,
				size = UDim2.fromScale(0.242, 0.118),
				position = UDim2.fromScale(0.78, -0.003),
				action = function()
					RewardsController:BuyAll()
				end,
				children = {
					AspectRatio = AspectRatio({ ratio = 3 }),
					Title = Text({
						text = "Buy All Gifts",
						backgroundTransparency = 1,
						color = Color3.fromRGB(255, 255, 255),
						position = UDim2.fromScale(0.5, 0.5),
						size = UDim2.fromScale(0.83, 0.597),
						stroke = 2,
					}),
					Price = Text({
						text = `{Template.Messages.Robux_Icon} 799`,
						backgroundTransparency = 1,
						color = Color3.fromRGB(255, 255, 255),
						position = UDim2.fromScale(0.5, -0.304),
						size = UDim2.fromScale(0.83, 0.597),
						stroke = 2,
					}),
				},
				hooks = hooks,
			}),

			Container = Roact.createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.52),
				Size = UDim2.fromScale(0.95, 0.87),
				BackgroundTransparency = 1,
			}, {
				AspectRatio = AspectRatio({ ratio = 1.65 }),
				Grid = Grid({
					cellPadding = UDim2.fromScale(0.01, 0.02),
					cellSize = UDim2.fromScale(0.24, 0.3),
					fillDirection = Enum.FillDirection.Horizontal,
					horizontalAlignment = Enum.HorizontalAlignment.Left,
					verticalAlignment = Enum.VerticalAlignment.Top,
				}),

				Roact.createFragment(RewardsCards),
			}),

			Reset = GreenButton({
				text = "Reset Gifts",
				pos = UDim2.fromScale(0.91, 1),
				size = UDim2.fromScale(0.242, 0.118),
				action = function()
					RewardsController:ResetGifts()
				end,
				hooks = hooks,
			}),
		}),
	})
end

Rewards = RoactHooks.new(Roact)(Rewards)
return Rewards
