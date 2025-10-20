--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game services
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
local Stroke = require(Components.Stroke)
local RoactSpring = require(ReplicatedStorage.Packages.RoactSpring)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController") 
-- Constants
local FramesConstants = require(StarterPlayer.StarterPlayerScripts.Client.Roact.Constants.FramesConstants)

--Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local Size = require(Helpers.Size)

-- Frames
--local Frames = script.Parent.Frames
--local Item = require(Frames.Item)

-- Datas
local PlayerTemplate = DataCacheController:GetFile("Player")


-- Settings
function BossFight(_, hooks)
    local UIReducer = RoduxHooks.useSelector(hooks, function(state) return state.UIReducer end)

    local styles, api = RoactSpring.useSpring(hooks, function()
        return {
            sizeAlpha = 1,
        }
    end)

    return Roact.createElement("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.5, 0.6),
        BackgroundTransparency = 1
    }, {
        GlobalTimer =  Roact.createElement("TextLabel",{
            Name = "GlobalTimer",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.484,0.025),
            Size = UDim2.fromScale(0.414,0.081),
            BackgroundTransparency = 1,
            TextSize = 28,
            Text = "Boss fight starts in (20)",
            TextColor3 = Color3.new(255, 255, 255),
            Font = Enum.Font.FredokaOne,
            ZIndex = 0,
            Visible = false,
        },{
            Stroke = Stroke({ thick = 1, color = Color3.fromRGB(0, 0, 0) }),

            QuitButton = Roact.createElement("ImageButton",{
                Name = "QuitButton",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5,2),
                Size = Size(styles, { X = 0.4, Y = 1 }),
                BackgroundTransparency = 1,
                Image = "rbxassetid://90198631807545",
                ZIndex = 0,
                Visible = true,

                [Roact.Event.MouseEnter] = function()
                    api.start({ sizeAlpha = 1.1, config = { duration = 0.2 } })
                end,
        
                [Roact.Event.MouseLeave] = function()
                    api.start({ sizeAlpha = 1, config = { duration = 0.2 } })
                end,

                [Roact.Event.MouseButton1Click] = function()
                    -- BossFightController:QuitBossFight()
                end,

            },{
                Roact.createElement("TextLabel",{
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.492,0.472),
                    Size = UDim2.fromScale(0.901,0.784),
                    BackgroundTransparency = 1,
                    TextScaled = true,
                    Text = "Quit",
                    TextColor3 = Color3.new(255, 255, 255),
                    Font = Enum.Font.FredokaOne,
                    ZIndex = 0,
                },{
                    Stroke = Stroke({ thick = 1.5, color = Color3.fromRGB(0, 0, 0) }),
                }),
            }),
        }),
        Content = White_Background({
            title = "Boss Fight",
            size = UDim2.fromScale(0.75, 1),
            pos = UDim2.fromScale(0.5, 0.5),
            ratio = 1.3,
            condition = UIReducer.CurrentUI == FramesConstants.BossFight,
            align = Enum.TextXAlignment.Left,
            hooks = hooks
        }, {
           PlayersLabel = Roact.createElement("TextLabel", {
                Name = "PlayersLabel",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.484,0.127),
                Size = UDim2.fromScale(0.442,0.149),
                BackgroundTransparency = 1,
                TextScaled = true,
                Text = "Players in queue",
                TextColor3 = Color3.new(255, 255, 255),
                Font = Enum.Font.FredokaOne,
            },{
                Stroke = Stroke({ thick = 2, color = Color3.fromRGB(0, 0, 0) }),

                Roact.createElement("ImageLabel",{
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0,1.467),
                    Size = UDim2.fromScale(0.262,0.962),
                    Name = 1,
                    BackgroundTransparency = 1,
                    Image = "rbxassetid://133699976116247"
                },{
                    Roact.createElement("UICorner",{
                        CornerRadius = UDim.new(1, 0)
                    })
                }),

                Roact.createElement("ImageLabel",{
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.25,1.467),
                    Size = UDim2.fromScale(0.262,0.962),
                    Name = 2,
                    BackgroundTransparency = 1,
                    Image = "rbxassetid://133699976116247"

                },{
                    Roact.createElement("UICorner",{
                        CornerRadius = UDim.new(1, 0)
                    })
                }),

                Roact.createElement("ImageLabel",{
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5,1.467),
                    Size = UDim2.fromScale(0.262,0.962),
                    Name = 3,
                    BackgroundTransparency = 1,
                    Image = "rbxassetid://133699976116247"

                },{
                    Roact.createElement("UICorner",{
                        CornerRadius = UDim.new(1, 0)
                    })
                }),

                Roact.createElement("ImageLabel",{
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.75,1.467),
                    Size = UDim2.fromScale(0.262,0.962),
                    Name = 4,
                    BackgroundTransparency = 1,
                    Image = "rbxassetid://133699976116247"

                },{
                    Roact.createElement("UICorner",{
                        CornerRadius = UDim.new(1, 0)
                    })
                }),

                Roact.createElement("ImageLabel",{
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(1,1.467),
                    Size = UDim2.fromScale(0.262,0.962),
                    Name = 5,
                    BackgroundTransparency = 1,
                    Image = "rbxassetid://133699976116247"

                },{
                    Roact.createElement("UICorner",{
                        CornerRadius = UDim.new(1, 0)
                    })
                }),

                Roact.createElement("ImageLabel",{
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0,2.694),
                    Size = UDim2.fromScale(0.262,0.962),
                    Name = 6,
                    BackgroundTransparency = 1,
                    Image = "rbxassetid://133699976116247"

                },{
                    Roact.createElement("UICorner",{
                        CornerRadius = UDim.new(1, 0)
                    })
                }),

                Roact.createElement("ImageLabel",{
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.25,2.694),
                    Size = UDim2.fromScale(0.262,0.962),
                    Name = 7,
                    BackgroundTransparency = 1,
                    Image = "rbxassetid://133699976116247"

                },{
                    Roact.createElement("UICorner",{
                        CornerRadius = UDim.new(1, 0)
                    })
                }),

                Roact.createElement("ImageLabel",{
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5,2.694),
                    Size = UDim2.fromScale(0.262,0.962),
                    Name = 8,
                    BackgroundTransparency = 1,
                    Image = "rbxassetid://133699976116247"

                },{
                    Roact.createElement("UICorner",{
                        CornerRadius = UDim.new(1, 0)
                    })
                }),

                Roact.createElement("ImageLabel",{
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.75,2.694),
                    Size = UDim2.fromScale(0.262,0.962),
                    Name = 9,
                    BackgroundTransparency = 1,
                    Image = "rbxassetid://133699976116247"

                },{
                    Roact.createElement("UICorner",{
                        CornerRadius = UDim.new(1, 0)
                    })
                }),

                Roact.createElement("ImageLabel",{
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(1,2.694),
                    Size = UDim2.fromScale(0.262,0.962),
                    Name = 10,
                    BackgroundTransparency = 1,
                    Image = "rbxassetid://133699976116247"

                },{
                    Roact.createElement("UICorner",{
                        CornerRadius = UDim.new(1, 0)
                    })
                }),
            }),

           TimerLabel =  Roact.createElement("TextLabel",{
                Name = "TimerLabel",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.484,0.67),
                Size = UDim2.fromScale(0.414,0.081),
                BackgroundTransparency = 1,
                TextSize = 20,
                Text = "Next game in (20)",
                TextColor3 = Color3.new(255, 255, 255),
                Font = Enum.Font.FredokaOne,
            },{
                Stroke = Stroke({ thick = 2, color = Color3.fromRGB(0, 0, 0) }),
            }),

            JoinButton = Roact.createElement("ImageButton",{
                Name = "JoinButton",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.498,0.835),
                Size = Size(styles, { X = 0.286, Y = 0.114 }),
                BackgroundTransparency = 1,
                Image = "rbxassetid://120636985899123",

                [Roact.Event.MouseEnter] = function()
                    api.start({ sizeAlpha = 1.1, config = { duration = 0.2 } })
                end,
        
                [Roact.Event.MouseLeave] = function()
                    api.start({ sizeAlpha = 1, config = { duration = 0.2 } })
                end,

                [Roact.Event.MouseButton1Click] = function()
                    -- BossFightController:JoinBossFight()
                end,

            },{
                Roact.createElement("TextLabel",{
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.492,0.472),
                    Size = UDim2.fromScale(0.901,0.784),
                    BackgroundTransparency = 1,
                    TextScaled = true,
                    Text = "Join",
                    TextColor3 = Color3.new(255, 255, 255),
                    Font = Enum.Font.FredokaOne,
                },{
                    Stroke = Stroke({ thick = 1.5, color = Color3.fromRGB(0, 0, 0) }),
                }),
            }),


            QuitButton = Roact.createElement("ImageButton",{
                Name = "QuitButton",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.498,0.835),
                Size = Size(styles, { X = 0.286, Y = 0.114 }),
                BackgroundTransparency = 1,
                Image = "rbxassetid://90198631807545",
                Visible = false,

                [Roact.Event.MouseEnter] = function()
                    api.start({ sizeAlpha = 1.1, config = { duration = 0.2 } })
                end,
        
                [Roact.Event.MouseLeave] = function()
                    api.start({ sizeAlpha = 1, config = { duration = 0.2 } })
                end,

                [Roact.Event.MouseButton1Click] = function()
                    -- BossFightController:QuitBossFight()
                end,

            },{
                Roact.createElement("TextLabel",{
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.492,0.472),
                    Size = UDim2.fromScale(0.901,0.784),
                    BackgroundTransparency = 1,
                    TextScaled = true,
                    Text = "Quit",
                    TextColor3 = Color3.new(255, 255, 255),
                    Font = Enum.Font.FredokaOne,
                },{
                    Stroke = Stroke({ thick = 1.5, color = Color3.fromRGB(0, 0, 0) }),
                }),
            }),

            StartedBossFightLabel = Roact.createElement("TextLabel",{
                Name = "StartedBossFightLabel",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.498,0.828),
                Size = UDim2.fromScale(0.431,0.102),
                TextScaled = true,
                Text = "Boss Fight Is Underway",
                TextColor3 = Color3.new(0.8745098039215686, 0.45098039215686275, 0.43529411764705883),
                BackgroundTransparency = 1,
                Visible = false,
                FontFace = Font.new(
                    "rbxasset://fonts/families/SourceSansPro.json",
                    Enum.FontWeight.Bold,
                    Enum.FontStyle.Normal
                ),
            })

        })
    })
end

BossFight = RoactHooks.new(Roact)(BossFight)
return BossFight