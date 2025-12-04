-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

-- Modules
local AnimManager = require(ReplicatedStorage.Assets.Modules:WaitForChild("AnimManager"))
local swimM = require(script.Parent.Swim)

-- Constants
local NORMAL_WALK_SPEED = 6
local SPRINT_SPEED = 19

-- Character Components
local character = script.Parent.Parent
local player = Players:GetPlayerFromCharacter(character)
local humanoid: Humanoid = character:WaitForChild("Humanoid")
local animController = AnimManager.new(character)
humanoid.WalkSpeed = 6.85

-- init
local swimController = swimM.new(character)

-- State Management
local currentState = ""
local stateStack : {[number]: string} = {}
local paramsLocal = {
	
}

-- FINITE STATE MACHINE (FSM)
local States = {
	Idle = {
		OnEnter = function()
			humanoid.WalkSpeed = NORMAL_WALK_SPEED
			animController:PlayAnimation("Idle", 0.25)
		end,
	},

	Walk = {
		OnEnter = function()
			humanoid.WalkSpeed = NORMAL_WALK_SPEED
			animController:PlayAnimation("Walk", 0.3)
		end,
	},

	Sprint = {
		OnEnter = function()
			humanoid.WalkSpeed = SPRINT_SPEED
			animController:PlayAnimation("Run", 0.25)
		end,
		
		--CanTransitionFrom = {"Walk"}
	},
	
	SwimIdle = {
		OnEnter = function()
			animController:PlayAnimation("SwimIdle")
		end,	
	},
	
	SwimSprint = {
		OnEnter = function()
			animController:PlayAnimation("SwimSprint")
			humanoid.WalkSpeed = SPRINT_SPEED
		end,
		
		--CanTransitionFrom = {"SwimWalk"}
	},

	SwimWalk = {
		OnEnter = function()
			animController:PlayAnimation("Swim")
			humanoid.WalkSpeed = NORMAL_WALK_SPEED
		end,	
	},

	Attack = {
		OnEnter = function()
			
		end,
		
		CanTransitionFrom = {"Idle", "Walking"}, -- transition rule:
	},
}

local function changeState(newStateName: string)
	if newStateName == currentState or not States[newStateName] then
		return
	end

	local newStateInfo = States[newStateName]
	if newStateInfo.CanTransitionFrom and not table.find(newStateInfo.CanTransitionFrom, currentState) then
		return
	end
	
	--table.insert(stateStack, newStateName)
	currentState = newStateName
	States[newStateName].OnEnter()
end

local function updateStage()
	local abc = if swimController.swimming then "Swim" else ""
	if humanoid.MoveDirection.Magnitude > 0 then
		abc = abc .. (if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then "Sprint" else "Walk")
	else
		abc = abc .. "Idle"
	end
	
	changeState(abc)
end

swimController._mechaniceUpdate = updateStage

UserInputService.InputBegan:Connect(function(input, isTyping)
	if isTyping then return end

	updateStage()
end)

UserInputService.InputEnded:Connect(function(input, isTyping)
	if isTyping then return end

	updateStage()
end)

humanoid.Died:Connect(function()
	swimController:Destroy()
end)

humanoid.Swimming:Connect(function(speed)
	swimController:initSwim()
end)

RunService.RenderStepped:Connect(function()
	updateStage()
end)

changeState("Idle")