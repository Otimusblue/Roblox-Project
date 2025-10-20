-- Game services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local StarterPlayer = game:GetService("StarterPlayer")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Zone = require(ReplicatedStorage.Shared.ZonePlus)
local Sound = require(ReplicatedStorage.Packages.Sound)

-- Data

-- Controllers
local AurasController
local AutoController
local GunsController
local NotificationController

local player = Players.LocalPlayer
local playerGui = player:FindFirstChildOfClass("PlayerGui")
local camera = workspace.CurrentCamera

local shootEvent = ReplicatedStorage.RemoteEvents:WaitForChild("ShootEvent")
local visualizeShootEvent = ReplicatedStorage.RemoteEvents:WaitForChild("VisualizeShootEvent")
local earnWinsEvent = ReplicatedStorage.RemoteEvents:WaitForChild("EarnWinsEvent")
local invalidShootEvent = ReplicatedStorage.RemoteEvents:WaitForChild("InvalidShootEvent")
local shootingEvent = ReplicatedStorage.BindableEvents:WaitForChild("ShootingEvent")

-- directory template for bullet model
local bulletDirectory = ReplicatedStorage.Assets:WaitForChild("Bullets")

local dailyRewardsBulletDirectory = bulletDirectory:FindFirstChild("DailyRewards")
local purchaseablesBulletDirectory = bulletDirectory:FindFirstChild("Purchaseables")
local regularBulletDirectory = bulletDirectory:FindFirstChild("Regulars")

-- purchaseable bullets
local gigaChadRevolverBulletTemplate = purchaseablesBulletDirectory:WaitForChild("GigaChadRevolver_Bullet")
local gigaChadRevolverGoldBulletTemplate = purchaseablesBulletDirectory:WaitForChild("GigaChadRevolver_GoldBullet")
local maximumBrainrotShotgunBulletTemplate = purchaseablesBulletDirectory:WaitForChild("MaximumBrainrotShotgun_Bullet")
local maximumBrainrotShotgunGoldBulletTemplate =
	purchaseablesBulletDirectory:WaitForChild("MaximumBrainrotShotgun_GoldBullet")

-- daily reward bullets
local rainbowRifleBulletTemplate = dailyRewardsBulletDirectory:WaitForChild("RainbowRifle_Bullet")
local rainbowRifleGoldBulletTemplate = dailyRewardsBulletDirectory:WaitForChild("RainbowRifle_GoldBullet")

-- regular bullets
local noobPistolBulletTemplate = regularBulletDirectory:WaitForChild("NoobPistol_Bullet")
local noobPistolGoldBulletTemplate = regularBulletDirectory:WaitForChild("NoobPistol_GoldBullet")
local noobPistolShinyBulletTemplate = regularBulletDirectory:WaitForChild("NoobPistolShiny_Bullet")
local noobPistolShinyGoldBulletTemplate = regularBulletDirectory:WaitForChild("NoobPistolShiny_GoldBullet")
local noobPistolVoidBulletTemplate = regularBulletDirectory:WaitForChild("NoobPistolVoid_Bullet")
local noobPistolVoidGoldBulletTemplate = regularBulletDirectory:WaitForChild("NoobPistolVoid_GoldBullet")

local goofyAhhPistolBulletTemplate = regularBulletDirectory:WaitForChild("GoofyAhhPistol_Bullet")
local goofyAhhPistolGoldBulletTemplate = regularBulletDirectory:WaitForChild("GoofyAhhPistol_GoldBullet")
local goofyAhhPistolShinyBulletTemplate = regularBulletDirectory:WaitForChild("GoofyAhhPistolShiny_Bullet")
local goofyAhhPistolShinyGoldBulletTemplate = regularBulletDirectory:WaitForChild("GoofyAhhPistolShiny_GoldBullet")
local goofyAhhPistolVoidBulletTemplate = regularBulletDirectory:WaitForChild("GoofyAhhPistolVoid_Bullet")
local goofyAhhPistolVoidGoldBulletTemplate = regularBulletDirectory:WaitForChild("GoofyAhhPistolVoid_GoldBullet")

local sigmaSniperBulletTemplate = regularBulletDirectory:WaitForChild("SigmaSniper_Bullet")
local sigmaSniperGoldBulletTemplate = regularBulletDirectory:WaitForChild("SigmaSniper_GoldBullet")
local sigmaSniperShinyBulletTemplate = regularBulletDirectory:WaitForChild("SigmaSniperShiny_Bullet")
local sigmaSniperShinyGoldBulletTemplate = regularBulletDirectory:WaitForChild("SigmaSniperShiny_GoldBullet")
local sigmaSniperVoidBulletTemplate = regularBulletDirectory:WaitForChild("SigmaSniperVoid_Bullet")
local sigmaSniperVoidGoldBulletTemplate = regularBulletDirectory:WaitForChild("SigmaSniperVoid_GoldBullet")

local ohioShotgunBulletTemplate = regularBulletDirectory:WaitForChild("OhioShotgun_Bullet")
local ohioShotgunGoldBulletTemplate = regularBulletDirectory:WaitForChild("OhioShotgun_GoldBullet")
local ohioShotgunShinyBulletTemplate = regularBulletDirectory:WaitForChild("OhioShotgunShiny_Bullet")
local ohioShotgunShinyGoldBulletTemplate = regularBulletDirectory:WaitForChild("OhioShotgunShiny_GoldBullet")
local ohioShotgunVoidBulletTemplate = regularBulletDirectory:WaitForChild("OhioShotgunVoid_Bullet")
local ohioShotgunVoidGoldBulletTemplate = regularBulletDirectory:WaitForChild("OhioShotgunVoid_GoldBullet")

local skibidiBlasterBulletTemplate = regularBulletDirectory:WaitForChild("SkibidiBlaster_Bullet")
local skibidiBlasterGoldBulletTemplate = regularBulletDirectory:WaitForChild("SkibidiBlaster_GoldBullet")
local skibidiBlasterShinyBulletTemplate = regularBulletDirectory:WaitForChild("SkibidiBlasterShiny_Bullet")
local skibidiBlasterShinyGoldBulletTemplate = regularBulletDirectory:WaitForChild("SkibidiBlasterShiny_GoldBullet")
local skibidiBlasterVoidBulletTemplate = regularBulletDirectory:WaitForChild("SkibidiBlasterVoid_Bullet")
local skibidiBlasterVoidGoldBulletTemplate = regularBulletDirectory:WaitForChild("SkibidiBlasterVoid_GoldBullet")

local susAmogusRifleBulletTemplate = regularBulletDirectory:WaitForChild("SusAmogusRifle_Bullet")
local susAmogusRifleGoldBulletTemplate = regularBulletDirectory:WaitForChild("SusAmogusRifle_GoldBullet")
local susAmogusRifleShinyBulletTemplate = regularBulletDirectory:WaitForChild("SusAmogusRifleShiny_Bullet")
local susAmogusRifleShinyGoldBulletTemplate = regularBulletDirectory:WaitForChild("SusAmogusRifleShiny_GoldBullet")
local susAmogusRifleVoidBulletTemplate = regularBulletDirectory:WaitForChild("SusAmogusRifleVoid_Bullet")
local susAmogusRifleVoidGoldBulletTemplate = regularBulletDirectory:WaitForChild("SusAmogusRifleVoid_GoldBullet")

local fanumTaxSMGBulletTemplate = regularBulletDirectory:WaitForChild("FanumTaxSMG_Bullet")
local fanumTaxSMGGoldBulletTemplate = regularBulletDirectory:WaitForChild("FanumTaxSMG_GoldBullet")
local fanumTaxSMGShinyBulletTemplate = regularBulletDirectory:WaitForChild("FanumTaxSMGShiny_Bullet")
local fanumTaxSMGShinyGoldBulletTemplate = regularBulletDirectory:WaitForChild("FanumTaxSMGShiny_GoldBullet")
local fanumTaxSMGVoidBulletTemplate = regularBulletDirectory:WaitForChild("FanumTaxSMGVoid_Bullet")
local fanumTaxSMGVoidGoldBulletTemplate = regularBulletDirectory:WaitForChild("FanumTaxSMGVoid_GoldBullet")

local chillGuySniperBulletTemplate = regularBulletDirectory:WaitForChild("ChillGuySniper_Bullet")
local chillGuySniperGoldBulletTemplate = regularBulletDirectory:WaitForChild("ChillGuySniper_GoldBullet")
local chillGuySniperShinyBulletTemplate = regularBulletDirectory:WaitForChild("ChillGuySniperShiny_Bullet")
local chillGuySniperShinyGoldBulletTemplate = regularBulletDirectory:WaitForChild("ChillGuySniperShiny_GoldBullet")
local chillGuySniperVoidBulletTemplate = regularBulletDirectory:WaitForChild("ChillGuySniperVoid_Bullet")
local chillGuySniperVoidGoldBulletTemplate = regularBulletDirectory:WaitForChild("ChillGuySniperVoid_GoldBullet")

local rizzShotgunBulletTemplate = regularBulletDirectory:WaitForChild("RizzShotgun_Bullet")
local rizzShotgunGoldBulletTemplate = regularBulletDirectory:WaitForChild("RizzShotgun_GoldBullet")
local rizzShotgunShinyBulletTemplate = regularBulletDirectory:WaitForChild("RizzShotgunShiny_Bullet")
local rizzShotgunShinyGoldBulletTemplate = regularBulletDirectory:WaitForChild("RizzShotgunShiny_GoldBullet")
local rizzShotgunVoidBulletTemplate = regularBulletDirectory:WaitForChild("RizzShotgunVoid_Bullet")
local rizzShotgunVoidGoldBulletTemplate = regularBulletDirectory:WaitForChild("RizzShotgunVoid_GoldBullet")

