local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Knit = require(ReplicatedStorage.Packages.Knit)

local DataService = nil
local GunsService = nil

local GunWeldService = Knit.CreateService({
	Name = "GunWeldService",
	Client = {},
})

-- Utility function to create or reuse a WeldConstraint
local function Weld(partA, partB)
	local weldConstraint = partA:FindFirstChildOfClass("WeldConstraint")

	if not weldConstraint then
		weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Parent = partA
	end

	weldConstraint.Part0 = partA
	weldConstraint.Part1 = partB
end

-- Utility function to create or reuse a WeldConstraint
local function UnWeld(partA, partB)
	local weldConstraint = partA:FindFirstChildOfClass("WeldConstraint")

	if weldConstraint then
		weldConstraint:Destroy()
	end

	weldConstraint.Part0 = nil
	weldConstraint.Part1 = nil
end

-- Returns the positional offset between two parts
local function getOffset(bodyPart, targetPart)
	return bodyPart.CFrame:ToObjectSpace(targetPart.CFrame)
end

local function getRifleVariant(variantName)
	local gunFolder = ReplicatedStorage.Assets.Guns

	local foundGun = gunFolder:FindFirstChild(variantName, true)
	if foundGun then
		return foundGun
	end
	return nil -- Return nil if not found
end

function GunWeldService:WeldGun(player: Player, sniperName, bodyPart)
	local character = player.Character or player.CharacterAdded:Wait()
	bodyPart = bodyPart or "UpperTorso"

	local targetBodyPart = character:WaitForChild(bodyPart)

	-- Fetch sniper model
	local targetModel = getRifleVariant(sniperName)
	if not targetModel then
		warn("Sniper model not found: " .. sniperName)
		return
	end

	local targetMeshPart = targetModel.Handle.Gun
	local rifle = targetMeshPart:Clone()
	if not rifle then
		warn("Rifle part missing from model: " .. sniperName)
		return
	end

	-- Reference sample rig for positioning
	local rigSample = game.Workspace.AvatarStuff.RigSample
	local rigBodyPart = rigSample:FindFirstChild(bodyPart)
	local rigRiflePart = rigBodyPart and rigBodyPart:FindFirstChild("MosinNagant_Diamond_Upgrade_4")
	local rigRifle = rigRiflePart and rigRiflePart:FindFirstChild("Rifle")

	if not (rigBodyPart and rigRiflePart and rigRifle) then
		warn("Rig sample missing necessary parts.")
		return
	end

	local torsoOffset = getOffset(rigBodyPart, rigRifle)
	rifle.Parent = targetBodyPart
	rifle.CFrame = targetBodyPart.CFrame * torsoOffset
	rifle.CFrame = rifle.CFrame * CFrame.Angles(0, math.rad(180), 0)



	-- Weld rifle to player's upper torso
	Weld(targetBodyPart, rifle)
end

function GunWeldService:WieldGun(player: Player)
	local character = player.Character or player.CharacterAdded:Wait()
	local rightHand = character:WaitForChild("RightHand")
	local upperTorso = character:WaitForChild("UpperTorso")

	local rifle = upperTorso:FindFirstChildOfClass("MeshPart")
	if rifle then
		local rigSample = game.Workspace.AvatarStuff.RigSample
		local rigRightHand = rigSample:FindFirstChild("RightHand")
		local rigRiflePart = rigRightHand and rigRightHand:FindFirstChild("MosinNagant_Diamond_Upgrade_4")
		local rigRifle = rigRiflePart and rigRiflePart:FindFirstChild("Rifle")

		if rigRifle then
			local handOffset = getOffset(rigRightHand, rigRifle)
			UnWeld(rifle.Parent, rifle)
			rifle.Parent = rightHand
			rifle.CFrame = rightHand.CFrame * handOffset
			rifle.CFrame = rifle.CFrame * CFrame.Angles(0, math.rad(180), 0)
			Weld(rightHand, rifle)
		end
	end
end

function GunWeldService:HolsterGun(player: Player)
	local character = player.Character or player.CharacterAdded:Wait()
	local rightHand = character:WaitForChild("RightHand")
	local upperTorso = character:WaitForChild("UpperTorso")

	local rifle = rightHand:FindFirstChildOfClass("MeshPart")
	if rifle then
		local rigSample = game.Workspace.AvatarStuff.RigSample
		local rigUpperTorso = rigSample:FindFirstChild("UpperTorso")
		local rigRiflePart = rigUpperTorso and rigUpperTorso:FindFirstChild("MosinNagant_Diamond_Upgrade_4")
		local rigRifle = rigRiflePart and rigRiflePart:FindFirstChild("Rifle")

		if rigRifle then
			local torsoOffset = getOffset(rigUpperTorso, rigRifle)
			UnWeld(rifle.Parent, rifle)
			rifle.Parent = upperTorso
			rifle.CFrame = upperTorso.CFrame * torsoOffset
			rifle.CFrame = rifle.CFrame * CFrame.Angles(0, math.rad(180), 0)
			Weld(upperTorso, rifle)
		end
	end
end

function GunWeldService:ReplaceRifle(player: Player, newSniperName: string)
	local character = player.Character or player.CharacterAdded:Wait()
	local rightHand = character:WaitForChild("RightHand")
	local upperTorso = character:WaitForChild("UpperTorso")

	local existingRifle = rightHand:FindFirstChildOfClass("MeshPart") or upperTorso:FindFirstChildOfClass("MeshPart")
	if existingRifle then
		local rifleParent = existingRifle.Parent
		UnWeld(rifleParent, existingRifle)
		existingRifle.Parent = nil
		existingRifle:Destroy()
		GunWeldService:WeldGun(player, newSniperName, rifleParent.Name)
		return
	end

	GunWeldService:WeldGun(player, newSniperName)
end

local function onCharacterAdded(character)
	local player = Players:GetPlayerFromCharacter(character)
	if player then
		local currentSniperName = GunsService:GetNameFromCurrentGun(player)
		task.wait(2)
		GunWeldService:WeldGun(player, currentSniperName)
	end
end

--|| Knit Lifecycle ||--
function GunWeldService:KnitInit()
	DataService = Knit.GetService("DataService")
	GunsService = Knit.GetService("GunsService")

	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then
			onCharacterAdded(player.Character)
		end
		player.CharacterAdded:Connect(onCharacterAdded)
	end

	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(onCharacterAdded)
	end)
end

return GunWeldService
