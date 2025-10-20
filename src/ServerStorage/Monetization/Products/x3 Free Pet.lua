local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)

--local FreePetService = Knit.GetService("FreePetService")

return table.freeze({
    [2669647854] = {
        ["Name"] = "x3 Free Pet",
        ["BeforeCheck"] = function(self, userId)
        end,
        ["Purchased"] = function(self, userId)
            --FreePetService:ChangeClaimable(Players:GetPlayerByUserId(userId), 3)
        end,
        ["RestrictedRegionCanBuy"] = true,
    }
})