local gyattMachineGunBulletTemplate = regularBulletDirectory:WaitForChild("GyattMachineGun_Bullet")
local gyattMachineGunGoldBulletTemplate = regularBulletDirectory:WaitForChild("GyattMachineGun_GoldBullet")
local gyattMachineGunShinyBulletTemplate = regularBulletDirectory:WaitForChild("GyattMachineGunShiny_Bullet")
local gyattMachineGunShinyGoldBulletTemplate = regularBulletDirectory:WaitForChild("GyattMachineGunShiny_GoldBullet")
local gyattMachineGunVoidBulletTemplate = regularBulletDirectory:WaitForChild("GyattMachineGunVoid_Bullet")
local gyattMachineGunVoidGoldBulletTemplate = regularBulletDirectory:WaitForChild("GyattMachineGunVoid_GoldBullet")

local animationTrack
local animationStoppedConnection -- Simpan koneksi event di sini
local bossAnimationInstance

local canShoot = false
local firstDistanceReached = false
local secondDistanceReached = false
local thirdDistanceReached = false
local randomEvent = false
local rifleFocus = false

local currentShootArea
local powerPercentage

local shootAreas
local shootAreaTable = require(ReplicatedStorage.Shared.Data.Template.ShootAreas) -- find boss data

local BASE_SPEED_BULLET = 90
local GOLD_SPEED_BULLET = 30

local SNIPER_SHOT_ANIMATION_ID = "rbxassetid://120380257032781"
local BOSS_DEATH_1_ANIMATION_ID = "rbxassetid://133085728175760"
local BOSS_DEATH_2_ANIMATION_ID = "rbxassetid://73369071424485"
local FIRST_DISTANCE = 35
local SECOND_DISTANCE = 105
local THIRD_DISTANCE = 180
local TARGET_DISTANCE = 225
local DEFAULT_JUMP_POWER = StarterPlayer.CharacterJumpPower
local FACE_DEAD_TEXTURES = {
	Thug_Boss = "rbxassetid://85914545809698",
	Soldier_Boss = "rbxassetid://82574166795435",
	SchoolGirl_Boss = "rbxassetid://118842231979333",
	Idol_Boss = "rbxassetid://80281189064746",
	Hunter_Boss = "rbxassetid://111342386665092",
	Zeus_Boss = "rbxassetid://113227883593292",
	ThomasShelby_Boss = "rbxassetid://127195892916786",
	Mafia_Boss = "rbxassetid://83976248726078",
	Engineer_Boss = "rbxassetid://83976248726078",
	MadScientist_Boss = "rbxassetid://123035384792547",
	HeeHeeMan_Boss = "rbxassetid://119647775112398",
	Noob_Boss = "rbxassetid://130092889990731",
	BlackBeard_Boss = "rbxassetid://112180368313341",
}
local FACE_TEXTURES = {
	Thug_Boss = "rbxassetid://85336682414948",
	Soldier_Boss = "rbxassetid://126440477015914",
	SchoolGirl_Boss = "rbxassetid://17253164574",
	Idol_Boss = "rbxassetid://17177561530",
	Hunter_Boss = "rbxassetid://17854543360",
	Zeus_Boss = "rbxassetid://18409300054",
	ThomasShelby_Boss = "rbxassetid://107090679096851",
	Mafia_Boss = "rbxassetid://78102347290080",
	Engineer_Boss = "rbxassetid://78102347290080",
	MadScientist_Boss = "rbxassetid://18409300054",
	HeeHeeMan_Boss = "rbxassetid://138017362245827",
	Noob_Boss = "rbxassetid://76184084498770",
	BlackBeard_Boss = "rbxassetid://85195974696373",
}

local areaDataByName = {}

local bulletPools = {
	NoobPistol = {},
	GoldNoobPistol = {},
	NoobPistolShiny = {},
	GoldNoobPistolShiny = {},
	NoobPistolVoid = {},
	GoldNoobPistolVoid = {},

	GoofyAhhPistol = {},
	GoldGoofyAhhPistol = {},
	GoofyAhhPistolShiny = {},
	GoldGoofyAhhPistolShiny = {},
	GoofyAhhPistolVoid = {},
	GoldGoofyAhhPistolVoid = {},

	SigmaSniper = {},
	GoldSigmaSniper = {},
	SigmaSniperShiny = {},
	GoldSigmaSniperShiny = {},
	SigmaSniperVoid = {},
	GoldSigmaSniperVoid = {},

	OhioShotgun = {},
	GoldOhioShotgun = {},
	OhioShotgunShiny = {},
	GoldOhioShotgunShiny = {},
	OhioShotgunVoid = {},
	GoldOhioShotgunVoid = {},

	SkibidiBlaster = {},
	GoldSkibidiBlaster = {},
	SkibidiBlasterShiny = {},
	GoldSkibidiBlasterShiny = {},
	SkibidiBlasterVoid = {},
	GoldSkibidiBlasterVoid = {},

	SusAmogusRifle = {},
	GoldSusAmogusRifle = {},
	SusAmogusRifleShiny = {},
	GoldSusAmogusRifleShiny = {},
	SusAmogusRifleVoid = {},
	GoldSusAmogusRifleVoid = {},

	FanumTaxSMG = {},
	GoldFanumTaxSMG = {},
	FanumTaxSMGShiny = {},
	GoldFanumTaxSMGShiny = {},
	FanumTaxSMGVoid = {},
	GoldFanumTaxSMGVoid = {},

	ChillGuySniper = {},
	GoldChillGuySniper = {},
	ChillGuySniperShiny = {},
	GoldChillGuySniperShiny = {},
	ChillGuySniperVoid = {},
	GoldChillGuySniperVoid = {},

	RizzShotgun = {},
	GoldRizzShotgun = {},
	RizzShotgunShiny = {},
	GoldRizzShotgunShiny = {},
	RizzShotgunVoid = {},
	GoldRizzShotgunVoid = {},

	GyattMachineGun = {},
	GoldGyattMachineGun = {},
	GyattMachineGunShiny = {},
	GoldGyattMachineGunShiny = {},
	GyattMachineGunVoid = {},
	GoldGyattMachineGunVoid = {},

	GigaChadRevolver = {},
	GoldGigaChadRevolver = {},

	MaximumBrainrotShotgun = {},
	GoldMaximumBrainrotShotgun = {},

	RainbowRifle = {},
	GoldRainbowRifle = {},
}

-- ShootController
local ShootController = Knit.CreateController({
	Name = "ShootController",
	Template = {},
	IsShooting = false,
})

--|| Local Functions ||--

