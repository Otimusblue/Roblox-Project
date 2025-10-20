-- Knit Packages
local MarketplaceService = game:GetService("MarketplaceService")
local PathfindingService = game:GetService("PathfindingService")
local Knit = require(game:GetService("ReplicatedStorage").Packages.Knit)

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local DataService
local GunsService = nil

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Sound = require(ReplicatedStorage.Packages.Sound)

-- bullet directory
local bulletDirectory = ReplicatedStorage.Assets:WaitForChild("Bullets")

local dailyRewardsBulletDirectory = bulletDirectory:FindFirstChild("DailyRewards")
local purchaseablesBulletDirectory = bulletDirectory:FindFirstChild("Purchaseables")
local regularBulletDirectory = bulletDirectory:FindFirstChild("Regulars")

-- daily rewards
local rainbowRifleBulletTemplate = dailyRewardsBulletDirectory:WaitForChild("RainbowRifle_Bullet")

-- purchaseables
local gigaChadRevolverBulletTemplate = purchaseablesBulletDirectory:WaitForChild("GigaChadRevolver_Bullet")
local maximumBrainrotShotgunBulletTemplate = purchaseablesBulletDirectory:WaitForChild("MaximumBrainrotShotgun_Bullet")

-- regulars
local NoobPistolBulletTemplate = regularBulletDirectory:WaitForChild("NoobPistol_Bullet")
local noobPistolShinyBulletTemplate = regularBulletDirectory:WaitForChild("NoobPistolShiny_Bullet")
local noobPistolVoidBulletTemplate = regularBulletDirectory:WaitForChild("NoobPistolVoid_Bullet")

local goofyAhhPistolBulletTemplate = regularBulletDirectory:WaitForChild("NoobPistol_Bullet")
local goofyAhhPistolShinyBulletTemplate = regularBulletDirectory:WaitForChild("GoofyAhhPistolShiny_Bullet")
local goofyAhhPistolVoidBulletTemplate = regularBulletDirectory:WaitForChild("GoofyAhhPistolVoid_Bullet")

local sigmaSniperBulletTemplate = regularBulletDirectory:WaitForChild("NoobPistol_Bullet")
local sigmaSniperShinyBulletTemplate = regularBulletDirectory:WaitForChild("SigmaSniperShiny_Bullet")
local sigmaSniperVoidBulletTemplate = regularBulletDirectory:WaitForChild("SigmaSniperVoid_Bullet")

local ohioShotgunBulletTemplate = regularBulletDirectory:WaitForChild("NoobPistol_Bullet")
local ohioShotgunShinyBulletTemplate = regularBulletDirectory:WaitForChild("OhioShotgunShiny_Bullet")
local ohioShotgunVoidBulletTemplate = regularBulletDirectory:WaitForChild("OhioShotgunVoid_Bullet")

local skibidiBlasterBulletTemplate = regularBulletDirectory:WaitForChild("NoobPistol_Bullet")
local skibidiBlasterShinyBulletTemplate = regularBulletDirectory:WaitForChild("SkibidiBlasterShiny_Bullet")
local skibidiBlasterVoidBulletTemplate = regularBulletDirectory:WaitForChild("SkibidiBlasterVoid_Bullet")

local susAmogusRifleBulletTemplate = regularBulletDirectory:WaitForChild("NoobPistol_Bullet")
local susAmogusRifleShinyBulletTemplate = regularBulletDirectory:WaitForChild("SusAmogusRifleShiny_Bullet")
local susAmogusRifleVoidBulletTemplate = regularBulletDirectory:WaitForChild("SusAmogusRifleVoid_Bullet")

local fanumTaxSMGBulletTemplate = regularBulletDirectory:WaitForChild("NoobPistol_Bullet")
local fanumTaxSMGShinyBulletTemplate = regularBulletDirectory:WaitForChild("FanumTaxSMGShiny_Bullet")
local fanumTaxSMGVoidBulletTemplate = regularBulletDirectory:WaitForChild("FanumTaxSMGVoid_Bullet")

local chillGuySniperBulletTemplate = regularBulletDirectory:WaitForChild("NoobPistol_Bullet")
local chillGuySniperShinyBulletTemplate = regularBulletDirectory:WaitForChild("ChillGuySniperShiny_Bullet")
local chillGuySniperVoidBulletTemplate = regularBulletDirectory:WaitForChild("ChillGuySniperVoid_Bullet")

