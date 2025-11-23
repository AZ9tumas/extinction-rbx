local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")

local Assets = ReplicatedStorage:WaitForChild("Assets")
local Remotes = Assets:WaitForChild("Remotes")
local ClientRemote = Remotes:WaitForChild("ClientRemote")

local ServerAssets = ServerStorage:WaitForChild("Assets")
local ClientScripts = ServerScriptService:WaitForChild("ClientScripts")
local Dinosaurs = ServerStorage:WaitForChild("Dinosaurs")
local PlayerFolder = ReplicatedStorage:WaitForChild("PlayerFolder")

local module = {}

local STAT_MAP = {
	Walk = "Speed",
	Run = "Sprint",
}

local function _createAndSyncStats(dinosaurData)
	local statsFolder = ServerAssets.StatsFolder:Clone()

	for _, sourceStat in ipairs(dinosaurData:GetChildren()) do
		local sourceName = sourceStat.Name
		local targetName = STAT_MAP[sourceName] or sourceName
		local targetStat = statsFolder:FindFirstChild(targetName)

		if targetStat then
			targetStat.Value = sourceStat.Value
			sourceStat.Changed:Connect(function(newValue)
				targetStat.Value = newValue
			end)
		end
	end

	return statsFolder
end

local function _getDinosaurModel(dinosaurName, region, gender)
	local dinoFolder = Dinosaurs:FindFirstChild(dinosaurName)
	if not dinoFolder then return nil end

	local regionFolder = dinoFolder:FindFirstChild(region)
	if not regionFolder then return nil end

	local model = regionFolder:FindFirstChild(gender)
	if not model then return nil end

	return model:Clone()
end

function module:CameraChange(player)
	ClientRemote:FireClient(player, "CameraChange")
end

function module:TransferGui(player, guiName)
	local guiAsset = ServerAssets:FindFirstChild(guiName)
	if not guiAsset then
		warn(`Attempted to transfer non-existent GUI: {guiName}`)
		return
	end

	local newGui = guiAsset:Clone()
	newGui.Parent = player.PlayerGui
end

function module:SpawnCharacter(player, dinosaurName, region, gender)
	local playerInstanceFolder = PlayerFolder:FindFirstChild(player.Name .. " Folder")
	if not playerInstanceFolder then return end

	local playerDinoData = playerInstanceFolder.Dinosaurs:FindFirstChild(dinosaurName)
	if not playerDinoData then return end

	local newModel: Model = _getDinosaurModel(dinosaurName, region, gender)
	if not newModel then
		warn(`Failed to spawn dinosaur model for {player.Name}: {dinosaurName}, {region}, {gender}`)
		return
	end

	local statsFolder = _createAndSyncStats(playerDinoData)
	statsFolder.Parent = newModel

	playerInstanceFolder.CoreValues.SelectedDino.Value = dinosaurName

	newModel.Name = player.Name
	newModel.Parent = workspace
	player.Character = newModel
	newModel:PivotTo(workspace.SpawnPoints.CFrame)
	
	local charModules = ClientScripts
	charModules:Clone().Parent = newModel

	self:CameraChange(player)
end

function module:GotoMenu(player)
	local character = player.Character
	if character then
		character:Destroy()
	end
end

return module