-- Fungsi untuk memainkan efek suara tembakan
-- TODO : Change when the SFX are ready
local function playShootSFX()
	GunsController:GetNameFromCurrentGun():andThen(function(sniperName)
		if (sniperName == "NoobPistol") then
			Sound:PlaySound("MISC_Noob_Pistol_Shoot", player.Character)
		elseif (sniperName == "NoobPistolShiny") then
			Sound:PlaySound("MISC_Noob_Pistol_Shoot", player.Character)
		elseif (sniperName == "NoobPistolVoid") then
			Sound:PlaySound("MISC_Noob_Pistol_Shoot", player.Character)
			
		elseif (sniperName == "GoofyAhhPistol") then
			Sound:PlaySound("MISC_GoofyAhh_Pistol_Shoot", player.Character)
		elseif (sniperName == "GoofyAhhPistolShiny") then
			Sound:PlaySound("MISC_GoofyAhh_Pistol_Shoot", player.Character)
		elseif (sniperName == "GoofyAhhPistolVoid") then
			Sound:PlaySound("MISC_GoofyAhh_Pistol_Shoot", player.Character)

		elseif (sniperName == "SigmaSniper") then
			Sound:PlaySound("MISC_Sigma_Sniper_Shoot", player.Character)
		elseif (sniperName == "SigmaSniperShiny") then
			Sound:PlaySound("MISC_Sigma_Sniper_Shoot", player.Character)
		elseif (sniperName == "SigmaSniperVoid") then
			Sound:PlaySound("MISC_Sigma_Sniper_Shoot", player.Character)

		elseif (sniperName == "OhioShotgun") then
			Sound:PlaySound("MISC_Ohio_Shotgun_Shoot", player.Character)
		elseif (sniperName == "OhioShotgunShiny") then
			Sound:PlaySound("MISC_Ohio_Shotgun_Shoot", player.Character)
		elseif (sniperName == "OhioShotgunVoid") then
			Sound:PlaySound("MISC_Ohio_Shotgun_Shoot", player.Character)

		elseif (sniperName == "SkibidiBlaster") then
			Sound:PlaySound("MISC_Skibidi_Blaster_Shoot", player.Character)
		elseif (sniperName == "SkibidiBlasterShiny") then
			Sound:PlaySound("MISC_Skibidi_Blaster_Shoot", player.Character)
		elseif (sniperName == "SkibidiBlasterVoid") then
			Sound:PlaySound("MISC_Skibidi_Blaster_Shoot", player.Character)

		elseif (sniperName == "SusAmogusRifle") then
			Sound:PlaySound("MISC_AmongUs_Rifle_Shoot", player.Character)
		elseif (sniperName == "SusAmogusRifleShiny") then
			Sound:PlaySound("MISC_AmongUs_Rifle_Shoot", player.Character)
		elseif (sniperName == "SusAmogusRifleVoid") then
			Sound:PlaySound("MISC_AmongUs_Rifle_Shoot", player.Character)

		elseif (sniperName == "FanumTaxSMG") then
			Sound:PlaySound("MISC_FanumTax_SMG_Shoot", player.Character)
		elseif (sniperName == "FanumTaxSMGShiny") then
			Sound:PlaySound("MISC_FanumTax_SMG_Shoot", player.Character)
		elseif (sniperName == "FanumTaxSMGVoid") then
			Sound:PlaySound("MISC_FanumTax_SMG_Shoot", player.Character)

		elseif (sniperName == "ChillGuySniper") then
			Sound:PlaySound("MISC_Chillguy_Sniper_Shoot", player.Character)
		elseif (sniperName == "ChillGuySniperShiny") then
			Sound:PlaySound("MISC_Chillguy_Sniper_Shoot", player.Character)
		elseif (sniperName == "ChillGuySniperVoid") then
			Sound:PlaySound("MISC_Chillguy_Sniper_Shoot", player.Character)

		elseif (sniperName == "RizzShotgun") then
			Sound:PlaySound("MISC_Rizz_Shotgun_Shoot", player.Character)
		elseif (sniperName == "RizzShotgunShiny") then
			Sound:PlaySound("MISC_Rizz_Shotgun_Shoot", player.Character)
		elseif (sniperName == "RizzShotgunVoid") then
			Sound:PlaySound("MISC_Rizz_Shotgun_Shoot", player.Character)
			
		elseif (sniperName == "GyattMachineGun") then
			Sound:PlaySound("MISC_Gyatt_Machinegun_Shoot", player.Character)
		elseif (sniperName == "GyattMachineGunShiny") then
			Sound:PlaySound("MISC_Gyatt_Machinegun_Shoot", player.Character)
		elseif (sniperName == "GyattMachineGunVoid") then
			Sound:PlaySound("MISC_Gyatt_Machinegun_Shoot", player.Character)

		elseif sniperName == "GigaChadRevolver" then
			Sound:PlaySound("MISC_Gigachad_Revolver_Shoot", player.Character)
		elseif sniperName == "MaximumBrainrotShotgun" then
			Sound:PlaySound("MISC_Brainrot_Max_Shoot", player.Character)
		elseif sniperName == "RewardRainbowRifle" then
			Sound:PlaySound("MISC_Rainbow_Rifle_Shoot", player.Character)
		else
			Sound:PlaySound("MISC_Noob_Pistol_Shoot", player.Character)
		end
		-- if sniperName == "Premium_Railgun_Rifle" then
		-- 	Sound:PlaySound("MISC_Shoot_Railgun")
		-- elseif sniperName == "Premium_Dragon_Rifle" then
		-- 	Sound:PlaySound("MISC_Shoot_Dragon")
		-- elseif sniperName == "Premium_Kawaii_Rifle" then
		-- 	Sound:PlaySound("MISC_Shoot_Kawaii")
		-- elseif sniperName == "Reward_IceDragon_Rifle" then
		-- 	Sound:PlaySound("MISC_Shoot_IceDragon")
		-- elseif sniperName == "Reward_Candy_Rifle" then
		-- 	Sound:PlaySound("MISC_Shoot_Candy")
		-- elseif sniperName == "Reward_Patapim_Rifle" then
		-- 	Sound:PlaySound("MISC_Shoot_Patapim")
		-- elseif sniperName == "Reward_Sahur_Rifle" then
		-- 	Sound:PlaySound("MISC_Shoot_Sahur")
		-- else
		-- 	Sound:PlaySound("MISC_Shoot")
		-- end
	end)
end

-- Fungsi untuk memainkan efek suara gagal
local function playShootFailSFX()
	Sound:PlaySound("MISC_Shoot_Fail")
end

-- local function playShootHitSFX()
-- 	Sound:PlaySound("MISC_Shoot_Hit")
-- end
-- override version
local function playShootHitSFX(sniperName)
	if (sniperName == "NoobPistol") then
		Sound:PlaySound("MISC_Noob_Pistol_Hit")
	elseif (sniperName == "NoobPistolShiny") then
		Sound:PlaySound("MISC_Noob_Pistol_Hit")
	elseif (sniperName == "NoobPistolVoid") then
		Sound:PlaySound("MISC_Noob_Pistol_Hit")
		
	elseif (sniperName == "GoofyAhhPistol") then
		Sound:PlaySound("MISC_GoofyAhh_Pistol_Hit")
	elseif (sniperName == "GoofyAhhPistolShiny") then
		Sound:PlaySound("MISC_GoofyAhh_Pistol_Hit")
	elseif (sniperName == "GoofyAhhPistolVoid") then
		Sound:PlaySound("MISC_GoofyAhh_Pistol_Hit")

	elseif (sniperName == "SigmaSniper") then
		Sound:PlaySound("MISC_Sigma_Sniper_Hit")
	elseif (sniperName == "SigmaSniperShiny") then
		Sound:PlaySound("MISC_Sigma_Sniper_Hit")
	elseif (sniperName == "SigmaSniperVoid") then
		Sound:PlaySound("MISC_Sigma_Sniper_Hit")

	elseif (sniperName == "OhioShotgun") then
		Sound:PlaySound("MISC_Ohio_Shotgun_Hit")
	elseif (sniperName == "OhioShotgunShiny") then
		Sound:PlaySound("MISC_Ohio_Shotgun_Hit")
	elseif (sniperName == "OhioShotgunVoid") then
		Sound:PlaySound("MISC_Ohio_Shotgun_Hit")

	elseif (sniperName == "SkibidiBlaster") then
		Sound:PlaySound("MISC_Skibidi_Blaster_Hit")
	elseif (sniperName == "SkibidiBlasterShiny") then
		Sound:PlaySound("MISC_Skibidi_Blaster_Hit")
	elseif (sniperName == "SkibidiBlasterVoid") then
		Sound:PlaySound("MISC_Skibidi_Blaster_Hit")

	elseif (sniperName == "SusAmogusRifle") then
		Sound:PlaySound("MISC_AmongUs_Rifle_Hit")
	elseif (sniperName == "SusAmogusRifleShiny") then
		Sound:PlaySound("MISC_AmongUs_Rifle_Hit")
	elseif (sniperName == "SusAmogusRifleVoid") then
		Sound:PlaySound("MISC_AmongUs_Rifle_Hit")

	elseif (sniperName == "FanumTaxSMG") then
		Sound:PlaySound("MISC_FanumTax_SMG_Hit")
	elseif (sniperName == "FanumTaxSMGShiny") then
		Sound:PlaySound("MISC_FanumTax_SMG_Hit")
	elseif (sniperName == "FanumTaxSMGVoid") then
		Sound:PlaySound("MISC_FanumTax_SMG_Hit")

	elseif (sniperName == "ChillGuySniper") then
		Sound:PlaySound("MISC_Chillguy_Sniper_Hit")
	elseif (sniperName == "ChillGuySniperShiny") then
		Sound:PlaySound("MISC_Chillguy_Sniper_Hit")
	elseif (sniperName == "ChillGuySniperVoid") then
		Sound:PlaySound("MISC_Chillguy_Sniper_Hit")

	elseif (sniperName == "RizzShotgun") then
		Sound:PlaySound("MISC_Rizz_Shotgun_Hit")
	elseif (sniperName == "RizzShotgunShiny") then
		Sound:PlaySound("MISC_Rizz_Shotgun_Hit")
	elseif (sniperName == "RizzShotgunVoid") then
		Sound:PlaySound("MISC_Rizz_Shotgun_Hit")
		
	elseif (sniperName == "GyattMachineGun") then
		Sound:PlaySound("MISC_Gyatt_Machinegun_Hit")
	elseif (sniperName == "GyattMachineGunShiny") then
		Sound:PlaySound("MISC_Gyatt_Machinegun_Hit")
	elseif (sniperName == "GyattMachineGunVoid") then
		Sound:PlaySound("MISC_Gyatt_Machinegun_Hit")

	elseif sniperName == "GigaChadRevolver" then
		Sound:PlaySound("MISC_Gigachad_Revolver_Hit")
	elseif sniperName == "MaximumBrainrotShotgun" then
		Sound:PlaySound("MISC_Brainrot_Max_Hit")
	elseif sniperName == "RewardRainbowRifle" then
		Sound:PlaySound("MISC_Rainbow_Rifle_Hit")
	else
		Sound:PlaySound("MISC_Noob_Pistol_Hit")
	end
end

local function getAnimator(character)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return nil
	end

	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end

	return animator
end

