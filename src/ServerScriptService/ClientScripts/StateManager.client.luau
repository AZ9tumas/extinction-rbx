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
local Camera = workspace.CurrentCamera

-- Modules
local AnimManager = require(ReplicatedStorage.Assets.Modules:WaitForChild("AnimManager"))
local swimM = require(script.Parent.Swim)
local PlayerModule = player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")
local ControlModule = require(PlayerModule:WaitForChild("ControlModule"))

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
	MoveVector = Vector2.zero,
}

local function updateMoveDir(actionName, inputState, inputObject)
	local forward = 0
	local backward = 0
	
	if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then
		forward = 1
	end
	
	if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then
		backward = 1
	end
	
	paramsLocal.MoveVector = Vector2.new(0, forward - backward)
end

local function handleRotation(actionName, inputState, inputObject)
	if inputState == Enum.UserInputState.Begin then
		if actionName == "RotateLeft" then
			paramsLocal.AngularVelocity = ROTATION_SPEED
		elseif actionName == "RotateRight" then
			paramsLocal.AngularVelocity = -ROTATION_SPEED
		end
	elseif inputState == Enum.UserInputState.End then
		-- Check if the other key is still held
		if actionName == "RotateLeft" then
			if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then
				paramsLocal.AngularVelocity = -ROTATION_SPEED
			else
				paramsLocal.AngularVelocity = 0
			end
		elseif actionName == "RotateRight" then
			if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then
				paramsLocal.AngularVelocity = ROTATION_SPEED
			else
				paramsLocal.AngularVelocity = 0
			end
		end
	end
end

local function bindAction()
	ContextActionService:BindAction("RotateLeft", handleRotation, true, Enum.KeyCode.A, Enum.KeyCode.Left)
	ContextActionService:BindAction("RotateRight", handleRotation, true, Enum.KeyCode.D, Enum.KeyCode.Right)
	ContextActionService:SetTitle("RotateLeft", "Left")
	ContextActionService:SetTitle("RotateRight", "Right")
	
	ContextActionService:BindAction("MoveForward", updateMoveDir, true, Enum.KeyCode.W, Enum.KeyCode.Up)
	ContextActionService:BindAction("MoveBackward", updateMoveDir, true, Enum.KeyCode.S, Enum.KeyCode.Down)
	ContextActionService:SetTitle("MoveForward", "Forward")
	ContextActionService:SetTitle("MoveBackward", "Backward")
end

bindAction()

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
	if paramsLocal.MoveVector.Magnitude > 0 then
		abc = abc .. (if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then "Sprint" else "Walk")
	else
		abc = abc .. "Idle"
	end
	
	changeState(abc)
end

local function movementUpdate(dt)
	if not character then return end
	if not humanoid then return end
	if not character.HumanoidRootPart then return end
	local hmr: BasePart = character.HumanoidRootPart

	-- update stages
	updateStage()

	-- update rotation
	if swimController.swimming then return end

	paramsLocal.RotationY += paramsLocal.AngularVelocity * dt
	paramsLocal.RotationY = paramsLocal.RotationY % 360
	AlignOrientation.CFrame = CFrame.fromEulerAnglesXYZ(0, math.rad(paramsLocal.RotationY), 0)
	local lookvec = hmr.CFrame.LookVector
	local camlook = Camera.CFrame.LookVector

	if paramsLocal.MoveVector.Y == 1 then lookvec = camlook end

	local moveDir = Vector2.new(
		lookvec.X * paramsLocal.MoveVector.Y,
		lookvec.Z * paramsLocal.MoveVector.Y
	)

	LinearVelocity.PlaneVelocity = moveDir * humanoid.WalkSpeed
end

local function cleanup()
	animController:Destroy()
	swimController:Destroy()
	ControlModule:Disable()
	ContextActionService:UnbindAction("RotateLeft")
	ContextActionService:UnbindAction("RotateRight")
	ContextActionService:UnbindAction("MoveForward")
	ContextActionService:UnbindAction("MoveBackward")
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