--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local Players = game:GetService("Players")
local StarterPlayer = game:GetService("StarterPlayer")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local Sound = require(ReplicatedStorage.Packages.Sound)

-- Store
local Store = require(StarterPlayer.StarterPlayerScripts.Client.Rodux.Store)
local InventoryActions = require(StarterPlayer.StarterPlayerScripts.Client.Rodux.Actions.InventoryActions)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local Text = require(Components.Text)
local Image = require(Components.Image)
local AspectRatio = require(Components.AspectRatio)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local NotificationController = Knit.GetController("NotificationController")
local TooltipController = Knit.GetController("TooltipController")

-- Services
local FruitService = Knit.GetService("FruitService")
local BoostService = Knit.GetService("BoostService")
local PetsService = Knit.GetService("PetsService")

-- UI
local UI = DataCacheController:GetFile("Images")
local Colors = DataCacheController:GetFile("Colors")

return function(InventoryReducer, params: table)
	setmetatable(params, {
		__index = {
			equipped = false :: boolean,
			deleting = false :: boolean,
			icon = "" :: string,
			name = "" :: string,
			id = 0 :: number,
			order = 0 :: number,
			power = "" :: string,
			type = "" :: string,
			hover = nil :: string,
			bg_color = Color3.fromRGB(255, 255, 255),
		},
	})

	local NameColor = Color3.fromRGB(255, 255, 255)
	if string.find(params.name, "Gold ") then
		NameColor = Colors["Gold"]
	elseif string.find(params.name, "Rainbow") then
		NameColor = Colors["Rainbow"]
	end

	return Roact.createElement("ImageButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = UI.Inventory_Item_Background,
		ImageColor3 = params.bg_color,
		ScaleType = Enum.ScaleType.Fit,
		LayoutOrder = params.order,

		[Roact.Event.MouseButton1Click] = function()
			Sound:PlaySound("UI_Click")
			--SoundController:CreateSound(Players.LocalPlayer.Character, "UI_Click")
			if params.type == "Pet" then
				if InventoryReducer.DeletingPets then
					if params.deleting then
						Store:dispatch(InventoryActions.removeDeletedPet(tostring(params.id)))
					else
						Store:dispatch(InventoryActions.addDeletedPet(tostring(params.id)))
					end
				else
					local _, res
					if params.equipped then
						_, res = PetsService:UnequipPet({ id = params.id, name = params.name }, false):await()
					else
						_, res = PetsService:EquipPet({ id = params.id, name = params.name }, false):await()
					end
					NotificationController:Notify({ tag = "Item", text = res.text, type = res.type })
				end
			elseif params.type == "Fruit" then
				FruitService:Consume(params.id)
			elseif params.type == "Boost" then
				BoostService:Consume(params.id)
			end
		end,

		[Roact.Event.MouseEnter] = function()
			if params.hover ~= nil then
				TooltipController:SetSize(UDim2.fromScale(0.15, 0.06))
				TooltipController:SetText(`{params.hover}`)
			end
		end,

		[Roact.Event.MouseLeave] = function()
			TooltipController:SetText(nil)
		end,
	}, {
		AspectRatio = AspectRatio({ ratio = 1 }),
		Deleting = Image({
			image = UI.Cross,
			position = UDim2.fromScale(0.5, 0.5),
			size = UDim2.fromScale(0.5, 0.5),
			backgroundTransparency = 1,
			visible = params.deleting,
			index = 12,
		}),
		Equipped = Image({
			image = UI.Check,
			position = UDim2.fromScale(0.5, 0.5),
			size = UDim2.fromScale(0.5, 0.5),
			backgroundTransparency = 1,
			visible = params.equipped,
			index = 11,
		}),
		Icon = Image({
			image = params.icon,
			position = UDim2.fromScale(0.5, 0.5),
			size = UDim2.fromScale(0.75, 0.75),
			backgroundTransparency = 1,
		}),
		Name = Text({
			text = params.name,
			position = UDim2.fromScale(0.5, 0.125),
			size = UDim2.fromScale(0.83, 0.264),
			backgroundTransparency = 1,
			color = NameColor,
			stroke = 2,
			index = 10,
		}),
		Power = Text({
			text = params.power,
			position = UDim2.fromScale(0.5, 0.855),
			size = UDim2.fromScale(0.83, 0.264),
			backgroundTransparency = 1,
			color = Color3.fromRGB(255, 255, 255),
			stroke = 2,
			index = 10,
		}),
	})
end
