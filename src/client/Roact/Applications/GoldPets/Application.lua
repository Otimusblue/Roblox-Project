--[=[
	Owner: JustStop__
	Version: v0.0.1
	Contact owner if any question, concern or feedback
]=]

-- Game Services
local Players = game:GetService("Players")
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
local GreenButton = require(Components.Buttons.GreenButton)
local Text = require(Components.Text)

-- Constants
local FramesConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

-- Helpers
local FormatNumber = require(ReplicatedStorage.Shared.Helpers.Numbers.FormatNumber)
local GetTableLength = require(ReplicatedStorage.Shared.Helpers.GetTableLength)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local GoldMachineController = Knit.GetController("GoldMachineController")

-- Frames
local Frames = script.Parent.Frames
local Scroll = require(Frames.Scroll)
local Pet = require(Frames.Pet)

-- UI
local UI = DataCacheController:GetFile("Images")
local Colors = DataCacheController:GetFile("Colors")

local PetsData = DataCacheController:GetFile("Pets")

-- GoldPets
function GoldPets(_, hooks)
	local PetsReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.PetsReducer
	end)
	local GoldPetsReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.GoldPetsReducer
	end)
	local UIReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.UIReducer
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

	local index = 0
	local MyPets = {}

	for id, pet in pairs(PetsReducer.Pets) do
		if string.find(pet.Name, "Gold ") or string.find(pet.Name, "Rainbow ") then
			continue
		end
		if MyPets[id] == nil then
			if SearchText == "" or string.find(string.lower(pet.Name), string.lower(SearchText)) then
				local Icon = UI[pet.Name]
				if Icon == nil then
					Icon = UI[pet.Name:gsub("Gold ", ""):gsub("Rainbow ", "")]
				end

				MyPets[id] = Pet({
					equipped = GoldPetsReducer.SelectedPets[id] ~= nil,
					icon = Icon,
					name = pet.Name,
					id = id,
					power = `x{FormatNumber(PetsData[pet.Name].Power)}`,
					bg_color = Colors[pet.Rarity],
					order = -PetsData[pet.Name].Power,
				})

				index += 1
			end
		end
	end

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, {
		Content = White_Background({
			title = "Gold Pets",
			size = UDim2.fromScale(0.5, 0.5),
			pos = UDim2.fromScale(0.5, 0.5),
			ratio = 1.5,
			condition = UIReducer.CurrentUI == FramesConstants.GoldPets,
			align = Enum.TextXAlignment.Left,
			hooks = hooks,
		}, {
			PlayerScroll = Scroll({ children = MyPets }),

			Accept = GreenButton({
				text = "Craft",
				pos = UDim2.fromScale(0.85, 0.9),
				size = UDim2.fromScale(0.243, 0.121),
				action = function()
					GoldMachineController:Craft()
				end,
				hooks = hooks,
			}),
			Amount = Text({
				text = `{GetTableLength(GoldPetsReducer.SelectedPets)}/4 ({GetTableLength(GoldPetsReducer.SelectedPets) / 4 * 100}%)`,
				color = Color3.fromRGB(255, 255, 255),
				position = UDim2.fromScale(0.85, 0.99),
				size = UDim2.fromScale(0.243, 0.055),
				backgroundTransparency = 1,
				stroke = 2,
			}),

			SearchBar = Roact.createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.244, 0.9),
				Size = UDim2.fromScale(0.441, 0.13),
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
		}),
	})
end

GoldPets = RoactHooks.new(Roact)(GoldPets)
return GoldPets
