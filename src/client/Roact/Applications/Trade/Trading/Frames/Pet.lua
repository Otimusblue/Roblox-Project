--[=[
    Owner: JustStop__
	Version: 0.0.1
    Contact owner if any question, concern or feedback
]=]

-- Game Services
local StarterPlayer = game:GetService("StarterPlayer")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.roact)

-- Components
local Components = StarterPlayer.StarterPlayerScripts.Client.Roact.Components
local Text = require(Components.Text)
local Image = require(Components.Image)
local AspectRatio = require(Components.AspectRatio)

-- Controllers
local DataCacheController = Knit.GetController("DataCacheController")
local TradeController = Knit.GetController("TradeController")

-- UI
local UI = DataCacheController:GetFile("Images")
local Colors = DataCacheController:GetFile("Colors")

return function(params: table)
    setmetatable(params, {
        __index = {
            trading = false :: boolean,
            icon = "" :: string,
            name = "" :: string,
            id = 0 :: number,
            order = 0 :: number,
            power = "" :: string,
            bg_color = Color3.fromRGB(255, 255, 255),
            my_side = true :: boolean
        }
    })

    local NameColor = Color3.fromRGB(255, 255, 255)
    if string.find(params.name, "Gold ") then
        NameColor = Colors["Gold"]
    elseif string.find(params.name, "Rainbow") then
        NameColor = Colors["Rainbow"]
    end

    return Roact.createElement("ImageButton", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Image = UI.Inventory_Item_Background,
        ImageColor3 = params.bg_color,
        ScaleType = Enum.ScaleType.Fit,
        LayoutOrder = params.order,

        [Roact.Event.MouseButton1Click] = function()
            if params.my_side then
                if params.trading then
                    TradeController:RemovePet({ id = params.id, name = params.name })
                else
                    TradeController:AddPet({ id = params.id, name = params.name })
                end
            end
        end
    }, {
        AspectRatio = AspectRatio({ ratio = 1 }),
        Equipped = Image({ image = UI.Check, position = UDim2.fromScale(0.5, 0.5), size = UDim2.fromScale(0.5, 0.5), backgroundTransparency = 1, visible = params.trading, index = 11 }),
        Icon = Image({ image = params.icon, position = UDim2.fromScale(0.5, 0.5), size = UDim2.fromScale(0.75, 0.75), backgroundTransparency = 1 }),
        Name = Text({ text = params.name, position = UDim2.fromScale(0.5, 0.125), size = UDim2.fromScale(0.83, 0.264), backgroundTransparency = 1, color = NameColor, stroke = 2, index = 10 }),
        Power = Text({ text = params.power, position = UDim2.fromScale(0.5, 0.855), size = UDim2.fromScale(0.83, 0.264), backgroundTransparency = 1, color = Color3.fromRGB(255, 255, 255), stroke = 2, index = 10 }),
    })
end