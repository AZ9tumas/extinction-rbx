-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")

-- Constants
local NORMAL_WALK_SPEED = 6
local SPRINT_SPEED = 19
local ROTATION_SPEED = 150 -- Degrees per second

-- Character Components
local character = script.Parent.Parent
local player = Players:GetPlayerFromCharacter(character)
local humanoid: Humanoid = character:WaitForChild("Humanoid")
local AlignOrientation: AlignOrientation = character.HumanoidRootPart:WaitForChild("AlignOrientation")
local LinearVelocity: LinearVelocity = character.HumanoidRootPart:WaitForChild("LinearVelocity")

-- Modules
local AnimManager = require(ReplicatedStorage.Assets.Modules:WaitForChild("AnimManager"))
local swimM = require(script.Parent.Swim)
local PlayerModule = player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")
local ControlModule = PlayerModule:WaitForChild("ControlModule")

-- init
local swimController = swimM.new(character)
local animController = AnimManager.new(character)
humanoid.WalkSpeed = 6.85

-- State Management
local currentState = ""
local stateStack : {[number]: string} = {}
local paramsLocal = {
	RotationY = 0,
	AngularVelocity = 0,
}

local function handleRotation(actionName, inputState, inputObject)
	if inputState == Enum.UserInputState.Begin then
		if actionName == "RotateLeft" then
			paramsLocal.AngularVelocity = ROTATION_SPEED
		elseif actionName == "RotateRight" then
			paramsLocal.AngularVelocity = -ROTATION_SPEED
		end
	elseif inputState == Enum.UserInputState.End then
		paramsLocal.AngularVelocity = 0
	end
end

ContextActionService:BindAction("RotateLeft", handleRotation, true, Enum.KeyCode.A, Enum.KeyCode.Left)
ContextActionService:BindAction("RotateRight", handleRotation, true, Enum.KeyCode.D, Enum.KeyCode.Right)
ContextActionService:SetTitle("RotateLeft", "Left")
ContextActionService:SetTitle("RotateRight", "Right")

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

local function movementUpdate(dt)
	-- stage update
	updateStage()

	-- update rotation
	if swimController.swimming then return end

	paramsLocal.RotationY += paramsLocal.AngularVelocity * dt
	paramsLocal.RotationY = paramsLocal.RotationY % 360
	AlignOrientation.CFrame = CFrame.fromEulerAnglesXYZ(0, math.rad(paramsLocal.RotationY), 0)

	LinearVelocity.VectorVelocity = ControlModule:GetMoveVector() * humanoid.WalkSpeed
end

local function cleanup()
	animController:Destroy()
	swimController:Destroy()
	ControlModule:Disable()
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

player.CharacterRemoving:Connect(cleanup)
humanoid.Died:Connect(cleanup)

humanoid.Swimming:Connect(function(speed)
	swimController:initSwim()
end)

RunService:BindToRenderStep("MovementUpdate", Enum.RenderPriority.Character.Value + 1, movementUpdate)
changeState("Idle")