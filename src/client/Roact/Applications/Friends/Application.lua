--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local Players = game:GetService("Players")
local StarterPlayerScripts = game:GetService("StarterPlayer").StarterPlayerScripts
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local RoactHooks = require(ReplicatedStorage.Packages.hooks)
local RoduxHooks = require(ReplicatedStorage.Packages.roduxhooks)

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local FormatNumber = require(Helpers.Numbers.FormatNumber)
local GetTableLength = require(Helpers.GetTableLength)

-- Components
local Components = StarterPlayerScripts.Client.Roact.Components
local White_Background = require(Components.Main.White_Background)
local TopLargeDisplay = require(Components.TopLargeDisplay)
local List = require(Components.List)
local Text = require(Components.Text)

-- Constants
local FramesConstants = require(StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

-- Frames
local Frames = script.Parent.Frames
local Rewards = require(Frames.Rewards.Rewards)
local Friend = require(Frames.Friends.Friend)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")

-- UI
local UI = DataCacheController:GetFile("Images")

-- Friends
function Friends(_, hooks)
	local UIReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.UIReducer
	end)
	local FriendsReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.FriendsReducer
	end)

	local friends = {}

	local function setOnlineStatus(friendTable, onlineFriendTable)
		for _, friend in friendTable do
			for _, onlineFriend in onlineFriendTable do
				if friend.Id == onlineFriend.VisitorId then
					friend.IsOnline = true
					break
				end
			end
		end
	end

	setOnlineStatus(FriendsReducer.Friends, FriendsReducer.OnlineFriends)

	local function NewTable(friends)
		local newTable = {}
		for index, value in friends do
			table.insert(newTable, value)
		end
		return newTable
	end

	local function SortOnlineFriend(friends)
		local out = NewTable(friends)
		table.sort(out, function(a, b)
			local aOnline = if a.IsOnline then 1 else 0
			local bOnline = if b.IsOnline then 1 else 0
			return aOnline < bOnline
		end)
		return out
	end

	local sortedFriend = SortOnlineFriend(FriendsReducer.Friends)

	for i, infos in pairs(sortedFriend) do
		if table.find(FriendsReducer.InvitedFriends, infos.Id) == nil then
			friends[i] = Friend({
				id = infos.Id,
				name = infos.Username,
				online = infos.IsOnline,
				hooks = hooks,
				icon = if infos.AvatarUrl == "" then UI.Player else infos.AvatarUrl,
				order = math.floor(1 / i * 100 + 2),
			})
		end
	end

	local friendsCount = GetTableLength(friends)

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, {
		Content = White_Background({
			title = "Friends",
			size = UDim2.fromScale(0.5, 0.5),
			pos = UDim2.fromScale(0.5, 0.5),
			ratio = 1.5,
			condition = UIReducer.CurrentUI == FramesConstants.Friends,
			align = Enum.TextXAlignment.Left,
			hooks = hooks,
		}, {
			Stars = Roact.createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.65, 0),
				Size = UDim2.fromScale(0.45, 0.16),
				ZIndex = 11,
			}, {
				Button = Roact.createElement(
					TopLargeDisplay,
					{ image = UI.Stars, mainText = FriendsReducer.Stars, hooks = hooks, noButton = true }
				),
			}),

			ScrollingFrame = Roact.createElement("ScrollingFrame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.525),
				Size = UDim2.fromScale(0.95, 0.775),
				ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
				AutomaticCanvasSize = Enum.AutomaticSize.XY,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ScrollBarImageTransparency = 0.32,
				ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
				ScrollBarThickness = 7,
				ClipsDescendants = true,
				BorderSizePixel = 0,
				CanvasSize = UDim2.fromScale(0, 1.1 + (friendsCount * 0.25)),
			}, {
				Container = Roact.createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0.95, 0.995),
					BackgroundTransparency = 1,
				}, {
					List = List({
						fillDirection = Enum.FillDirection.Vertical,
						horizontalAlignment = Enum.HorizontalAlignment.Center,
						verticalAlignment = Enum.VerticalAlignment.Top,
						padding = UDim.new(0.1, 0),
					}),

					Rewards = Rewards(hooks),
					-- Invite = GreenButton({
					-- 	text = "Invite",
					-- 	pos = UDim2.fromScale(0.5, 0.7),
					-- 	size = UDim2.fromScale(0.5, 0.4),
					-- 	action = function()
					-- 		local inviteOptions = Instance.new("ExperienceInviteOptions")
					-- 		inviteOptions.InviteUser = 123131
					-- 		SocialService:PromptGameInvite(Players.LocalPlayer, inviteOptions)
					-- 	end,
					-- 	hooks = hooks,
					-- 	order = 2,
					-- }),

					Roact.createFragment(friends),

					NoFriends = Text({
						text = "You've invited all your friends ! 🙁",
						color = Color3.fromRGB(205, 207, 207),
						size = UDim2.fromScale(0.806, 0.3),
						rotation = -15,
						visible = GetTableLength(friends) == 0,
						index = 2,
						order = 2,
					}),
				}),
			}),
		}),
	})
end

Friends = RoactHooks.new(Roact)(Friends)
return Friends
