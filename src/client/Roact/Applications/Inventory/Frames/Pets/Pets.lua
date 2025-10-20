--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local StarterPlayer = game:GetService("StarterPlayer")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local RoduxHooks = require(ReplicatedStorage.Packages.roduxhooks)

-- Helpers
local GetTableLength = require(ReplicatedStorage.Shared.Helpers.GetTableLength)

-- Store
local Store = require(StarterPlayer.StarterPlayerScripts.Client.Rodux.Store)
local InventoryActions = require(StarterPlayer.StarterPlayerScripts.Client.Rodux.Actions.InventoryActions)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local GreenButton = require(Components.Buttons.GreenButton)
local RedButton = require(Components.Buttons.RedButton)

-- Frames
local Frames = script.Parent.Frames
local PetsCount = require(Frames.PetsCount)

-- Inventory Components
local InventoryComponents = script.Parent.Parent.Components
local Item = require(InventoryComponents.Item)
local ScrollFrame = require(InventoryComponents.ScrollFrame)

-- Helpers
local FormatNumber = require(ReplicatedStorage.Shared.Helpers.Numbers.FormatNumber)

-- Services
local PetsService = Knit.GetService("PetsService")

-- Constants
local InventoryConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.InventoryConstants)

-- UI
local DataCacheController = Knit.GetController("DataCacheController")
local UI = DataCacheController:GetFile("Images")
local Colors = DataCacheController:GetFile("Colors")
local PetsData = DataCacheController:GetFile("Pets")

return function(hooks)
	local InventoryReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.InventoryReducer
	end)
	local PetsReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.PetsReducer
	end)

	local TextBoxRef = hooks.useValue(Roact.createRef())
	local SearchText, SetSearchText = hooks.useState("")

	hooks.useEffect(function()
		local TextBox = TextBoxRef.value:getValue()
		local connection = TextBox:GetPropertyChangedSignal("Text"):Connect(function()
			SetSearchText(string.lower(TextBox.Text))
		end)

		return function()
			connection:Disconnect()
		end
	end, {})

	local EquippedPets = {}
	local Pets = {}
	local All_Pets = {}

	local index = 0
	for id, Pet in pairs(PetsReducer.EquippedPets) do
		local Icon = UI[Pet.Name]
		if Icon == nil then
			Icon = UI[Pet.Name:gsub("Gold ", ""):gsub("Rainbow ", "")]
		end

		local PetItem = Item(InventoryReducer, {
			equipped = true,
			deleting = InventoryReducer.DeletedPets[tostring(id)] == true and InventoryReducer.DeletingPets == true,
			icon = Icon,
			name = Pet.Name,
			id = id,
			order = -(PetsData[Pet.Name].Power * 10000),
			power = `x{FormatNumber(PetsData[Pet.Name].Power)}`,
			rarity = Pet.Rarity,
			bg_color = Colors[Pet.Rarity],
			hooks = hooks,
			type = "Pet",
		})

		if string.find(string.lower(Pet.Name), string.lower(SearchText)) then
			EquippedPets[tostring(id)] = PetItem
		end

		All_Pets[tostring(id)] = PetItem
		index += 1
	end

	for id, Pet in pairs(PetsReducer.Pets) do
		if EquippedPets[tostring(id)] == nil then
			local Icon = UI[Pet.Name]
			if Icon == nil then
				Icon = UI[Pet.Name:gsub("Gold ", ""):gsub("Rainbow ", "")]
			end

			local PetItem = Item(InventoryReducer, {
				equipped = false,
				deleting = InventoryReducer.DeletedPets[tostring(id)] == true and InventoryReducer.DeletingPets == true,
				icon = Icon,
				name = Pet.Name,
				id = id,
				order = -PetsData[Pet.Name].Power,
				power = `x{FormatNumber(PetsData[Pet.Name].Power)}`,
				type = "Pet",
				bg_color = Colors[Pet.Rarity],
			})

			if string.find(string.lower(Pet.Name), string.lower(SearchText)) then
				Pets[tostring(id)] = PetItem
			end

			All_Pets[tostring(id)] = PetItem
			index += 1
		end
	end

	local LeftButton = nil
	local RightButton = nil

	if InventoryReducer.DeletingPets == false then
		LeftButton = GreenButton({
			text = "Equip Best",
			pos = UDim2.fromScale(0.134, 0.9),
			size = UDim2.fromScale(0.243, 0.121),
			action = function()
				PetsService:EquipBest()
			end,
			hooks = hooks,
		})
		RightButton = RedButton({
			text = "Delete",
			pos = UDim2.fromScale(0.4, 0.9),
			size = UDim2.fromScale(0.243, 0.121),
			action = function()
				Store:dispatch(InventoryActions.setDeletingPets(true))
			end,
			hooks = hooks,
		})
	else
		LeftButton = RedButton({
			text = "Delete",
			pos = UDim2.fromScale(0.134, 0.9),
			size = UDim2.fromScale(0.243, 0.121),
			action = function()
				Store:dispatch(InventoryActions.setDeletingPets(false))
				for id, deleting in pairs(InventoryReducer.DeletedPets) do
					if deleting == true then
						PetsService:DeletePet(id)
					end
				end
			end,
			hooks = hooks,
		})
		RightButton = RedButton({
			text = "Cancel",
			pos = UDim2.fromScale(0.4, 0.9),
			size = UDim2.fromScale(0.243, 0.121),
			action = function()
				Store:dispatch(InventoryActions.setDeletingPets(false))
				for id, deleting in pairs(InventoryReducer.DeletedPets) do
					if deleting == true then
						Store:dispatch(InventoryActions.removeDeletedPet(id))
					end
				end
			end,
			hooks = hooks,
		})
	end

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.95, 0.95),
		Visible = InventoryReducer.Inventory == InventoryConstants.Pets,
	}, {
		LeftButton = LeftButton,
		RightButton = RightButton,

		SearchBar = Roact.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.67, 0),
			Size = UDim2.fromScale(0.45, 0.16),
			ZIndex = 10,
		}, {
			Background = Roact.createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Image = UI.Background,
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
			}, {
				TextBox = Roact.createElement("TextBox", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					CursorPosition = -1,
					Position = UDim2.fromScale(0.6, 0.45),
					Size = UDim2.fromScale(0.676, 0.433),
					PlaceholderText = "Search pets",
					Text = "",
					TextEditable = true,
					FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json"),
					TextScaled = true,
					TextTransparency = 0.75,
					TextXAlignment = Enum.TextXAlignment.Left,

					[Roact.Ref] = TextBoxRef.value,
				}),

				Icon = Roact.createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Image = UI.Pets,
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.14, 0.486),
					Size = UDim2.fromScale(0.144, 0.678),
					ImageTransparency = 0.88,
					ImageColor3 = Color3.fromRGB(0, 0, 0),
					ScaleType = Enum.ScaleType.Fit,
				}),
			}),
		}),

		EquippedPetsCount = PetsCount({
			count = GetTableLength(EquippedPets),
			max = InventoryReducer.MaxEquipped,
			pos = UDim2.fromScale(0.668, 0.9),
		}),
		StoragePetsCount = PetsCount({
			count = GetTableLength(All_Pets),
			max = InventoryReducer.MaxStored,
			pos = UDim2.fromScale(0.872, 0.9),
		}),

		ScrollFrame = ScrollFrame({ equippedPets = EquippedPets, pets = Pets }),
	})
end