-- Fungsi untuk memuat dan memutar animasi
local function playSniperShotAnimation(callback)
	local character = player.Character
	if not character then
		return
	end

	local animator = getAnimator(character)
	if not animator then
		return
	end

	-- Buat animasi jika belum ada track
	if not animationTrack then
		local animation = Instance.new("Animation")
		animation.Name = "SniperShotAnimation"
		animation.AnimationId = SNIPER_SHOT_ANIMATION_ID
		animation.Parent = character

		animationTrack = animator:LoadAnimation(animation) -- Gunakan animator
	end

	-- Lepas koneksi event lama jika ada
	if animationStoppedConnection then
		animationStoppedConnection:Disconnect()
		animationStoppedConnection = nil
	end

	-- Sambungkan event selesai animasi ke callback
	animationStoppedConnection = animationTrack.Stopped:Connect(callback)

	-- Hentikan animasi jika masih berjalan, lalu mainkan animasi
	if animationTrack.IsPlaying then
		animationTrack:Stop()
	end

	-- Mainkan animasi
	animationTrack:Play()

	playShootSFX()
end

local function playBossDeathAnimation(target, bullet, sniperName, isGold)
	print("[Boss] Play Death Animation")
	local children = target:GetChildren()
	local humanoid = children[1]:FindFirstChild("Humanoid")

	if not humanoid then
		local model = target:GetChildren()[1]
		local animationsFolder = model:WaitForChild("Animations")
		local deathAnimation = animationsFolder:WaitForChild("Death")
		local id = deathAnimation.AnimationId

		if tostring(id) ~= "" then
			local controller = model:FindFirstChildOfClass("AnimationController")

			-- If there's no AnimationController, create one
			if not controller then
				controller = Instance.new("AnimationController")
				controller.Name = "AnimationController"
				controller.Parent = model
			end

			-- Load and play the animation
			local track = controller:LoadAnimation(deathAnimation)
			track:Play()
			Sound:PlaySound(`MISC_Boss_{model}`, model)

			task.wait(1.4)
		end

		ShootController:CleanupAfterShoot(bullet, sniperName, isGold)
		return
	end

	local randomNumber = math.random(1, 2)
	local bossAnimation

	if randomNumber == 1 then
		bossAnimation = children[1]:FindFirstChild("BossDeath1")

		if not bossAnimation then
			bossAnimation = Instance.new("Animation")
			bossAnimation.Name = "BossDeath1"
			bossAnimation.AnimationId = BOSS_DEATH_1_ANIMATION_ID
			bossAnimation.Parent = children[1]
		end
	else
		bossAnimation = children[1]:FindFirstChild("BossDeath2")

		if not bossAnimation then
			bossAnimation = Instance.new("Animation")
			bossAnimation.Name = "BossDeath2"
			bossAnimation.AnimationId = BOSS_DEATH_2_ANIMATION_ID
			bossAnimation.Parent = children[1]
		end
	end

	local bossAnimationTrack = humanoid:LoadAnimation(bossAnimation)
	bossAnimationTrack.Priority = Enum.AnimationPriority.Action

	bossAnimationTrack:Play()

	children[1].UpperTorso.Effects.Hit.Enabled = true
	children[1].UpperTorso.Effects.Spark.Enabled = true

	-- Cek apakah boss ada di table, lalu set texture
	if children[1] and children[1]:FindFirstChild("Head") and children[1].Head:FindFirstChild("face") then
		local deadFaceTexture = FACE_DEAD_TEXTURES[children[1].Name]
		if deadFaceTexture then
			children[1].Head.face.Texture = deadFaceTexture
		end
	end

	task.wait(0.1)

	children[1].UpperTorso.Effects.Hit.Enabled = false
	children[1].UpperTorso.Effects.Spark.Enabled = false

	task.wait(1.4)

	if children[1] and children[1]:FindFirstChild("Head") and children[1].Head:FindFirstChild("face") then
		local faceTexture = FACE_TEXTURES[children[1].Name]
		if faceTexture then
			children[1].Head.face.Texture = faceTexture
		end
	end

	-- Panggil fungsi untuk clean up bullet
	ShootController:CleanupAfterShoot(bullet, sniperName, isGold)
end

