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
local SniperCard = require(Frames.SniperCard)

-- Constants
local FramesConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local StoreController = Knit.GetController("StoreController")
local MonetizationController = Knit.GetController("MonetizationController")

-- UI
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")

function Sniper(_, hooks)
	local UIReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.UIReducer
	end)
	local SniperReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.SniperReducer
	end)


	local Snipers = {}
	for index, Sniper in pairs(Template.Guns) do
		Snipers[index] = SniperCard({
			id = index,
			name = Sniper.Name,
			displayName = Sniper.DisplayName,
			price = Sniper.Price,
			image = Sniper.Image,
			possessed = table.find(SniperReducer.Snipers, index) ~= nil,
			equipped = SniperReducer.CurrentSniper == index,
			multiplier = Sniper.Multiplier,
			VIP = Sniper.VIP,
			Reward = Sniper.Reward,
			Boss = Sniper.Boss,
			power = Sniper.Power,
			order = Sniper.Order,
		}, hooks)
	end

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, {
		Content = White_Background({
			title = "Gun",
			size = UDim2.fromScale(1, 0.65),
			pos = UDim2.fromScale(0.5, 0.5),
			ratio = 1.45,
			condition = UIReducer.CurrentUI == FramesConstants.Sniper,
			align = Enum.TextXAlignment.Left,
			hooks = hooks,
		}, {
			Container = Roact.createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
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
					CanvasSize = UDim2.fromScale(0, 7),
				}, {
					Padding = Roact.createElement("UIPadding", {
						PaddingTop = UDim.new(0, 0),
						PaddingBottom = UDim.new(0.02, 0),
						PaddingLeft = UDim.new(0.02, 0),
						PaddingRight = UDim.new(0.02, 0),
					}),
					Grid = Grid({
						cellPadding = UDim2.fromScale(0.01, 0.02),
						cellSize = UDim2.fromScale(0.314, 0.7),
						fillDirection = Enum.FillDirection.Horizontal,
						horizontalAlignment = Enum.HorizontalAlignment.Left,
						verticalAlignment = Enum.VerticalAlignment.Top,
					}),
					Roact.createFragment(Snipers),
				}),
			}),
		}),
	})
end

Sniper = RoactHooks.new(Roact)(Sniper)
return Sniper
