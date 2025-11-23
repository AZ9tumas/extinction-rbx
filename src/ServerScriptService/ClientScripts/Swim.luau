-- Services
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- Module Definition
local SwimController = {}
SwimController.__index = SwimController

local CONFIG = {
	TILT_ANGLE = 4,
	VERTICAL_SPEED = 1,
	UPDATE_NAME = "CustomSwimUpdate"
}

-- Pre-configured RaycastParams for water detection
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = {workspace.Terrain}

function SwimController.new(char: Model)
	local self = setmetatable({}, SwimController)

	self.char = char
	self.Humanoid = char:WaitForChild("Humanoid")
	self.HumanoidRootPart = char:WaitForChild("HumanoidRootPart")

	-- These are assumed to be pre-existing on the character model
	self.AlignOrientation = self.HumanoidRootPart:WaitForChild("AlignOrientation")
	self.LinearVelocity = self.HumanoidRootPart:WaitForChild("LinearVelocity")

	self.swimming = false
	self.currentYAngle = math.rad(self.HumanoidRootPart.Orientation.Y)

	return self
end

function SwimController:SwimUpdate(dt: number)
	local camera = workspace.CurrentCamera
	if not camera then return end

	local moveDirection = self.Humanoid.MoveDirection
	local finalvel = Vector3.zero
	local finalrot = camera.CFrame.LookVector
	
	local verticalInpt = 0
	if UserInputService:IsKeyDown(Enum.KeyCode.E) then
		verticalInpt = 1
	elseif UserInputService:IsKeyDown(Enum.KeyCode.Q) then
		verticalInpt = -1
	end

	if moveDirection.Magnitude > 0.01 then
		-- velocity
		finalvel = self.Humanoid.MoveDirection
		finalvel = Vector3.new(finalvel.X, verticalInpt * CONFIG.VERTICAL_SPEED, finalvel.Z).Unit
		
		-- orientation
		local turnSpeed = self.AlignOrientation.MaxAngularVelocity
		finalrot = Vector3.new(self.Humanoid.MoveDirection.X, verticalInpt * CONFIG.TILT_ANGLE / turnSpeed, self.Humanoid.MoveDirection.Z).Unit
		self.AlignOrientation.CFrame = CFrame.lookAt(Vector3.zero, finalrot)
	end

	local targetVelocity = finalvel * self.Humanoid.WalkSpeed
	self.LinearVelocity.VectorVelocity = targetVelocity
end

function SwimController:initSwim()
	if self.swimming then return end
	self.swimming = true

	self.AlignOrientation.Enabled = true
	self.LinearVelocity.Enabled = true

	-- Use BindToRenderStep for higher priority execution, as requested
	RunService:BindToRenderStep(CONFIG.UPDATE_NAME, Enum.RenderPriority.Character.Value + 1, function(dt)
		self:SwimUpdate(dt)
	end)
end


function SwimController:Destroy()
	if not self.swimming then return end
	self.swimming = false

	-- Unbind the function from RenderStep using the same name
	RunService:UnbindFromRenderStep(CONFIG.UPDATE_NAME)

	self.AlignOrientation.Enabled = false
	self.LinearVelocity.Enabled = false
	self.LinearVelocity.VectorVelocity = Vector3.zero -- Reset velocity on exit
end


return SwimController