-- Fungsi untuk menonaktifkan pergerakan karakter dan input
local function disableMovement()
	-- Nonaktifkan input gerakan dengan ContextActionService
	ContextActionService:BindAction(
		"DisableMovement",
		function()
			return Enum.ContextActionResult.Sink
		end,
		false,
		Enum.PlayerActions.CharacterForward,
		Enum.PlayerActions.CharacterBackward,
		Enum.PlayerActions.CharacterLeft,
		Enum.PlayerActions.CharacterRight
	)

	local character = player.Character
	if character then
		local humanoid = character:FindFirstChild("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = 0
			humanoid.AutoRotate = false
			humanoid:Move(Vector3.zero, false)

			local rootPart = character:FindFirstChild("HumanoidRootPart")
			if rootPart then
				rootPart.Velocity = Vector3.zero
			end
		end
	end
end

-- Fungsi untuk mengaktifkan kembali pergerakan karakter
local function enableMovement()
	-- Hapus penghalang input
	ContextActionService:UnbindAction("DisableMovement")

	local character = player.Character
	if character then
		local humanoid = character:FindFirstChild("Humanoid")
		if humanoid then
			humanoid.AutoRotate = true
			return AurasController:UpdateMoveSpeed()
		end
	end
end

local function disableJump()
	-- Nonaktifkan input gerakan dengan ContextActionService
	ContextActionService:BindAction("DisableJump", function()
		return Enum.ContextActionResult.Sink
	end, false, Enum.PlayerActions.CharacterJump)

	local character = player.Character
	if character then
		local humanoid = character:FindFirstChild("Humanoid")
		if humanoid then
			humanoid.JumpPower = 0
		end
	end
end

local function enableJump()
	-- Hapus penghalang input
	ContextActionService:UnbindAction("DisableJump")

	local character = player.Character
	if character then
		local humanoid = character:FindFirstChild("Humanoid")
		if humanoid then
			humanoid.JumpPower = DEFAULT_JUMP_POWER
		end
	end
end

--|| Functions ||--

-- Fungsi untuk mengaktifkan kemampuan menembak
function ShootController:EnableShoot()
	canShoot = true
end

-- Fungsi untuk menonaktifkan kemampuan menembak
function ShootController:DisableShoot()
	canShoot = false
end

-- Fungsi untuk menembak
function ShootController:Shoot()
	local character = game.Players.LocalPlayer.Character
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end

	local rightHand = character:FindFirstChild("RightHand")

	if not rightHand:FindFirstChild("Gun") or self.IsShooting then
		return
	end

	if canShoot then
		self.IsShooting = true
		self:DisableShoot()

		shootingEvent:Fire()

		disableMovement()

		AutoController.BlockAutoTrain = true
		AutoController.BlockAutoWin = true

		shootEvent:FireServer()
	end
end

local function getBulletFromPool(sniperName, isGold)
	local pool
	if isGold then
		if sniperName == "NoobPistol" then
			pool = bulletPools.GoldNoobPistol
		elseif sniperName == "NoobPistolShiny" then
			pool = bulletPools.GoldNoobPistolShiny
		elseif sniperName == "NoobPistolVoid" then
			pool = bulletPools.GoldNoobPistolVoid
		elseif sniperName == "GoofyAhhPistol" then
			pool = bulletPools.GoldGoofyAhhPistol
		elseif sniperName == "GoofyAhhPistolShiny" then
			pool = bulletPools.GoldGoofyAhhPistolShiny
		elseif sniperName == "GoofyAhhPistolVoid" then
			pool = bulletPools.GoldGoofyAhhPistolVoid
		elseif sniperName == "SigmaSniper" then
			pool = bulletPools.GoldSigmaSniper
		elseif sniperName == "SigmaSniperShiny" then
			pool = bulletPools.GoldSigmaSniperShiny
		elseif sniperName == "SigmaSniperVoid" then
			pool = bulletPools.GoldSigmaSniperVoid
		elseif sniperName == "OhioShotgun" then
			pool = bulletPools.GoldOhioShotgun
		elseif sniperName == "OhioShotgunShiny" then
			pool = bulletPools.GoldOhioShotgunShiny
		elseif sniperName == "OhioShotgunVoid" then
			pool = bulletPools.GoldOhioShotgunVoid
		elseif sniperName == "SkibidiBlaster" then
			pool = bulletPools.GoldSkibidiBlaster
		elseif sniperName == "SkibidiBlasterShiny" then
			pool = bulletPools.GoldSkibidiBlasterShiny
		elseif sniperName == "SkibidiBlasterVoid" then
			pool = bulletPools.GoldSkibidiBlasterVoid
		elseif sniperName == "SusAmogusRifle" then
			pool = bulletPools.GoldSusAmogusRifle
		elseif sniperName == "SusAmogusRifleShiny" then
			pool = bulletPools.GoldSusAmogusRifleShiny
		elseif sniperName == "SusAmogusRifleVoid" then
			pool = bulletPools.GoldSusAmogusRifleVoid
		elseif sniperName == "FanumTaxSMG" then
			pool = bulletPools.GoldFanumTaxSMG
		elseif sniperName == "FanumTaxSMGShiny" then
			pool = bulletPools.GoldFanumTaxSMGShiny
		elseif sniperName == "FanumTaxSMGVoid" then
			pool = bulletPools.GoldFanumTaxSMGVoid
		elseif sniperName == "ChillGuySniper" then
			pool = bulletPools.GoldChillGuySniper
		elseif sniperName == "ChillGuySniperShiny" then
			pool = bulletPools.GoldChillGuySniperShiny
		elseif sniperName == "ChillGuySniperVoid" then
			pool = bulletPools.GoldChillGuySniperVoid
		elseif sniperName == "RizzShotgun" then
			pool = bulletPools.GoldRizzShotgun
		elseif sniperName == "RizzShotgunShiny" then
			pool = bulletPools.GoldRizzShotgunShiny
		elseif sniperName == "RizzShotgunVoid" then
			pool = bulletPools.GoldRizzShotgunVoid
		elseif sniperName == "GyattMachineGun" then
			pool = bulletPools.GoldGyattMachineGun
		elseif sniperName == "GyattMachineGunShiny" then
			pool = bulletPools.GoldGyattMachineGunShiny
		elseif sniperName == "GyattMachineGunVoid" then
			pool = bulletPools.GoldGyattMachineGunVoid
		elseif sniperName == "GigaChadRevolver" then
			pool = bulletPools.GoldGigaChadRevolver
		elseif sniperName == "MaximumBrainrotShotgun" then
			pool = bulletPools.GoldMaximumBrainrotShotgun
		elseif sniperName == "RewardRainbowRifle" then
			pool = bulletPools.GoldRainbowRifle
		else
			pool = bulletPools.GoldNoobPistol
		end
	else
		if sniperName == "NoobPistol" then
			pool = bulletPools.NoobPistol
		elseif sniperName == "NoobPistolShiny" then
			pool = bulletPools.NoobPistolShiny
		elseif sniperName == "NoobPistolVoid" then
			pool = bulletPools.NoobPistolVoid
		elseif sniperName == "GoofyAhhPistol" then
			pool = bulletPools.GoofyAhhPistol
		elseif sniperName == "GoofyAhhPistolShiny" then
			pool = bulletPools.GoofyAhhPistolShiny
		elseif sniperName == "GoofyAhhPistolVoid" then
			pool = bulletPools.GoofyAhhPistolVoid
		elseif sniperName == "SigmaSniper" then
			pool = bulletPools.SigmaSniper
		elseif sniperName == "SigmaSniperShiny" then
			pool = bulletPools.SigmaSniperShiny
		elseif sniperName == "SigmaSniperVoid" then
			pool = bulletPools.SigmaSniperVoid
		elseif sniperName == "OhioShotgun" then
			pool = bulletPools.OhioShotgun
		elseif sniperName == "OhioShotgunShiny" then
			pool = bulletPools.OhioShotgunShiny
		elseif sniperName == "OhioShotgunVoid" then
			pool = bulletPools.OhioShotgunVoid
		elseif sniperName == "SkibidiBlaster" then
			pool = bulletPools.SkibidiBlaster
		elseif sniperName == "SkibidiBlasterShiny" then
			pool = bulletPools.SkibidiBlasterShiny
		elseif sniperName == "SkibidiBlasterVoid" then
			pool = bulletPools.SkibidiBlasterVoid
		elseif sniperName == "SusAmogusRifle" then
			pool = bulletPools.SusAmogusRifle
		elseif sniperName == "SusAmogusRifleShiny" then
			pool = bulletPools.SusAmogusRifleShiny
		elseif sniperName == "SusAmogusRifleVoid" then
			pool = bulletPools.SusAmogusRifleVoid
		elseif sniperName == "FanumTaxSMG" then
			pool = bulletPools.FanumTaxSMG
		elseif sniperName == "FanumTaxSMGShiny" then
			pool = bulletPools.FanumTaxSMGShiny
		elseif sniperName == "FanumTaxSMGVoid" then
			pool = bulletPools.FanumTaxSMGVoid
		elseif sniperName == "ChillGuySniper" then
			pool = bulletPools.ChillGuySniper
		elseif sniperName == "ChillGuySniperShiny" then
			pool = bulletPools.ChillGuySniperShiny
		elseif sniperName == "ChillGuySniperVoid" then
			pool = bulletPools.ChillGuySniperVoid
		elseif sniperName == "RizzShotgun" then
			pool = bulletPools.RizzShotgun
		elseif sniperName == "RizzShotgunShiny" then
			pool = bulletPools.RizzShotgunShiny
		elseif sniperName == "RizzShotgunVoid" then
			pool = bulletPools.RizzShotgunVoid
		elseif sniperName == "GyattMachineGun" then
			pool = bulletPools.GyattMachineGun
		elseif sniperName == "GyattMachineGunShiny" then
			pool = bulletPools.GyattMachineGunShiny
		elseif sniperName == "GyattMachineGunVoid" then
			pool = bulletPools.GyattMachineGunVoid
		elseif sniperName == "GigaChadRevolver" then
			pool = bulletPools.GigaChadRevolver
		elseif sniperName == "MaximumBrainrotShotgun" then
			pool = bulletPools.MaximumBrainrotShotgun
		elseif sniperName == "RewardRainbowRifle" then
			pool = bulletPools.RainbowRifle
		else
			pool = bulletPools.NoobPistol
		end
	end

	if #pool > 0 then
		local bullet = table.remove(pool)
		bullet.Parent = workspace
		return bullet
	else
		if isGold then
			if sniperName == "NoobPistol" then
				return noobPistolGoldBulletTemplate:Clone()
			elseif sniperName == "NoobPistolShiny" then
				return noobPistolShinyGoldBulletTemplate:Clone()
			elseif sniperName == "NoobPistolVoid" then
				return noobPistolVoidGoldBulletTemplate:Clone()
			elseif sniperName == "GoofyAhhPistol" then
				return goofyAhhPistolGoldBulletTemplate:Clone()
			elseif sniperName == "GoofyAhhPistolShiny" then
				return goofyAhhPistolShinyGoldBulletTemplate:Clone()
			elseif sniperName == "GoofyAhhPistolVoid" then
				return goofyAhhPistolVoidGoldBulletTemplate:Clone()
			elseif sniperName == "SigmaSniper" then
				return sigmaSniperGoldBulletTemplate:Clone()
			elseif sniperName == "SigmaSniperShiny" then
				return sigmaSniperShinyGoldBulletTemplate:Clone()
			elseif sniperName == "SigmaSniperVoid" then
				return sigmaSniperVoidGoldBulletTemplate:Clone()
			elseif sniperName == "OhioShotgun" then
				return ohioShotgunGoldBulletTemplate:Clone()
			elseif sniperName == "OhioShotgunShiny" then
				return ohioShotgunShinyGoldBulletTemplate:Clone()
			elseif sniperName == "OhioShotgunVoid" then
				return ohioShotgunVoidGoldBulletTemplate:Clone()
			elseif sniperName == "SkibidiBlaster" then
				return skibidiBlasterGoldBulletTemplate:Clone()
			elseif sniperName == "SkibidiBlasterShiny" then
				return skibidiBlasterShinyGoldBulletTemplate:Clone()
			elseif sniperName == "SkibidiBlasterVoid" then
				return skibidiBlasterVoidGoldBulletTemplate:Clone()
			elseif sniperName == "SusAmogusRifle" then
				return susAmogusRifleGoldBulletTemplate:Clone()
			elseif sniperName == "SusAmogusRifleShiny" then
				return susAmogusRifleShinyGoldBulletTemplate:Clone()
			elseif sniperName == "SusAmogusRifleVoid" then
				return susAmogusRifleVoidGoldBulletTemplate:Clone()
			elseif sniperName == "FanumTaxSMG" then
				return fanumTaxSMGGoldBulletTemplate:Clone()
			elseif sniperName == "FanumTaxSMGShiny" then
				return fanumTaxSMGShinyGoldBulletTemplate:Clone()
			elseif sniperName == "FanumTaxSMGVoid" then
				return fanumTaxSMGVoidGoldBulletTemplate:Clone()
			elseif sniperName == "ChillGuySniper" then
				return chillGuySniperGoldBulletTemplate:Clone()
			elseif sniperName == "ChillGuySniperShiny" then
				return chillGuySniperShinyGoldBulletTemplate:Clone()
			elseif sniperName == "ChillGuySniperVoid" then
				return chillGuySniperVoidGoldBulletTemplate:Clone()
			elseif sniperName == "RizzShotgun" then
				return rizzShotgunGoldBulletTemplate:Clone()
			elseif sniperName == "RizzShotgunShiny" then
				return rizzShotgunShinyGoldBulletTemplate:Clone()
			elseif sniperName == "RizzShotgunVoid" then
				return rizzShotgunVoidGoldBulletTemplate:Clone()
			elseif sniperName == "GyattMachineGun" then
				return gyattMachineGunGoldBulletTemplate:Clone()
			elseif sniperName == "GyattMachineGunShiny" then
				return gyattMachineGunShinyGoldBulletTemplate:Clone()
			elseif sniperName == "GyattMachineGunVoid" then
				return gyattMachineGunVoidGoldBulletTemplate:Clone()
			elseif sniperName == "GigaChadRevolver" then
				return gigaChadRevolverGoldBulletTemplate:Clone()
			elseif sniperName == "MaximumBrainrotShotgun" then
				return maximumBrainrotShotgunGoldBulletTemplate:Clone()
			elseif sniperName == "RewardRainbowRifle" then
				return rainbowRifleGoldBulletTemplate:Clone()
			else
				return noobPistolGoldBulletTemplate:Clone()
			end
		else
			if sniperName == "NoobPistol" then
				return noobPistolBulletTemplate:Clone()
			elseif sniperName == "NoobPistolShiny" then
				return noobPistolShinyBulletTemplate:Clone()
			elseif sniperName == "NoobPistolVoid" then
				return noobPistolVoidBulletTemplate:Clone()
			elseif sniperName == "GoofyAhhPistol" then
				return goofyAhhPistolBulletTemplate:Clone()
			elseif sniperName == "GoofyAhhPistolShiny" then
				return goofyAhhPistolShinyBulletTemplate:Clone()
			elseif sniperName == "GoofyAhhPistolVoid" then
				return goofyAhhPistolVoidBulletTemplate:Clone()
			elseif sniperName == "SigmaSniper" then
				return sigmaSniperBulletTemplate:Clone()
			elseif sniperName == "SigmaSniperShiny" then
				return sigmaSniperShinyBulletTemplate:Clone()
			elseif sniperName == "SigmaSniperVoid" then
				return sigmaSniperVoidBulletTemplate:Clone()
			elseif sniperName == "OhioShotgun" then
				return ohioShotgunBulletTemplate:Clone()
			elseif sniperName == "OhioShotgunShiny" then
				return ohioShotgunShinyBulletTemplate:Clone()
			elseif sniperName == "OhioShotgunVoid" then
				return ohioShotgunVoidBulletTemplate:Clone()
			elseif sniperName == "SkibidiBlaster" then
				return skibidiBlasterBulletTemplate:Clone()
			elseif sniperName == "SkibidiBlasterShiny" then
				return skibidiBlasterShinyBulletTemplate:Clone()
			elseif sniperName == "SkibidiBlasterVoid" then
				return skibidiBlasterVoidBulletTemplate:Clone()
			elseif sniperName == "SusAmogusRifle" then
				return susAmogusRifleBulletTemplate:Clone()
			elseif sniperName == "SusAmogusRifleShiny" then
				return susAmogusRifleShinyBulletTemplate:Clone()
			elseif sniperName == "SusAmogusRifleVoid" then
				return susAmogusRifleVoidBulletTemplate:Clone()
			elseif sniperName == "FanumTaxSMG" then
				return fanumTaxSMGBulletTemplate:Clone()
			elseif sniperName == "FanumTaxSMGShiny" then
				return fanumTaxSMGShinyBulletTemplate:Clone()
			elseif sniperName == "FanumTaxSMGVoid" then
				return fanumTaxSMGVoidBulletTemplate:Clone()
			elseif sniperName == "ChillGuySniper" then
				return chillGuySniperBulletTemplate:Clone()
			elseif sniperName == "ChillGuySniperShiny" then
				return chillGuySniperShinyBulletTemplate:Clone()
			elseif sniperName == "ChillGuySniperVoid" then
				return chillGuySniperVoidBulletTemplate:Clone()
			elseif sniperName == "RizzShotgun" then
				return rizzShotgunBulletTemplate:Clone()
			elseif sniperName == "RizzShotgunShiny" then
				return rizzShotgunShinyBulletTemplate:Clone()
			elseif sniperName == "RizzShotgunVoid" then
				return rizzShotgunVoidBulletTemplate:Clone()
			elseif sniperName == "GyattMachineGun" then
				return gyattMachineGunBulletTemplate:Clone()
			elseif sniperName == "GyattMachineGunShiny" then
				return gyattMachineGunShinyBulletTemplate:Clone()
			elseif sniperName == "GyattMachineGunVoid" then
				return gyattMachineGunVoidBulletTemplate:Clone()
			elseif sniperName == "GigaChadRevolver" then
				return gigaChadRevolverBulletTemplate:Clone()
			elseif sniperName == "MaximumBrainrotShotgun" then
				return maximumBrainrotShotgunBulletTemplate:Clone()
			elseif sniperName == "RewardRainbowRifle" then
				return rainbowRifleBulletTemplate:Clone()
			else
				return noobPistolBulletTemplate:Clone()
			end
		end
	end
end

local function returnBulletToPool(sniperName, bullet, isGold)
	task.defer(function()
		bullet.Parent = nil
	end)

	local mesh = bullet:WaitForChild("Mesh")

	bullet.PrimaryPart.Position = Vector3.new(0, -1000, 0) -- Move it out of view
	-- TODO : Toggle VFX if available
	-- bullet.Shock.Enabled = false
	-- bullet.Spark.Enabled = false
	mesh.Transparency = 0
	if bullet:FindFirstChild("Electric") then
		bullet.Electric.Enabled = true
	end
	if bullet:FindFirstChild("Gold") then
		bullet.Gold.Enabled = true
	end

	if isGold then
		if sniperName == "NoobPistol" then
			table.insert(bulletPools.GoldNoobPistol, bullet)
		elseif sniperName == "NoobPistolShiny" then
			table.insert(bulletPools.GoldNoobPistolShiny, bullet)
		elseif sniperName == "NoobPistolVoid" then
			table.insert(bulletPools.GoldNoobPistolVoid, bullet)
		elseif sniperName == "GoofyAhhPistol" then
			table.insert(bulletPools.GoldGoofyAhhPistol, bullet)
		elseif sniperName == "GoofyAhhPistolShiny" then
			table.insert(bulletPools.GoldGoofyAhhPistolShiny, bullet)
		elseif sniperName == "GoofyAhhPistolVoid" then
			table.insert(bulletPools.GoldGoofyAhhPistolVoid, bullet)
		elseif sniperName == "SigmaSniper" then
			table.insert(bulletPools.GoldSigmaSniper, bullet)
		elseif sniperName == "SigmaSniperShiny" then
			table.insert(bulletPools.GoldSigmaSniperShiny, bullet)
		elseif sniperName == "SigmaSniperVoid" then
			table.insert(bulletPools.GoldSigmaSniperVoid, bullet)
		elseif sniperName == "OhioShotgun" then
			table.insert(bulletPools.GoldOhioShotgun, bullet)
		elseif sniperName == "OhioShotgunShiny" then
			table.insert(bulletPools.GoldOhioShotgunShiny, bullet)
		elseif sniperName == "OhioShotgunVoid" then
			table.insert(bulletPools.GoldOhioShotgunVoid, bullet)
		elseif sniperName == "SkibidiBlaster" then
			table.insert(bulletPools.GoldSkibidiBlaster, bullet)
		elseif sniperName == "SkibidiBlasterShiny" then
			table.insert(bulletPools.GoldSkibidiBlasterShiny, bullet)
		elseif sniperName == "SkibidiBlasterVoid" then
			table.insert(bulletPools.GoldSkibidiBlasterVoid, bullet)
		elseif sniperName == "SusAmogusRifle" then
			table.insert(bulletPools.GoldSusAmogusRifle, bullet)
		elseif sniperName == "SusAmogusRifleShiny" then
			table.insert(bulletPools.GoldSusAmogusRifleShiny, bullet)
		elseif sniperName == "SusAmogusRifleVoid" then
			table.insert(bulletPools.GoldSusAmogusRifleVoid, bullet)
		elseif sniperName == "FanumTaxSMG" then
			table.insert(bulletPools.GoldFanumTaxSMG, bullet)
		elseif sniperName == "FanumTaxSMGShiny" then
			table.insert(bulletPools.GoldFanumTaxSMGShiny, bullet)
		elseif sniperName == "FanumTaxSMGVoid" then
			table.insert(bulletPools.GoldFanumTaxSMGVoid, bullet)
		elseif sniperName == "ChillGuySniper" then
			table.insert(bulletPools.GoldChillGuySniper, bullet)
		elseif sniperName == "ChillGuySniperShiny" then
			table.insert(bulletPools.GoldChillGuySniperShiny, bullet)
		elseif sniperName == "ChillGuySniperVoid" then
			table.insert(bulletPools.GoldChillGuySniperVoid, bullet)
		elseif sniperName == "RizzShotgun" then
			table.insert(bulletPools.GoldRizzShotgun, bullet)
		elseif sniperName == "RizzShotgunShiny" then
			table.insert(bulletPools.GoldRizzShotgunShiny, bullet)
		elseif sniperName == "RizzShotgunVoid" then
			table.insert(bulletPools.GoldRizzShotgunVoid, bullet)
		elseif sniperName == "GyattMachineGun" then
			table.insert(bulletPools.GoldGyattMachineGun, bullet)
		elseif sniperName == "GyattMachineGunShiny" then
			table.insert(bulletPools.GoldGyattMachineGunShiny, bullet)
		elseif sniperName == "GyattMachineGunVoid" then
			table.insert(bulletPools.GoldGyattMachineGunVoid, bullet)
		elseif sniperName == "GigaChadRevolver" then
			table.insert(bulletPools.GoldGigaChadRevolver, bullet)
		elseif sniperName == "MaximumBrainrotShotgun" then
			table.insert(bulletPools.GoldMaximumBrainrotShotgun, bullet)
		elseif sniperName == "RewardRainbowRifle" then
			table.insert(bulletPools.GoldRainbowRifle, bullet)
		else
			table.insert(bulletPools.GoldNoobPistol, bullet)
		end
	else
		if sniperName == "NoobPistol" then
			table.insert(bulletPools.NoobPistol, bullet)
		elseif sniperName == "NoobPistolShiny" then
			table.insert(bulletPools.NoobPistolShiny, bullet)
		elseif sniperName == "NoobPistolVoid" then
			table.insert(bulletPools.NoobPistolVoid, bullet)
		elseif sniperName == "GoofyAhhPistol" then
			table.insert(bulletPools.GoofyAhhPistol, bullet)
		elseif sniperName == "GoofyAhhPistolShiny" then
			table.insert(bulletPools.GoofyAhhPistolShiny, bullet)
		elseif sniperName == "GoofyAhhPistolVoid" then
			table.insert(bulletPools.GoofyAhhPistolVoid, bullet)
		elseif sniperName == "SigmaSniper" then
			table.insert(bulletPools.SigmaSniper, bullet)
		elseif sniperName == "SigmaSniperShiny" then
			table.insert(bulletPools.SigmaSniperShiny, bullet)
		elseif sniperName == "SigmaSniperVoid" then
			table.insert(bulletPools.SigmaSniperVoid, bullet)
		elseif sniperName == "OhioShotgun" then
			table.insert(bulletPools.OhioShotgun, bullet)
		elseif sniperName == "OhioShotgunShiny" then
			table.insert(bulletPools.OhioShotgunShiny, bullet)
		elseif sniperName == "OhioShotgunVoid" then
			table.insert(bulletPools.OhioShotgunVoid, bullet)
		elseif sniperName == "SkibidiBlaster" then
			table.insert(bulletPools.SkibidiBlaster, bullet)
		elseif sniperName == "SkibidiBlasterShiny" then
			table.insert(bulletPools.SkibidiBlasterShiny, bullet)
		elseif sniperName == "SkibidiBlasterVoid" then
			table.insert(bulletPools.SkibidiBlasterVoid, bullet)
		elseif sniperName == "SusAmogusRifle" then
			table.insert(bulletPools.SusAmogusRifle, bullet)
		elseif sniperName == "SusAmogusRifleShiny" then
			table.insert(bulletPools.SusAmogusRifleShiny, bullet)
		elseif sniperName == "SusAmogusRifleVoid" then
			table.insert(bulletPools.SusAmogusRifleVoid, bullet)
		elseif sniperName == "FanumTaxSMG" then
			table.insert(bulletPools.FanumTaxSMG, bullet)
		elseif sniperName == "FanumTaxSMGShiny" then
			table.insert(bulletPools.FanumTaxSMGShiny, bullet)
		elseif sniperName == "FanumTaxSMGVoid" then
			table.insert(bulletPools.FanumTaxSMGVoid, bullet)
		elseif sniperName == "ChillGuySniper" then
			table.insert(bulletPools.ChillGuySniper, bullet)
		elseif sniperName == "ChillGuySniperShiny" then
			table.insert(bulletPools.ChillGuySniperShiny, bullet)
		elseif sniperName == "ChillGuySniperVoid" then
			table.insert(bulletPools.ChillGuySniperVoid, bullet)
		elseif sniperName == "RizzShotgun" then
			table.insert(bulletPools.RizzShotgun, bullet)
		elseif sniperName == "RizzShotgunShiny" then
			table.insert(bulletPools.RizzShotgunShiny, bullet)
		elseif sniperName == "RizzShotgunVoid" then
			table.insert(bulletPools.RizzShotgunVoid, bullet)
		elseif sniperName == "GyattMachineGun" then
			table.insert(bulletPools.GyattMachineGun, bullet)
		elseif sniperName == "GyattMachineGunShiny" then
			table.insert(bulletPools.GyattMachineGunShiny, bullet)
		elseif sniperName == "GyattMachineGunVoid" then
			table.insert(bulletPools.GyattMachineGunVoid, bullet)
		elseif sniperName == "GigaChadRevolver" then
			table.insert(bulletPools.GigaChadRevolver, bullet)
		elseif sniperName == "MaximumBrainrotShotgun" then
			table.insert(bulletPools.MaximumBrainrotShotgun, bullet)
		elseif sniperName == "RewardRainbowRifle" then
			table.insert(bulletPools.RainbowRifle, bullet)
		else
			table.insert(bulletPools.NoobPistol, bullet)
		end
	end
end

-- Fungsi untuk memvisualisasikan peluru dari posisi karakter
function ShootController:VisualizeShoot(bulletDistance, bulletStart, target, criticalChance)
	local character = player.Character
	if not character or not target then
		return
	end

	-- Mainkan animasi tembakan dan tunggu hingga selesai
	playSniperShotAnimation(function() end)

	local rightHand = character:FindFirstChild("RightHand")
	if not rightHand then
		return
	end

	local randomEventChance = math.random() * 100
	powerPercentage = bulletDistance / TARGET_DISTANCE

	-- Cek apakah power cukup dan sniper critical/gold bullet
	if randomEventChance <= criticalChance and powerPercentage >= 1 then
		randomEvent = true
	end

	if randomEvent then
		camera.CameraSubject = rightHand.Gun.Effects
		camera.CameraType = Enum.CameraType.Orbital
		camera.FieldOfView = 25 -- prev 15
	end

	rightHand.Gun.Effects.Glow.Enabled = true
	rightHand.Gun.Effects.Spark.Enabled = true

	task.wait(0.1)

	rightHand.Gun.Effects.Glow.Enabled = false
	rightHand.Gun.Effects.Spark.Enabled = false

	local startLocalPosition = rightHand.Gun.Effects.Position
	local startPosition = rightHand.Gun.CFrame:PointToWorldSpace(startLocalPosition)
	local targetPosition = target.Position

	GunsController:GetNameFromCurrentGun():andThen(function(sniperName)
		local bullet
		if not randomEvent then
			bullet = getBulletFromPool(sniperName, false)
			camera.CameraSubject = bullet
			camera.CameraType = Enum.CameraType.Track
		else
			bullet = getBulletFromPool(sniperName, true)
			Sound:PlaySound("MISC_Gold_Woosh")
		end

		bullet.PrimaryPart.CFrame = CFrame.new(startPosition, startPosition + (startPosition - targetPosition).Unit)
		bullet.Parent = workspace

		local direction = (targetPosition - startPosition).Unit
		local totalDistance = (targetPosition - startPosition).Magnitude

		local speed
		if randomEvent then
			speed = GOLD_SPEED_BULLET
		else
			speed = BASE_SPEED_BULLET
		end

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

			local progress = distanceTraveled / totalDistance

			-- Check distance milestones
			if distanceTraveled >= FIRST_DISTANCE and not firstDistanceReached then
				earnWinsEvent:FireServer(FIRST_DISTANCE, randomEvent)
				firstDistanceReached = true
				Sound:PlaySound("UI_Wins")
			elseif distanceTraveled >= SECOND_DISTANCE and not secondDistanceReached then
				earnWinsEvent:FireServer(SECOND_DISTANCE, randomEvent)
				secondDistanceReached = true
				Sound:PlaySound("UI_Wins")
			elseif distanceTraveled >= THIRD_DISTANCE and not thirdDistanceReached then
				earnWinsEvent:FireServer(THIRD_DISTANCE, randomEvent)
				thirdDistanceReached = true
				Sound:PlaySound("UI_Wins")
			end

			-- Handle random event special effects
			if randomEvent then
				if progress >= 0.97 then -- Near target
					connection:Disconnect()

					local children = target:GetChildren()
					local rootPart = children[1]:FindFirstChild("RootPart")

					camera.CameraSubject = rootPart

					-- adjusts the camera focus depending if the model has rootpart or not
					-- because usually, camera when focused on humanoidrootpart cant see the whole model
					if rootPart == nil then
						local targetRootPart = children[1]:FindFirstChild("HumanoidRootPart")
						camera.CameraSubject = targetRootPart
					end

					local randomCameraChance = math.random(1, 2)
					if randomCameraChance == 1 then
						camera.CameraType = Enum.CameraType.Watch
						camera.FieldOfView = 48 -- prev 35
					else
						camera.CameraType = Enum.CameraType.Track
						camera.FieldOfView = 45 -- prev 32
					end

					-- Slow motion effect for the last bit
					local slowIncrement = (totalDistance - distanceTraveled) / 90
					for i = 1, 90 do
						if not bullet or not bullet.Parent then
							break
						end
						distanceTraveled = distanceTraveled + slowIncrement
						bullet.PrimaryPart.Position = startPosition + (direction * distanceTraveled)
						task.wait()
					end

					self:HandleBulletHit(bullet, target, sniperName, true)
				elseif distanceTraveled >= FIRST_DISTANCE and not rifleFocus then
					rifleFocus = true
					camera.FieldOfView = 45
					camera.CameraSubject = bullet
					speed = BASE_SPEED_BULLET -- Increase speed after first distance
				end
			elseif
				distanceTraveled >= totalDistance
				or (
					not randomEvent
					and (
						(bulletDistance < FIRST_DISTANCE and distanceTraveled >= totalDistance * 0.1)
						or (bulletDistance >= FIRST_DISTANCE and distanceTraveled >= totalDistance * powerPercentage)
						or (bulletDistance < TARGET_DISTANCE and distanceTraveled >= totalDistance * 0.95)
					)
				)
			then
				connection:Disconnect()

				if distanceTraveled >= totalDistance then
					self:HandleBulletHit(bullet, target, sniperName, randomEvent)
				else
					self:HandleBulletMiss(bullet, sniperName, randomEvent)
				end
			end
		end)

		Sound:PlaySound("MISC_Bullet_Fly")
	end)
