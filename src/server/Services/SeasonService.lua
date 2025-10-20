--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

-- Services
local DataService = nil
local DataCacheService = nil
local PetsService = nil
local MonetizationService = nil

-- SeasonService
local SeasonService = Knit.CreateService({
    Name = "SeasonService",

    Client = {
        QuestsUpdated = Knit.CreateSignal(),
        SeasonUpdated = Knit.CreateSignal(),
        ClaimedRewardsUpdate = Knit.CreateSignal()
    },

    Template = {},
    SeasonTemplate = {}
})

--|| Client Functions ||--
function SeasonService.Client:ClaimQuest(player: Player, quest: string)
    return self.Server:ClaimQuest(player, quest)
end

function SeasonService.Client:ClaimReward(player: Player, reward: number)
    return self.Server:ClaimReward(player, reward)
end

function SeasonService.Client:PremiumClaimReward(player: Player, reward: number)
    return self.Server:PremiumClaimReward(player, reward)
end

--|| Functions ||--
function SeasonService:QuestExists(quests, quest)
    for index, q in quests do
        if q.Title == quest.Title then
            return true
        end
    end
    print("false")
    return false
end

function SeasonService:GenerateQuests(player: Player)
    local data = DataService:GetData(player)
    if data == nil then return warn("[SEASON SERVICE] Player has no data: " .. player.Name) end

    local New = {}
    local Quests = 2

    for i = 1, Quests do
        local Quest = self.Template.Season.Quests[math.random(1, #self.Template.Season.Quests)]

        while self:QuestExists(New, Quest) do
            Quest = self.Template.Season.Quests[math.random(1, #self.Template.Season.Quests)]
        end

        if not data.Season.Quests[`Quest {i}`] then
            New[`Quest {i}`] = {
                ["Title"] = Quest.Title,
                ["Description"] = Quest.Description,
                ["Amount"] = Quest.Amount,
                ["Current"] = 0
            }
        end
    end

    return New
end

function SeasonService:UpdateSeason(player: Player)
    local data = DataService:GetData(player)
    if data == nil then return warn("[SEASON SERVICE] Player has no data: " .. player.Name) end

    if data.Season.Season ~= self.Template.Season["Current Season"] then
        data.Season = table.clone(self.SeasonTemplate)
        data.Season.Season = self.Template.Season["Current Season"]
        data.Season.Quests = self:GenerateQuests(player)

        self.Client.QuestsUpdated:Fire(player, data.Season.Quests)
    end
end

function SeasonService:Increase(player: Player, type: string, value: number)
    local data = DataService:GetData(player)
    if data == nil then return warn("[SEASON SERVICE] Player has no data: " .. player.Name) end

    local Season = data.Season
    for _, Quest in Season.Quests do
        if Quest.Title == type then
            Quest.Current = math.min(Quest.Current + value, Quest.Amount)
        end
    end

    self.Client.QuestsUpdated:Fire(player, Season.Quests)
end

function SeasonService:ClaimQuest(player: Player, quest: string)
    local data = DataService:GetData(player)
    if data == nil then return warn("[SEASON SERVICE] Player has no data: " .. player.Name) end

    local Season = data.Season
    if Season.Quests[quest].Current == Season.Quests[quest].Amount then
        Season.Quests[quest] = nil
        Season.Completed += 1

        local Quests = self:GenerateQuests(player)
        for Quest, Data in Quests do
            if not Season.Quests[Quest] then
                Season.Quests[Quest] = Data
            end
        end

        self.Client.QuestsUpdated:Fire(player, Season.Quests)
        self.Client.SeasonUpdated:Fire(player, Season.Completed)

        return { text = self.Template.Messages.Notifications.Quest_Completed, type = "SUCCESS" }
    end

    return { text = self.Template.Messages.Notifications.Quest_Not_Completed, type = "ERROR" }
end

function SeasonService:ClaimReward(player: Player, reward: number)
    local data = DataService:GetData(player)
    if data == nil then return warn("[SEASON SERVICE] Player has no data: " .. player.Name) end

    local Season = data.Season
    if Season.Completed >= reward and not table.find(Season.Claimed, reward) then
        local Reward = self.Template.Season.Rewards[reward]
        if Reward.Type == "Currency" then
            DataService:ChangeValue(player, Reward.Currency, Reward.Amount, true)
        elseif Reward.Type == "Pet" then
            for i = 1, Reward.Amount do
                PetsService:AddPet(player, Reward.Pet)
            end
        end

        table.insert(Season.Claimed, reward)

        self.Client.ClaimedRewardsUpdate:Fire(player, { free = Season.Claimed, premium = Season["Premium Claimed"] })

        return { text = self.Template.Messages.Notifications.Quest_Reward_Claimed, type = "SUCCESS" }
    end

    return { text = self.Template.Messages.Notifications.Quest_Reward_Not_Claimed, type = "ERROR" }
end

function SeasonService:PremiumClaimReward(player: Player, reward: number)
    local data = DataService:GetData(player)
    if data == nil then return warn("[SEASON SERVICE] Player has no data: " .. player.Name) end

    if not MonetizationService:HasGamepass(player, "Season Pass - Premium") then
        MonetizationService:PromptPurchase(player, 986676901, "GamePasses")
        return { text = self.Template.Messages.Notifications.Quest_Reward_Not_Claimed, type = "ERROR" }
    end

    local Season = data.Season
    if Season.Completed >= reward and not table.find(Season["Premium Claimed"], reward) then
        local Reward = self.Template.Season["Premium Rewards"][reward]
        if Reward.Type == "Currency" then
            DataService:ChangeValue(player, Reward.Currency, Reward.Amount, true)
        elseif Reward.Type == "Pet" then
            for i = 1, Reward.Amount do
                PetsService:AddPet(player, Reward.Pet)
            end
        end

        table.insert(Season["Premium Claimed"], reward)

        self.Client.ClaimedRewardsUpdate:Fire(player, { free = Season.Claimed, premium = Season["Premium Claimed"] })

        return { text = self.Template.Messages.Notifications.Quest_Reward_Claimed, type = "SUCCESS" }
    end

    return { text = self.Template.Messages.Notifications.Quest_Reward_Not_Claimed, type = "ERROR" }
end

--|| Knit Lifecycle ||--
function SeasonService:KnitInit()
    DataService = Knit.GetService("DataService")
    DataCacheService = Knit.GetService("DataCacheService")
    PetsService = Knit.GetService("PetsService")
    MonetizationService = Knit.GetService("MonetizationService")

    self.Template = DataCacheService:GetFile("Template")
    self.SeasonTemplate = DataCacheService:GetFile("SeasonTemplate")

    Players.PlayerAdded:Connect(function(player) self:UpdateSeason(player) end)

    print("[SEASON SERVICE] Service loaded successfully.")
end

return SeasonService