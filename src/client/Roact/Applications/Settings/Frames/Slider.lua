--[=[
    Volume Slider Component
    Used to control global sound parameters
    Supports both mobile and desktop interfaces
]=]

-- Game services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local RoactSpring = require(ReplicatedStorage.Packages.RoactSpring)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local Text = require(Components.Text)
local Corner = require(Components.Corner)
local GreenButton = require(Components.Buttons.GreenButton)
local RedButton = require(Components.Buttons.RedButton)

return function(params: {})
	-- Default parameters
	setmetatable(params, {
		__index = {
			Name = "" :: string,
			Value = 100 :: number,
			OnChange = function(value) end,
			Enabled = true :: boolean,
			OnToggle = function(enabled) end,
			hooks = nil,
			Order = 0,
		},
	})

	local hooks = params.hooks
	local useState = hooks.useState
	local useEffect = hooks.useEffect

	-- State for dragging
	local isDragging, setIsDragging = useState(false)
	-- State for current value
	local currentValue, setCurrentValue = useState(params.Value)
	-- State for slider position
	local sliderPos, setSliderPos = useState(UDim2.fromScale(params.Value / 100, 0.5))
	-- State for toggle
	local isEnabled, setIsEnabled = useState(params.Enabled)

	-- Spring animation for the fill bar
	local fillStyles = RoactSpring.useSpring(hooks, {
		config = {
			tension = 300,
			friction = 20,
		},
		size = UDim2.new(currentValue / 100, 0, 1, 0),
	})

	-- Handle input (both mouse and touch)
	local function updateValue(input, frame)
		if not isEnabled then
			return
		end

		local sliderFrame = frame
		local inputPosition

		if input.UserInputType == Enum.UserInputType.Touch then
			-- Get touch position relative to slider frame
			local touchPosition = input.Position
			local framePosition = sliderFrame.AbsolutePosition
			inputPosition = touchPosition.X - framePosition.X
		else
			inputPosition = input.Position.X - sliderFrame.AbsolutePosition.X
		end

		local relativeX = math.clamp(inputPosition / sliderFrame.AbsoluteSize.X, 0, 1)
		local newValue = math.floor(relativeX * 100)

		setCurrentValue(newValue)
		setSliderPos(UDim2.fromScale(relativeX, 0.5))
		params.OnChange(newValue)
	end
	-- Toggle button
	local toggleButton = if isEnabled
		then GreenButton({
			text = "On",
			pos = UDim2.fromScale(0.7, 0.25),
			size = UDim2.fromScale(0.15, 0.799),
			action = function()
				setIsEnabled(false)
				params.OnToggle(false)
			end,
			hooks = params.hooks,
		})
		else RedButton({
			text = "Off",
			pos = UDim2.fromScale(0.7, 0.25),
			size = UDim2.fromScale(0.15, 0.799),
			action = function()
				setIsEnabled(true)
				params.OnToggle(true)
			end,
			hooks = params.hooks,
		})

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 0.9,
		Size = UDim2.fromScale(0.979, 0.17),
		LayoutOrder = params.Order,
	}, {
		Stroke = Roact.createElement("UIStroke", {
			Thickness = 2,
			Color = Color3.fromRGB(25, 25, 25),
		}),

		Corner = Corner({ radius = 0.3 }),

		Title = Text({
			text = params.Name,
			color = Color3.fromRGB(255, 255, 255),
			position = UDim2.fromScale(0.18, 0.32),
			size = UDim2.fromScale(0.2, 0.4),
			backgroundTransparency = 1,
			stroke = 2.2,
		}),

		ToggleButton = toggleButton,

		-- Value display
		Value = Text({
			text = tostring(currentValue) .. "%",
			color = Color3.fromRGB(255, 255, 255),
			position = UDim2.fromScale(0.9, 0.2),
			size = UDim2.fromScale(0.1, 0.3),
			backgroundTransparency = 1,
			stroke = 2.2,
		}),

		-- Slider container (enlarged to 90% of frame width)
		SliderFrame = Roact.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.7),
			Size = UDim2.fromScale(0.9, 0.3),
			BackgroundColor3 = Color3.fromRGB(40, 40, 40),
			BackgroundTransparency = if isEnabled then 0 else 0.5,

			[Roact.Event.InputBegan] = function(obj, input)
				if
					(
						input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Touch
					) and isEnabled
				then
					setIsDragging(true)
					updateValue(input, obj)
				end
			end,

			[Roact.Event.InputChanged] = function(obj, input)
				if
					isDragging
					and isEnabled
					and (
						input.UserInputType == Enum.UserInputType.MouseMovement
						or input.UserInputType == Enum.UserInputType.Touch
					)
				then
					updateValue(input, obj)
				end
			end,

			[Roact.Event.InputEnded] = function(obj, input)
				if
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
				then
					setIsDragging(false)
				end
			end,
		}, {
			Corner = Corner({ radius = 0.3 }),

			-- Fill bar that animates
			Fill = Roact.createElement("Frame", {
				AnchorPoint = Vector2.new(0, 0),
				Position = UDim2.fromScale(0, 0),
				Size = fillStyles.size,
				BackgroundColor3 = Color3.fromRGB(255, 140, 0), -- Changed to orange
				BackgroundTransparency = if isEnabled then 0 else 0.5,
			}, {
				Corner = Corner({ radius = 0.3 }),
			}),

			-- Slider knob
			Knob = Roact.createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = sliderPos,
				Size = UDim2.fromScale(0.1, 1.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = if isEnabled then 0 else 0.5,
			}, {
				Corner = Corner({ radius = 0.3 }),
			}),
		}),
	})
end