local rizzShotgunBulletTemplate = regularBulletDirectory:WaitForChild("NoobPistol_Bullet")
local rizzShotgunShinyBulletTemplate = regularBulletDirectory:WaitForChild("RizzShotgunShiny_Bullet")
local rizzShotgunVoidBulletTemplate = regularBulletDirectory:WaitForChild("RizzShotgunVoid_Bullet")

local gyattMachineGunBulletTemplate = regularBulletDirectory:WaitForChild("NoobPistol_Bullet")
local gyattMachineGunShinyBulletTemplate = regularBulletDirectory:WaitForChild("GyattMachineGunShiny_Bullet")
local gyattMachineGunVoidBulletTemplate = regularBulletDirectory:WaitForChild("GyattMachineGunVoid_Bullet")


local SNIPER_SHOT_ANIMATION_ID = "rbxassetid://120380257032781"
local SOUND_RANGE = 70

local BulletService = Knit.CreateService({
	Name = "BulletService",
	Client = {},

	BulletPools = {
		Noob = {},
		NoobShiny = {},
		NoobVoid = {},
		
		GoofyAhhPistol = {},
		GoofyAhhPistolShiny = {},
		GoofyAhhPistolVoid = {},

		SigmaSniper = {},
		SigmaSniperShiny = {},
		SigmaSniperVoid = {},

		OhioShotgun = {},
		OhioShotgunShiny = {},
		OhioShotgunVoid = {},

		SkibidiBlaster = {},
		SkibidiBlasterShiny = {},
		SkibidiBlasterVoid = {},

		SusAmogusRifle = {},
		SusAmogusRifleShiny = {},
		SusAmogusRifleVoid = {},

		FanumTaxSMG = {},
		FanumTaxSMGShiny = {},
		FanumTaxSMGVoid = {},

		ChillGuySniper = {},
		ChillGuySniperShiny = {},
		ChillGuySniperVoid = {},

		RizzShotgun = {},
		RizzShotgunShiny = {},
		RizzShotgunVoid = {},

		GyattMachineGun = {},
		GyattMachineGunShiny = {},
		GyattMachineGunVoid = {},

		GigaChadRevolver = {},
		MaximumBrainrotShotgun = {},
		RainbowRifle = {},
	},

	AnimationTrack = {},
	CachedGlowEffect = {},
	CachedSparkEffect = {},
})

