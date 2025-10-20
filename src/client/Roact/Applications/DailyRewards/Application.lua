--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local RoactHooks = require(ReplicatedStorage.Packages.hooks)
local RoduxHooks = require(ReplicatedStorage.Packages.roduxhooks)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local White_Background = require(Components.Main.White_Background)
local ImageButton = require(Components.ImageButton)
local Text = require(Components.Text)
local AspectRatio = require(Components.AspectRatio)
local List = require(Components.List)

-- Frames
local Frames = script.Parent.Frames
local WeekFrame = require(Frames.WeekFrame)

-- Constants
local FramesConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local DailyRewardsController = Knit.GetController("DailyRewardsController")
local MonetizationController = Knit.GetController("MonetizationController")

-- UI
local UI = DataCacheController:GetFile("Images")
local Template = DataCacheController:GetFile("Template")

-- DailyRewards
function DailyRewards(_, hooks)
	local UIReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.UIReducer
	end)

	local DailyRewardsReducer = RoduxHooks.useSelector(hooks, function(state)
		return state.DailyRewardsReducer
	end)

	local Weeks = {}
	local count = 1

	for day = 1, #DailyRewardsReducer.rewards do
		local reward = DailyRewardsReducer.rewards[day]

		if Weeks[count] == nil then
			Weeks[count] = {}
		end

		table.insert(Weeks[count], {
			day = day,
			reward = reward,
		})

		if (day % 7) == 0 then
			count += 1
		end
	end

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, {
		Content = White_Background({
			title = "Daily Rewards",
			image = UI.UI_FrameDaily,
			size = UDim2.fromScale(0.5, 0.5),
			pos = UDim2.fromScale(0.5, 0.5),
			ratio = 1.7,
			condition = UIReducer.CurrentUI == FramesConstants.DailyRewards,
			align = Enum.TextXAlignment.Left,
			hooks = hooks,
		}, {
			Skip = ImageButton({
				image = UI.Yellow_Button,
				backgroundTransparency = 1,
				size = UDim2.fromScale(0.242, 0.118),
				position = UDim2.fromScale(0.544, -0.003),
				action = function()
					DailyRewardsController:Skip()
				end,
				children = {
					AspectRatio = AspectRatio({ ratio = 3 }),
					Title = Text({
						text = "Skip 1 Day",
						backgroundTransparency = 1,
						color = Color3.fromRGB(255, 255, 255),
						position = UDim2.fromScale(0.5, 0.5),
						size = UDim2.fromScale(0.83, 0.597),
						stroke = 2,
					}),
					Price = Text({
						text = `{Template.Messages.Robux_Icon} {MonetizationController:GetPrice(
							"Daily Rewards - Skip 1"
						)}`,
						backgroundTransparency = 1,
						color = Color3.fromRGB(255, 255, 255),
						position = UDim2.fromScale(0.5, -0.304),
						size = UDim2.fromScale(0.83, 0.597),
						stroke = 2,
					}),
				},
				hooks = hooks,
			}),

			SkipAll = ImageButton({
				image = UI.Button,
				backgroundTransparency = 1,
				size = UDim2.fromScale(0.242, 0.118),
				position = UDim2.fromScale(0.78, -0.003),
				action = function()
					DailyRewardsController:BuyAll()
				end,
				children = {
					AspectRatio = AspectRatio({ ratio = 3 }),
					Title = Text({
						text = "Skip All",
						backgroundTransparency = 1,
						color = Color3.fromRGB(255, 255, 255),
						position = UDim2.fromScale(0.5, 0.5),
						size = UDim2.fromScale(0.83, 0.597),
						stroke = 2,
					}),
					Price = Text({
						text = `{Template.Messages.Robux_Icon} {MonetizationController:GetPrice(
							"Daily Rewards - Buy All"
						)}`,
						backgroundTransparency = 1,
						color = Color3.fromRGB(255, 255, 255),
						position = UDim2.fromScale(0.5, -0.304),
						size = UDim2.fromScale(0.83, 0.597),
						stroke = 2,
					}),
				},
				hooks = hooks,
			}),

			Container = Roact.createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.52),
				Size = UDim2.fromScale(0.95, 0.87),
				BackgroundTransparency = 1,
			}, {
				-- AspectRatio = AspectRatio({ ratio = 1.65 }),
				-- List = List({ fillDirection = Enum.FillDirection.Vertical, horizontalAlignment = Enum.HorizontalAlignment.Left, verticalAlignment = Enum.VerticalAlignment.Top }),
				-- ScrollingFrame = Roact.createElement("ScrollingFrame", {
				--     AnchorPoint = Vector2.new(0.5, 0.5),
				--     BackgroundTransparency = 1,
				--     Position = UDim2.fromScale(0.495, 0.479),
				--     Size = UDim2.fromScale(1, 1),
				--     ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
				--     AutomaticCanvasSize = Enum.AutomaticSize.XY,
				--     ScrollingDirection = Enum.ScrollingDirection.XY,
				--     ScrollBarImageTransparency = 0.32,
				--     ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
				--     ScrollBarThickness = 0,
				--     ClipsDescendants = true,
				--     BorderSizePixel = 0,
				--     CanvasSize = UDim2.fromScale(0, 2)
				-- }, {
				--     Grid = Grid({ cellPadding = UDim2.fromScale(0.01, 0.02), cellSize = UDim2.fromScale(0.23, 0.47), fillDirection = Enum.FillDirection.Horizontal, horizontalAlignment = Enum.HorizontalAlignment.Left, verticalAlignment = Enum.VerticalAlignment.Top }),

				--     Roact.createFragment(RewardsCards)
				-- })
				ScrollingFrame = Roact.createElement("ScrollingFrame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1),
					ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
					AutomaticCanvasSize = Enum.AutomaticSize.XY,
					ScrollingDirection = Enum.ScrollingDirection.X,
					ScrollBarImageTransparency = 0.32,
					ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
					ScrollBarThickness = 8,
					ClipsDescendants = true,
					BorderSizePixel = 0,
					CanvasSize = UDim2.fromScale(0, 4),
				},
				 {
					List = List({
						fillDirection = Enum.FillDirection.Horizontal,
						horizontalAlignment = Enum.HorizontalAlignment.Left,
						verticalAlignment = Enum.VerticalAlignment.Center,
						padding = UDim.new(0.013, 0),
					}),
					Week1 = WeekFrame(1, Weeks[1], hooks),
					-- Week2 = WeekFrame(2, Weeks[2], hooks),
					-- Week3 = WeekFrame(3, Weeks[3], hooks),
					-- Week4 = WeekFrame(4, Weeks[4], hooks),
				}),
			}),
		}),
	})
end

DailyRewards = RoactHooks.new(Roact)(DailyRewards)
return DailyRewards
