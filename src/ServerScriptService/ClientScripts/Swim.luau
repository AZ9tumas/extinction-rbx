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

	self.connections = {}
	self.swimming = false

	-- function that was initialized in state manager.
	self._mechaniceUpdate = nil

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

	-- no flying
	local rayOrigin = self.HumanoidRootPart.Position
	local rayDirection = Vector3.new(0, -100, 0)
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Include
	rayParams.FilterDescendantsInstances = {workspace.Terrain}

	local result: RaycastResult? = workspace:Raycast(rayOrigin, rayDirection, rayParams)
	if result and result.Material == Enum.Material.Water then
		local dist = (rayOrigin - result.Position).Magnitude
		local halfsize = (self.HumanoidRootPart.Size.Y / 2)

		if dist >= halfsize and dist <= halfsize * 2 then
			verticalInpt = math.min(0, verticalInpt)
		elseif dist > halfsize * 2 then
			print("disable swimming")
			self.swimming = false
			self:Destroy()
			
			self.LinearVelocity.VectorVelocity = Vector3.zero
			self.LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
			self.LinearVelocity.PlaneVelocity = Vector2.zero

			return
		end
	end

	if moveDirection.Magnitude > 0.01 then
		-- velocity
		-- Use the character's current facing direction (LookVector) for movement
		local charLook = self.HumanoidRootPart.CFrame.LookVector
		
		-- We want to move in the direction the character is facing
		-- Humanoid.MoveDirection is usually camera-relative, so we ignore it for direction
		-- and instead construct a velocity vector based on the character's forward vector.
		
		finalvel = charLook
		finalvel = Vector3.new(finalvel.X, verticalInpt * CONFIG.VERTICAL_SPEED, finalvel.Z).Unit
		
		-- orientation: Face the direction of movement (which is now just the character's look vector)
		local turnSpeed = self.AlignOrientation.MaxAngularVelocity
		
		-- Calculate target look direction based on movement
		local targetLook = Vector3.new(finalvel.X, verticalInpt * CONFIG.TILT_ANGLE / turnSpeed, finalvel.Z).Unit
		
		self.AlignOrientation.CFrame = CFrame.lookAt(Vector3.zero, targetLook)
	else
		local currentLook = self.AlignOrientation.CFrame.LookVector
		local flatLook = Vector3.new(currentLook.X, 0, currentLook.Z)
		if flatLook.Magnitude > 0.01 then
			self.AlignOrientation.CFrame = CFrame.lookAt(Vector3.zero, flatLook)
		end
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
		(self.LinearVelocity :: LinearVelocity).PlaneVelocity = Vector2.zero
		self.LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
		self.LinearVelocity.VectorVelocity = Vector3.zero

		self:SwimUpdate(dt)
	end)

	self.swimming = true
end

function SwimController:Destroy()
	if not self.swimming then return end
	self.swimming = false

	RunService:UnbindFromRenderStep(CONFIG.UPDATE_NAME)

	--self.AlignOrientation.Enabled = false
	--self.LinearVelocity.Enabled = false
	self.LinearVelocity.VectorVelocity = Vector3.zero
	self.swimming = false

	if self._mechaniceUpdate then self._mechaniceUpdate() end
end


return SwimController