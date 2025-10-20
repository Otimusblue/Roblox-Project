--[=[
	Owner: JustStop__
	Version: v0.0.1
	Contact owner if any question, concern or feedback
]=]

-- Game Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerService = game:GetService("Players")
local BadgeService = game:GetService("BadgeService")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local TableUtil = require(ReplicatedStorage.Packages.TableUtil)
local FunnelsModule = require(ReplicatedStorage.Packages.funnelsModule)

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local FormatNumber = require(Helpers.Numbers.FormatNumber)
local FindValue = require(Helpers.Table.FindValue)

-- Services
local DataCacheService = nil

-- ProfileService
local ServerModules = script.Parent.Parent.Modules
local ProfileService = require(ServerModules.ProfileService)
local ProfileTemplate = nil
local ProfileStore = nil

local BadgesId = {
	["Zone1"] = 354076718799188,
	["Zone2"] = 343430844840958,
	["Zone3"] = 3376541364324697,
	["Zone4"] = 4191908753980663,
	["Zone5"] = 1779022691421303,
	["Zone6"] = 1332329093683468,
	["Zone7"] = 1454421693353295, 
	["Zone8"] = 2411996485913419,
	["Zone9"] = 1608029850692947,
	["Zone10"] = 3617480505349896,


	["Zone11"] = 2335969904918419,
	["Zone12"] = 3900862391273148,
	["Zone13"] = 1115879586442357,
	["Zone14"] = 2522175748733158,
	["Zone15"] = 2324908514366540,
	["Zone16"] = 3419757284109098,
	["Zone17"] = 24763881409732,
	["Zone18"] = 277963709190187,
}

-- -- uji coba clone test
-- local BadgesId = {
-- 	["Zone1"] = 1264641120375243,
-- 	["Zone2"] = 3230354610411972,
-- 	["Zone3"] = 1973556443732272,
-- 	["Zone4"] = 886226419818940,
-- 	["Zone5"] = 2409672484779275,
-- 	["Zone6"] = 1,
-- 	["Zone7"] = 1,
-- 	["Zone8"] = 1,
-- 	["Zone9"] = 1,
-- 	["Zone10"] = 1,
-- 	["Zone11"] = 11,
-- 	["Zone12"] = 12,
-- 	["Zone13"] = 13,
-- 	["Zone14"] = 14,
-- 	["Zone15"] = 15,
-- 	["Zone16"] = 16,
-- 	["Zone17"] = 17,
-- 	["Zone18"] = 18,
-- }

-- Tambahkan table untuk menyimpan checkpoint terakhir setiap player
local economyMilestones = {}

-- Variables
local USE_DEFAULT_DATA = false

-- Knit Logic
local DataService = Knit.CreateService({
	Name = "DataService",
	Profiles = {},
	Template = {},
	Client = {
		DataInit = Knit.CreateSignal(),

		Money1Updated = Knit.CreateSignal(),
		Money2Updated = Knit.CreateSignal(),
		WinsUpdated = Knit.CreateSignal(),
		RebirthsUpdated = Knit.CreateSignal(),
		AreasUpdated = Knit.CreateSignal(),
		AreaUpdated = Knit.CreateSignal(),
		TutorialCompleted = Knit.CreateSignal(),
		PowerUpdated = Knit.CreateSignal(),
	},
})

-- Constants
local TYPES = {
	Money1 = "Money1Updated",
	Money2 = "Money2Updated",
	Wins = "WinsUpdated",
	Rebirth = "RebirthsUpdated",
}

--|| Client Functions ||--

-- Returns player's data to client
function DataService.Client:GetData(player: Player): {} | nil
	return self.Server:GetData(player)
end

function DataService.Client:TutorialFinished(player: Player, state: boolean)
	return self.Server:TutorialFinished(player, state)
end

function DataService.Client:AddArea(player: Player, name: string)
	return self.Server:AddArea(player, name)
end

function DataService.Client:TutorialProgressed(player: Player, step: number)
	return self.Server:TutorialProgressed(player, step)
end

