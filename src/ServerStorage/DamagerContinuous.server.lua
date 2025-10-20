local skillPart = script.Parent
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local DAMAGE_AMOUNT = 10
local HIT_COOLDOWN = 1 -- detik

local CleanupDamagerEvent = game:GetService("ServerStorage").Events:WaitForChild("CleanupDamagerEvent")

local touchingPlayers = {} -- [Player] = true
local lastHitTimes = {} -- [Player] = tick()

-- Helper: ambil Player dari part
local function getPlayerFromPart(part)
	local character = part:FindFirstAncestorOfClass("Model")
	if not character then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return nil
	end
	return Players:GetPlayerFromCharacter(character)
end

-- Saat disentuh, tambahkan ke tabel
skillPart.Touched:Connect(function(hit)
	local player = getPlayerFromPart(hit)
	if player then
		touchingPlayers[player] = true
	end
end)

-- Saat tidak disentuh, hapus dari tabel
skillPart.TouchEnded:Connect(function(hit)
	local player = getPlayerFromPart(hit)
	if player then
		touchingPlayers[player] = nil
		lastHitTimes[player] = nil
	end
end)

-- Loop yang mendamage pemain secara periodik
RunService.Heartbeat:Connect(function()
	local now = tick()
	for player in pairs(touchingPlayers) do
		local character = player.Character
		if not character then
			continue
		end

		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then
			continue
		end

		local lastHit = lastHitTimes[player] or 0
		if now - lastHit >= HIT_COOLDOWN then
			humanoid:TakeDamage(DAMAGE_AMOUNT)
			lastHitTimes[player] = now
		end
	end
end)

CleanupDamagerEvent.Event:Connect(function()
	touchingPlayers = {}
	lastHitTimes = {}
end)