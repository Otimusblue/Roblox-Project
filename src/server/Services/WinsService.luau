-- Game Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local Map = require(Helpers.Table.Map)
local RandomElement = require(Helpers.Table.RandomElement)

-- Services
local DataService = nil
local DataCacheService = nil
local FruitService = nil

local currentChance = 0

-- Knit Logic
local WinsService = Knit.CreateService({
	Name = "WinsService",
	Client = {
		WinsUpdated = Knit.CreateSignal(),
		FruitsWon = Knit.CreateSignal(),
	},
})

--|| Client Methods ||--

function WinsService.Client:ChangeValue(player: Player, value: number, cancelMultipliers: boolean): {} | nil
	return self.Server:ChangeValue(player, value, cancelMultipliers)
end

--|| Server Methods ||--

function WinsService:ChangeValue(player: Player, value: number, cancelMultipliers: boolean)
    local data = DataService:GetData(player)
    DataService:ChangeValue(player, "Wins", value, cancelMultipliers)

    if not data.TutorialComplete then
        self.Client.WinsUpdated:Fire(player, value)
    end

	if math.random(1, 1000) <= currentChance then
        local Fruits = DataCacheService:GetFile("Items")
        local Chances = Map(Fruits, function(i, v)
            if v.BoostType == "Fruit" then return v.Chance end
        end, false)

        local SelectedFruits = {}
        for i = 1, math.random(1, 2) do
            local r = RandomElement(Chances)
            table.insert(SelectedFruits, Fruits[r])
        end

        for _, Fruit in SelectedFruits do
            FruitService:AddFruit(player, Fruit.Id, 1)
        end

        self.Client.FruitsWon:Fire(player, SelectedFruits);

		currentChance = 0
	else
		currentChance += 1
    end

	return true
end

--|| Knit Lifecycle ||--
function WinsService:KnitInit()
	DataService = Knit.GetService("DataService")
	DataCacheService = Knit.GetService("DataCacheService")
	FruitService = Knit.GetService("FruitService")
end

return WinsService