end

function ShootController:HandleBulletHit(bullet, target, sniperName, isGold)
	playShootHitSFX(sniperName)

	local mesh = bullet:WaitForChild("Mesh")
	mesh.Transparency = 1

	if isGold then
		local gold = mesh:FindFirstChild("Gold")
		if gold then
			-- loop through its child
			local effects = gold:GetChildren()
			for _, effect in effects do
				effect.Enabled = true
			end

			task.wait(0.5)

			for _, effect in effects do
				effect.Enabled = false
			end
		end
		Sound:PlaySound("MISC_Gold_Explode")
		
	end

	local hit = mesh:FindFirstChild("Hit")
	if hit then
		-- loop through its child
		local effects = hit:GetChildren()
		for _, effect in effects do
			effect.Enabled = true
		end

		task.wait(0.5)

		for _, effect in effects do
			effect.Enabled = false
		end
	end

	if
		sniperName == "NoobPistol"
		or (sniperName == "NoobPistolShiny")
		or (sniperName == "NoobPistolVoid")
		or sniperName == "GoofyAhhPistol"
		or (sniperName == "GoofyAhhPistolShiny")
		or (sniperName == "GoofyAhhPistolVoid")
		or sniperName == "SigmaSniper"
		or sniperName == "SigmaSniperShiny"
		or sniperName == "SigmaSniperVoid"
		or sniperName == "OhioShotgun"
		or sniperName == "OhioShotgunShiny"
		or sniperName == "OhioShotgunVoid"
		or sniperName == "SkibidiBlaster"
		or sniperName == "SkibidiBlasterShiny"
		or sniperName == "SkibidiBlasterVoid"
		or sniperName == "SusAmogusRifle"
		or sniperName == "SusAmogusRifleShiny"
		or sniperName == "SusAmogusRifleVoid"
		or sniperName == "FanumTaxSMG"
		or sniperName == "FanumTaxSMGShiny"
		or sniperName == "FanumTaxSMGVoid"
		or sniperName == "ChillGuySniper"
		or sniperName == "ChillGuySniperShiny"
		or sniperName == "ChillGuySniperVoid"
		or sniperName == "RizzShotgun"
		or sniperName == "RizzShotgunShiny"
		or sniperName == "RizzShotgunVoid"
		or sniperName == "GyattMachineGun"
		or sniperName == "GyattMachineGunShiny"
		or sniperName == "GyattMachineGunVoid"
		or sniperName == "GigaChadRevolver"
		or sniperName == "MaximumBrainrotShotgun"
		or sniperName == "RewardRainbowRifle"
		-- sniperName == "Premium_Railgun_Rifle"
		-- or sniperName == "Premium_Dragon_Rifle"
		-- or sniperName == "Premium_Kawaii_Rifle"
		-- or sniperName == "Reward_IceDragon_Rifle"
		-- or sniperName == "Reward_Candy_Rifle"
		-- or sniperName == "Reward_Patapim_Rifle"
		-- or sniperName == "Reward_Sahur_Rifle"
	then
		if bullet:FindFirstChild("Electric") then
			bullet.Electric.Enabled = false
		end
	end

	earnWinsEvent:FireServer(TARGET_DISTANCE, isGold)
	playBossDeathAnimation(target, bullet, sniperName, isGold)
