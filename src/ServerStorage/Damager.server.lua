local skillPart = script.Parent
local DAMAGE_AMOUNT = 20
local HIT_COOLDOWN = 1 -- detik

local CleanupDamagerEvent = game:GetService("ServerStorage").Events:WaitForChild("CleanupDamagerEvent")

-- Tracking cooldown per pemain
local lastHitTimes = {}

skillPart.Touched:Connect(function(hit)
	local character = hit:FindFirstAncestorOfClass("Model")
	if not character then return end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end

	local player = game:GetService("Players"):GetPlayerFromCharacter(character)
	local now = tick()

	-- Cegah spam damage (cooldown per player)
	if player then
		local lastHit = lastHitTimes[player] or 0
		if now - lastHit < HIT_COOLDOWN then
			return
		end
		lastHitTimes[player] = now
	end

	-- Berikan damage
	humanoid:TakeDamage(DAMAGE_AMOUNT)
end)

CleanupDamagerEvent.Event:Connect(function()
	lastHitTimes = {}
end)