--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- Packages
local Roact = require(ReplicatedStorage.Packages.roact)
local RoactHooks = require(ReplicatedStorage.Packages.hooks)
local RoduxHooks = require(ReplicatedStorage.Packages.roduxhooks)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local Stroke = require(Components.Stroke)

local function tableFilter(tbl, func)
	local filtered = {}
	for k, v in pairs(tbl) do
		if func(v, k) then
			table.insert(filtered, v)
		end
	end
	return filtered
end

function BossGui(_, hooks)
	local useState = hooks.useState
	local useEffect = hooks.useEffect

	local BossFightReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.BossFightReducer
	end)

	local currentHealth = BossFightReducer.CurrentHealth
	currentHealth = math.clamp(currentHealth, 0, BossFightReducer.InitialHealth)

	local bossHealthPercentage = currentHealth / BossFightReducer.InitialHealth

	local lastHealth, setLastHealth = useState(currentHealth)
	-- Ubah dari single damage menjadi array damage effects
	local damageEffects, setDamageEffects = useState({})

	-- Deteksi perubahan health untuk tampilkan damage text
	useEffect(function()
		if currentHealth < lastHealth then
			local delta = lastHealth - currentHealth

			-- Tambahkan damage effect baru ke array
			setDamageEffects(function(prevEffects)
				local newEffect = {
					id = os.clock(), -- Gunakan timestamp sebagai ID unik
					delta = delta,
					offset = 0,
					alpha = 1,
				}
				return { newEffect, table.unpack(prevEffects) }
			end)

			-- Animasikan semua damage effects
			local duration = 1
			local elapsed = 0

			local connection
			connection = RunService.Heartbeat:Connect(function(dt)
				elapsed += dt
				local t = math.clamp(elapsed / duration, 0, 1)

				setDamageEffects(function(effects)
					local updatedEffects = {}
					for _, effect in ipairs(effects) do
						local effectTime = os.clock() - effect.id
						local effectT = math.clamp(effectTime / duration, 0, 1)

						table.insert(updatedEffects, {
							id = effect.id,
							delta = effect.delta,
							offset = effectT * 12, -- naik pelan
							alpha = 1 - effectT, -- fade out
						})
					end

					-- Hapus effect yang sudah selesai
					return tableFilter(updatedEffects, function(effect)
						return (os.clock() - effect.id) < duration
					end)
				end)

				if elapsed >= duration then
					connection:Disconnect()
				end
			end)
		end
		setLastHealth(currentHealth)
	end, { currentHealth })

	-- Render multiple damage texts
	local damageTexts = {}
	local baseX = 0.45
	local offsetStep = 0.1

	for i, effect in ipairs(damageEffects) do
		local sideIndex
		if i == 1 then
			sideIndex = 0
		else
			sideIndex = math.floor(i / 2)
			if i % 2 == 0 then
				sideIndex *= 1 -- kanan
			else
				sideIndex *= -1 -- kiri
			end
		end

		local newPosScaleX = baseX + (sideIndex * offsetStep)

		damageTexts[`DamageText_${effect.id}`] = Roact.createElement("TextLabel", {
			Name = `DamageText_${effect.id}`,
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(newPosScaleX, 0, 0, -6 - effect.offset),
			Size = UDim2.new(0.09, 0, 0.5, 0),
			BackgroundTransparency = 1,
			Text = `-{effect.delta}`,
			TextColor3 = Color3.fromRGB(255, 50, 50),
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
			TextStrokeTransparency = 1 - effect.alpha,
			TextTransparency = 1 - effect.alpha,
			TextSize = 26,
			TextScaled = true,
			Font = Enum.Font.FredokaOne,
			ZIndex = 3,
		})
	end

	local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

	return Roact.createFragment({
		BossGui = Roact.createElement("Frame", {
			Name = "BossGui",
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BorderColor3 = Color3.fromRGB(255, 255, 255),
			BorderSizePixel = 3,
			Position = UDim2.new(0.5, 0, 0.1, 0),
			Size = if isMobile then UDim2.new(0, 600, 0, 30) else UDim2.new(0, 750, 0, 50),
			Visible = false,
		}, {
			UIAspectRatioConstraint = Roact.createElement("UIAspectRatioConstraint", {
				AspectRatio = 10,
				DominantAxis = Enum.DominantAxis.Width,
			}),
			UICorner = Roact.createElement("UICorner", {
				CornerRadius = UDim.new(0, 6),
			}),
			UIStroke = Roact.createElement("UIStroke", {
				Color = Color3.fromRGB(0, 0, 0),
				Thickness = 3,
			}),
			Fill = Roact.createElement("Frame", {
				Name = "Fill",
				BackgroundColor3 = if bossHealthPercentage > 0.67
					then Color3.fromRGB(0, 255, 0)
					elseif bossHealthPercentage > 0.33 then Color3.fromRGB(255, 128, 0)
					else Color3.fromRGB(255, 0, 0),
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0),
				Size = UDim2.new(bossHealthPercentage, 0, 1, 0),
			}, {
				UICorner = Roact.createElement("UICorner", {
					CornerRadius = UDim.new(0, 6),
				}),
			}),
			HealthText = Roact.createElement("TextLabel", {
				Name = "HealthText",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.414, 0.414),
				BackgroundTransparency = 1,
				TextSize = 32,
				Text = `{currentHealth}`,
				TextColor3 = Color3.new(1, 1, 1),
				Font = Enum.Font.FredokaOne,
				ZIndex = 2,
			}, {
				Stroke = Stroke({ thick = 1.5, color = Color3.fromRGB(0, 0, 0) }),
			}),
			Roact.createFragment(damageTexts), -- Render all damage texts
		}),

		CountdownText = Roact.createElement("TextLabel", {
			Name = "ReloadingText",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.fromScale(0.1, 0.15),
			BackgroundTransparency = 1,
			Text = "5",
			TextColor3 = Color3.fromRGB(255, 255, 0),
			TextScaled = true,
			Font = Enum.Font.FredokaOne,
			ZIndex = 10,
			Visible = false,
		}, {
			Stroke = Stroke({ thick = 2, color = Color3.fromRGB(0, 0, 0) }),
		}),

		ReloadingText = Roact.createElement("TextLabel", {
			Name = "ReloadingText",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 0.85, 0),
			Size = UDim2.new(0, 200, 0, 30),
			BackgroundTransparency = 1,
			Text = "Reloading...",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 28,
			Font = Enum.Font.FredokaOne,
			ZIndex = 10,
			Visible = false,
		}, {
			Stroke = Stroke({ thick = 1, color = Color3.fromRGB(0, 0, 0) }),
		}),
	})
end

BossGui = RoactHooks.new(Roact)(BossGui)
return BossGui
