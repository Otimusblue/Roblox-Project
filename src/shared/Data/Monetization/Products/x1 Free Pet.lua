local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)


return table.freeze({
    [2669646233] = {
        ["Name"] = "x1 Free Pet",
        ["BeforeCheck"] = function(self, userId)
        end,
        ["Purchased"] = function(self, userId)
            --FreePetService:ChangeClaimable(Players:GetPlayerByUserId(userId), 1)
        end,
        ["RestrictedRegionCanBuy"] = false,
    }
})