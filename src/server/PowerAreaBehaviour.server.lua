local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Zone = require(ReplicatedStorage.Shared.ZonePlus)
local DataService = require(ServerScriptService.Server.Services.DataService)
local PowerService = require(ServerScriptService.Server.Services.PowerService)
local BulletService = require(ServerScriptService.Server.Services.BulletService)
local GunWeldService = require(ServerScriptService.Server.Services.GunWeldService)
local GunsService = require(ServerScriptService.Server.Services.GunsService)
local MonetizationService = require(ServerScriptService.Server.Services.MonetizationService)
local Helpers = ReplicatedStorage.Shared.Helpers
local FormatNumber = require(Helpers.Numbers.FormatNumber)
local Colors = require(ReplicatedStorage.Shared.Data.Colors)
local FindValue = require(Helpers.Table.FindValue)

local startFaceTargetEvent = ReplicatedStorage.RemoteEvents:WaitForChild("StartFaceTargetEvent")
local stopFaceTargetEvent = ReplicatedStorage.RemoteEvents:WaitForChild("StopFaceTargetEvent")
local playShotAnimationEvent = ReplicatedStorage.RemoteEvents:WaitForChild("PlayShotAnimationEvent")
local powerNotificationEvent = ReplicatedStorage.RemoteEvents:WaitForChild("PowerNotificationEvent")
local updatePowerPerSecondEvent = ReplicatedStorage.RemoteEvents:WaitForChild("UpdatePowerPerSecondEvent")
local enablePowerClickEvent = ReplicatedStorage.RemoteEvents:WaitForChild("EnablePowerClickEvent")
local disablePowerClickEvent = ReplicatedStorage.RemoteEvents:WaitForChild("DisablePowerClickEvent")
local powerClickFarmEvent = ReplicatedStorage.RemoteEvents:WaitForChild("PowerClickFarmEvent")
local disableAutoTrainEvent = ReplicatedStorage.RemoteEvents:WaitForChild("DisableAutoTrainEvent")

local powerAreas = CollectionService:GetTagged("PowerArea")
print(powerAreas)

-- get power area data
local powerAreasData = require(ServerStorage.Scripts.Template.PowerAreas)

local connection = {}

