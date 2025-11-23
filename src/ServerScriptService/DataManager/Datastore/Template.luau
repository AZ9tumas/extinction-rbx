local Data = {
	["CoreValues"] = {
		Banned = false,
		Reason = "",
		Fossils = 0,
		SelectedDino = "Koreaceratops"
	},
	
	["PlayerValues"] = {
		PlayerLevel = 1,
		PlayerExp = 0,
	},
	
	["Stats"] = {
		["Dinosaur Kills"] = 0,
	},
	-- DONT USE ANY OTHER PRICE OTHER THEN "Starter Dinosaur" THAT ISNT A NUMBER
	["Dinosaurs"] = {
		["Dryosaurus"] = {
			Owned = true,
			Price = "Free",
			Diet = "Herbivore",
			LifeStyle = "Terrestrial",
			GrowthTime = 10, -- In Minutes
			Health = 65,
			Hunger = 190,
			Thirst = 120,
			Damage = 4,
			Walk = 7,
			Run = 33,
			Age = 1,
			Defense = 0,
			Passive = "",
			Gain = 4 -- per minute
		},
		["Kaprosuchus"] = {
			Owned = true,
			Price = "Free",
			Diet = "Carnivore",
			LifeStyle = "Semi-Aquatic",
			GrowthTime = 20, -- In Minutes
			Health = 65,
			Hunger = 200,
			Thirst = 160,
			Damage = 25,
			Walk = 3,
			Run = 15,
			Age = 1,
			Defense = 20,
			Passive = "",
			Gain = 10 -- per minute
		},
		["Koreaceratops"] = {
			Owned = true,
			Price = "Starter Dinosaur",
			Diet = "Herbivore",
			LifeStyle = "Semi-Aquatic",
			GrowthTime = 6, -- In Minutes
			Health = 50,
			Hunger = 130,
			Thirst = 80,
			Damage = 5,
			Walk = 8,
			Run = 18,
			Age = 1,
			Defense = 0,
			Passive = "Underwater Burrow",
			Gain = 3 -- per minute
		}
	},
	
	["Codes"] = {
		["CODE1"] = false,
		["CODE2"] = false
	}
}

return Data
