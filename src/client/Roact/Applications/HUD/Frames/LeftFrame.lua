--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local StarterPlayerScripts = game:GetService("StarterPlayer").StarterPlayerScripts
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local RoactHooks = require(ReplicatedStorage.Packages.hooks)
local RoduxHooks = require(ReplicatedStorage.Packages.roduxhooks)
local CTA = require(script.Parent.RightFrame.CTAbutton)
-- Components
local Components = StarterPlayerScripts.Client.Roact.Components
local UIButton = require(Components.UIButton)
local Text = require(Components.Text)
local Gradient = require(Components.Gradient)

-- Constants
local FramesConstants = require(StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

-- UI
local DataCacheController = Knit.GetController("DataCacheController")
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")
-- LeftFrame
function LeftFrame(_, hooks)
	local RejoinReducer = RoduxHooks.useSelector(hooks, function(state) return state.RejoinReducer end)
	local NotificationReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.NotificationReducer
	end)
	local RebirthNotif = NotificationReducer.Notifications["Rebirth"]
	local AreaNotif = NotificationReducer.Notifications["Areas"]
	local AuraNotif = NotificationReducer.Notifications["Auras"]
	local StoreNotif = NotificationReducer.Notifications["Store"]
	local SniperNotif = NotificationReducer.Notifications["Snipers"]
	local function IsPlayerOnMobile()
		return UserInputService.TouchEnabled
	end

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = if IsPlayerOnMobile() then UDim2.fromScale(0.065, 0.45) else UDim2.fromScale(0.065, 0.5),
		Size = UDim2.fromScale(0.111, 0.355),
		ZIndex = 1,
	}, {
		UIAspectRatioConstraint = Roact.createElement("UIAspectRatioConstraint", {
			AspectRatio = 0.8,
		}),
        Rejoin = Roact.createElement(CTA, {
            bottomText="REJOIN PET",
            upperText="📅",
            image = UI.Rejoin_Pet,
            frame = FramesConstants.Rejoin,
            size =  Vector2.new(0.6, 0.6),
            position = Vector2.new(0.1,-1.05),
			Visible = not RejoinReducer.ClaimedRejoinPet
        }),
		Buttons = Roact.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.45, 0.5),
			Size = UDim2.fromScale(0.95, 1),
			BackgroundTransparency = 1,
		}, {

			UIGrid = Roact.createElement("UIGridLayout", {
				CellPadding = UDim2.fromScale(0.01, 0.01),
				CellSize = UDim2.fromScale(0.49, 0.39),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				FillDirectionMaxCells = 2,
				SortOrder = Enum.SortOrder.LayoutOrder,
				StartCorner = Enum.StartCorner.TopLeft,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),

			Store = UIButton({
				background = UI.Gold_Background,
				icon = UI.Store,
				text = "Store",
				pos = UDim2.fromScale(0.275, 0.015),
				size = UDim2.fromScale(0.4, 0.3),
				order = 1,
				frame = FramesConstants.Store,
				hooks = hooks,
				notifs = StoreNotif,
				aspectRatio = 1,
				animate = true,
			}),
			Pets = UIButton({
				background = UI.Blue_Background,
				icon = UI.Pets,
				text = "Pets",
				pos = UDim2.fromScale(0.275, 0.015),
				size = UDim2.fromScale(0.4, 0.3),
				order = 2,
				frame = FramesConstants.Inventory,
				hooks = hooks,
				aspectRatio = 1,
			}),
			Rebirth = UIButton({
				background = UI.Blue_Background,
				icon = UI.Rebirth,
				text = "Rebirth",
				pos = UDim2.fromScale(0.275, 0.015),
				size = UDim2.fromScale(0.4, 0.3),
				order = 3,
				frame = FramesConstants.Rebirth,
				hooks = hooks,
				notifs = RebirthNotif,
				aspectRatio = 1,
			}),
			Travel = UIButton({
				background = UI.Blue_Background,
				icon = UI.Travel,
				text = "Travel",
				pos = UDim2.fromScale(0.275, 0.015),
				size = UDim2.fromScale(0.4, 0.3),
				order = 4,
				frame = FramesConstants.Travel,
				hooks = hooks,
				notifs = AreaNotif,
				aspectRatio = 1,
			}),
			Auras = UIButton({
				background = UI.Blue_Background,
				icon = UI.Auras,
				text = "Aura",
				pos = UDim2.fromScale(0.275, 0.015),
				size = UDim2.fromScale(0.4, 0.3),
				order = 5,
				frame = FramesConstants.Aura,
				hooks = hooks,
				aspectRatio = 1,
				notifs = AuraNotif,
			}),
			Invite = UIButton({
				background = UI.Blue_Background,
				icon = UI.Invite,
				text = "Invite",
				pos = UDim2.fromScale(0.275, 0.015),
				size = UDim2.fromScale(0.4, 0.3),
				order = 6,
				frame = FramesConstants.Friends,
				hooks = hooks,
				aspectRatio = 1,
			}),
			Codes = UIButton({
				background = UI.Blue_Background,
				icon = UI.Codes,
				text = "Codes",
				pos = UDim2.fromScale(0.275, 0.015),
				size = UDim2.fromScale(0.4, 0.3),
				order = 7,
				hooks = hooks,
				frame = FramesConstants.Codes,
				visible = false,
				aspectRatio = 1,
			}),
			Dances = UIButton({
				background = UI.Blue_Background,
				icon = UI.Snipers,
				text = "Guns",
				pos = UDim2.fromScale(0.275, 0.015),
				size = UDim2.fromScale(0.4, 0.3),
				order = 7,
				hooks = hooks,
				frame = FramesConstants.Sniper,
				visible = true,
				aspectRatio = 1,
				notifs = SniperNotif,
			}),
			Trading = UIButton({
				background = UI.Blue_Background,
				icon = UI.Trading,
				text = "Trading",
				pos = UDim2.fromScale(0.275, 0.015),
				size = UDim2.fromScale(0.4, 0.3),
				order = 8,
				hooks = hooks,
				frame = FramesConstants.TradeList,
				aspectRatio = 1,
			}),
		}),
	})
end

LeftFrame = RoactHooks.new(Roact)(LeftFrame)
return LeftFrame
