-- Knit Packages
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Packages.Knit)
local CollectionService = game:GetService("CollectionService")

local Trove = require(ReplicatedStorage.Packages.Trove)

-- Services
local DataService
local LeaderboardService = nil

local WINS_DANCE_ANIMATION_ID = "rbxassetid://79957476053414"
local REBIRTH_DANCE_ANIMATION_ID = "rbxassetid://90865107226758"
local MONEY2_DANCE_ANIMATION_ID = "rbxassetid://124883023317037"
local ROBUXSPENT_DANCE_ANIMATION_ID = "rbxassetid://84031270403489"

local PodiumService = Knit.CreateService({
	Name = "PodiumService",
	Client = {},
	DanceCharacterTrove = {},
})

function PodiumService:CreateTopPlayersModel()
	local TopPlayers = LeaderboardService:GetTopPlayers()
	local podiums = CollectionService:GetTagged("Podium")

	-- table.sort(podiums, function(a, b)
	-- 	return a.Name < b.Name -- or any other property
	-- end)

	for _, podium in podiums do
		local key
		local value
		-- for key, value in pairs(TopPlayers) do
		if podium.Name == "Powers_Top50" then
			key = "Money2"
		elseif podium.Name == "Wins_Top50" then
			key = "Wins"
		elseif podium.Name == "RobuxSpender_Top50" then
			key = "RobuxSpent"
		elseif podium.Name == "Rebirths_Top50" then
			key = "Rebirth"
		end

		value = TopPlayers[key] 
		local podiumModel = podium:WaitForChild(`{key}Leaderboard`)
 
		if podiumModel then
			local character = Players:CreateHumanoidModelFromUserId(value.Id)
			character.Parent = podiumModel
			character:ScaleTo(1)
			character.HumanoidRootPart.Anchored = true
			character.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			character.HumanoidRootPart.CFrame = podiumModel.Parent:WaitForChild("NpcPlacement").CFrame
				+ Vector3.new(0, 2.6, 0)
			self.DanceCharacterTrove:Add(character)
			local billboadPlayerName =
				podiumModel.Parent.NpcPlacement:WaitForChild("Billboard"):WaitForChild("PlayerName")
			billboadPlayerName.Text = value.Name

			local animationTrack
			local animation = Instance.new("Animation")
			animation.Name = "DanceAnimation"

			if key == "Wins" then
				animation.AnimationId = WINS_DANCE_ANIMATION_ID
			elseif key == "Rebirth" then
				animation.AnimationId = REBIRTH_DANCE_ANIMATION_ID
			elseif key == "Money2" then
				animation.AnimationId = MONEY2_DANCE_ANIMATION_ID
			elseif key == "RobuxSpent" then
				animation.AnimationId = ROBUXSPENT_DANCE_ANIMATION_ID
			end

			animation.Parent = character

			animationTrack = character.Humanoid:LoadAnimation(animation)
			animationTrack.Looped = true
			animationTrack:Play()
			-- end
		end
	end
end

function PodiumService:LeaderboardsUpdated()
	self.DanceCharacterTrove:Clean()
	self:CreateTopPlayersModel()
end

--|| Client Functions ||--

-- KNIT START
function PodiumService:KnitStart()
	DataService = Knit.GetService("DataService")
	LeaderboardService = Knit.GetService("LeaderboardService")

	self.DanceCharacterTrove = Trove.new()

	LeaderboardService.LeaderboardsUpdated:Connect(function()
		self:LeaderboardsUpdated()
	end)
end

return PodiumService
