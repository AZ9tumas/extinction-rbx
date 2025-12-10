local Players = game:GetService("Players")
local DatastoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local dataModule = { }
local CurrentStore = DatastoreService:GetDataStore("235447")
local Template = require(script.Template)
local PlrData = require(script.PlayerData)
local DoNotSave = {} -- Table to track players who failed to load data

local function DeepCopy(Base)
	local NewCopy = {}
	for i,v in pairs(Base) do
		if type(v) == "table" then
			v = DeepCopy(v)
		end
		NewCopy[i] = v
	end
	return NewCopy
end

local function GetScan(DefData,CurrentData)
	for i,v in pairs(DefData) do 
		if typeof(v) == "table" then
			if CurrentData[i] then
				GetScan(v,CurrentData[i])
			end
			else
			if CurrentData[i] ~= nil then
				DefData[i] = CurrentData[i]
				else
			end
		end
	end
end

local function SecondScan(CurrentData,DefData)
	for i,v in pairs(CurrentData) do
		if typeof(v) == "table" then
			SecondScan(v,DefData[i])
			else
			if DefData[i] == nil then
				DefData[i] = v
			end
		end
	end
end

local function SetData(DefData,CurrentData)
	GetScan(DefData,CurrentData)
	SecondScan(CurrentData,DefData)
	return DefData
end

function dataModule:LoadData(player: Player)
	if PlrData[player.Name] ~= nil then
		warn(player.Name.."'s data was already loaded")
		return PlrData[player.Name]
	end
	
	local playerdata = nil
	local success, _error
	local attempts = 0
	
	repeat
		success, _error = pcall(function()
			playerdata = CurrentStore:GetAsync(player.UserId)
		end)
		attempts += 1
		if not success then task.wait(1) end
	until success or attempts >= 3

	if not success then
		warn("FAILED to get DATA after 3 attempts: " .. tostring(_error))
		DoNotSave[player.UserId] = true -- Mark as unsafe to save
	end
	
	if playerdata == nil then
		playerdata = Template
	end
	
	local Copy = DeepCopy(Template)
	PlrData[player.Name] = SetData(Copy,playerdata)
	playerdata = PlrData[player.Name]
	return playerdata
end

function dataModule:READ(player: Player)
	if PlrData[player.Name] == nil then
		return dataModule:LoadData(player)
	end
	return PlrData[player.Name]
end

function dataModule:SaveData(player: Player)
	if DoNotSave[player.UserId] then
		warn("Data saving prevented for " .. player.Name .. " due to load failure.")
		PlrData[player.Name] = nil
		DoNotSave[player.UserId] = nil
		return
	end

	local playerData = PlrData[player.Name]
	if playerData == nil then
		warn("Players data didnt save")
		return
	end
	
	local success, _error = pcall(function()
		CurrentStore:SetAsync(player.UserId,PlrData[player.Name])
	end)
	PlrData[player.Name] = nil
	
	if not success then
		warn("FAILD TO SAVE")
	end
end

function dataModule:BindToClose()
	if RunService:IsStudio() then return end
	for _, player in ipairs(Players:GetChildren()) do
		dataModule:SaveData(player)
	end
end

return dataModule
