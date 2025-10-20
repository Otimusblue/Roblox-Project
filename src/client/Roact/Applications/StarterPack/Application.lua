--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local StarterPlayerScripts = game:GetService("StarterPlayer").StarterPlayerScripts
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local RoactHooks = require(ReplicatedStorage.Packages.hooks)
local RoduxHooks = require(ReplicatedStorage.Packages.roduxhooks)
local RoactSpring = require(ReplicatedStorage.Packages.RoactSpring)

-- Components
local Components = StarterPlayerScripts.Client.Roact.Components
local Text = require(Components.Text)
local GradientText = require(Components.GradientText)
-- Constants
local Gradients = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.GradientsConstants)

local AspectRatio = require(Components.AspectRatio)
local Image = require(Components.Image)
local Stroke = require(Components.Stroke)
local CloseButton = require(Components.CloseButton)

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local FormatDuration = require(Helpers.FormatDuration)

-- Constants
local FramesConstants = require(StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

-- UI
local UIController = Knit.GetController("UIController")
local DataCacheController = Knit.GetController("DataCacheController")
local UI = DataCacheController:GetFile("Images")


-- Services
local MonetizationService = Knit.GetService("MonetizationService")
local Template = DataCacheController:GetFile("Template")
-- StarterPack
function StarterPack(_, hooks)
	local StarterPacks = Template.Shop.StarterPacks
	local StarterPacksReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.StarterPacksReducer
	end)

	local UIReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.UIReducer
	end)

	local SeasonReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.SeasonReducer
	end)
	local QuestsReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.QuestsReducer
	end)

	local styles, api = RoactSpring.useSpring(hooks, function()
		return {
			sizeAlpha = 1,
		}
	end)
	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = UIReducer.CurrentUI == FramesConstants.StarterPack,
		ZIndex = 100,
	}, {
		BackgroundImage = Image({
			image = StarterPacks[StarterPacksReducer.BoughtStarterPacks].ValueIcons,
			backgroundTransparency = 1,
			position = UDim2.fromScale(0.5, 0.5),
			size = UDim2.fromScale(1, 1),
			index = 100,
			children = {
				AspectRatio = AspectRatio({ ratio = 1 }),

				CloseButton = CloseButton(
					function()
						UIController:HideFrame()
					end,
					hooks,
					{
						pos = UDim2.fromScale(0.931, 0.25),
					}
				),

				Button = Roact.createElement("ImageButton", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Image = StarterPacks[StarterPacksReducer.BoughtStarterPacks].PriceIcon,
					Position = UDim2.fromScale(0.65, 0.65),
					ZIndex = 100,
					Size = styles.sizeAlpha:map(function(sizeAlpha)
						return UDim2.fromScale(sizeAlpha * 0.2, sizeAlpha * 0.1)
					end),
					BackgroundTransparency = 1,

					[Roact.Event.MouseButton1Click] = function()
						UIController:HideFrame()
						MonetizationService:PromptPurchase(StarterPacks[StarterPacksReducer.BoughtStarterPacks].Name, "Packs")
					end,

					[Roact.Event.MouseEnter] = function()
						api.start({ sizeAlpha = 1.05, config = { duration = 0.2 } })
					end,

					[Roact.Event.MouseLeave] = function()
						api.start({ sizeAlpha = 1, config = { duration = 0.2 } })
					end,

					[Roact.Event.MouseButton1Down] = function()
						api.start({ sizeAlpha = 0.905, config = { duration = 0.2 } })
					end,

					[Roact.Event.MouseButton1Up] = function()
						api.start({ sizeAlpha = 1, config = { duration = 0.2 } })
					end,
				}, {
					AspectRatio = AspectRatio({ ratio = 3.5 }),
				}),

				Pet = Image({
					image = StarterPacks[StarterPacksReducer.BoughtStarterPacks].PetIcon,
					position = UDim2.fromScale(0.25, 0.5),
					size = UDim2.fromScale(0.4, 0.4),
					backgroundTransparency = 1,
					index = 100,
					children = {
						AspectRatio = AspectRatio({ ratio = 1 }),

						Text = Text({
							backgroundTransparency = 1,
							color = Color3.fromRGB(249, 221, 74),
							text = "OP PET!",
							position = UDim2.fromScale(0.7, 0.8),
							size = UDim2.fromScale(0.4, 0.15),
							rotation = -15,
							index = 100,
							children = {
								Stroke = Stroke({ thick = 3, color = Color3.fromRGB(234, 65, 67) }),
							},
						}),
						Multiplier = Text({
							backgroundTransparency = 1,
							color = Color3.fromRGB(255, 255, 255),
							text = StarterPacks[StarterPacksReducer.BoughtStarterPacks].Multiplier,
							gradient = Gradients.Rainbow,
							position = UDim2.fromScale(0.3, 0.3),
							size = UDim2.fromScale(0.3, 0.3),
							rotation = -15,
							gradientRotation = 20,
							index = 100,
							children = {
								Stroke = Stroke({ thick = 3, color = Color3.fromRGB(0,0,0) }),
							},
						}),
					},
				}),

				-- Timer = Text({
				-- 	backgroundTransparency = 1,
				-- 	color = Color3.fromRGB(249, 221, 74),
				-- 	text = FormatDuration(20 * 60 - QuestsReducer.PlayTime),
				-- 	position = UDim2.fromScale(0.8, 0.375),
				-- 	size = UDim2.fromScale(0.4, 0.05),
				-- 	index = 100,
				-- 	rotation = 0,
				-- 	children = {
				-- 		Stroke = Stroke({ thick = 3, color = Color3.fromRGB(234, 65, 67) }),
				-- 	},
				-- }),
			},
		}),
	})
end

StarterPack = RoactHooks.new(Roact)(StarterPack)
return StarterPack
