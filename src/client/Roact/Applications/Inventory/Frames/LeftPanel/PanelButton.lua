--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local Players = game:GetService("Players")
local StarterPlayer = game:GetService("StarterPlayer")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)
local Sound = require(ReplicatedStorage.Packages.Sound)

-- Store
local Store = require(StarterPlayer.StarterPlayerScripts.Client.Rodux.Store)
local InventoryActions = require(StarterPlayer.StarterPlayerScripts.Client.Rodux.Actions.InventoryActions)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local AspectRatio = require(Components.AspectRatio)
local Image = require(Components.Image)
local Text = require(Components.Text)

-- UI
local DataCacheController = Knit.GetController("DataCacheController")
local UI = DataCacheController:GetFile("Images")

return function(params: table)
    setmetatable(params, { __index = { name = "" :: string }})

    return Roact.createElement("ImageButton", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Image = UI.Blue_Background,
        Size = UDim2.fromScale(1, 1),

        [Roact.Event.MouseButton1Click] = function()
            Sound:PlaySound("UI_Click")
            --SoundController:CreateSound(Players.LocalPlayer.Character, "UI_Click")
            Store:dispatch(InventoryActions.setInventory(params.name))
        end
    }, {
        AspectRatio = AspectRatio({ ratio = 1 }),
        Image = Image({ image = UI[params.name], backgroundTransparency = 1, position = UDim2.fromScale(0.5, 0.5), size = UDim2.fromScale(0.7, 0.7), index = 2 }),
        Text = Text({ text = params.name, backgroundTransparency = 1, position = UDim2.fromScale(0.5, 0.9), size = UDim2.fromScale(1, 0.3), color = Color3.fromRGB(255, 255, 255), stroke = 1.5, index = 3 }),
    })
end