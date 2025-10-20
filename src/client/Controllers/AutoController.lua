-- Services
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

-- Knit packages
local Packages = ReplicatedStorage.Packages
local Knit = require(Packages.Knit)
local Actions = StarterPlayer.StarterPlayerScripts.Client.Rodux.Actions
local Store = require(StarterPlayer.StarterPlayerScripts.Client.Rodux.Store)
local AutoActions = require(Actions.AutoActions)
local DataService

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local FindValue = require(Helpers.Table.FindValue)
local shootAreaTable = require(ReplicatedStorage.Shared.Data.Template.ShootAreas)

-- Controllers
local PetsController
local NotificationController
local DataCacheController

-- data
local powerAreasData

local player = Players.LocalPlayer

local powerAreas
local shootAreas

local mostEffectivePowerArea = nil
local mostEffectiveShootArea = nil

-- Convert array table to dictionary for fast lookup
local areaDataByName = {}
for _, data in pairs(shootAreaTable) do
	if data.Area then
		areaDataByName[data.Area] = data
	end
end

local FIRST_DISTANCE = 35
local SECOND_DISTANCE = 105
local THIRD_DISTANCE = 180
local TARGET_DISTANCE = 225
local MATH_OFFSET = 24.3

-- Remote Events
local disableAutoTrainEvent = ReplicatedStorage.RemoteEvents:WaitForChild("DisableAutoTrainEvent")

-- TemplateController
local AutoController = Knit.CreateController({
	Name = "AutoController",
	IsAutoTraining = false,
	IsAutoWinning = false,
	IsMovingPlayer = false,
	BlockAutoTrain = false,
	BlockAutoWin = false,
})

--|| Local Functions ||--

function AutoController:GetMostEffectiveArea(playerData)
	local playerPower = playerData.Money2
	local unlockedAreas = playerData.Areas.Unlocked

	local effectivePowerArea = nil

	for _, powerArea in pairs(powerAreas) do
		local area = powerArea:GetAttribute("Area")
		local index = powerArea:GetAttribute("Index")

		if table.find(unlockedAreas, area) ~= nil then
			local vip = powerAreasData[area][index].VIP

			if vip then
				if not FindValue(playerData.Gamepasses, "VIP") then
					continue
				end
			end

			local powerRequired = powerAreasData[area][index].PowerRequirement

			if playerPower >= powerRequired then
				local powerPerSecond = powerAreasData[area][index].PowerPerSecond

				if effectivePowerArea ~= nil then
					-- Bandingkan powerPerSecond untuk mencari area terbaik
					if powerPerSecond > effectivePowerArea.powerPerSecond then
						effectivePowerArea = { area = powerArea, powerPerSecond = powerPerSecond }
					end
				else
					effectivePowerArea = { area = powerArea, powerPerSecond = powerPerSecond }
				end
			end
		end
	end

	-- **Pindahkan player ke mostEffectivePowerArea jika ditemukan**
	if not mostEffectivePowerArea or mostEffectivePowerArea.area ~= effectivePowerArea.area then
		mostEffectivePowerArea = effectivePowerArea

		local targetArea = effectivePowerArea.area -- Ambil objek area
		local character = player.Character

		if character then
			local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
			if humanoidRootPart then
				self.IsMovingPlayer = true

				-- **Raycast ke bawah untuk menemukan tanah**
				local rayOrigin = targetArea.Position + Vector3.new(0, 5, 0) -- Mulai sedikit di atas target
				local rayDirection = Vector3.new(0, -50, 0) -- Arahkan raycast ke bawah

				local rayParams = RaycastParams.new()
				rayParams.FilterDescendantsInstances = { character } -- Hindari mendeteksi karakter sendiri
				rayParams.FilterType = Enum.RaycastFilterType.Blacklist

				local raycastResult = workspace:Raycast(rayOrigin, rayDirection, rayParams)

				if raycastResult then
					local groundPosition = raycastResult.Position + Vector3.new(0, 3, 0) -- Tambahkan offset agar tidak tertanam dalam tanah
					humanoidRootPart.CFrame = CFrame.new(groundPosition) -- Pindahkan ke tanah
				else
					-- Jika tidak menemukan permukaan, tetap gunakan targetArea tetapi tambahkan offset ke bawah
					humanoidRootPart.CFrame = targetArea.CFrame + Vector3.new(0, -3, 0)
				end

				-- **Pastikan pets muncul jika setting aktif**
				local _, Data = DataService:GetData(Players.LocalPlayer):await()
				if Data.Settings.Pets_Visible == true then
					PetsController:AddPets(Players.LocalPlayer, {})
					PetsController:AddPets(Players.LocalPlayer, Data.Inventory.EquippedPets)
				end

				task.wait(1)
				self.IsMovingPlayer = false
			end
		end
	end
