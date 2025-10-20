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
local RoduxHooks = require(ReplicatedStorage.Packages.roduxhooks)
local RoactHooks = require(ReplicatedStorage.Packages.hooks)

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local FormatDuration = require(Helpers.FormatDuration)
local FormatNumber = require(Helpers.Numbers.FormatNumber)
local Size = require(Helpers.Size)

-- Constants
local Gradients = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.GradientsConstants)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local Text = require(Components.Text)
local AspectRatio = require(Components.AspectRatio)
local Image = require(Components.Image)
local Stroke = require(Components.Stroke)
local Corner = require(Components.Corner)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local RewardsController = Knit.GetController("RewardsController")

-- UI
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")

-- RewardsCard
local function RewardCard(params: table, hooks)
	local styles, api = RoactSpring.useSpring(hooks, function()
		return {
			sizeAlpha = 1,
		}
	end)

	local ButtonText = FormatDuration(params.time - params.playerTime)
	if not params.claimed and params.playerTime >= params.time then
		ButtonText = "CLAIM"
	elseif params.claimed then
		ButtonText = "CLAIMED"
	end

	local ButtonColor = Color3.fromRGB(0, 255, 55)
	if params.claimed then
		ButtonColor = Color3.fromRGB(255, 255, 255)
	end

	local BgImage = UI.TR_White
	if params.rewardType == "Pets" then
		BgImage = UI.TR_Gold
	end
	if params.rewardType == "Egg" then
		BgImage = UI.TR_Purple
	end
	if params.rewardType == "Fruit" then
		BgImage = UI.TR_Blue
	end
	if params.claimed == true then
		BgImage = UI.TR_Gray
	end

	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		LayoutOrder = params.id,
	}, {
		Roact.createElement("ImageButton", {
			Image = BgImage,
			Size = Size(styles, { X = 1, Y = 1 }),
			BackgroundTransparency = 1,
			[Roact.Event.MouseButton1Click] = function()
				if not params.claimed then
					RewardsController:ClaimReward(params.id)
				end
			end,
			[Roact.Event.MouseEnter] = function()
				api.start({ sizeAlpha = 1.1, config = { mass = 1, tension = 1000, friction = 50 } })
			end,
			[Roact.Event.MouseLeave] = function()
				api.start({ sizeAlpha = 1 , config = { mass = 1, tension = 1000, friction = 50 }})
			end,
		}, {
			Icon = Image({
				image = UI[params.image],
				backgroundTransparency = 1,
				position = UDim2.fromScale(0.5, 0.45),
				size = UDim2.fromScale(0.75, 0.75),
				order = 1,
				children = { AspectRatio = AspectRatio({ ratio = 1 }) },
			}),
			Time = Text({
				text = ButtonText,
				color = ButtonColor,
				backgroundTransparency = 1,
				position = UDim2.fromScale(0.5, 0.925),
				size = UDim2.fromScale(0.7, 0.215),
				stroke = 2,
			}),

			OP = Text({
				text = "OP!",
				color = Color3.fromRGB(255, 255, 255),
				backgroundTransparency = 1,
				position = UDim2.fromScale(0.2, 0.15),
				size = UDim2.fromScale(0.5, 0.35),
				visible = params.rewardType == "Pets",
				rotation = -15,
				stroke = 2,
				index = 10,
				children = {
					Gradient = Roact.createElement("UIGradient", {
						Color = Gradients.Rainbow,
						Rotation = 75,
					}),
				},
			}),

			Amount = Text({
				text = `x{if typeof(params.amount) == "number" then FormatNumber(params.amount) else "1"}`,
				color = Color3.fromRGB(255, 255, 255),
				backgroundTransparency = 1,
				position = UDim2.fromScale(0.5, 0.7),
				size = UDim2.fromScale(0.5, 0.215),
				stroke = 2,
				index = 10,
			}),

			Claimable = Roact.createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.9, 0.1),
				Size = UDim2.fromScale(0.25, 0.4),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				Visible = not params.claimed and params.playerTime >= params.time,
			}, {
				AspectRatio = AspectRatio({ ratio = 1 }),
				Corner = Corner({ radius = 1 }),
				Stroke = Stroke({ thick = 2 }),

				Text = Text({
					text = "!",
					color = Color3.fromRGB(255, 0, 0),
					backgroundTransparency = 1,
					stroke = 2,
					position = UDim2.fromScale(0.5, 0.5),
					size = UDim2.fromScale(0.99, 0.99),
					rotation = 7.5,
				}),
			}),

			Claimed = Roact.createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.9, 0.1),
				Size = UDim2.fromScale(0.25, 0.4),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				Visible = params.claimed,
			}, {
				AspectRatio = AspectRatio({ ratio = 1 }),
				Corner = Corner({ radius = 1 }),
				Stroke = Stroke({ thick = 2 }),

				Image = Image({
					image = UI.Check,
					backgroundTransparency = 1,
					position = UDim2.fromScale(0.5, 0.5),
					size = UDim2.fromScale(0.7, 0.7),
					rotation = 7.5,
				}),
			}),
		}),
	})
end

RewardCard = RoactHooks.new(Roact)(RewardCard)

return RewardCard