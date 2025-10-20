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

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
-- local SnipersController = Knit.GetController("SnipersController")

-- UI
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")

-- Constants
local FramesConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

-- SniperCard
return function(params: table, hooks)
	setmetatable(params, {
		__index = {
			Text = "",
			Color = Color3.fromHex("ffffff"),
			Index = 1,
		},
	})

	return Roact.createElement("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Image = "rbxassetid://16254630604",
		BorderColor3 = Color3.fromHex("000000"),
		BackgroundColor3 = Color3.fromHex("ffffff"),
		BackgroundTransparency = 1,
		ImageColor3 = params.Color,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(0.9, 0.25),
		LayoutOrder = params.Index,
	}, {
		UpdateText = Roact.createElement("TextLabel", {
			TextWrapped = false,
			TextColor3 = Color3.fromHex("ffffff"),
			BorderColor3 = Color3.fromHex("000000"),
			Text = params.Text,
			Size = UDim2.fromScale(0.95, 0.6),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Font = 26,
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.45),
			TextScaled = true,
			TextSize = 14,
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.fromHex("ffffff"),
		}, { UIStroke = Roact.createElement("UIStroke", {
			Thickness = 2,
		}) }),
	})
end
