local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NumberWithComma = require(ReplicatedStorage.Shared.Helpers.Numbers.NumberWithComma)

return table.freeze({
	Description = "Get a chance to win these exclusive pets!",

	Pets = {
		{ Name = "Lirili", Chance = 50, Icon = "Lirili", Text = `x{NumberWithComma(500)} Power`, Order = 1 },
		{
			Name = "Udindindun",
			Chance = 35,
			Icon = "Udindindun",
			Text = `x{NumberWithComma(4500)} Power`,
			Order = 2,
		},
		{
			Name = "Patapim",
			Chance = 12,
			Icon = "Patapim",
			Text = `x{NumberWithComma(15000)} Power`,
			Order = 3,
		},
		{
			Name = "Tralalero",
			Chance = 3,
			Icon = "Tralalero",
			Text = `x{NumberWithComma(650000)} Power`,
			Order = 4,
		},
		{
			Name = "Tung Tung Sahur",
			Chance = 1,
			Icon = "Tung Tung Sahur",
			Text = `x{NumberWithComma(2500000)} Power`,
			Order = 5,
		},
	},
})