function BulletService:PlayShootSFX(player)
	local RightHand = player.Character:FindFirstChild("RightHand") or player.Character:FindFirstChild("Right Arm")
	local Rifle = nil
	if RightHand then
		Rifle = RightHand:FindFirstChild("Gun")
	end

	if not Rifle then
		return
	end

	local gunName = GunsService:GetNameFromCurrentGun(player)

	if (gunName == "NoobPistol") then
		Sound:PlaySound("MISC_Noob_Pistol_Shoot", player.Character)
	elseif (gunName == "NoobPistolShiny") then
		Sound:PlaySound("MISC_Noob_Pistol_Shoot", player.Character)
	elseif (gunName == "NoobPistolVoid") then
		Sound:PlaySound("MISC_Noob_Pistol_Shoot", player.Character)
		
	elseif (gunName == "GoofyAhhPistol") then
		Sound:PlaySound("MISC_GoofyAhh_Pistol_Shoot", player.Character)
	elseif (gunName == "GoofyAhhPistolShiny") then
		Sound:PlaySound("MISC_GoofyAhh_Pistol_Shoot", player.Character)
	elseif (gunName == "GoofyAhhPistolVoid") then
		Sound:PlaySound("MISC_GoofyAhh_Pistol_Shoot", player.Character)

	elseif (gunName == "SigmaSniper") then
		Sound:PlaySound("MISC_Sigma_Sniper_Shoot", player.Character)
	elseif (gunName == "SigmaSniperShiny") then
		Sound:PlaySound("MISC_Sigma_Sniper_Shoot", player.Character)
	elseif (gunName == "SigmaSniperVoid") then
		Sound:PlaySound("MISC_Sigma_Sniper_Shoot", player.Character)

	elseif (gunName == "OhioShotgun") then
		Sound:PlaySound("MISC_Ohio_Shotgun_Shoot", player.Character)
	elseif (gunName == "OhioShotgunShiny") then
		Sound:PlaySound("MISC_Ohio_Shotgun_Shoot", player.Character)
	elseif (gunName == "OhioShotgunVoid") then
		Sound:PlaySound("MISC_Ohio_Shotgun_Shoot", player.Character)

	elseif (gunName == "SkibidiBlaster") then
		Sound:PlaySound("MISC_Skibidi_Blaster_Shoot", player.Character)
	elseif (gunName == "SkibidiBlasterShiny") then
		Sound:PlaySound("MISC_Skibidi_Blaster_Shoot", player.Character)
	elseif (gunName == "SkibidiBlasterVoid") then
		Sound:PlaySound("MISC_Skibidi_Blaster_Shoot", player.Character)

	elseif (gunName == "SusAmogusRifle") then
		Sound:PlaySound("MISC_AmongUs_Rifle_Shoot", player.Character)
	elseif (gunName == "SusAmogusRifleShiny") then
		Sound:PlaySound("MISC_AmongUs_Rifle_Shoot", player.Character)
	elseif (gunName == "SusAmogusRifleVoid") then
		Sound:PlaySound("MISC_AmongUs_Rifle_Shoot", player.Character)

	elseif (gunName == "FanumTaxSMG") then
		Sound:PlaySound("MISC_FanumTax_SMG_Shoot", player.Character)
	elseif (gunName == "FanumTaxSMGShiny") then
		Sound:PlaySound("MISC_FanumTax_SMG_Shoot", player.Character)
	elseif (gunName == "FanumTaxSMGVoid") then
		Sound:PlaySound("MISC_FanumTax_SMG_Shoot", player.Character)

	elseif (gunName == "ChillGuySniper") then
		Sound:PlaySound("MISC_Chillguy_Sniper_Shoot", player.Character)
	elseif (gunName == "ChillGuySniperShiny") then
		Sound:PlaySound("MISC_Chillguy_Sniper_Shoot", player.Character)
	elseif (gunName == "ChillGuySniperVoid") then
		Sound:PlaySound("MISC_Chillguy_Sniper_Shoot", player.Character)

	elseif (gunName == "RizzShotgun") then
		Sound:PlaySound("MISC_Rizz_Shotgun_Shoot", player.Character)
	elseif (gunName == "RizzShotgunShiny") then
		Sound:PlaySound("MISC_Rizz_Shotgun_Shoot", player.Character)
	elseif (gunName == "RizzShotgunVoid") then
		Sound:PlaySound("MISC_Rizz_Shotgun_Shoot", player.Character)
		
	elseif (gunName == "GyattMachineGun") then
		Sound:PlaySound("MISC_Gyatt_Machinegun_Shoot", player.Character)
	elseif (gunName == "GyattMachineGunShiny") then
		Sound:PlaySound("MISC_Gyatt_Machinegun_Shoot", player.Character)
	elseif (gunName == "GyattMachineGunVoid") then
		Sound:PlaySound("MISC_Gyatt_Machinegun_Shoot", player.Character)

	elseif gunName == "GigaChadRevolver" then
		Sound:PlaySound("MISC_Gigachad_Revolver_Shoot", player.Character)
	elseif gunName == "MaximumBrainrotShotgun" then
		Sound:PlaySound("MISC_Brainrot_Max_Shoot", player.Character)
	elseif gunName == "RewardRainbowRifle" then
		Sound:PlaySound("MISC_Rainbow_Rifle_Shoot", player.Character)
	else
		Sound:PlaySound("MISC_Noob_Pistol_Shoot", player.Character)
	end
end

--|| Client Functions ||--
function BulletService.Client:VisualizeBullet(player, target, bulletSpeed)
	self:VisualizeBullet(player, target, bulletSpeed)
end

function BulletService.Client:VisualizeShoot(player: Player, target, bulletSpeed)
	self.Server:VisualizeShoot(player, target, bulletSpeed)
end

