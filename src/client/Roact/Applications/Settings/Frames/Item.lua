--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

-- Services
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local RoactSpring = require(ReplicatedStorage.Packages.RoactSpring)

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local Size = require(Helpers.Size)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local Text = require(Components.Text)
local Stroke = require(Components.Stroke)
local Corner = require(Components.Corner)
local GreenButton = require(Components.Buttons.GreenButton)
local RedButton = require(Components.Buttons.RedButton)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")

-- Images
local UI = DataCacheController:GetFile("Images")

return function(params: {})
	setmetatable(params, {
		__index = {
			Name = "" :: string,
			Value = true :: boolean,
			Action = function() end,
			hooks = nil,
			Order = 0 :: number,
		},
	})

	local Button = nil
	if params.Value == true then
		Button = GreenButton({
			text = "On",
			pos = UDim2.fromScale(0.837, 0.483),
			size = UDim2.fromScale(0.282, 0.799),
			action = params.Action,
			hooks = params.hooks,
		})
	else
		Button = RedButton({
			text = "Off",
			pos = UDim2.fromScale(0.837, 0.483),
			size = UDim2.fromScale(0.282, 0.799),
			action = params.Action,
			hooks = params.hooks,
		})
	end

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 0.9,
		Size = UDim2.fromScale(0.979, 0.17),
		LayoutOrder = params.Order,
	}, {
		Stroke = Roact.createElement("UIStroke", { Thickness = 2, Color = Color3.fromRGB(25, 25, 25) }),
		Corner = Corner({ radius = 0.3 }),

		Button = Button,
		Title = Text({
			text = params.Name,
			color = Color3.fromRGB(255, 255, 255),
			position = UDim2.fromScale(0.359, 0.488),
			size = UDim2.fromScale(0.611, 0.4),
			backgroundTransparency = 1,
			stroke = 2.2,
		}),
	})
end
