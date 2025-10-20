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
local RoactSpring = require(ReplicatedStorage.Packages.RoactSpring)

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local FormatNumber = require(Helpers.Numbers.FormatNumber)
local Size = require(Helpers.Size)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local Image = require(Components.Image)
local Text = require(Components.Text)
local List = require(Components.List)
local AspectRatio = require(Components.AspectRatio)
local Gradient = require(Components.Gradient)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local FriendsController = Knit.GetController("FriendsController")

-- UI
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")

-- Reward
return function(params)
	setmetatable(params, {
		__index = {
			title = "" :: string,
			icon = "" :: string,
			price = 0 :: number,
			order = 0 :: number,
			hooks = nil :: any,
		},
	})

	local styles, api = RoactSpring.useSpring(params.hooks, function()
		return {
			sizeAlpha = 1,
		}
	end)

	return Image({
		image = UI.Vertical_Background,
		backgroundTransparency = 1,
		size = UDim2.fromScale(0.25, 0.86),
		children = {
			Gradient = Roact.createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(243, 254, 193)),
					ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(0.65, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(243, 254, 193)),
				}),
				Rotation = 90,
			}),

			Buy = Roact.createElement("ImageButton", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.99),
				Size = Size(styles, { X = 0.825, Y = 0.222 }),
				Image = UI.Button,
				BackgroundTransparency = 1,

				[Roact.Event.MouseButton1Click] = function()
					FriendsController:BuyReward(params.order)
				end,

				[Roact.Event.MouseEnter] = function()
					api.start({ sizeAlpha = 1.1 })
				end,

				[Roact.Event.MouseLeave] = function()
					api.start({ sizeAlpha = 1 })
				end,

				[Roact.Event.MouseButton1Down] = function()
					api.start({ sizeAlpha = 0.8 })
				end,

				[Roact.Event.MouseButton1Up] = function()
					api.start({ sizeAlpha = 1 })
				end,
			}, {
				AspectRatio = AspectRatio({ ratio = 3 }),
				List = List({
					fillDirection = Enum.FillDirection.Horizontal,
					horizontalAlignment = Enum.HorizontalAlignment.Center,
					verticalAlignment = Enum.VerticalAlignment.Center,
				}),

				Icon = Image({
					image = UI.Stars,
					backgroundTransparency = 1,
					size = UDim2.fromScale(0.282, 0.844),
					order = 1,
					children = { AspectRatio = AspectRatio({ ratio = 1 }) },
				}),
				Price = Text({
					text = FormatNumber(params.price),
					color = Color3.fromRGB(255, 255, 255),
					size = UDim2.fromScale(0.588, 0.642),
					stroke = 2,
					order = 2,
				}),
			}),

			Title = Text({
				text = string.upper(params.title),
				backgroundTransparency = 1,
				color = Color3.fromRGB(255, 255, 255),
				position = UDim2.fromScale(0.5, 0),
				size = UDim2.fromScale(1, 0.23),
				stroke = 1.93,
				children = {
					UIGradient = Gradient({
						startColor = Color3.fromRGB(255, 200, 0),
						endColor = Color3.fromRGB(255, 255, 0),
						roatation = 90,
					}),
				},
			}),

			Image = Image({
				image = params.icon,
				backgroundTransparency = 1,
				position = UDim2.fromScale(0.5, 0.5),
				size = UDim2.fromScale(0.68, 0.92),
			}),
		},
	})
end