--|| Functions ||--
function BulletService:GetBulletFromPool(sniperName)
	local pool
	if (sniperName == "NoobPistol") then
		pool = self.BulletPools.Noob
	elseif (sniperName == "NoobPistolShiny") then
		pool = self.BulletPools.NoobShiny
	elseif (sniperName == "NoobPistolVoid") then
		pool = self.BulletPools.NoobVoid
		
	elseif (sniperName == "GoofyAhhPistol") then
		pool = self.BulletPools.GoofyAhhPistol
	elseif (sniperName == "GoofyAhhPistolShiny") then
		pool = self.BulletPools.GoofyAhhPistolShiny
	elseif (sniperName == "GoofyAhhPistolVoid") then
		pool = self.BulletPools.GoofyAhhPistolVoid

	elseif (sniperName == "SigmaSniper") then
		pool = self.BulletPools.SigmaSniper
	elseif (sniperName == "SigmaSniperShiny") then
		pool = self.BulletPools.SigmaSniperShiny
	elseif (sniperName == "SigmaSniperVoid") then
		pool = self.BulletPools.SigmaSniperVoid

	elseif (sniperName == "OhioShotgun") then
		pool = self.BulletPools.OhioShotgun
	elseif (sniperName == "OhioShotgunShiny") then
		pool = self.BulletPools.OhioShotgunShiny
	elseif (sniperName == "OhioShotgunVoid") then
		pool = self.BulletPools.OhioShotgunVoid

	elseif (sniperName == "SkibidiBlaster") then
		pool = self.BulletPools.SkibidiBlaster
	elseif (sniperName == "SkibidiBlasterShiny") then
		pool = self.BulletPools.SkibidiBlasterShiny
	elseif (sniperName == "SkibidiBlasterVoid") then
		pool = self.BulletPools.SkibidiBlasterVoid

	elseif (sniperName == "SusAmogusRifle") then
		pool = self.BulletPools.SusAmogusRifle
	elseif (sniperName == "SusAmogusRifleShiny") then
		pool = self.BulletPools.SusAmogusRifleShiny
	elseif (sniperName == "SusAmogusRifleVoid") then
		pool = self.BulletPools.SusAmogusRifleVoid

	elseif (sniperName == "FanumTaxSMG") then
		pool = self.BulletPools.FanumTaxSMG
	elseif (sniperName == "FanumTaxSMGShiny") then
		pool = self.BulletPools.FanumTaxSMGShiny
	elseif (sniperName == "FanumTaxSMGVoid") then
		pool = self.BulletPools.FanumTaxSMGVoid

	elseif (sniperName == "ChillGuySniper") then
		pool = self.BulletPools.ChillGuySniper
	elseif (sniperName == "ChillGuySniperShiny") then
		pool = self.BulletPools.ChillGuySniperShiny
	elseif (sniperName == "ChillGuySniperVoid") then
		pool = self.BulletPools.ChillGuySniper

	elseif (sniperName == "RizzShotgun") then
		pool = self.BulletPools.RizzShotgun
	elseif (sniperName == "RizzShotgunShiny") then
		pool = self.BulletPools.RizzShotgunShiny
	elseif (sniperName == "RizzShotgunVoid") then
		pool = self.BulletPools.RizzShotgunVoid
		
	elseif (sniperName == "GyattMachineGun") then
		pool = self.BulletPools.GyattMachineGun
	elseif (sniperName == "GyattMachineGunShiny") then
		pool = self.BulletPools.GyattMachineGunShiny
	elseif (sniperName == "GyattMachineGunVoid") then
		pool = self.BulletPools.GyattMachineGunVoid

	elseif sniperName == "GigaChadRevolver" then
		pool = self.BulletPools.GigaChadRevolver
	elseif sniperName == "MaximumBrainrotShotgun" then
		pool = self.BulletPools.MaximumBrainrotShotgun
	elseif sniperName == "RewardRainbowRifle" then
		pool = self.BulletPools.RainbowRifle
	else
		pool = self.BulletPools.Noob
	end

	if #pool > 0 then
		local bullet = table.remove(pool)
		bullet.Parent = workspace
		return bullet
	else
		if (sniperName == "NoobPistol") then
			return NoobPistolBulletTemplate:Clone()
		elseif (sniperName == "NoobPistolShiny") then
			return noobPistolShinyBulletTemplate:Clone()
		elseif (sniperName == "NoobPistolVoid") then
			return noobPistolVoidBulletTemplate:Clone()
			
		elseif (sniperName == "GoofyAhhPistol") then
			return goofyAhhPistolBulletTemplate:Clone()
		elseif (sniperName == "GoofyAhhPistolShiny") then
			return goofyAhhPistolShinyBulletTemplate:Clone()
		elseif (sniperName == "GoofyAhhPistolVoid") then
			return goofyAhhPistolVoidBulletTemplate:Clone()

		elseif (sniperName == "SigmaSniper") then
			return sigmaSniperBulletTemplate:Clone()
		elseif (sniperName == "SigmaSniperShiny") then
			return sigmaSniperShinyBulletTemplate:Clone()
		elseif (sniperName == "SigmaSniperVoid") then
			return sigmaSniperVoidBulletTemplate:Clone()

		elseif (sniperName == "OhioShotgun") then
			return ohioShotgunBulletTemplate:Clone()
		elseif (sniperName == "OhioShotgunShiny") then
			return ohioShotgunShinyBulletTemplate:Clone()
		elseif (sniperName == "OhioShotgunVoid") then
			return ohioShotgunVoidBulletTemplate:Clone()

		elseif (sniperName == "SkibidiBlaster") then
			return skibidiBlasterBulletTemplate:Clone()
		elseif (sniperName == "SkibidiBlasterShiny") then
			return skibidiBlasterShinyBulletTemplate:Clone()
		elseif (sniperName == "SkibidiBlasterVoid") then
			return skibidiBlasterVoidBulletTemplate:Clone()

		elseif (sniperName == "SusAmogusRifle") then
			return susAmogusRifleBulletTemplate:Clone()
		elseif (sniperName == "SusAmogusRifleShiny") then
			return susAmogusRifleShinyBulletTemplate:Clone()
		elseif (sniperName == "SusAmogusRifleVoid") then
			return susAmogusRifleVoidBulletTemplate:Clone()

		elseif (sniperName == "FanumTaxSMG") then
			return fanumTaxSMGBulletTemplate:Clone()
		elseif (sniperName == "FanumTaxSMGShiny") then
			return fanumTaxSMGShinyBulletTemplate:Clone()
		elseif (sniperName == "FanumTaxSMGVoid") then
			return fanumTaxSMGVoidBulletTemplate:Clone()

		elseif (sniperName == "ChillGuySniper") then
			return chillGuySniperBulletTemplate:Clone()
		elseif (sniperName == "ChillGuySniperShiny") then
			return chillGuySniperShinyBulletTemplate:Clone()
		elseif (sniperName == "ChillGuySniperVoid") then
			return chillGuySniperVoidBulletTemplate:Clone()

		elseif (sniperName == "RizzShotgun") then
			return rizzShotgunBulletTemplate:Clone()
		elseif (sniperName == "RizzShotgunShiny") then
			return rizzShotgunShinyBulletTemplate:Clone()
		elseif (sniperName == "RizzShotgunVoid") then
			return rizzShotgunVoidBulletTemplate:Clone()
			
		elseif (sniperName == "GyattMachineGun") then
			return gyattMachineGunBulletTemplate:Clone()
		elseif (sniperName == "GyattMachineGunShiny") then
			return gyattMachineGunShinyBulletTemplate:Clone()
		elseif (sniperName == "GyattMachineGunVoid") then
			return gyattMachineGunVoidBulletTemplate:Clone()

		elseif sniperName == "GigaChadRevolver" then
			return gigaChadRevolverBulletTemplate:Clone()
		elseif sniperName == "MaximumBrainrotShotgun" then
			return maximumBrainrotShotgunBulletTemplate:Clone()
		elseif sniperName == "RewardRainbowRifle" then
			return rainbowRifleBulletTemplate:Clone()
		-- elseif sniperName == "Premium_Railgun_Rifle" then
		-- 	return railgunBulletTemplate:Clone()
		-- elseif sniperName == "Premium_Dragon_Rifle" then
		-- 	return dragonBulletTemplate:Clone()
		-- elseif sniperName == "Premium_Kawaii_Rifle" then
		-- 	return kawaiiBullet:Clone()
		-- elseif sniperName == "Reward_IceDragon_Rifle" then
		-- 	return iceDragonBulletTemplate:Clone()
		-- elseif sniperName == "Reward_Candy_Rifle" then
		-- 	return candyBulletTemplate:Clone()
		-- elseif sniperName == "Reward_Patapim_Rifle" then
		-- 	return patapimBulletTemplate:Clone()
		-- elseif sniperName == "Reward_Sahur_Rifle" then
		-- 	return sahurBulletTemplate:Clone()
		else
			return NoobPistolBulletTemplate:Clone()
		end
	end
