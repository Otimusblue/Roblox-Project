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
local Sound = require(ReplicatedStorage.Packages.Sound)

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local FormatNumber = require(Helpers.Numbers.FormatNumber)
local Size = require(Helpers.Size)


-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local Text = require(Components.Text)
local AspectRatio = require(Components.AspectRatio)
local Corner = require(Components.Corner)
local Stroke = require(Components.Stroke)
local List = require(Components.List)
local Image = require(Components.Image)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local GunsController = Knit.GetController("GunsController")
local MonetizationController = Knit.GetController("MonetizationController")
local StoreController = Knit.GetController("StoreController")
local UIController = Knit.GetController("UIController")

-- UI
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")

-- Constants
local FramesConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

-- SniperCard
return function(params: table, hooks)
	setmetatable(params, {
		__index = {
			id = "" :: string,
			name = "" :: string,
			price = 0 :: number,
			color = Color3.fromRGB(255, 255, 255) :: Color3,
			possessed = false :: boolean,
			equipped = false :: boolean,
			power = 1 :: number,
			image = "" :: string,
			VIP = false :: boolean,
			Reward = false :: boolean,
			Boss = false :: boolean,
			multiplier = 1 :: number,
			order = 0 :: number,
		},
	})
	local styles, api = RoactSpring.useSpring(hooks, function()
		return {
			sizeAlpha = 1,
		}
	end)

	local ButtonText = ""
	if params.possessed and not params.equipped then
		ButtonText = "Equip"
	elseif params.possessed and params.equipped then
		ButtonText = "Equipped"
	end

	local ButtonColor = Color3.fromRGB(255, 255, 255)
	if params.possessed and params.equipped then
		ButtonColor = Color3.fromRGB(180, 180, 180)
	end

	return Roact.createElement("ImageLabel", {
		Image = UI.Vertical_Background,
		BackgroundTransparency = 1,
		LayoutOrder = params.order,
		ImageColor3 = if params.VIP then Color3.fromRGB(255, 245, 220)
					  elseif params.Reward then Color3.fromRGB(245, 220, 255)
					  elseif params.Boss then Color3.fromRGB(255, 200, 200)
					  else Color3.fromRGB(255, 255, 255),
	}, {
		AuraImage = Roact.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.35),
			Size = UDim2.fromScale(1, 1),
			Image = params.image,
			BackgroundTransparency = 1,
			ImageTransparency = 0,
			ImageColor3 = params.color or Color3.fromRGB(255, 255, 255),
			ZIndex = 2,
		}, {
			AspectRatio = AspectRatio({ ratio = 1 }),
			-- Corner = Corner({ radius = 0.5 }), -- Coins arrondis
			UIGradient = Roact.createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 0.2),
				}),
			}),
		}),
		PremiumBadge = params.VIP and Roact.createElement("ImageLabel", {
			Image = UI.Premium,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.2, 0.2),
			Position = UDim2.fromScale(0.85, 0.1),
			AnchorPoint = Vector2.new(0.5, 0.5),
		}, {
			AspectRatio = AspectRatio({ ratio = 1 }),
		}),

		Icon = Image({
			image = UI.Money2,
			backgroundTransparency = 1,
			size = UDim2.fromScale(0.282, 0.844),
			position = UDim2.fromScale(0.1, 0.1),
			index = 10,
		}),

		MultiplierText = Text({
			text = `x{params.multiplier or 1}`,
			color = Color3.fromRGB(255, 255, 0),
			size = UDim2.fromScale(0.5, 0.25),
			position = UDim2.fromScale(0.5, 0.1),
			backgroundTransparency = 1,
			stroke = 1.5,
			align = Enum.TextXAlignment.Left,
			index = 10,
		}),

		Text = Text({
			text = params.displayName,
			color = Color3.fromRGB(255, 255, 255),
			stroke = 1.8,
			backgroundTransparency = 1,
			position = UDim2.fromScale(0.5, 0.625),
			size = UDim2.fromScale(0.609, 0.147),
			index = 10,
		}),

		Buy = Roact.createElement("ImageButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.83),
			Size = Size(styles, { X = 0.825, Y = 0.222 }),
			Image = UI.Button,
			ImageColor3 = ButtonColor,
			BackgroundTransparency = 1,

			[Roact.Event.MouseButton1Click] = function()
				if not params.possessed then
					if params.VIP then
						StoreController:BuyItem({ name = `Gun - {params.displayName}` })
					elseif params.Reward then
						UIController:ShowFrame({ frame = FramesConstants.DailyRewards })
					elseif params.Boss then
						UIController:ShowFrame({ frame = FramesConstants.BossFight })
					elseif not (params.VIP or params.Reward or params.Boss) then
						GunsController:BuyGun(params.id)
					end
				else
					if not params.equipped then
						GunsController:EquipGun(params.id)
					end
				end
				Sound:PlaySound("UI_Click")
			end,

			[Roact.Event.MouseEnter] = function()
				api.start({ sizeAlpha = 1.1 })
			end,

			[Roact.Event.MouseLeave] = function()
				api.start({ sizeAlpha = 1 })
			end,

			[Roact.Event.MouseButton1Down] = function()
				api.start({ sizeAlpha = 0.8 })
			end,

			[Roact.Event.MouseButton1Up] = function()
				api.start({ sizeAlpha = 1 })
			end,
		}, {
			AspectRatio = AspectRatio({ ratio = 3 }),
			List = List({
				fillDirection = Enum.FillDirection.Horizontal,
				horizontalAlignment = Enum.HorizontalAlignment.Center,
				verticalAlignment = Enum.VerticalAlignment.Center,
			}),

			Icon = Image({
				image = UI.Money2,
				backgroundTransparency = 1,
				size = UDim2.fromScale(0.282, 0.844),
				order = 1,
				visible = params.possessed == false and not (params.VIP or params.Reward or params.Boss),
				children = { AspectRatio = AspectRatio({ ratio = 1 }) },
			}),

			Price = Text({
				text = (if not params.possessed
					then (if params.VIP and params.name == "GigaChadRevolver"
						then `{Template.Messages.Robux_Icon} {MonetizationController:GetPrice("Gun - Giga Chad Revolver")}`
						elseif params.VIP and params.name == "MaximumBrainrotShotgun"
						then `{Template.Messages.Robux_Icon} {MonetizationController:GetPrice("Gun - Giga Chad Revolver")}`
						-- elseif params.VIP and params.name == "Premium_Kawaii_Rifle"
						-- then `{Template.Messages.Robux_Icon} {MonetizationController:GetPrice("Sniper - Kawaii")}`
						elseif params.Reward
						then "Daily Rewards Exclusive"
						elseif params.Boss
						then "Boss Exclusive"
						else FormatNumber(params.price))
					else ButtonText),
				color = Color3.fromRGB(255, 255, 255),
				size = UDim2.fromScale(0.588, 0.642),
				stroke = 2,
				order = 2,
			}),
		}),
	})
end