--|| Local Functions ||--
function DataService:_createLeaderStats(player: Player, data: {})
	local LeaderStats = Instance.new("Folder")
	LeaderStats.Name = "leaderstats"

	local Money2 = Instance.new("StringValue")
	Money2.Name = self.Template.Economy.Money2 -- To change with config call when done
	Money2.Value = FormatNumber(data.Money2)
	Money2.Parent = LeaderStats

	local Wins = Instance.new("StringValue")
	Wins.Name = "Wins"
	Wins.Value = FormatNumber(data.Wins)
	Wins.Parent = LeaderStats

	LeaderStats.Parent = player
end

-- Update LeaderStats
function DataService:_updateLeaderStats(player: Player)
	local data = self:GetData(player)
	player.leaderstats[self.Template.Economy.Money2].Value = FormatNumber(data.Money2)
	player.leaderstats.Wins.Value = FormatNumber(data.Wins)
end

-- Init & cache player profile
function DataService:_initAndCache(player: Player, profile: {})
	local data = profile.Data

	self:_createLeaderStats(player, data)

	self.Profiles[player] = profile
	player:SetAttribute("DataLoaded", true)

	print("[DATA SERVICE] Data loaded: " .. player.Name)
end

-- Delete player datas
function DataService:_deletePlayerProfile(userId: string)
	return ProfileStore:WipeProfileAsync("FinalData_1" .. PlayerService:GetUserIdFromNameAsync(userId.Name)) --FinalData_6
end

-- Load player datas
function DataService:_loadData(player: Player)
	local profile = ProfileStore:LoadProfileAsync("FinalData_1" .. player.UserId) ---FinalData_6

	if profile ~= nil then
		profile:AddUserId(player.UserId)
		profile:Reconcile()
		profile:ListenToRelease(function()
			self.Profiles[player] = nil
			player:Kick("Data loaded on another server. Please rejoin!")
		end)

		if player:IsDescendantOf(Players) == true then
			if USE_DEFAULT_DATA then
				profile.Data = TableUtil.Copy(ProfileTemplate, true)
			end

			self:_initAndCache(player, profile)
			return profile
		else
			profile:Release()
		end
	else
		player:Kick("An error occured while loading your datas. Please rejoin!")
	end
end

-- Saver player datas
function DataService:_saveData(player: Player)
	local profile = self.Profiles[player]

	if profile ~= nil then
		profile.Data.LastConnection = os.time()
		profile:Release()
	end

	self.Profiles[player] = nil
	print("[DATA SERVICE] Data saved: " .. player.Name)
end

-- Reset player datas
function DataService:_resetData(player: Player)
	-- Pastikan profil dan template tersedia
	if not ProfileTemplate or not ProfileStore then
		warn("[DATA SERVICE] ProfileTemplate or ProfileStore not initialized!")
		return false
	end

	local profile = self.Profiles[player]

	if profile then
		-- Set data pemain ke template default
		profile.Data = TableUtil.Copy(ProfileTemplate, true)

		-- Perbarui data dan tampilan leaderstats
		self:_updateLeaderStats(player)

		-- Kirim notifikasi pembaruan data ke client
		player:SetAttribute("DataLoaded", true)
		print("[DATA SERVICE] Data has been reset for player:", player.Name)
		return true
	else
		warn("[DATA SERVICE] Failed to reset data for player:", player.Name, "- Profile not found!")
		return false
	end
end

--|| Server Functions ||--
function DataService:GetData(player: Player): {} | nil
	local profile = self.Profiles[player]

	if profile == nil then
		repeat
			task.wait(1)
			profile = self.Profiles[player]
		until profile ~= nil or player.Parent == nil
	end

	if profile ~= nil then
		return profile.Data
	else
		return nil
	end
end

