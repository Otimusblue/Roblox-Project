-- Game Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

-- Services
local DataService = nil

-- Knit Logic
local PowerService = Knit.CreateService({
	Name = "PowerService",
	Client = {
		PowerUpdated = Knit.CreateSignal(),
	},
})

--|| Server Functions ||--

function PowerService:ChangeValue(player: Player, value: number, cancelMultipliers: boolean)
	local data = DataService:GetData(player)
	DataService:ChangeValue(player, "Money2", value, cancelMultipliers)

	if not data.TutorialComplete then
		self.Client.PowerUpdated:Fire(player, value)
	end

	return true
end

--|| Knit Lifecycle ||--
function PowerService:KnitInit()
	DataService = Knit.GetService("DataService")
end

return PowerService