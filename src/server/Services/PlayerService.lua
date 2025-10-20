--[=[
	Owner: JustStop__
	Version: 0.0.1
	Contact owner if any question, concern or feedback
]=]

-- Game Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

-- Helpers
local AddOutline = require(ReplicatedStorage.Shared.Helpers.AddOutline)

-- PlayerService
local PlayerService = Knit.CreateService({
    Name = "PlayerService"
})

--|| Functions ||--
function PlayerService:CharacterAdded(character: Model)
    AddOutline(character)
    for _, descendant in character:GetDescendants() do
        self:DescendantAdded(descendant)
    end

    character.DescendantAdded:Connect(function(descendant: BasePart?)
        self:DescendantAdded(descendant)
    end)
end

function PlayerService:DescendantAdded(descendant: BasePart?)
    if descendant:IsA("BasePart") then
        descendant.CollisionGroup = "Characters"
    end
end

--|| Knit Lifecycle ||--
function PlayerService:KnitInit()
    PhysicsService:RegisterCollisionGroup("Characters")
    PhysicsService:CollisionGroupSetCollidable("Characters", "Characters", false)


    Players.PlayerAdded:Connect(function(player: Player)
        player.CharacterAdded:Connect(function(character: Model)
            self:CharacterAdded(character)
        end)
    end)

    print("[PLAYER SERVICE] Service loaded successfully.")
end

return PlayerService