-- Game Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

-- Helpers
local FormatNumber = require(ReplicatedStorage.Shared.Helpers.Numbers.FormatNumber)

-- Services
local DataService = nil
local PetsService = nil
local FruitsService = nil
local BoostService = nil
local GunsService = nil
local MonetizationService = nil

local player = Players.LocalPlayer

local updatePowerPerSecondEvent = ReplicatedStorage.RemoteEvents:WaitForChild("UpdatePowerPerSecondEvent")

-- Store powerPerSecond data
local powerPerSecondData = {}

-- UpdatePowerPerSecondController
local UpdatePowerPerSecondController = Knit.CreateController({
	Name = "UpdatePowerPerSecondController",
})

local function reupdatePowerPerSecond()
    for _, data in ipairs(powerPerSecondData) do
        -- Hitung nilai akhir dan perbarui UI
        GunsService:GetPowerMultiplierFromCurrentGun(player):andThen(function(sniperMultiplier)
            local powerReceived = data.power * sniperMultiplier
            powerReceived = math.floor(powerReceived * 10) / 10

            DataService:GetValue("Money2", powerReceived, false):andThen(function(value)
                data.textObject.Text = FormatNumber(value) .. "/s"
            end)
        end)
    end
end

-- Fungsi untuk mengecek apakah powerPerSecondText sudah ada dalam tabel
local function isPowerPerSecondExists(powerPerSecondText)
    for _, data in ipairs(powerPerSecondData) do
        if data.textObject == powerPerSecondText then
            return true -- Sudah ada, jangan tambahkan lagi
        end
    end
    return false -- Belum ada, bisa ditambahkan
end

local function updatePowerPerSecond(powerPerSecond, powerPerSecondText)
    -- Cek apakah powerPerSecondText sudah ada sebelum memasukkan data
    if not isPowerPerSecondExists(powerPerSecondText) then
        table.insert(powerPerSecondData, {
            power = powerPerSecond,
            textObject = powerPerSecondText
        })
    end

    -- Hitung nilai akhir dan perbarui UI
    GunsService:GetPowerMultiplierFromCurrentGun(player):andThen(function(sniperMultiplier)
        local powerReceived = powerPerSecond * sniperMultiplier
        powerReceived = math.floor(powerReceived * 10) / 10

        DataService:GetValue("Money2", powerReceived, false):andThen(function(value)
            powerPerSecondText.Text = FormatNumber(value) .. "/s"
        end)
    end)
end

--|| Knit Lifecycle ||--
function UpdatePowerPerSecondController:KnitInit()
    -- DataService = Knit.GetService("DataService")
    -- DataService.RebirthsUpdated:Connect(reupdatePowerPerSecond)

    -- PetsService = Knit.GetService("PetsService")
    -- PetsService.PetsUpdated:Connect(reupdatePowerPerSecond)

    -- FruitsService = Knit.GetService("FruitService")
    -- FruitsService.FruitsUpdated:Connect(reupdatePowerPerSecond)

    -- BoostService = Knit.GetService("BoostService")
    -- BoostService.BoostsUpdated:Connect(reupdatePowerPerSecond)

    -- GunsService = Knit.GetService("GunsService")
    -- GunsService.GunsUpdated:Connect(reupdatePowerPerSecond)

    -- MonetizationService = Knit.GetService("MonetizationService")
    -- MonetizationService.GamepassesUpdate:Connect(reupdatePowerPerSecond)

    -- updatePowerPerSecondEvent.OnClientEvent:Connect(updatePowerPerSecond)

	print("[UPDATE POWER PER SECOND CONTROLLER] Controller loaded successfully!")
end

return UpdatePowerPerSecondController