end

function BulletService:ReturnBulletToPool(sniperName, bullet)
	local pool
	if (sniperName == "NoobPistol") then
		pool = self.BulletPools.Noob
	elseif (sniperName == "NoobPistolShiny") then
		pool = self.BulletPools.NoobShiny
	elseif (sniperName == "NoobPistolVoid") then
		pool = self.BulletPools.NoobVoid
		
	elseif (sniperName == "GoofyAhhPistol") then
		pool = self.BulletPools.GoofyAhhPistol
	elseif (sniperName == "GoofyAhhPistolShiny") then
		pool = self.BulletPools.GoofyAhhPistolShiny
	elseif (sniperName == "GoofyAhhPistolVoid") then
		pool = self.BulletPools.GoofyAhhPistolVoid

	elseif (sniperName == "SigmaSniper") then
		pool = self.BulletPools.SigmaSniper
	elseif (sniperName == "SigmaSniperShiny") then
		pool = self.BulletPools.SigmaSniperShiny
	elseif (sniperName == "SigmaSniperVoid") then
		pool = self.BulletPools.SigmaSniperVoid

	elseif (sniperName == "OhioShotgun") then
		pool = self.BulletPools.OhioShotgun
	elseif (sniperName == "OhioShotgunShiny") then
		pool = self.BulletPools.OhioShotgunShiny
	elseif (sniperName == "OhioShotgunVoid") then
		pool = self.BulletPools.OhioShotgunVoid

	elseif (sniperName == "SkibidiBlaster") then
		pool = self.BulletPools.SkibidiBlaster
	elseif (sniperName == "SkibidiBlasterShiny") then
		pool = self.BulletPools.SkibidiBlasterShiny
	elseif (sniperName == "SkibidiBlasterVoid") then
		pool = self.BulletPools.SkibidiBlasterVoid

	elseif (sniperName == "SusAmogusRifle") then
		pool = self.BulletPools.SusAmogusRifle
	elseif (sniperName == "SusAmogusRifleShiny") then
		pool = self.BulletPools.SusAmogusRifleShiny
	elseif (sniperName == "SusAmogusRifleVoid") then
		pool = self.BulletPools.SusAmogusRifleVoid

	elseif (sniperName == "FanumTaxSMG") then
		pool = self.BulletPools.FanumTaxSMG
	elseif (sniperName == "FanumTaxSMGShiny") then
		pool = self.BulletPools.FanumTaxSMGShiny
	elseif (sniperName == "FanumTaxSMGVoid") then
		pool = self.BulletPools.FanumTaxSMGVoid

	elseif (sniperName == "ChillGuySniper") then
		pool = self.BulletPools.ChillGuySniper
	elseif (sniperName == "ChillGuySniperShiny") then
		pool = self.BulletPools.ChillGuySniperShiny
	elseif (sniperName == "ChillGuySniperVoid") then
		pool = self.BulletPools.ChillGuySniperVoid

	elseif (sniperName == "RizzShotgun") then
		pool = self.BulletPools.RizzShotgun
	elseif (sniperName == "RizzShotgunShiny") then
		pool = self.BulletPools.RizzShotgunShiny
	elseif (sniperName == "RizzShotgunVoid") then
		pool = self.BulletPools.RizzShotgunVoid
		
	elseif (sniperName == "GyattMachineGun") then
		pool = self.BulletPools.GyattMachineGun
	elseif (sniperName == "GyattMachineGunShiny") then
		pool = self.BulletPools.GyattMachineGunShiny
	elseif (sniperName == "GyattMachineGunVoid") then
		pool = self.BulletPools.GyattMachineGunVoid

	elseif sniperName == "GigaChadRevolver" then
		pool = self.BulletPools.GigaChadRevolver
	elseif sniperName == "MaximumBrainrotShotgun" then
		pool = self.BulletPools.MaximumBrainrotShotgun
	elseif sniperName == "RewardRainbowRifle" then
		pool = self.BulletPools.RainbowRifle
	else
		pool = self.BulletPools.Noob
	end

	task.defer(function()
		bullet.Parent = nil
	end)

	table.insert(pool, bullet)