for _, powerArea in pairs(powerAreas) do
	local area = powerArea:GetAttribute("Area")
	local index = powerArea:GetAttribute("Index")

	local powerPerSecond = powerAreasData[area][index].PowerPerSecond
	local powerRequired = powerAreasData[area][index].PowerRequirement
	local powerRequirementDirectory = powerArea.Parent:WaitForChild("Requirement")

	local powerRequiredText = powerRequirementDirectory:WaitForChild("BillboardGui").RequiredText
	local powerPerSecondText = powerRequirementDirectory:WaitForChild("BillboardGui").PlusText
	local vip = powerAreasData[area][index].VIP

	-- "+" .. powerPerSecond .. "/s"
	print(powerPerSecondText.Name)
	powerPerSecondText.Text = "+" .. powerPerSecond .. "/s"

	if vip then
		powerRequiredText.Text = "VIP Required"
		powerRequiredText.TextColor3 = Colors["Gold"]
	else 
		powerRequiredText.Text = FormatNumber(powerRequired) .. " Required"
	end

	local zone = Zone.new(powerArea)
	zone:setDetection("Centre")

	local target = powerArea.Parent:FindFirstChild("TargetPivot")

	-- Tabel untuk menyimpan koneksi dan status player dalam zona
	local activePlayersInZone = {}

	-- Fungsi untuk menambahkan power setiap detik
	local function startPowerGain(player)
		if connection[player] then
			return
		end

		local counter = 1

		connection[player] = RunService.Heartbeat:Connect(function(deltaTime)
			counter -= deltaTime

			if counter <= 0 then
				connection[player]:Disconnect()
				connection[player] = nil

				if activePlayersInZone[player] then
					return
				end -- Jangan duplikat koneksi

				activePlayersInZone[player] = true
				task.spawn(function()
					local playerData = DataService:GetData(player)

					if vip then
						if not FindValue(playerData.Gamepasses, "VIP") then
							MonetizationService:PromptPurchase(player, "VIP", "GamePasses")
							return
						end
					end

					while activePlayersInZone[player] do
						-- Tunggu karakter tersedia
						local character = player.Character or player.CharacterAdded:Wait()

						-- Tunggu hingga Humanoid ada di karakter
						local humanoid = character:FindFirstChild("Humanoid")
						while not humanoid do
							character = player.Character or player.CharacterAdded:Wait()
							humanoid = character:FindFirstChild("Humanoid")
							task.wait()
						end

						-- Hitung power yang diterima
						local powerMultiplier = GunsService:GetPowerMultiplierFromCurrentGun(player)
						local powerReceived = powerMultiplier * powerPerSecond
						powerReceived = math.round(powerReceived * 10) / 10

						if playerData.Money2 >= powerRequired and humanoid.Health > 0 then
							-- playShotAnimationEvent:FireClient(player, target)
							BulletService:VisualizeShoot(player, target)
							PowerService:ChangeValue(player, powerReceived, false)
						elseif playerData.Money2 < powerRequired then
							powerNotificationEvent:FireClient(
								player,
								"You need " .. FormatNumber(powerRequired - playerData.Money2) .. " more power!"
							)
						else
							powerNotificationEvent:FireClient(player, "You are dead!")
						end

						task.wait(1)
					end
				end)
			end
		end)
	end

	local function stopPowerGain(player)
		disableAutoTrainEvent:FireClient(player)

		if connection[player] then
			connection[player]:Disconnect()
			connection[player] = nil
		end

		if activePlayersInZone[player] then
			activePlayersInZone[player] = nil -- Hentikan loop power gain
		end
	end

	local function powerClickFarm(player)
		if not activePlayersInZone[player] then
			return
		end

		local playerData = DataService:GetData(player)

		if vip then
			if not FindValue(playerData.Gamepasses, "VIP") then
				MonetizationService:PromptPurchase(player, "VIP", "GamePasses")
				return
			end
		end
		
		local character = player.Character
		local humanoid = character:FindFirstChild("Humanoid")
		local powerMultiplier = GunsService:GetPowerMultiplierFromCurrentGun(player)
		local powerReceived = powerMultiplier * powerPerSecond
		powerReceived = math.round(powerReceived * 10) / 10

		if playerData.Money2 >= powerRequired and humanoid.Health > 0 then
			PowerService:ChangeValue(player, powerReceived, false) -- Panggil fungsi AddPower dari PowerService
		elseif playerData.Money2 < powerRequired then
			powerNotificationEvent:FireClient(
				player,
				"You need " .. FormatNumber(powerRequired - playerData.Money2) .. " more power!"
			)
		else
			powerNotificationEvent:FireClient(player, "You are dead!")
		end
	end

	-- Handle player entering the zone
	zone.playerEntered:Connect(function(player)
		startFaceTargetEvent:FireClient(player, target) -- Kirim event untuk mulai menghadap target
		enablePowerClickEvent:FireClient(player)
		GunWeldService:WieldGun(player)
		startPowerGain(player) -- Mulai penambahan power setiap detik
	end)

	-- Handle player exiting the zone
	zone.playerExited:Connect(function(player)
		stopFaceTargetEvent:FireClient(player) -- Kirim event untuk berhenti menghadap target
		disablePowerClickEvent:FireClient(player)
		GunWeldService:HolsterGun(player)
		stopPowerGain(player) -- Hentikan penambahan power
	end)

	powerClickFarmEvent.OnServerEvent:Connect(powerClickFarm)
end

local function updatePlayerPowerPerSecond(player)
	for _, powerArea in pairs(powerAreas) do
		local powerPerSecond = powerArea:GetAttribute("PowerPerSecond") or 0
		local powerPerSecondText = powerArea.Parent.Requirement:WaitForChild("BillboardGui").PlusText

		updatePowerPerSecondEvent:FireClient(player, powerPerSecond, powerPerSecondText)
	end
end

local function onCharacterAdded(character)
	local player = Players:GetPlayerFromCharacter(character)

	task.wait(3)

	updatePlayerPowerPerSecond(player)
end

local function onPlayerAdded(player)
	-- Jalankan saat karakter pertama kali ditambahkan
	player.CharacterAdded:Connect(onCharacterAdded)
end


-- Sambungkan event saat pemain bergabung
Players.PlayerAdded:Connect(onPlayerAdded)