end

function ShootController:HandleBulletMiss(bullet, sniperName, isGold)
	Sound:StopSound("MISC_Bullet_Fly")
	playShootFailSFX()
	bullet.Mesh.Transparency = 1

	if isGold then
		if bullet:FindFirstChild("Gold") then
			bullet.Gold.Enabled = false
			bullet.GoldHit_1.Enabled = true
			bullet.GoldHit_2.Enabled = true
			task.wait(0.1)
			bullet.GoldHit_1.Enabled = false
			bullet.GoldHit_2.Enabled = false
		end
	end

	if
		sniperName == "NoobPistol"
		or (sniperName == "NoobPistolShiny")
		or (sniperName == "NoobPistolVoid")
		or sniperName == "GoofyAhhPistol"
		or (sniperName == "GoofyAhhPistolShiny")
		or (sniperName == "GoofyAhhPistolVoid")
		or sniperName == "SigmaSniper"
		or sniperName == "SigmaSniperShiny"
		or sniperName == "SigmaSniperVoid"
		or sniperName == "OhioShotgun"
		or sniperName == "OhioShotgunShiny"
		or sniperName == "OhioShotgunVoid"
		or sniperName == "SkibidiBlaster"
		or sniperName == "SkibidiBlasterShiny"
		or sniperName == "SkibidiBlasterVoid"
		or sniperName == "SusAmogusRifle"
		or sniperName == "SusAmogusRifleShiny"
		or sniperName == "SusAmogusRifleVoid"
		or sniperName == "FanumTaxSMG"
		or sniperName == "FanumTaxSMGShiny"
		or sniperName == "FanumTaxSMGVoid"
		or sniperName == "ChillGuySniper"
		or sniperName == "ChillGuySniperShiny"
		or sniperName == "ChillGuySniperVoid"
		or sniperName == "RizzShotgun"
		or sniperName == "RizzShotgunShiny"
		or sniperName == "RizzShotgunVoid"
		or sniperName == "GyattMachineGun"
		or sniperName == "GyattMachineGunShiny"
		or sniperName == "GyattMachineGunVoid"
		or sniperName == "GigaChadRevolver"
		or sniperName == "MaximumBrainrotShotgun"
		or sniperName == "RewardRainbowRifle"
	then
		if bullet:FindFirstChild("Electric") then
			bullet.Electric.Enabled = false
		end
	end

	-- TODO: Add toggle VFX (if available)
	-- bullet.Shock.Enabled = true
	-- bullet.Spark.Enabled = true
	task.wait(1)

	self:CleanupAfterShoot(bullet, sniperName, isGold)
