--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

-- Store
local Store = require(StarterPlayer.StarterPlayerScripts.Client.Rodux.Store)
local NotificationActions = require(StarterPlayer.StarterPlayerScripts.Client.Rodux.Actions.NotificationActions)

-- Controllers
local DataCacheController = nil
local NotificationController = nil

-- UINotificationController
local UINotificationController = Knit.CreateController({
	Name = "UINotificationController",

	Notifications = {},
	Stored_Datas = {},

	SendNotif = false,

	-- Datas
	RebirthTable = {},
	Template = {},
})

--|| Functions ||--
function UINotificationController:InitChecks()
	task.spawn(function()
		while task.wait(0.5) do
			local State = Store:getState()

			local Rebirth = State["PlayerReducer"].Rebirth
			local Wins = State["PlayerReducer"].Wins
			local Money2 = State["PlayerReducer"].Money2
			local Areas = State["AreaReducer"].Areas
			local Auras = State["AuraReducer"].Auras
			local Snipers = State["SniperReducer"].Snipers
			if self.Stored_Datas["Wins"] ~= Wins then
				self.Stored_Datas["Wins"] = Wins

				if self.RebirthTable[Rebirth + 1] ~= nil and Wins >= self.RebirthTable[Rebirth + 1] then
					local RebirthCount = 1

					if
						self.Notifications["Rebirth"] ~= RebirthCount
						and self.SendNotif == true
						and RebirthCount > 0
					then
						NotificationController:Notify({
							tag = "UINotification",
							text = self.Template.Messages.Notifications.Can_Rebirth_X_Times(1),
							type = "SUCCESS",
						})
					end

					self.Notifications["Rebirth"] = RebirthCount
					Store:dispatch(NotificationActions.setNotification("Rebirth", RebirthCount))
				elseif self.RebirthTable[Rebirth + 1] ~= nil and Wins < self.RebirthTable[Rebirth + 1] then
					local RebirthCount = 0

					self.Notifications["Rebirth"] = RebirthCount
					Store:dispatch(NotificationActions.setNotification("Rebirth", RebirthCount))
				end

				-- local AreaCount = 0
				-- for name, area in self.Template.Areas do
				-- 	if not table.find(Areas, name) and Wins >= area.Price then
				-- 		AreaCount += 1
				-- 	end
				-- end

				-- if self.Notifications["Areas"] ~= AreaCount and self.SendNotif == true and AreaCount > 0 then
				-- 	NotificationController:Notify({
				-- 		text = self.Template.Messages.Notifications.Can_Buy_X_Areas(1),
				-- 		type = "SUCCESS",
				-- 	})
				-- end

				-- self.Notifications["Areas"] = AreaCount
				-- Store:dispatch(NotificationActions.setNotification("Areas", AreaCount))

				local AuraCount = 0
				for id, trail in self.Template.Auras do
					if not table.find(Auras, id) and Wins >= trail.Price and not trail.VIP then
						AuraCount += 1
					end
				end

				if self.Notifications["Auras"] ~= AuraCount and self.SendNotif == true and AuraCount > 0 then
					NotificationController:Notify({
						tag = "UINotification",
						text = self.Template.Messages.Notifications.Can_Buy_X_Auras(AuraCount),
						type = "SUCCESS",
					})
				end

				self.Notifications["Auras"] = AuraCount
				Store:dispatch(NotificationActions.setNotification("Auras", AuraCount))
			end

			if self.Stored_Datas["Money2"] ~= Money2 then
				self.Stored_Datas["Money2"] = Money2

				local SniperCount = 0
				for id, sniper in self.Template.Guns do
					if
						not table.find(Snipers, id)
						and sniper.Price ~= 0
						and Money2 >= sniper.Price
						and not (sniper.VIP or sniper.Reward)
					then
						SniperCount += 1
					end
				end

				if self.Notifications["Snipers"] ~= SniperCount and self.SendNotif == true and SniperCount > 0 then
					NotificationController:Notify({
						tag = "UINotification",
						text = self.Template.Messages.Notifications.Can_Buy_X_Snipers(SniperCount),
						type = "SUCCESS",
					})
				end

				self.Notifications["Snipers"] = SniperCount
				Store:dispatch(NotificationActions.setNotification("Snipers", SniperCount))
			end

			local DailyRewardsReducer = State["DailyRewardsReducer"]
			local RewardClaimable = false

			for id, _ in DailyRewardsReducer.rewards do
				if
					DailyRewardsReducer.lastRedeemedId == 0
					or (
						os.time() - DailyRewardsReducer.lastRedeemedTimestamp >= 86400
						and id == DailyRewardsReducer.lastRedeemedId + 1
					)
				then
					RewardClaimable = true
					break
				end
			end

			if
				self.Notifications["DailyRewards"] ~= RewardClaimable
				and self.SendNotif == true
				and RewardClaimable == 1
			then
				NotificationController:Notify({
					tag = "UINotification",
					text = self.Template.Messages.Notifications.Can_Buy_Claim_Daily_Reward,
					type = "SUCCESS",
				})
			end
			-- We need to make sure we update UI only when a value changes
			-- It is to make continuous UI animations
			local notification = if RewardClaimable then 1 else 0
			if self.Notifications["DailyRewards"] ~= notification then
				self.Notifications["DailyRewards"] = notification
				Store:dispatch(NotificationActions.setNotification("DailyRewards", if RewardClaimable then 1 else 0))
			end
		end
	end)
end

--|| Knit Lifecycle ||--
function UINotificationController:KnitInit()
	DataCacheController = Knit.GetController("DataCacheController")
	NotificationController = Knit.GetController("NotificationController")

	task.delay(1, function()
		self:InitChecks()

		task.wait(10)

		self.SendNotif = true
	end)

	self.RebirthTable = DataCacheController:GetFile("RebirthTable")
	self.Template = DataCacheController:GetFile("Template")

	print("[UI NOTIFICATION CONTROLLER] Controller loaded successfully!")
end

return UINotificationController
