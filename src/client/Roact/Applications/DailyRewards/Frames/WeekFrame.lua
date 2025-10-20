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
local GradColors = {
	Legendary = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("ffffff")),
		ColorSequenceKeypoint.new(0.5, Color3.fromHex("fff70a")), -- Gold
		ColorSequenceKeypoint.new(1, Color3.fromHex("ff5776")), -- Pink
	}),

	Epic = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("e0ccff")), -- Light purple
		ColorSequenceKeypoint.new(0.5, Color3.fromHex("a45eff")), -- Medium purple
		ColorSequenceKeypoint.new(1, Color3.fromHex("6a00ff")), -- Deep purple
	}),

	Rare = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("cceeff")), -- Light blue
		ColorSequenceKeypoint.new(0.5, Color3.fromHex("3399ff")), -- Medium blue
		ColorSequenceKeypoint.new(1, Color3.fromHex("0066cc")), -- Deep blue
	}),

	Uncommon = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("ccffcc")), -- Light green
		ColorSequenceKeypoint.new(0.5, Color3.fromHex("66cc66")), -- Medium green
		ColorSequenceKeypoint.new(1, Color3.fromHex("228b22")), -- Forest green
	}),

	Common = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("ffffff")), -- White
		ColorSequenceKeypoint.new(0.5, Color3.fromHex("eeeeee")), -- Light grey
		ColorSequenceKeypoint.new(1, Color3.fromHex("cccccc")), -- Grey
	}),
}

-- Frames
local Frames = script.Parent
local RewardCard = require(Frames.RewardCard)
local Day1to6Frame = require(Frames.Day1to6Frame)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")

-- UI
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")

return function(order, props, hooks)
	props = props or {}

	local RewardsCards1to6 = {}
	local RewardsCards7
	for id, item in ipairs(props) do
		if table.getn(RewardsCards1to6) >= 6 then
			RewardsCards7 = RewardCard({
				id = item.day,
				amount = item.reward.Amount,
				claimed = item.reward.Claimed,
				currency = item.reward.Currency,
				image = item.reward.Image,
				name = item.reward.Name,
				reward = item.reward.Reward,
				size = UDim2.fromScale(0.3, 0.925),
				exclusive = true,
				gradColor = GradColors[Template.NewDailyRewards[item.day].Rarity],
			}, hooks)
			break
		else
			table.insert(
				RewardsCards1to6,
				RewardCard({
					id = item.day,
					amount = item.reward.Amount,
					claimed = item.reward.Claimed,
					currency = item.reward.Currency,
					image = item.reward.Image,
					name = item.reward.Name,
					reward = item.reward.Reward,
					gradColor = GradColors[Template.NewDailyRewards[item.day].Rarity],
				}, hooks)
			)
		end
	end

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BorderColor3 = Color3.fromHex("000000"),
		BackgroundColor3 = Color3.fromHex("ffffff"),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(0.975, 0.975),
		LayoutOrder = order,
		BackgroundTransparency = 1,
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			VerticalAlignment = 0,
			FillDirection = 0,
			HorizontalAlignment = 0,
			SortOrder = 2,
		}),
		Day1to6Frame = Day1to6Frame(RewardsCards1to6, hooks),

		Roact.createFragment(RewardsCards7),
	})
end