end

function BulletService:VisualizeBullet(player, target, bulletSpeed)
	local character = player.Character
	if not character or not target then
		return
	end

	local rightHand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	if not rightHand then
		return
	end

	local startPosition = rightHand:FindFirstChild("Rifle") and rightHand.Gun.Effects.Position or rightHand.Position
	local targetPosition = target:GetPivot().Position
	local direction = (targetPosition - startPosition).Unit

	local sniperName = GunsService:GetNameFromCurrentGun(player)
	local bullet = self:GetBulletFromPool(sniperName)
	local mesh = bullet:FindFirstChild("Mesh")


	bullet.PrimaryPart.CFrame = CFrame.new(startPosition, startPosition + (startPosition - targetPosition).Unit)
	bullet.Parent = workspace

	local distanceToTarget = (targetPosition - startPosition).Magnitude
	local speed = bulletSpeed or 100 -- Default speed if not provided
	local distanceTraveled = 0

	local connection
	connection = RunService.Heartbeat:Connect(function(deltaTime)
		if not bullet or not bullet.Parent then
			connection:Disconnect()
			return
		end

		-- Calculate movement based on actual frame time for smoothness
		local frameIncrement = speed * deltaTime
		distanceTraveled = distanceTraveled + frameIncrement

		-- Update bullet position
		bullet.PrimaryPart.Position = startPosition + (direction * distanceTraveled)
		

		if distanceTraveled >= distanceToTarget then
			connection:Disconnect()

			Sound:PlaySound("MISC_Shoot_Hit_Training", target)

			local hitEffect = mesh:FindFirstChild("Hit")
			
			-- not that efficient, but gets the job done
			hitEffect.Fx_1.Enabled = true
			hitEffect.Fx_2.Enabled = true
			hitEffect.Fx_3.Enabled = true

			task.wait(0.1)

			hitEffect.Fx_1.Enabled = false
			hitEffect.Fx_2.Enabled = false
			hitEffect.Fx_3.Enabled = false

			task.wait(0.9)

			self:ReturnBulletToPool(sniperName, bullet)
		end
	end)
