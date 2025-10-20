-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Knit packages
local Packages = ReplicatedStorage.Packages
local Knit = require(Packages.Knit)

-- Player
local player = Players.LocalPlayer

local DataService = nil
local TitleService = nil

local titleGui

-- TitleController
local TitleController = Knit.CreateController({
	Name = "TitleController",
})

--|| Local Functions ||--

--|| Functions ||--

function TitleController:KnitStart()
	DataService = Knit.GetService("DataService")
	TitleService = Knit.GetService("TitleService")

	TitleService.TitleGuiCreated:Connect(function(gui)
		task.spawn(function()
			local attempts = 0
			local maxAttempts = math.huge -- tanpa batas, bisa kamu ganti jika ingin limit

			local character = player.Character or player.CharacterAdded:Wait()

			-- Tunggu sampai gui tidak nil dan sudah masuk ke hierarchy (sudah direplikasi)
			while (not gui or not gui:IsDescendantOf(workspace)) and attempts < maxAttempts do
				attempts += 1
				gui = character:FindFirstChild("PlayerTitleGui")
				task.wait(0.1)
			end

			-- Setelah valid, assign
			if gui then
				titleGui = gui

				-- Ambil data dan update title
				DataService:GetData()
					:andThen(function(data)
						if not data then
							return
						end

						TitleService:UpdateTitleData(data.Money2)
					end)
					:catch(function(err)
						warn("Gagal ambil data player: " .. tostring(err))
					end)
			else
				warn("titleGui tidak valid setelah penantian lama.")
			end
		end)
	end)

	DataService.TutorialCompleted:Connect(function()
		titleGui.Enabled = true
	end)

	DataService.PowerUpdated:Connect(function(power)
		TitleService:UpdateTitleData(power)
	end)
end

return TitleController
