-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

-- Knit packages
local Packages = ReplicatedStorage.Packages
local Knit = require(Packages.Knit)

-- Player
local player = Players.LocalPlayer

local rotationSpeed = 360 -- derajat per detik
local rotationAxis = Vector3.new(0, 1, 0) -- sumbu Y

-- RotatorController
local RotatorController = Knit.CreateController({
	Name = "RotatorController",
})

--|| Local Functions ||--

--|| Functions ||--

function RotatorController:KnitStart()
	task.delay(3, function()
		local rotatingModels = CollectionService:GetTagged("RotatingModel")
		for _, model in pairs(rotatingModels) do
			if model:IsA("Model") then
				RunService.Heartbeat:Connect(function(dt)
					local angle = math.rad(rotationSpeed * dt)
					local rotation =
						CFrame.Angles(rotationAxis.X * angle, rotationAxis.Y * angle, rotationAxis.Z * angle)

					-- Ambil pivot model saat ini
					local pivot = model:GetPivot()

					-- Rotasi di tempat
					local newPivot = pivot * rotation

					model:PivotTo(newPivot)
				end)
			end
		end
	end)
end

return RotatorController
