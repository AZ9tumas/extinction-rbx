local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Player = Players.LocalPlayer

local Assets = ReplicatedStorage.Assets
local Remotes = Assets.Remotes
local ClientRemote = Remotes.ClientRemote

local Camera = workspace.Camera

local module = {}

function module:CameraChange(Player,Event)
	Camera.CameraSubject = workspace:WaitForChild(Players.LocalPlayer.Name).PrimaryPart
	Camera.CameraType = Enum.CameraType.Custom
	Camera.CameraSubject = workspace:WaitForChild(Players.LocalPlayer.Name).PrimaryPart
	print("Ending scene play...")
end


return module
