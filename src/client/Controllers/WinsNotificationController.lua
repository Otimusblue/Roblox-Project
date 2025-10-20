-- Game Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

-- Controllers
local NotificationController = nil

-- Bindable Events
local winsNotificationEvent = ReplicatedStorage.RemoteEvents:WaitForChild("WinsNotificationEvent")

-- WinsNotificationController
local WinsNotificationController = Knit.CreateController({
	Name = "WinsNotificationController",
})

local function notifyPlayer(message)
	NotificationController:Notify({ tag = "WinsNotification", text = message, type = "WINS" })
end

--|| Knit Lifecycle ||--
function WinsNotificationController:KnitInit()
	NotificationController = Knit.GetController("NotificationController")

	winsNotificationEvent.OnClientEvent:Connect(notifyPlayer)

	print("[WINS NOTIFICATION CONTROLLER] Controller loaded successfully!")
end

return WinsNotificationController
