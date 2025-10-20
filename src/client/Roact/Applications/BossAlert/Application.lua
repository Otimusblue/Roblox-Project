--[=[
    Owner: ultim_2503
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
local Text = require(Components.Text)
local Stroke = require(Components.Stroke)

-- BossAlert
function BossAlert(_, hooks)
	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 0,
	}, {
		BattleText = Text({
			AnchorPoint = Vector2.new(0.5, 0.5),
			backgroundTransparency = 1,
			color = Color3.fromRGB(255, 255, 255),
			text = "Boss fight will start soon",
			size = UDim2.fromScale(0.271, 0.098),
			position = UDim2.fromScale(0.480, 0.230),
			textScaled = true,
			--rotation = 0,
			children = {
				Stroke = Stroke({ thick = 1, color = Color3.fromRGB(0, 0, 0) }),
			},
			index = 0,
		}),
	})
end

BossAlert = RoactHooks.new(Roact)(BossAlert)
return BossAlert
