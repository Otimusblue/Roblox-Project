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
local ImageButton = require(Components.ImageButton)
local Text = require(Components.Text)
local AspectRatio = require(Components.AspectRatio)
local List = require(Components.List)
local Grid = require(Components.Grid)

-- Frames
local Frames = script.Parent.Frames
local AuraCard = require(Frames.AuraCard)

-- Constants
local FramesConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local StoreController = Knit.GetController("StoreController")
local MonetizationController = Knit.GetController("MonetizationController")

-- UI
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")

function Aura(_, hooks)
	local UIReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.UIReducer
	end)
	local AuraReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.AuraReducer
	end)


	local Auras = {}
	for index, Aura in pairs(Template.Auras) do
		Auras[index] = AuraCard({
			id = index,
			name = Aura.Name,
			displayName = Aura.DisplayName,
			price = Aura.Price,
			image = Aura.Image,
			possessed = table.find(AuraReducer.Auras, index) ~= nil,
			equipped = AuraReducer.CurrentAura == index,
			multiplier = Aura.Multiplier,
			VIP = Aura.VIP,
			speed = Aura.Speed,
		}, hooks)
	end

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, {
		Content = White_Background({
			title = "Auras",
			size = UDim2.fromScale(1, 0.65),
			pos = UDim2.fromScale(0.5, 0.5),
			ratio = 1.45,
			condition = UIReducer.CurrentUI == FramesConstants.Aura,
			align = Enum.TextXAlignment.Left,
			hooks = hooks,
		}, {
			Skip1Aura = ImageButton({
				image = UI.Yellow_Button,
				backgroundTransparency = 1,
				size = UDim2.fromScale(0.242, 0.118),
				position = UDim2.fromScale(0.544, -0.003),
				action = function()
					StoreController:BuyItem({ name = "Aura - Skip 1" })
				end,
				children = {
					AspectRatio = AspectRatio({ ratio = 3 }),
					Title = Text({
						text = "Skip 1 Aura",
						backgroundTransparency = 1,
						color = Color3.fromRGB(255, 255, 255),
						position = UDim2.fromScale(0.5, 0.5),
						size = UDim2.fromScale(0.83, 0.597),
						stroke = 2,
					}),
					Price = Text({
						text = `{Template.Messages.Robux_Icon} {MonetizationController:GetPrice("Aura - Skip 1")}`,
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
					StoreController:BuyItem({ name = "Aura - Buy All" })
				end,
				children = {
					AspectRatio = AspectRatio({ ratio = 3 }),
					Title = Text({
						text = "Buy All",
						backgroundTransparency = 1,
						color = Color3.fromRGB(255, 255, 255),
						position = UDim2.fromScale(0.5, 0.5),
						size = UDim2.fromScale(0.83, 0.597),
						stroke = 2,
					}),
					Price = Text({
						text = `{Template.Messages.Robux_Icon} {MonetizationController:GetPrice("Aura - Buy All")}`,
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
				Position = UDim2.fromScale(0.5, 0.58),
				Size = UDim2.fromScale(0.95, 1),
				BackgroundTransparency = 1,
			}, {
				AspectRatio = AspectRatio({ ratio = 1.65 }),
				List = List({
					fillDirection = Enum.FillDirection.Vertical,
					horizontalAlignment = Enum.HorizontalAlignment.Left,
					verticalAlignment = Enum.VerticalAlignment.Top,
				}),

				ScrollingFrame = Roact.createElement("ScrollingFrame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.495, 0.479),
					Size = UDim2.fromScale(1, 1),
					ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
					AutomaticCanvasSize = Enum.AutomaticSize.XY,
					ScrollingDirection = Enum.ScrollingDirection.XY,
					ScrollBarImageTransparency = 0.32,
					ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
					ScrollBarThickness = 0,
					ClipsDescendants = true,
					BorderSizePixel = 0,
					CanvasSize = UDim2.fromScale(0, 2),
				}, {
					Padding = Roact.createElement("UIPadding", {
						PaddingTop = UDim.new(0.02, 0),
						PaddingBottom = UDim.new(0.02, 0),
						PaddingLeft = UDim.new(0.02, 0),
						PaddingRight = UDim.new(0.02, 0),
					}),
					Grid = Grid({
						cellPadding = UDim2.fromScale(0.01, 0.02),
						cellSize = UDim2.fromScale(0.23, 0.47),
						fillDirection = Enum.FillDirection.Horizontal,
						horizontalAlignment = Enum.HorizontalAlignment.Left,
						verticalAlignment = Enum.VerticalAlignment.Top,
					}),
					Roact.createFragment(Auras),
				}),
			}),
		}),
	})
end

Aura = RoactHooks.new(Roact)(Aura)
return Aura
