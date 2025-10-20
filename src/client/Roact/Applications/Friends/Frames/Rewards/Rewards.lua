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

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local List = require(Components.List)

-- Frames
local Frames = script.Parent
local Reward = require(Frames.Reward)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")

-- UI
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")

-- Rewards
return function(hooks)
	local rewards = {}

	for id, reward in pairs(Template.Friends.Rewards) do
		rewards[id] = Reward({
			title = reward.Title,
			icon = UI[reward.Icon],
			price = reward.Price,
			order = id,
			hooks = hooks,
		})
	end

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromScale(1, 0.55),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
	}, {
		List = List({
			fillDirection = Enum.FillDirection.Horizontal,
			horizontalAlignment = Enum.HorizontalAlignment.Center,
			verticalAlignment = Enum.VerticalAlignment.Center,
			padding = UDim.new(0.05, 0),
		}),

		Roact.createFragment(rewards),
	})
end
