local RunService = game:GetService("RunService")
local rotatingPart = script.Parent -- Ganti sesuai nama part atau model

local rotationSpeed = 90 -- derajat per detik
local rotationAxis = Vector3.new(0, 1, 0) -- rotasi di sumbu Y

RunService.Heartbeat:Connect(function(dt)
	local angle = math.rad(rotationSpeed * dt)
	local currentCFrame = rotatingPart.CFrame
	local pivot = rotatingPart.Position

	-- Buat rotasi di tempat (sekitar titik pusat)
	local rotatedCFrame = CFrame.new(pivot) * CFrame.Angles(rotationAxis.X * angle, rotationAxis.Y * angle, rotationAxis.Z * angle)
	rotatingPart.CFrame = rotatedCFrame * (currentCFrame - pivot)
end)
