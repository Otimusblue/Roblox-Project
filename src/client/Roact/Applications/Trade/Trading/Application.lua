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
local RedButton = require(Components.Buttons.RedButton)
local Text = require(Components.Text)
local Image = require(Components.Image)

-- Helpers
local FormatNumber = require(ReplicatedStorage.Shared.Helpers.Numbers.FormatNumber)

-- Controllers
local TradeController = Knit.GetController("TradeController")
local DataCacheController = Knit.GetController("DataCacheController")

-- Frames
local Frames = script.Parent.Frames
local Scroll = require(Frames.Scroll)
local Pet = require(Frames.Pet)

-- UI
local UI = DataCacheController:GetFile("Images")
local Colors = DataCacheController:GetFile("Colors")

local PetsData = DataCacheController:GetFile("Pets")

-- Trading
function Trading(_, hooks)
	local TradeReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.TradeReducer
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

	local index = 0

	local MyPets = {}
	for id, pet in pairs(TradeReducer.MyPets) do
		if SearchText == "" or string.find(string.lower(pet.Name), string.lower(SearchText)) then
			local Icon = UI[pet.Name]
			if Icon == nil then
				Icon = UI[pet.Name:gsub("Gold ", ""):gsub("Rainbow ", "")]
			end

			MyPets[id] = Pet({
				trading = true,
				icon = Icon,
				name = pet.Name,
				id = id,
				power = `x{FormatNumber(PetsData[pet.Name].Power)}`,
				bg_color = Colors[pet.Rarity],
				my_side = true,
				order = index,
			})

			index += 1
		end
	end

	for id, pet in pairs(PetsReducer.Pets) do
		if MyPets[id] == nil then
			if SearchText == "" or string.find(string.lower(pet.Name), string.lower(SearchText)) then
				local Icon = UI[pet.Name]
				if Icon == nil then
					Icon = UI[pet.Name:gsub("Gold ", ""):gsub("Rainbow ", "")]
				end

				MyPets[id] = Pet({
					trading = false,
					icon = Icon,
					name = pet.Name,
					id = id,
					power = `x{FormatNumber(PetsData[pet.Name].Power)}`,
					bg_color = Colors[pet.Rarity],
					my_side = true,
					order = index,
				})

				index += 1
			end
		end
	end

	local HisPets = {}
	index = 0
	for id, pet in pairs(TradeReducer.HisPets) do
		local Icon = UI[pet.Name]
		if Icon == nil then
			Icon = UI[pet.Name:gsub("Gold ", ""):gsub("Rainbow ", "")]
		end

		HisPets[id] = Pet({
			trading = true,
			icon = Icon,
			name = pet.Name,
			id = id,
			power = `x{FormatNumber(PetsData[pet.Name].Power)}`,
			bg_color = Colors[pet.Rarity],
			my_side = false,
			order = index,
		})

		index += 1
	end

	local AcceptButtonText = "Accept"
	if TradeReducer.Ready and TradeReducer.OtherReady then
		AcceptButtonText = "Cancel"
	end

	local AcceptButton = GreenButton({
		text = AcceptButtonText,
		pos = UDim2.fromScale(0.85, 0.9),
		size = UDim2.fromScale(0.243, 0.121),
		action = function()
			TradeController:Ready(true)
		end,
		hooks = hooks,
	})
	if TradeReducer.Ready and TradeReducer.OtherReady then
		AcceptButton = RedButton({
			text = AcceptButtonText,
			pos = UDim2.fromScale(0.85, 0.9),
			size = UDim2.fromScale(0.243, 0.121),
			action = function()
				TradeController:Ready(false)
			end,
			hooks = hooks,
		})
	end

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, {
		Content = White_Background({
			title = "Trade",
			size = UDim2.fromScale(0.5, 0.5),
			pos = UDim2.fromScale(0.5, 0.5),
			ratio = 1.5,
			action = function()
				TradeController:CancelTrade()
			end,
			condition = TradeReducer.Trading == true,
			align = Enum.TextXAlignment.Left,
			hooks = hooks,
		}, {
			PlayerName = Text({
				text = "Your Pets",
				backgroundTransparency = 1,
				color = Color3.fromRGB(255, 255, 255),
				stroke = 2.487,
				position = UDim2.fromScale(0.246, 0.121),
				size = UDim2.fromScale(0.416, 0.08),
				index = 3,
			}),
			OtherPlayerName = Text({
				text = `{if TradeReducer.IncomingRequest
					then TradeReducer.IncomingRequest.Name
					elseif TradeReducer.OutgoingRequest then TradeReducer.OutgoingRequest.Name
					else "Other"}'s Pets`,
				backgroundTransparency = 1,
				color = Color3.fromRGB(255, 255, 255),
				stroke = 2.487,
				position = UDim2.fromScale(0.709, 0.121),
				size = UDim2.fromScale(0.416, 0.08),
				index = 3,
			}),

			Timer = Text({
				text = TradeReducer.Timer,
				backgroundTransparency = 1,
				color = Color3.fromRGB(255, 255, 255),
				position = UDim2.fromScale(0.5, 0.5),
				size = UDim2.fromScale(0.4, 0.3),
				stroke = 3,
				index = 10,
				visible = TradeReducer.Ready and TradeReducer.OtherReady,
			}),

			PlayerScroll = Scroll({ pets = MyPets, ready = false, pos = UDim2.fromScale(0.244, 0.479) }),
			OtherPlayerScroll = Scroll({ pets = HisPets, ready = true, pos = UDim2.fromScale(0.744, 0.479) }),

			PlayerReady = Image({
				image = UI.Check,
				position = UDim2.fromScale(0.244, 0.479),
				size = UDim2.fromScale(0.5, 0.3),
				backgroundTransparency = 1,
				visible = TradeReducer.Ready,
				index = 20,
			}),
			OtherPlayerReady = Image({
				image = UI.Check,
				position = UDim2.fromScale(0.744, 0.479),
				size = UDim2.fromScale(0.5, 0.3),
				backgroundTransparency = 1,
				visible = TradeReducer.OtherReady,
				index = 20,
			}),

			Decline = RedButton({
				text = "Decline",
				pos = UDim2.fromScale(0.6, 0.9),
				size = UDim2.fromScale(0.243, 0.121),
				action = function()
					TradeController:CancelTrade()
				end,
				hooks = hooks,
			}),
			Accept = AcceptButton,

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

Trading = RoactHooks.new(Roact)(Trading)
return Trading