end

function BulletService:VisualizeShoot(player, target, bulletSpeed)
	local character = player.Character
	if not character then
		return
	end

	local humanoid = character:FindFirstChild("Humanoid")
	if not humanoid then
		return
	end

	-- Buat animasi jika belum ada track
	if not self.AnimationTrack[player] then
		local animation = Instance.new("Animation")
		animation.Name = "SniperShotAnimation"
		animation.AnimationId = SNIPER_SHOT_ANIMATION_ID
		animation.Parent = character

		self.AnimationTrack[player] = humanoid:LoadAnimation(animation)
	end

	-- Hentikan animasi jika masih berjalan, lalu mainkan animasi
	if self.AnimationTrack[player].IsPlaying then
		self.AnimationTrack[player]:Stop()
	end

	-- Mainkan animasi dan suara tembakan
	self:PlayShootSFX(player) -- Mainkan SFX saat animasi dimulai
	self.AnimationTrack[player]:Play()
	-- visualizeBullet(target)
	BulletService:VisualizeBullet(player, target, bulletSpeed)

	self.CachedGlowEffect[player] = character.RightHand.Gun.Effects.Glow
	self.CachedSparkEffect[player] = character.RightHand.Gun.Effects.Spark

	self.CachedGlowEffect[player].Enabled = true
	self.CachedSparkEffect[player].Enabled = true

	task.wait(0.1)

	self.CachedGlowEffect[player].Enabled = false
	self.CachedSparkEffect[player].Enabled = false
end

-- KNIT START
function BulletService:KnitStart()
	DataService = Knit.GetService("DataService")
	GunsService = Knit.GetService("GunsService")

	local function characterAdded(player: Player, character: Instance)
		self.AnimationTrack[player] = nil
	end

	local function playerAdded(player: Player)
		player.CharacterAdded:Connect(function(character)
			characterAdded(player, character)
		end)
	end

	Players.PlayerAdded:Connect(playerAdded)
	for _, player in pairs(Players:GetChildren()) do
		playerAdded(player)
	end
end

return BulletService
