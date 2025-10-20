--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local RoactHooks = require(ReplicatedStorage.Packages.hooks)
local RoduxHooks = require(ReplicatedStorage.Packages.roduxhooks)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local CloseButton = require(Components.CloseButton)
local AspectRatio = require(Components.AspectRatio)
local Title = require(Components.Main.Title)
local Log = require(script.Parent.Log)

local FramesConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

-- Controllers
local SettingsController = Knit.GetController("SettingsController")
local DataCacheController = Knit.GetController("DataCacheController")
local UIController = Knit.GetController("UIController")
local UpdateLogController = Knit.GetController("UpdateLogController")

local UI = DataCacheController:GetFile("Images")

-- Constants

function UpdateLog(_, hooks)
	local UIReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.UIReducer
	end)
	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(0.5, 0.6),
	}, {

		Content = Roact.createElement("ImageLabel", {
			Image = UI.White_Background,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.75, 1),
			Visible = UIReducer.CurrentUI == FramesConstants.UpdateLog,
			ImageColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
		}, {
			Ratio = AspectRatio({ ratio = 1.3 }),
			Close = CloseButton(function()
				UIController:HideFrame()
				UpdateLogController:SetAlreadyRead()
			end, hooks, { pos = UDim2.fromScale(0.931, -0.041) }),

			TitleShadow = Title({ title = "Update Log", shadow = true, align = Enum.TextXAlignment.Left }),
			TextTitle = Title({ title = "Update Log", align = Enum.TextXAlignment.Left }),

			UpdateVerText = Roact.createElement("TextLabel", {
				TextWrapped = true,
				TextColor3 = Color3.fromHex("ffffff"),
				Text = "Update 4",
				TextScaled = true,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Font = 26,
				BackgroundTransparency = 1,
				TextXAlignment = 0,
				Position = UDim2.fromScale(0.85, 0.975),
				ZIndex = 101,
				TextSize = 14,
				Size = UDim2.fromScale(0.25, 0.1),
			}, {
				UIStroke = Roact.createElement("UIStroke", {
					Color = Color3.fromHex("191919"),
					Thickness = 2.487,
				}),
			}),

			DateText = Roact.createElement("TextLabel", {
				TextWrapped = true,
				TextColor3 = Color3.fromHex("ffffff"),
				Text = "30/7/2025",
				TextScaled = true,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Font = 26,
				BackgroundTransparency = 1,
				TextXAlignment = 0,
				Position = UDim2.fromScale(0.5, 0.1),
				ZIndex = 101,
				TextSize = 14,
				Size = UDim2.fromScale(0.25, 0.1),
			}, {
				UIStroke = Roact.createElement("UIStroke", {
					Color = Color3.fromHex("191919"),
					Thickness = 2.487,
				}),
			}),

			ScrollingFrame = Roact.createElement("ScrollingFrame", {
				ScrollBarImageColor3 = Color3.fromHex("000000"),
				ScrollBarImageTransparency = 0.32,
				ScrollBarThickness = 4,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.525),
				AutomaticCanvasSize = 3,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(0.9, 0.75),
			}, {
				Update1 = Log({
					Text = "🎯 OFFLINE TRAINING 🎯",
					Color = Color3.fromRGB(115, 211, 255),
					Index = 1,
				}, hooks),
				UIPadding = Roact.createElement("UIPadding", {
					PaddingTop = UDim.new(0.01, 0),
					PaddingLeft = UDim.new(0.005, 0),
					PaddingRight = UDim.new(0.005, 0),
				}),
				List = Roact.createElement("UIListLayout", {
					SortOrder = 2,
					HorizontalAlignment = 0,
					Padding = UDim.new(0.04, 0),
				}),
			}),
		}),
	})
end

UpdateLog = RoactHooks.new(Roact)(UpdateLog)
return UpdateLog
