local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local Zone = require(ReplicatedStorage.Shared.ZonePlus)
local DataService = require(ServerScriptService.Server.Services.DataService)
local WinsService = require(ServerScriptService.Server.Services.WinsService)
-- local SniperWeldService = require(ServerScriptService.Server.Services.SniperWeldService)
local GunWeldService = require(ServerScriptService.Server.Services.GunWeldService)
-- local SnipersService = require(ServerScriptService.Server.Services.SnipersService)
local GunsService = require(ServerScriptService.Server.Services.GunsService)

local startFaceTargetEvent = ReplicatedStorage.RemoteEvents:WaitForChild("StartFaceTargetEvent")
local stopFaceTargetEvent = ReplicatedStorage.RemoteEvents:WaitForChild("StopFaceTargetEvent")
local shootEvent = ReplicatedStorage.RemoteEvents:WaitForChild("ShootEvent")
local visualizeShootEvent = ReplicatedStorage.RemoteEvents:WaitForChild("VisualizeShootEvent")
local earnWinsEvent = ReplicatedStorage.RemoteEvents:WaitForChild("EarnWinsEvent")
local updateWinsIncreaseEvent = ReplicatedStorage.RemoteEvents:WaitForChild("UpdateWinsIncreaseEvent")
local invalidShootEvent = ReplicatedStorage.RemoteEvents:WaitForChild("InvalidShootEvent")

local shootAreas = CollectionService:GetTagged("ShootArea")
local shootAreaTable = require(ReplicatedStorage.Shared.Data.Template.ShootAreas)

local FIRST_DISTANCE = 35
local SECOND_DISTANCE = 105
local THIRD_DISTANCE = 180
local TARGET_DISTANCE = 225
local MATH_OFFSET = 24.3

-- Convert array table to dictionary for fast lookup
local areaDataByName = {}
for _, data in pairs(shootAreaTable) do
	if data.Area then
		areaDataByName[data.Area] = data
	end
end

-- shorting table for tagged Collection
-- table.sort(shootAreas, function(a, b)
-- 	return a.Name < b.Name -- or any other property
-- end)

for _, shootArea in pairs(shootAreas) do
	local areaName = shootArea:GetAttribute("Area")

	local data = areaDataByName[areaName]

	if data then
		local targetPower = data.TargetPower or 0
		local firstWins = data.FirstWins or 0
		local secondWins = data.SecondWins or 0
		local thirdWins = data.ThirdWins or 0
		local targetWins = data.TargetWins or 0
		local zone = Zone.new(shootArea)
		zone:setDetection("Centre")

		print(areaName .. " targetPower: " .. targetPower .. " FirstWins: " .. firstWins)

		-- Tabel untuk menyimpan koneksi dan status player dalam zona
		local activePlayersInZone = {}

		local shootAreaParent = shootArea.Parent
		local target = shootAreaParent:WaitForChild("Target")
		local model = target:GetChildren()[1]
		local animationsFolder = model.Animations
		local idleAnimation = animationsFolder:WaitForChild("Idle")
		local id = idleAnimation.AnimationId

		if tostring(id) ~= "" then
			local controller = model:FindFirstChildOfClass("AnimationController")

			-- If there's no AnimationController, create one
			if not controller then
				controller = Instance.new("AnimationController")
				controller.Name = "AnimationController"
				controller.Parent = model
			end

			-- Load and play the animation
			local track = controller:LoadAnimation(idleAnimation)
			track:Play()
		end

		local bulletStart = shootArea.Parent.BulletStart

		local function processShoot(player)
			if not activePlayersInZone[player] then
				invalidShootEvent:FireClient(player, shootArea)
				return
			end

			local playerData = DataService:GetData(player)

			-- perhitungan rumus untuk jarak tembak
			local powerSqrt = math.sqrt(playerData.Money2)
			local targetPowerSqrt = math.sqrt(targetPower)

			local bulletDistance = powerSqrt / targetPowerSqrt * TARGET_DISTANCE
				+ (1 - powerSqrt / targetPowerSqrt) * MATH_OFFSET

			bulletDistance = math.max(
				0,
				(powerSqrt / targetPowerSqrt * TARGET_DISTANCE + (1 - powerSqrt / targetPowerSqrt) * MATH_OFFSET)
			)

			local rawCriticalChance = GunsService:GetPowerMultiplierFromCurrentGun(player) / 2
			local criticalChance = math.clamp(rawCriticalChance, 0, 50)

			visualizeShootEvent:FireClient(player, bulletDistance, bulletStart, target, criticalChance)
		end

		shootEvent.OnServerEvent:Connect(processShoot)

		local function earnWins(player, bulletDistance, randomEvent)
			if not activePlayersInZone[player] then
				return
			end

			local winsIncrease

			if bulletDistance == TARGET_DISTANCE then
				winsIncrease = targetWins
			elseif bulletDistance == THIRD_DISTANCE then
				winsIncrease = thirdWins
			elseif bulletDistance == SECOND_DISTANCE then
				winsIncrease = secondWins
			elseif bulletDistance == FIRST_DISTANCE then
				winsIncrease = firstWins
			end

			if randomEvent then
				winsIncrease *= 2
			end

			WinsService:ChangeValue(player, winsIncrease, false)
		end

		earnWinsEvent.OnServerEvent:Connect(earnWins)

		-- Handle player entering the zone
		zone.playerEntered:Connect(function(player)
			startFaceTargetEvent:FireClient(player, target) -- Kirim event untuk mulai menghadap target
			GunWeldService:WieldGun(player)

			if not activePlayersInZone[player] then
				activePlayersInZone[player] = true
			end
		end)

		-- Handle player exiting the zone
		zone.playerExited:Connect(function(player)
			stopFaceTargetEvent:FireClient(player) -- Kirim event untuk berhenti menghadap target
			GunWeldService:HolsterGun(player)

			if activePlayersInZone[player] then
				activePlayersInZone[player] = nil
			end
		end)
	else
		warn("No data found for area: " .. tostring(areaName))
	end
end

local function updateWinsIncrease(player)
	for _, shootArea in pairs(shootAreas) do
		local areaName = shootArea:GetAttribute("Area")
		local data = areaDataByName[areaName]

		if data then
			local firstWins = data.FirstWins or 0
			local secondWins = data.SecondWins or 0
			local thirdWins = data.ThirdWins or 0
			local firstWinsText = shootArea.Parent.Win_1:WaitForChild("SurfaceGui").ScoreText
			local secondWinsText = shootArea.Parent.Win_2:WaitForChild("SurfaceGui").ScoreText
			local thirdWinsText = shootArea.Parent.Win_3:WaitForChild("SurfaceGui").ScoreText

			updateWinsIncreaseEvent:FireClient(player, firstWins, firstWinsText)
			updateWinsIncreaseEvent:FireClient(player, secondWins, secondWinsText)
			updateWinsIncreaseEvent:FireClient(player, thirdWins, thirdWinsText)
		else
			warn("Unable To Update Wins Increase because No data found for area: " .. tostring(areaName))
		end
	end
end

local function onCharacterAdded(character)
	local player = Players:GetPlayerFromCharacter(character)

	task.wait(3)

	updateWinsIncrease(player)
end

local function onPlayerAdded(player)
	-- Jalankan saat karakter pertama kali ditambahkan
	player.CharacterAdded:Connect(onCharacterAdded)
end

-- Sambungkan event saat pemain bergabung
Players.PlayerAdded:Connect(onPlayerAdded)
