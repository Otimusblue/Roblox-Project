--[=[
    Owner: JustStop__
    Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local TweenService = game:GetService("TweenService")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local RoduxHooks = require(ReplicatedStorage.Packages.roduxhooks)

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local FormatDuration = require(Helpers.FormatDuration)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local Text = require(Components.Text)
local AspectRatio = require(Components.AspectRatio)
local Image = require(Components.Image)
local Corner = require(Components.Corner)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local DailyRewardsController = Knit.GetController("DailyRewardsController")
local NotificationController = Knit.GetController("NotificationController")

-- UI
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")

-- Animation Settings
local HOVER_SCALE = 1.05
local CLICK_SCALE = 0.95
local TWEEN_DURATION = 0.15
local TWEEN_INFO = TweenInfo.new(TWEEN_DURATION, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- Helper function to scale UDim2
local function scaleUDim2(udim2, scale)
	return UDim2.new(udim2.X.Scale * scale, udim2.X.Offset * scale, udim2.Y.Scale * scale, udim2.Y.Offset * scale)
end

-- RewardsCard
return function(params: table, hooks)
	setmetatable(params, {
		__index = {
			id = 0 :: number,
			amount = 0 :: number,
			claimed = false :: boolean,
			currency = "" :: string,
			image = "" :: string,
			name = "" :: string,
			reward = "" :: string,
			time = 0 :: number,
			size = UDim2.fromScale(0.3, 0.45) :: UDim2,
			gradColor = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("ffffff")),
				ColorSequenceKeypoint.new(0.5, Color3.fromHex("ff5dfc")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("b300ff")),
			}),
			gradRotation = 30,
			exclusive = false :: boolean,
		},
	})

	local DailyRewardsReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.DailyRewardsReducer
	end)

	-- local _ = RoduxHooks.useSelector(hooks, function(state)
	-- 	return state.RewardsReducer
	-- end) -- Called so it updates the timer but we won't use it.

	local canBeClaimed = false
	if
		not params.claimed
		and os.time() - DailyRewardsReducer.lastRedeemedTimestamp >= 86400
		and params.id == DailyRewardsReducer.lastRedeemedId + 1
	then
		canBeClaimed = true
	elseif
		not params.claimed
		and params.id > DailyRewardsReducer.lastRedeemedId
		and params.id ~= DailyRewardsReducer.lastRedeemedId + 1
	then
		canBeClaimed = false
	end

	-- Create a reference to store the button instance
	local buttonRef = Roact.createRef()

	-- Animation functions
	local function animateHover()
		local button = buttonRef:getValue()
		if button then
			TweenService:Create(button, TWEEN_INFO, {
				Size = scaleUDim2(params.size, HOVER_SCALE),
			}):Play()
		end
	end

	local function animateNormal()
		local button = buttonRef:getValue()
		if button then
			TweenService:Create(button, TWEEN_INFO, {
				Size = params.size,
			}):Play()
		end
	end

	local function animateClick()
		local button = buttonRef:getValue()
		if button then
			TweenService
				:Create(button, TweenInfo.new(TWEEN_DURATION / 2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Size = scaleUDim2(params.size, CLICK_SCALE),
				})
				:Play()
		end
	end

	return Roact.createElement("ImageButton", {
		Image = if params.exclusive then UI.UI_FrameDailyOP else UI.Vertical_Background,
		BackgroundTransparency = 1,
		LayoutOrder = params.id,
		Size = params.size,
		Interactable = not params.claimed,
		[Roact.Ref] = buttonRef,

		[Roact.Event.MouseEnter] = animateHover,
		[Roact.Event.MouseLeave] = animateNormal,
		[Roact.Event.MouseButton1Down] = animateClick,
		[Roact.Event.MouseButton1Up] = animateHover,

		[Roact.Event.MouseButton1Click] = function()
			print("Claimed reward: " .. params.id)
			if not params.claimed and params.id == DailyRewardsReducer.lastRedeemedId + 1 then
				DailyRewardsController:ClaimReward(params.id)
			elseif not params.claimed and params.id ~= DailyRewardsReducer.lastRedeemedId + 1 then
				NotificationController:Notify({
					tag = "RewardCard",
					text = "You need to claim the previous rewards first!",
					type = "ERROR",
				})
			end
			animateHover()
		end,
	}, {
		UIGradient = Roact.createElement("UIGradient", {
			Color = params.gradColor,
			Rotation = params.gradRotation,
		}),

		DayText = Text({
			text = "Day " .. params.id,
			color = Color3.fromRGB(255, 255, 255),
			stroke = 1.8,
			backgroundTransparency = 1,
			position = UDim2.fromScale(0.5, 0.05),
			size = UDim2.fromScale(0.7, 0.2),
			index = 12,
		}),

		ShadowDayText = Text({
			text = "Day " .. params.id,
			color = Color3.fromRGB(0, 0, 0),
			stroke = 1.8,
			backgroundTransparency = 1,
			position = UDim2.fromScale(0.5, 0.06),
			size = UDim2.fromScale(0.7, 0.2),
			index = 11,
		}),

		NameText = Text({
			text = params.name:gsub("MONEY_1", Template.Economy.Money1):gsub("MONEY_2", Template.Economy.Money2),
			color = Color3.fromRGB(255, 255, 0),
			stroke = 1.8,
			backgroundTransparency = 1,
			position = UDim2.fromScale(0.5, 0.825),
			size = if params.exclusive then UDim2.fromScale(0.8, 0.25) else UDim2.fromScale(0.7, 0.2),
			index = 4,
		}),

		ShadowNameText = Text({
			text = params.name:gsub("MONEY_1", Template.Economy.Money1):gsub("MONEY_2", Template.Economy.Money2),
			color = Color3.fromRGB(0, 0, 0),
			stroke = 1.8,
			backgroundTransparency = 1,
			position = UDim2.fromScale(0.5, 0.836),
			size = if params.exclusive then UDim2.fromScale(0.8, 0.25) else UDim2.fromScale(0.7, 0.2),
			index = 3,
			visible = params.exclusive,
		}),

		IconMask = Roact.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.9, 0.9),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
		}, {
			Icon = Image({
				image = UI[params.image],
				backgroundTransparency = 1,
				position = UDim2.fromScale(0.5, 0.45),
				size = if params.exclusive then UDim2.fromScale(1.5, 1.5) else UDim2.fromScale(0.7, 0.7),
				order = 1,
				children = { AspectRatio = AspectRatio({ ratio = 1 }) },
				index = 2,
			}),
			Ray = Image({
				image = UI["UI_Ray"],
				backgroundTransparency = 1,
				position = UDim2.fromScale(0.5, 0.45),
				size = UDim2.fromScale(2, 2),
				order = 1,
				children = { AspectRatio = AspectRatio({ ratio = 1 }) },
				index = 1,
				visible = params.exclusive,
			}),
		}),

		CanBeClaimed = Text({
			text = "Claim",
			color = Color3.fromRGB(68, 255, 68),
			stroke = 1.8,
			backgroundTransparency = 1,
			position = UDim2.fromScale(0.5, 0.5),
			size = UDim2.fromScale(0.7, 0.2),
			index = 9,
			visible = canBeClaimed,
		}),

		Claimed = Roact.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 0.4,
			BackgroundColor3 = Color3.fromRGB(0, 255, 0),
			Visible = params.claimed,
			ZIndex = 10,
		}, {
			Corner = Corner({ radius = 0.1 }),
			BoughtText = Text({
				text = "Claimed!",
				color = Color3.fromRGB(255, 255, 255),
				position = UDim2.fromScale(0.5, 0.5),
				size = UDim2.fromScale(0.7, 0.3),
				backgroundTransparency = 1,
				stroke = 3,
				index = 11,
			}),
		}),
	})
end