-- Get the amount of given wins froms packs in the store based on player's rebirths
function DataService:GetWinsPackAmount(player: Player, pack: string)
	local PACKS_BASE = {
		["Zone1"] = {
			SMALL = 40,
			REGULAR = 300,
			BIG = 3000,
			HUGE = 60000,
		},
		["Zone2"] = {
			SMALL = 600,
			REGULAR = 4500,
			BIG = 45000,
			HUGE = 900000,
		},
		["Zone3"] = {
			SMALL = 9000,
			REGULAR = 67500,
			BIG = 675000,
			HUGE = 13500000,
		},
		["Zone4"] = {
			SMALL = 135000,
			REGULAR = 1012500,
			BIG = 10125000,
			HUGE = 202500000,
		},
		["Zone5"] = {
			SMALL = 2025000,
			REGULAR = 15187500,
			BIG = 151875000,
			HUGE = 3037500000,
		},
		["Zone6"] = {
			SMALL = 30375000,
			REGULAR = 227812500,
			BIG = 2278125000,
			HUGE = 45562500000,
		},
		["Zone7"] = {
			SMALL = 455625000,
			REGULAR = 3417187500,
			BIG = 34171875000,
			HUGE = 683437500000,
		},
		["Zone8"] = {
			SMALL = 6834375000,
			REGULAR = 51257812500,
			BIG = 512578125000,
			HUGE = 10251562500000,
		},
		["Zone9"] = {
			SMALL = 102515625000,
			REGULAR = 768867187500,
			BIG = 7688671875000,
			HUGE = 153773437500000,
		},
		["Zone10"] = {
			SMALL = 1537734375000,
			REGULAR = 11533007812500,
			BIG = 115330078125000,
			HUGE = 2306601562500000,
		},
		["Zone11"] = {
			SMALL = 23066015625000,
			REGULAR = 172995117187500,
			BIG = 1729951171875000,
			HUGE = 34599023437500000,
		},
		["Zone12"] = {
			SMALL = 345990234375000,
			REGULAR = 2594926757812500,
			BIG = 25949267578125000,
			HUGE = 518985351562500000,
		},
		["Zone13"] = {
			SMALL = 5189853515625000,
			REGULAR = 38923901367187500,
			BIG = 389239013671875000,
			HUGE = 7784780273437499400,
		},
		["Zone14"] = {
			SMALL = 77847802734375000,
			REGULAR = 583858520507812600,
			BIG = 5838585205078125600,
			HUGE = 116771704101562482680,
		},
		["Zone15"] = {
			SMALL = 116771704101562510,
			REGULAR = 875787780761718910,
			BIG = 8757877807617187800,
			HUGE = 175157556152343724000,
		},
		["Zone16"] = {
			SMALL = 175157556152343770,
			REGULAR = 1313681671142578430,
			BIG = 13136816711425781700,
			HUGE = 262736334228515586000,
		},
		["Zone17"] = {
			SMALL = 1313681671142578000,
			REGULAR = 9852612533569338000,
			BIG = 98526125335693380000,
			HUGE = 1970522506713867700000,
		},
		["Zone18"] = {
			SMALL = 9852612533569337000,
			REGULAR = 73894594001770030000,
			BIG = 738945940017700300000,
			HUGE = 14789188003540006000000,
		},
	}

	local data = self:GetData(player)
	if data == nil then
		return 0
	end

	return math.round(
		PACKS_BASE[data.Areas.Unlocked[table.maxn(data.Areas.Unlocked)]][pack]
			+ PACKS_BASE[data.Areas.Unlocked[table.maxn(data.Areas.Unlocked)]][pack] * (1.1 * data.Rebirth)
	)
end