end

function AutoController:AutoTrain()
	if self.IsAutoTraining == true then
		Store:dispatch(AutoActions.setAutoTraining(false))
		self.IsAutoTraining = false

		mostEffectivePowerArea = nil
	else
		if self.IsMovingPlayer then
			NotificationController:Notify({
				tag = "Auto",
				text = "Please wait a while to auto train." :: string,
				type = "ERROR",
			})

			return
		end

		if self.IsAutoWinning or self.BlockAutoTrain then
			NotificationController:Notify({
				tag = "Auto",
				text = "You can't auto train while shooting." :: string,
				type = "ERROR",
			})

			return
		end

		Store:dispatch(AutoActions.setAutoTraining(true))
		self.IsAutoTraining = true

		DataService:GetData(player):andThen(function(playerData)
			self:GetMostEffectiveArea(playerData)
		end)
	end
end

function AutoController:AutoWin()
	if self.IsAutoWinning == true then
		Store:dispatch(AutoActions.setAutoWinning(false))
		self.IsAutoWinning = false
	else
		if self.IsMovingPlayer then
			NotificationController:Notify({
				tag = "Auto",
				text = "Please wait a while to auto train." :: string,
				type = "ERROR",
			})

			return
		end

		if self.BlockAutoWin then
			NotificationController:Notify({
				tag = "Auto",
				text = "You can't auto win while shooting." :: string,
				type = "ERROR",
			})

			return
		end

		if self.IsAutoTraining then
			Store:dispatch(AutoActions.setAutoTraining(false))
			self.IsAutoTraining = false

			mostEffectivePowerArea = nil
		end

		Store:dispatch(AutoActions.setAutoWinning(true))
		self.IsAutoWinning = true

		mostEffectiveShootArea = nil

		DataService:GetData(player):andThen(function(playerData)
			local playerPower = playerData.Money2
			local unlockedAreas = playerData.Areas.Unlocked

			for _, shootArea in pairs(shootAreas) do
				local areaName = shootArea:GetAttribute("Area")

				-- can be optimized further, but since the structure is like this:
				--[[
					{
						[1]: "Zone1"
					}
				]]
				-- could do optimization on the unlockedAreas Structure
				for _, unlockedAreasIndex in pairs(unlockedAreas) do

					if unlockedAreasIndex == areaName then
						local data = areaDataByName[areaName]

						if data then
							local area = data.Areas

							local targetPower = data.TargetPower or 0
							local firstWins = data.FirstWins or 0
							local secondWins = data.SecondWins or 0
							local thirdWins = data.ThirdWins or 0
							local targetWins = data.TargetWins or 0

							-- perhitungan rumus untuk jarak tembak
							local powerSqrt = math.sqrt(playerPower)
							local targetPowerSqrt = math.sqrt(targetPower)
							local bulletDistance = powerSqrt / targetPowerSqrt * TARGET_DISTANCE
								+ (1 - powerSqrt / targetPowerSqrt) * MATH_OFFSET
							bulletDistance = math.max(
								0,
								(
									powerSqrt / targetPowerSqrt * TARGET_DISTANCE
									+ (1 - powerSqrt / targetPowerSqrt) * MATH_OFFSET
								)
							)

							local winsIncrease = 0

							if bulletDistance >= TARGET_DISTANCE then
								winsIncrease = firstWins + secondWins + thirdWins + targetWins
							elseif bulletDistance >= THIRD_DISTANCE then
								winsIncrease = firstWins + secondWins + thirdWins
							elseif bulletDistance >= SECOND_DISTANCE then
								winsIncrease = firstWins + secondWins
							elseif bulletDistance >= FIRST_DISTANCE then
								winsIncrease = firstWins
							end

							if mostEffectiveShootArea ~= nil then
								-- Bandingkan winsIncrease untuk mencari area terbaik
								if winsIncrease > mostEffectiveShootArea.winsIncrease then
									mostEffectiveShootArea = { area = shootArea, winsIncrease = winsIncrease }
								end
							else
								mostEffectiveShootArea = { area = shootArea, winsIncrease = winsIncrease }
							end
						end
					else
						warn("No data found for area: " .. tostring(areaName))
					end
				end
			end

			-- **Pindahkan player ke mostEffectiveShootArea jika ditemukan**
			if mostEffectiveShootArea then
				local targetArea = mostEffectiveShootArea.area -- Ambil objek area
				local character = player.Character

				if character then
					local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
					if humanoidRootPart then
						self.IsMovingPlayer = true
						-- **Raycast ke bawah untuk mencari tanah**
						local rayOrigin = targetArea.Position + Vector3.new(0, 5, 0) -- Mulai sedikit di atas target
						local rayDirection = Vector3.new(0, -50, 0) -- Arahkan raycast ke bawah

						local rayParams = RaycastParams.new()
						rayParams.FilterDescendantsInstances = { character } -- Hindari mendeteksi karakter sendiri
						rayParams.FilterType = Enum.RaycastFilterType.Blacklist

						local raycastResult = workspace:Raycast(rayOrigin, rayDirection, rayParams)

						if raycastResult then
							local groundPosition = raycastResult.Position + Vector3.new(0, 3, 0) -- Tambahkan offset agar tidak tertanam dalam tanah
							humanoidRootPart.CFrame = CFrame.new(groundPosition) -- Pindahkan ke tanah
						else
							-- Jika tidak menemukan permukaan, tetap gunakan targetArea tetapi tambahkan offset ke bawah
							humanoidRootPart.CFrame = targetArea.CFrame + Vector3.new(0, -3, 0)
						end

						-- **Pastikan pets muncul jika setting aktif**
						local _, Data = DataService:GetData(Players.LocalPlayer):await()
						if Data.Settings.Pets_Visible == true then
							PetsController:AddPets(Players.LocalPlayer, {})
							PetsController:AddPets(Players.LocalPlayer, Data.Inventory.EquippedPets)
						end

						task.wait(1)
						self.IsMovingPlayer = false
					end
				end
			end
		end)
	end
end

--|| Functions ||--
function AutoController:KnitStart()
	DataService = Knit.GetService("DataService")

	PetsController = Knit.GetController("PetsController")
	NotificationController = Knit.GetController("NotificationController")
	DataCacheController = Knit.GetController("DataCacheController")

	self.Template = DataCacheController:GetFile("Template")

	disableAutoTrainEvent.OnClientEvent:Connect(function()
		if not self.IsMovingPlayer then
			if self.IsAutoTraining then
				self:AutoTrain()
			end
		end
	end)

	task.delay(3, function()
		powerAreas = CollectionService:GetTagged("PowerArea")
		shootAreas = CollectionService:GetTagged("ShootArea")

		powerAreasData = self.Template.PowerAreas
	end)

	task.spawn(function()
		while true do
			task.wait(1)

			if self.IsAutoTraining then
				DataService:GetData(player):andThen(function(playerData)
					self:GetMostEffectiveArea(playerData)
				end)
			end
		end
	end)
end

return AutoController
