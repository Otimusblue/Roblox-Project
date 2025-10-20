--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

-- Services
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local RoactSpring = require(ReplicatedStorage.Packages.RoactSpring)
local Sound = require(ReplicatedStorage.Packages.Sound)

-- Helpers
local Helpers = ReplicatedStorage.Shared.Helpers
local Size = require(Helpers.Size)
local FormatNumber = require(Helpers.Numbers.FormatNumber)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local Text = require(Components.Text)
local Stroke = require(Components.Stroke)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")

-- Images
local UI = DataCacheController:GetFile("Images")

return function(params: {})
    setmetatable(params, {
        __index = {
            id = "" :: string,
            name = "" :: string,
            background = "" :: string,
            unlocked = false :: boolean,
            price = 0 :: number,
            order = 0 :: number,
            action = function() end,
            hooks = nil
        }
    })

    local styles, api = RoactSpring.useSpring(params.hooks, function()
        return {
            sizeAlpha = 1,
        }
    end)

    return Roact.createElement("ImageButton", {
        Image = if UI[params.id .. "_Background"] == nil then UI.Blue_Button else UI[params.id .. "_Background"],
        ImageColor3 = if params.unlocked then Color3.fromRGB(255, 255, 255) else Color3.fromRGB(64, 65, 76),
        BackgroundTransparency = 1,
        LayoutOrder = params.order,

        [Roact.Event.MouseButton1Click] = function()
            Sound:PlaySound("UI_Click")
            --SoundController:CreateSound(Players.LocalPlayer.Character, "UI_Click")
            if params.unlocked == true then
                params.action()
            end
        end,
    }, {
        Name = Text({ text = params.name, color = Color3.fromRGB(255, 255, 255), backgroundTransparency = 1, position = UDim2.fromScale(0.5, 0.45), size = UDim2.fromScale(0.5, 0.4), stroke = 2, align = Enum.TextXAlignment.Center }),
        
        PriceFrame = Roact.createElement("ImageButton", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 1),
            Size = Size(styles, { X = 0.5, Y = 0.5 }),
            Image = UI.Button,
            BackgroundTransparency = 1,
            Visible = params.unlocked == false,

            [Roact.Event.MouseButton1Click] = function()
                Sound:PlaySound("UI_Click")
                --SoundController:CreateSound(Players.LocalPlayer.Character, "UI_Click")
                params.action()
            end,

            [Roact.Event.MouseEnter] = function()
                api.start({  sizeAlpha = 1.1 })
            end,
    
            [Roact.Event.MouseLeave] = function()
                api.start({ sizeAlpha = 1 })
            end,
    
            [Roact.Event.MouseButton1Down] = function()
                api.start({  sizeAlpha = 0.8 })
            end,
    
            [Roact.Event.MouseButton1Up] = function()
                api.start({ sizeAlpha = 1 })
            end
        }, {
            Price = Roact.createElement("TextLabel", {
                Text = FormatNumber(params.price) .. "  Wins",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.45),
                Size = UDim2.fromScale(0.9, 0.5),
                FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json"),
                TextColor3 = Color3.fromRGB(255, 255, 255),
                BackgroundTransparency = 1,
                TextScaled = true,
            }, {
                Stroke = Stroke({ thick = 2 }),
            })
        })
    })
end