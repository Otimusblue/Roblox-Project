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
local List = require(Components.List)
local White_Background = require(Components.Main.White_Background)

-- Controllers
local SettingsController = Knit.GetController("SettingsController")
local DataCacheController = Knit.GetController("DataCacheController")
local UIController = Knit.GetController("UIController")

-- Constants
local FramesConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

-- Frames
local Frames = script.Parent.Frames
local VolumeSlider = require(Frames.Slider)
local Item = require(Frames.Item)

-- Datas
local PlayerTemplate = DataCacheController:GetFile("Player")
local SoundController = Knit.GetController("SoundController")

local UserInputService = game:GetService("UserInputService") -- Add this service

function Settings(_, hooks)
	local UIReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.UIReducer
	end)
	local SettingsReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.SettingsReducer
	end)

	local Settings = {}

	Settings["UI_Volume"] = VolumeSlider({
		Name = "UI",
		Value = SettingsReducer.UI_Volume,
		OnChange = function(value)
			SoundController:SetGlobalVolume("UI", value)
		end,
		OnToggle = function(enabled)
			if enabled then
				SoundController:SetGlobalVolume("UI", 100)
			else
				SoundController:SetGlobalVolume("UI", 0)
			end
		end,
		hooks = hooks,
		isLarge = true, -- New prop for 90% width
		Order = 1,
	})

	Settings["Music_Volume"] = VolumeSlider({
		Name = "Ambients",
		Value = SettingsReducer.Music_Volume,
		OnChange = function(value)
			SoundController:SetGlobalVolume("MUSIC", value)
		end,
		OnToggle = function(enabled)
			if enabled then
				SoundController:SetGlobalVolume("MUSIC", 100)
			else
				SoundController:SetGlobalVolume("MUSIC", 0)
			end
		end,
		hooks = hooks,
		isLarge = true,
		Order = 2,
	})

	Settings["Effects_Volume"] = VolumeSlider({
		Name = "Effect & Music",
		Value = SettingsReducer.MISC_Volume,
		OnChange = function(value)
			SoundController:SetGlobalVolume("MISC", value)
		end,
		OnToggle = function(enabled)
			SoundController:ToggleGlobalVolume("MISC", enabled)
		end,
		hooks = hooks,
		isLarge = true,
		Order = 3,
	})

	Settings["Trade"] = Item({
		Name = "Trade",
		Value = SettingsReducer.Trade,
		Action = function()
			SettingsController:Toggle("Trade")
		end,
		hooks = hooks,
		Order = 4,
	})

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.5, 0.6),
		BackgroundTransparency = 1,
	}, {
		Content = White_Background({
			title = "Settings",
			size = UDim2.fromScale(0.75, 1),
			pos = UDim2.fromScale(0.5, 0.5),
			ratio = 1.3,
			condition = UIReducer.CurrentUI == FramesConstants.Settings,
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
				ScrollingDirection = Enum.ScrollingDirection.XY,
				ScrollBarImageTransparency = 0.32,
				ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
				ScrollBarThickness = 4, -- Added visible scrollbar for mobile
				ClipsDescendants = true,
				BorderSizePixel = 0,
				CanvasSize = UDim2.fromScale(0, 1),
			}, {
				Container = Roact.createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0.95, 0.95),
				}, {
					List = List({
						padding = UDim.new(0.04, 0),
						fillDirection = Enum.FillDirection.Vertical,
						horizontalAlignment = Enum.HorizontalAlignment.Center,
						verticalAlignment = Enum.VerticalAlignment.Top,
					}),

					Roact.createFragment(Settings),
				}),
			}),
		}),
	})
end

Settings = RoactHooks.new(Roact)(Settings)
return Settings
