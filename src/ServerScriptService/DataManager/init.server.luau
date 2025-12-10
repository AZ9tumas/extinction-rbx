local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerInfo = ReplicatedStorage.PlayerFolder

local DataStore = require(script.Datastore)
local Template = require(script.Datastore.Template)

local function DeepCopy(Table)
	local NewCopy = {}
	for i,v in pairs(Table) do
		if type(v) == "table" then
			v = DeepCopy(v)
		end
		NewCopy[i] = v
	end
	return NewCopy
end

local function playerAdded(player: Player)
	print("Player Added, Data loading")
	local playerData = DataStore:LoadData(player)
	
	if not playerData then
		warn("Failed to load data for " .. player.Name .. ", using default.")
		playerData = DeepCopy(Template)
	end

	print("Player data:", playerData)
	
	local PlayerFolder = Instance.new("Folder")
	PlayerFolder.Name = player.Name.." Folder"
	PlayerFolder.Parent = PlayerInfo
	
	local DinosaurValues = playerData["Dinosaurs"]
	local DinosaurFolder = Instance.new("Folder")
	DinosaurFolder.Name = "Dinosaurs"
	DinosaurFolder.Parent = PlayerFolder

	for i,v in pairs(DinosaurValues) do
		local NewInstance = Instance.new("Folder")
		NewInstance.Name = i
		NewInstance.Parent = DinosaurFolder

		for e,r in pairs(DinosaurValues[i]) do
			local NewValue = Instance.new("StringValue")
			NewValue.Name = e
			NewValue.Value = tostring(r)
			NewValue.Parent = NewInstance

			NewValue.Changed:Connect(function()
				DinosaurValues[i][e] = NewValue.Value
				print(DinosaurValues[i][e])
			end)
		end
	end
	
	for i,v in pairs(playerData) do
		if i ~= "Dinosaurs" then
			local NewFolder = Instance.new("Folder")
			NewFolder.Name = i
			NewFolder.Parent = PlayerFolder
			
			for e,r in pairs(playerData[NewFolder.Name]) do
				if typeof(r) == "boolean" then
					local NewValue = Instance.new("BoolValue")
					NewValue.Value = r
					NewValue.Name = e
					NewValue.Parent = NewFolder
					
					NewValue.Changed:Connect(function()
						playerData[i][e] = NewValue.Value
					end)
					
					elseif typeof(r) == "number" then
					local NewValue = Instance.new("NumberValue")
					NewValue.Value = r
					NewValue.Name = e
					NewValue.Parent = NewFolder
					
					if NewValue.Name == "PlayerLevel" then
						local MaxExp = Instance.new("NumberValue")
						MaxExp.Name = "MaxExp"
						MaxExp.Value = NewValue.Value * 50 + 100
						MaxExp.Parent = NewValue
					end
					
					NewValue.Changed:Connect(function()
						if NewValue.Name == "PlayerExp" then
							local MaxExp = NewFolder["PlayerLevel"]["MaxExp"]
							
							if NewValue.Value >= MaxExp.Value then
								local NewExp = NewValue.Value - tonumber(MaxExp.Value)
								NewFolder["PlayerLevel"].Value += tonumber(1)
								NewValue.Value = tonumber(NewExp)
								MaxExp.Value = NewFolder["PlayerLevel"].Value * 50 + 100
								
							end
						end
						
						playerData[i][e] = NewValue.Value
						print(e.." was changed to "..NewValue.Value)
					end)
					elseif typeof(r) == "string" then
					local NewValue = Instance.new("StringValue")
					NewValue.Value = r
					NewValue.Name = e
					NewValue.Parent = NewFolder
					
					NewValue.Changed:Connect(function()
						playerData[i][e] = NewValue.Value
						print(e.." was changed to "..NewValue.Value)
					end)
				end
			end
		end
	end
	print("Data Loaded")
end

local function playerRemoving(player:Player)
	DataStore:SaveData(player)
end

Players.PlayerAdded:Connect(playerAdded)
Players.PlayerRemoving:Connect(playerRemoving)
game:BindToClose(function()
	DataStore:BindToClose()
end)