end

function ShootController:CleanupAfterShoot(bullet, sniperName, isGold)
	firstDistanceReached = false
	secondDistanceReached = false
	thirdDistanceReached = false
	randomEvent = false

	returnBulletToPool(sniperName, bullet, isGold)

	AutoController.BlockAutoTrain = false
	AutoController.BlockAutoWin = false

	local character = player.Character
	if character then
		local humanoid = character:FindFirstChild("Humanoid")
		if humanoid then
			camera.CameraType = Enum.CameraType.Custom
			camera.CameraSubject = humanoid
			camera.FieldOfView = 70
		end
	end

	rifleFocus = false
	enableMovement()
	self:EnableShoot()
	self.IsShooting = false
end

--|| Knit Lifecycle ||--
function ShootController:KnitStart()
	AurasController = Knit.GetController("AurasController")
	AutoController = Knit.GetController("AutoController")
	-- SnipersController = Knit.GetController("SnipersController")
	GunsController = Knit.GetController("GunsController")
	NotificationController = Knit.GetController("NotificationController")

	-- **Listener untuk Mouse & Touch**
	UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
		if gameProcessedEvent then
			return
		end

		-- **PC - Klik Mouse Kiri (LMB)**
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			self:Shoot()
		elseif input.KeyCode == Enum.KeyCode.ButtonR2 then
			self:Shoot()
		end
	end)

	-- **Support untuk Mobile (Touch)**
	UserInputService.TouchTap:Connect(function(touchPositions, gameProcessedEvent)
		if gameProcessedEvent then
			return
		end

		self:Shoot()
	end)

	-- Fungsi saat karakter mati
	local function onCharacterDied()
		self:DisableShoot()
	end

	visualizeShootEvent.OnClientEvent:Connect(function(bulletDistance, bulletStart, target, criticalChance)
		self:VisualizeShoot(bulletDistance, bulletStart, target, criticalChance)
	end)

	invalidShootEvent.OnClientEvent:Connect(function(shootArea)
		if shootArea == currentShootArea then
			enableMovement():andThen(function()
				self.IsShooting = false
			end)

			AutoController.BlockAutoTrain = false
			AutoController.BlockAutoWin = false
		end
	end)

	-- Fungsi saat karakter ditambahkan
	local function onCharacterAdded(character)
		animationTrack = nil -- Reset animasi

		local humanoid = character:WaitForChild("Humanoid", 5)
		if humanoid then
			humanoid.Died:Connect(onCharacterDied)
		end
	end

	-- Sambungkan event ketika karakter ditambahkan
	player.CharacterAdded:Connect(onCharacterAdded)

	if player.Character then
		onCharacterAdded(player.Character)
	end

	task.delay(3, function()
		shootAreas = CollectionService:GetTagged("ShootArea")

		-- store zone data in areaDataByName
		for _, data in pairs(shootAreaTable) do
			if data.Area then
				areaDataByName[data.Area] = data
			end
		end

		for _, shootArea in pairs(shootAreas) do
			local zone = Zone.new(shootArea)
			zone:setDetection("Centre")

			-- Handle player entering the zone
			zone.playerEntered:Connect(function(p)
				if p ~= player then
					return
				end

				self:EnableShoot()
				disableJump()

				currentShootArea = shootArea
			end)

			-- Handle player exiting the zone
			zone.playerExited:Connect(function(p)
				if p ~= player then
					return
				end

				self:DisableShoot()
				enableJump()

				AutoController.BlockAutoTrain = false
				AutoController.BlockAutoWin = false

				if AutoController.IsAutoWinning then
					AutoController:AutoWin()
				end
			end)
		end
	end)

	RunService.Heartbeat:Connect(function()
		if AutoController.IsAutoWinning and canShoot and not self.IsShooting then
			task.wait(1)

			self:Shoot()
		end
	end)

	-- print("[SHOOT CONTROLLER] Controller started successfully.")
end

return ShootController
