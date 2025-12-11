local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")

local Assets = ServerStorage:WaitForChild("Assets")

local module = {}
module.__index = module

export type CharacterStructure = {
	HumanoidRootPart: BasePart,
	Humanoid: Humanoid,
	AlignOrientation: AlignOrientation?,
	LinearVelocity: LinearVelocity?,
	_swimmingConnection: RBXScriptConnection?,
	_stateChangedConnection: RBXScriptConnection?,
	_connections: {RBXScriptConnection}?,
}

function module.new(char)
	local self = setmetatable({}, module)
	
	self.Character = char
	self.HumanoidRootPart = char:WaitForChild("HumanoidRootPart")
	self.Humanoid = char:WaitForChild("Humanoid")
	self.AlignOrientation = nil
	self.LinearVelocity = nil
	
	self._connections = {}
	
	return self
end

function module:SetupAlignOrientation(): AlignOrientation
	
	local att = Instance.new("Attachment", self.HumanoidRootPart)
	att.Name = "AlienOrientationAttachment"
	
	local a = Assets:FindFirstChild("AlignOrientation"):Clone()
	a.Parent = self.HumanoidRootPart
	a.Attachment0 = att
	--a.Enabled = false
	print("Setup")
	
	self.AlignOrientation = a
	
	return a
end

function module:RemoveAlignOrientation()
	if self.AlignOrientation then
		self.AlignOrientation:Destroy()
		self.AlignOrientation = nil		
	end
	
	print("Removed AlignOrientation")
end

function module:SetupLinearVelocity()
	local att = Instance.new("Attachment", self.HumanoidRootPart)
	att.Name = "LinearVelocityAttachment"
	--att.CFrame = CFrame.new(self.HumanoidRootPart.Position, self.HumanoidRootPart.CFrame.LookVector)

	local v: LinearVelocity = Assets:FindFirstChild("LinearVelocity"):Clone()
	v.Attachment0 = att
	v.Parent = self.HumanoidRootPart
	v.PlaneVelocity = Vector2.zero
	--v.Enabled = false
	
	self.LinearVelocity = v
	
	return v
end

function module:RemoveLinearVelocity()
	if self.LinearVelocity then
		self.LinearVelocity:Destroy()
		self.LinearVelocity = nil
	end
end

function module:InitSwimming()
	
	local hum = self.Humanoid
	local hmr = self.HumanoidRootPart
	local a = self.AlignOrientation
	print("Initialized Swimming")
	
	self._connections["Swimming"] = hum.Swimming:Connect(function()
		a.Enabled = true
		self.LinearVelocity.Enabled = true
		
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = {workspace.Terrain}

		self.LinearVelocity.PlaneVelocity = Vector2.zero
		self.LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
		self.LinearVelocity.VectorVelocity = Vector3.zero
		
		local down = workspace:Raycast(hmr.Position, Vector3.new(0, -200, 0), params)
		local up = workspace:Raycast(hmr.Position, Vector3.new(0, 200, 0), params)
		
	end)

	self._connections["SurfaceLoop"] = RunService.Heartbeat:Connect(function()
		if self.LinearVelocity and self.LinearVelocity.Enabled then
            if hum:GetState() ~= Enum.HumanoidStateType.Swimming then
				local rayOrigin = hmr.Position
				local rayDirection = Vector3.new(0, -100, 0)
				local rayParams = RaycastParams.new()
				rayParams.FilterType = Enum.RaycastFilterType.Include
				rayParams.FilterDescendantsInstances = {workspace.Terrain}

				local halfsize = (hmr.Size.Y / 2)

				local result: RaycastResult? = workspace:Raycast(rayOrigin, rayDirection, rayParams)
				
				if result and result.Material == Enum.Material.Water and (result.Position - rayOrigin).Magnitude > halfsize * 2 then
					--a.Enabled = false
					--self.LinearVelocity.Enabled = false

					-- stop swimming
					self.LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
					self.LinearVelocity.PlaneVelocity = Vector2.zero
				end
            end
        end
	end)
end

function module:DeactivateSwimming()
	for connName, conn: RBXScriptConnection in pairs(self._connections) do
		conn:Disconnect()
	end
end

return module