-- Edit value in player data & leaderstats
function DataService:ChangeValue(player: Player, key: string, value: number, cancelMultipliers: boolean?)
	local data = self:GetData(player)
	if data == nil then
		return
	end
	if not table.find({ "Money1", "Money2", "Rebirth", "Wins" }, key) then
		return
	end -- Can't use this function if not for a number data

	local function GetFriends()
		local Friends = {}
		for _, Player in Players:GetPlayers() do
			if Player ~= player then
				if Player:IsFriendsWith(player.UserId) then
					table.insert(Friends, Player)
				end
			end
		end
		return Friends
	end

	if not cancelMultipliers then
		if key == "Money1" or key == "Money2" then
			local multipliers = 0
			for _, pet in data.Inventory.EquippedPets do
				multipliers += self.Pets[pet.Name].Power
			end
			if table.find(data.Areas.Unlocked, data.Areas.Current) > 1 then
				value *= (table.find(data.Areas.Unlocked, data.Areas.Current) - 1) * 4
			end
			value *= if multipliers > 0 then multipliers else 1
		end

		local Items = DataCacheService:GetFile("Items")
		for _, item in data.Inventory.ActiveFruits do
			if key == Items[item.Name].Type then
				value *= 1 + Items[item.Name].Boost -- +10% multiplier
			end
		end

		for _, item in data.Inventory.ActiveBoosts do
			if key == Items[item.Name].Type then
				value *= 2 -- +100% multiplier
			end
		end

		value = value * (1 + (data.Rebirth * 0.2)) -- Each rebirth give a +20% multiplier
		value = value * (1 + (#GetFriends() * 0.10)) -- Each friend online gives a +10% multiplier to the player
		if data.Codes.Verified then
			value *= 2
		end -- If player is verified, he gets a +100% multiplier
		if player.MembershipType == Enum.MembershipType.Premium then
			value *= 1.1
		end -- If player is roblox premium, he gets a +10% multiplier
		if FindValue(data.Gamepasses, "VIP") then
			value *= 2
		end
		if
			FindValue(
				data.Gamepasses,
				"x2 "
					.. key:gsub("Money1", self.Template.Economy.Money1)
						:gsub("Money2", self.Template.Economy.Money2)
						:gsub("Rebirth", "Rebirths")
			)
		then
			value *= 2
		end
	end
	value = math.round(value)

	data[key] += value

	if data[key] < 0 then
		data[key] = 0
	end

	-- --- INI BAGIAN TAMBAHAN UNTUK LOG ECONOMY HANYA PADA KELIPATAN 1 T ---
	local milestoneKey = player.UserId .. "_" .. key
	local currentMilestone = math.floor(data[key] / 1_000_000_000_000)

	if not economyMilestones[milestoneKey] then
		economyMilestones[milestoneKey] = -1 -- inisialisasi milestone terakhir
	end

	if currentMilestone > economyMilestones[milestoneKey] then
		economyMilestones[milestoneKey] = currentMilestone
		FunnelsModule:LogInGameEconomyEvent(player, key, math.abs(value), data[key])
	end
	-- --------------------------------------------------------------------------

	task.delay(1.5, function()
		self.Client[TYPES[key]]:Fire(player, value)
		if key == "Money2" then
			self.Client.PowerUpdated:Fire(player, data.Money2)
		end
	end) -- Send information to client to update stores
	self:_updateLeaderStats(player)

	return value
end

function DataService:ChangeValueRebirth(player: Player)
	local data = self:GetData(player)
	local value = 1
	if FindValue(data.Gamepasses, "x2 Rebirths") then
		value *= 2
	end
	data.Rebirth += 1 * value
	self.Client.RebirthsUpdated:Fire(player, value)

	FunnelsModule:LogInGameEconomyEvent(player, "Rebirth", value, data.Rebirth)

	return 1
end

function DataService.Client:ChangeValueSettings(player, category, value)
	return self.Server:ChangeValueSettings(player, category, value)
end

function DataService:ChangeValueSettings(player: Player, category, value)
	local data = self:GetData(player)
	if data.Settings.Sound[category] then
		data.Settings.Sound[category] = value
	end
end

function DataService.Client:GetValue(player: Player, key: string, value: number, cancelMultipliers: boolean?)
	return self.Server:GetValue(player, key, value, cancelMultipliers)
end

function DataService:GetValue(player: Player, key: string, value: number, cancelMultipliers: boolean?)
	local data = self:GetData(player)
	if data == nil then
		return
	end
	if not table.find({ "Money1", "Money2", "Rebirth", "Wins" }, key) then
		return
	end -- Can't use this function if not for a number data

	local function GetFriends()
		local Friends = {}
		for _, Player in Players:GetPlayers() do
			if Player ~= player then
				if Player:IsFriendsWith(player.UserId) then
					table.insert(Friends, Player)
				end
			end
		end
		return Friends
	end

	if not cancelMultipliers then
		if key == "Money1" or key == "Money2" then
			local multipliers = 0
			for _, pet in data.Inventory.EquippedPets do
				multipliers += self.Pets[pet.Name].Power
			end

			value *= if multipliers > 0 then multipliers else 1
		end

		local Items = DataCacheService:GetFile("Items")
		for _, item in data.Inventory.ActiveFruits do
			if key == Items[item.Name].Type then
				value *= 1 + Items[item.Name].Boost -- +10% multiplier
			end
		end

		for _, item in data.Inventory.ActiveBoosts do
			if key == Items[item.Name].Type then
				value *= 2 -- +100% multiplier
			end
		end

		value = value * (1 + (data.Rebirth * 0.2)) -- Each rebirth give a +20% multiplier
		value = value * (1 + (#GetFriends() * 0.10)) -- Each friend online gives a +10% multiplier to the player
		if data.Codes.Verified then
			value *= 2
		end -- If player is verified, he gets a +100% multiplier
		if player.MembershipType == Enum.MembershipType.Premium then
			value *= 1.1
		end -- If player is roblox premium, he gets a +10% multiplier
		if FindValue(data.Gamepasses, "VIP") then
			value *= 2
		end
		if
			FindValue(
				data.Gamepasses,
				"x2 "
					.. key:gsub("Money1", self.Template.Economy.Money1)
						:gsub("Money2", self.Template.Economy.Money2)
						:gsub("Rebirth", "Rebirths")
			)
		then
			value *= 2
		end
	end

	value = math.round(value)
	return value
end

function DataService:UpdateData(player: Player, data: {})
	self.Profiles[player] = data
end

-- Add area to player's data
function DataService:AddArea(player: Player, name: string)
	local data = self:GetData(player)
	if data == nil then
		return
	end

	local number = tonumber(string.match(name, "%d+"))

	table.insert(data.Areas.Unlocked, name)
	self.Client.AreasUpdated:Fire(player, data.Areas.Unlocked)
	FunnelsModule:LogProgressionStep(player, 1, number)

	self:GiveBadge(player, BadgesId[name])
end

-- Change player's area
function DataService:SetArea(player: Player, name: string)
	local data = self:GetData(player)
	if data == nil then
		return
	end

	data.Area = name
	self.Client.AreaUpdated:Fire(player, data.Area)
end

function DataService:TutorialProgressed(player: Player, step: number)
	FunnelsModule:LogOnboardingStep(player, step + 1)
end

-- Change tutorial state
function DataService:TutorialFinished(player: Player, state: boolean)
	local data = self:GetData(player)
	if data == nil then
		return
	end

	data.TutorialComplete = true

	self.Client.TutorialCompleted:Fire(player)

	FunnelsModule:LogOnboardingStep(player, 5)
end

function DataService:GiveBadge(player: Player, badgeId: number)
	local data = self:GetData(player)
	if data == nil then
		return
	end

	-- Check if badge exists and is enabled
	local success, result = pcall(function()
		return BadgeService:GetBadgeInfoAsync(badgeId) -- Change this to desired badge ID
	end)

	if not success or not result.IsEnabled then
		print(`Get badge info error for {player.Name}`)
		return
	end

	-- Check if player already has badge
	local successCheck, resultCheck = pcall(function()
		return BadgeService:UserHasBadgeAsync(player.UserId, badgeId)
	end)

	if not successCheck then
		print(`Check has badge error for {player.Name}`)
		return
	end

	if resultCheck then
		print(`Player {player.Name} already has badge {result.Name}`)
		return
	end

	-- Award badge
	local successAward, resultAward = pcall(function()
		return BadgeService:AwardBadge(player.UserId, badgeId)
	end)

	if successAward then
		print(`Awarded badge {result.Name} to {player.Name}`)
	else
		print(`Failed to award badge {result.Name} to {player.Name}: {resultAward}`)
	end
end

function DataService:GiveBadgeForEachUnlockedArea(player: Player)
	local data = self:GetData(player)
	if data == nil then
		return
	end

	for _, value in data.Areas.Unlocked do
		if BadgesId[value] then
			local badgeId = BadgesId[value]

			self:GiveBadge(player, badgeId)
		end
	end
end

--|| Knit Lifecycle ||--
function DataService:KnitInit()
	DataCacheService = Knit.GetService("DataCacheService")

	ProfileTemplate = DataCacheService:GetFile("Player")
	ProfileStore = ProfileService.GetProfileStore("1", ProfileTemplate)

	self.Template = DataCacheService:GetFile("Template")
	self.Pets = DataCacheService:GetFile("Pets")

	local funnelInfo = {
		groupName = "Progression",
		step = 1,
		name = "Player Joined",
	}

	local function _playerAdded(player: Player)
		self:_loadData(player)
		self:GiveBadgeForEachUnlockedArea(player)
	end

	local function _playerRemoved(player: Player)
		self:_saveData(player)
		-- self:_resetData(player)
	end

	for _, Player in pairs(Players:GetPlayers()) do
		_playerAdded(Player)
	end

	Players.PlayerAdded:Connect(_playerAdded)
	Players.PlayerRemoving:Connect(_playerRemoved)

	print("[DATA SERVICE] Service loaded successfully.")
end

return DataService
