local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local TweenService = game:GetService("TweenService")

local Assets = ReplicatedStorage.Assets
local Remotes = Assets.Remotes
local ClientRemote = Remotes.ClientRemote
local Modules = ServerScriptService.Modules

local RemoteHandler = require(Modules.RemoteHandler)
local movementSetup = require(Modules.MovementSetup)

local charObjs: {[number]: movementSetup.CharacterStructure} = {}

game.Players.PlayerAdded:Connect(function(player)
	--player.DevComputerMovementMode = Enum.DevComputerMovementMode.Scriptable
	--player.DevTouchMovementMode = Enum.DevTouchMovementMode.Scriptable
	
	player.CharacterAdded:Connect(function(char)
		local charobj = movementSetup.new(char)
		
		charobj:SetupAlignOrientation()
		charobj:SetupLinearVelocity()
		charobj:InitSwimming()
		
		charObjs[player.UserId] = charobj
	end)
	
	player.CharacterRemoving:Connect(function(char)
		local charobj = charObjs[player.UserId]
		if not charobj then return end
		
		charobj:RemoveAlignOrientation()
		charobj:RemoveLinearVelocity()
		charobj:DeactivateSwimming()
	end)
	
	local Newremote = Instance.new("RemoteEvent")
	Newremote.Name = player.Name.." Remote"
	Newremote.Parent = Remotes
	RemoteHandler:TransferGui(player, "MainGui")
	
	Newremote.OnServerEvent:Connect(function(plr,Event,...)
		if RemoteHandler[Event] then
			print(player.Name.." "..Event, ...)
			RemoteHandler[Event](RemoteHandler, plr, ...)
		end
	end)
end)

ClientRemote.OnServerEvent:Connect(function(player,Event,...)
	print(tostring(Event))
	if RemoteHandler[Event] then
		print(player.Name.." Has Fired the: "..Event, ...)
		RemoteHandler[Event](RemoteHandler, player, Event, ...)
	else
		warn("Wrong Event sent to server")
	end
end)