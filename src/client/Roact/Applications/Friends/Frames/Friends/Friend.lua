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
local Image = require(Components.Image)
local Text = require(Components.Text)
local GreenButton = require(Components.Buttons.GreenButton)
local AspectRatio = require(Components.AspectRatio)
local Corner = require(Components.Corner)
local Stroke = require(Components.Stroke)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local FriendsController = Knit.GetController("FriendsController")

-- UI
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")

-- Friend
return function(params)
	setmetatable(params, {
		__index = {
			id = 2 :: number,
			name = "" :: string,
			icon = UI.Player :: string,
			online = false :: boolean,
			hooks = nil,
			order = 2,
		},
	})

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromScale(0.8, 0.3),
		BackgroundTransparency = 1,
		LayoutOrder = params.order,
	}, {
		Icon = Roact.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.1, 0.5),
			Size = UDim2.fromScale(0.2, 0.9),
		}, {
			Corner = Corner({ radius = 1 }),
			Stroke = Stroke({ thick = 2 }),

			Image({
				image = params.icon,
				backgroundTransparency = 1,
				position = UDim2.fromScale(0.5, 0.5),
				size = UDim2.fromScale(0.9, 0.9),
				children = {
					AspectRatio = AspectRatio({ ratio = 1 }),
					Corner = Corner({ radius = 1 }),
				},
			}),
		}),

		Name = Text({
			text = params.name,
			backgroundTransparency = 1,
			position = UDim2.fromScale(0.45, 0.65),
			size = UDim2.fromScale(0.4, 0.5),
			color = Color3.fromRGB(255, 255, 255),
			stroke = 2,
			textScaled = false,
			textSize = 20,
			align = Enum.TextXAlignment.Left,
		}),
		Status = Text({
			text = `{if params.online == false then "Offline" else "Online"}`,
			backgroundTransparency = 1,
			position = UDim2.fromScale(0.45, 0.25),
			size = UDim2.fromScale(0.4, 0.5),
			color = Color3.fromRGB(255, 255, 255),
			textScaled = false,
			textSize = 15,
			align = Enum.TextXAlignment.Left,
			stroke = 2,
			strokeColor = if params.online == false then Color3.fromRGB(255, 0, 23) else Color3.fromRGB(89, 255, 0),
		}),

		Invite = GreenButton({
			text = "Invite",
			pos = UDim2.fromScale(0.9, 0.65),
			size = UDim2.fromScale(1, 0.4),
			action = function()
				FriendsController:InviteFriend(params.id)
			end,
			hooks = params.hooks,
		}),
		Text = Text({
			text = "+1",
			backgroundTransparency = 1,
			position = UDim2.fromScale(0.875, 0.25),
			size = UDim2.fromScale(0.2, 0.25),
			color = Color3.fromRGB(255, 255, 255),
			stroke = 2,
		}),
		Star = Image({
			image = UI.Stars,
			backgroundTransparency = 1,
			position = UDim2.fromScale(0.975, 0.24),
			size = UDim2.fromScale(0.3, 0.3),
		}),
	})
end
