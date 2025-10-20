--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local StarterPlayerScripts = game:GetService("StarterPlayer").StarterPlayerScripts
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local RoactHooks = require(ReplicatedStorage.Packages.hooks)
local RoduxHooks = require(ReplicatedStorage.Packages.roduxhooks)
local RoactSpring = require(ReplicatedStorage.Packages.RoactSpring)

-- Components
local Components = StarterPlayerScripts.Client.Roact.Components
local UIButton = require(Components.UIButton)
local CTA = require(script.Parent.RightFrame.CTAbutton)

-- Constants
local FramesConstants = require(StarterPlayerScripts.Client.Roact.Constants.FramesConstants)
-- Controllers
local UIController = Knit.GetController("UIController")
-- UI
local DataCacheController = Knit.GetController("DataCacheController")
local Text = require(Components.Text)
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")

-- LeftFrame
function BottomFrame(_, hooks)
	local function IsPlayerOnMobile()
		return UserInputService.TouchEnabled
	end
	local styles, api = RoactSpring.useSpring(hooks, function()
		return {
			sizeAlpha = 1,
		}
	end)

	local StarterPacks = Template.Shop.StarterPacks
	local StarterPacksReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.StarterPacksReducer
	end)
	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = if IsPlayerOnMobile() then UDim2.fromScale(0.5, 1.25) else UDim2.fromScale(0.5, 1.25),
		Size = UDim2.fromScale(0.111, 0.355),
		ZIndex = 1,
	}, {

		UIAspectRatioConstraint = Roact.createElement("UIAspectRatioConstraint", {
			AspectRatio = 0.6,
		}),
		StarterPack = Roact.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(-0.6, 0.4),
			Size = UDim2.fromScale(1.2, 1.2),
			BackgroundTransparency = 1,
		}, {
			UIAspectRatioConstraint = Roact.createElement("UIAspectRatioConstraint", {
				AspectRatio = 1,
			}),
			--[[StarterPack = Roact.createElement(CTA, {
				upperText = "LIMITED!",
				bottomText = "",
				image = StarterPacks[StarterPacksReducer.BoughtStarterPacks].ShopIcon,
				frame = FramesConstants.Store,
				link = function()
					local SoundController = Knit.GetController("SoundController")
					--SoundController:CreateSound(Players.LocalPlayer.Character, "UI_Open")

					UIController:ShowFrame({ frame = "StarterPack" })
				end,
				size = styles.sizeAlpha:map(function(sizeAlpha)
					return Vector2.fromScale(sizeAlpha * 0.9, sizeAlpha * 0.9)
				end),
				position = Vector2.new(0.1, 0),
			}),]]
		}),

		Click = UIButton({
			background = UI.Blue_Background,
			icon = UI.Grey_Click,
			text = "Click",
			pos = UDim2.fromScale(0.24, 0.34),
			size = UDim2.fromScale(0.9, 0.4),
			order = 3,
			frame = "",
			hooks = hooks,
			hover = false,
		}),
	})
end

BottomFrame = RoactHooks.new(Roact)(BottomFrame)
return BottomFrame
