--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local Players = game:GetService("Players")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local RoactHooks = require(ReplicatedStorage.Packages.hooks)
local RoduxHooks = require(ReplicatedStorage.Packages.roduxhooks)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local Grid = require(Components.Grid)
local White_Background = require(Components.Main.White_Background)

-- Services
local DataService = Knit.GetService("DataService")

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local UIController = Knit.GetController("UIController")
local TeleportController = Knit.GetController("TeleportController")

-- Constants
local FramesConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

-- Frames
local Frames = script.Parent.Frames
local Item = require(Frames.Item)

-- Datas
local Template = DataCacheController:GetFile("Template")

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local FindValue = require(Helpers.Table.FindValue)

-- Travel
function Travel(_, hooks)
	local UIReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.UIReducer
	end)
	local AreaReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.AreaReducer
	end)

	local teleporters = {}
	-- local n = 0
	for zoneId, teleporter in Template.Areas do
		if table.find(AreaReducer.Areas, teleporter.Id) ~= nil then
			teleporters[teleporter.Name] = Item({
				id = teleporter.Id,
				name = teleporter.Name,
				price = 0,
				unlocked = true,
				order = teleporter.Order,
				action = function()
					DataService:GetData(Players.LocalPlayer):andThen(function(playerData)
						-- if FindValue(playerData.Gamepasses, "Teleport") then
						-- 	if AutoController.IsAutoWinning or AutoController.BlockAutoWin then return end
						-- 	TeleportController:RequestTeleport(teleporter.Id)
						-- 	UIController:HideFrame()
						-- else
						-- 	MonetizationService:PromptPurchase("Teleport", "GamePasses")
						-- end
						TeleportController:RequestTeleport(teleporter.Id)
						UIController:HideFrame()
					end)
				end,
				hooks = hooks,
			})
		else
			teleporters[teleporter.Name] = Item({
				id = teleporter.Id,
				name = teleporter.Name,
				price = teleporter.Price, -- Template.Areas[teleporter.Name].Price,
				unlocked = false,
				order = teleporter.Order,
				action = function()
					UIController:BuyArea(teleporter)
				end,
				hooks = hooks,
			})
		end
		-- n += 1
	end

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.5, 0.6),
		BackgroundTransparency = 1,
	}, {
		Content = White_Background({
			title = "Travel",
			size = UDim2.fromScale(0.5, 1),
			pos = UDim2.fromScale(0.5, 0.5),
			ratio = 0.75,
			condition = UIReducer.CurrentUI == FramesConstants.Travel,
			align = Enum.TextXAlignment.Left,
			hooks = hooks,
		}, {
			ScrollingFrame = Roact.createElement("ScrollingFrame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.9, 0.9),
				ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
				AutomaticCanvasSize = Enum.AutomaticSize.XY,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ScrollBarImageTransparency = 0.32,
				ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
				ScrollBarThickness = 5,
				ClipsDescendants = true,
				BorderSizePixel = 0,
				CanvasSize = UDim2.fromScale(0, 3),
			}, {
				Container = Roact.createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0.95, 0.95),
				}, {
					Grid = Grid({
						cellPadding = UDim2.fromScale(0, 0.1),
						cellSize = UDim2.fromScale(0.9, 0.25),
						fillDirection = Enum.FillDirection.Horizontal,
						horizontalAlignment = Enum.HorizontalAlignment.Center,
						verticalAlignment = Enum.VerticalAlignment.Top,
						fillDirectionMaxCells = 1,
					}),

					Roact.createFragment(teleporters),
				}),
			}),
		}),
	})
end

Travel = RoactHooks.new(Roact)(Travel)
return Travel
