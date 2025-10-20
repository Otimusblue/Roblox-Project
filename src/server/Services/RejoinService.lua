--[=[
	Owner: JustStop__
	Version: v.0.0.1
	Contact owner if any question, concern or feedback
]=]

-- Game Service
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

-- Services
local DataService = nil
local PetsService = nil
local DataCacheService = nil

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local SetInterval = require(Helpers.SetInterval)
local DeepCopy = require(Helpers.Table.DeepCopy)


-- RejoinService
local RejoinService = Knit.CreateService({
	Name = "RejoinService",
	Client = {
        RejoinUpdated = Knit.CreateSignal(),
    },
	Template = {},
})

function RejoinService.Client:Claim(player: Player)
    return self.Server:Claim(player)
end
function RejoinService:Claim(player)
    local data = DataService:GetData(player)
	print(data)
    if not data then return warn("[FREE PET SERVICE] Player has no data: " .. player.Name) end
    if (os.time() - data.FirstConnection < 86400) or data.ClaimedRejoinPet or not data.Codes.Verified then return { text = self.Template.Messages.Notifications.No_Pet_Claimable, type = "ERROR" } end
    local added = PetsService:AddPet(player, self.Template.RejoinPet.Name)
    if added then
		data.ClaimedRejoinPet = true
		self.Client.RejoinUpdated:Fire(player, {FirstConnection = data.FirstConnection,ClaimedRejoinPet = data.ClaimedRejoinPet})
        return { text = self.Template.Messages.Notifications.Pet_Claimed(self.Template.RejoinPet.Name), type = "SUCCESS" }
    end

    return { text = self.Template.Messages.Notifications.Max_Pet_Stored(data.Inventory.Storage.Stored), type = "ERROR" }
end
--|| Knit Lifecycle ||--
function RejoinService:KnitInit()
	DataCacheService = Knit.GetService("DataCacheService")
    DataService = Knit.GetService("DataService")
    PetsService = Knit.GetService("PetsService")

	self.Template = DataCacheService:GetFile("Template")
	print("[REJOIN SERVICE] Service started successfully.")
end

return RejoinService