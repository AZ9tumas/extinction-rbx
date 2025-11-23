local Spring = {}
Spring.__index = Spring

function Spring.new(stiffness: number, damping: number)
	local self = setmetatable({}, Spring)

	self.Target = 0
	self.Position = 0
	self.Velocity = 0

	self.Stiffness = stiffness or 100
	self.Damping = damping or 10

	return self
end

function Spring:Update(deltaTime: number): number
	-- Calculate the spring force (F = -kx)
	local force = self.Stiffness * (self.Target - self.Position)

	-- Calculate the damping force (F = -bv)
	local dampingForce = self.Damping * self.Velocity

	-- Calculate acceleration (a = F/m, assuming mass m=1)
	local acceleration = force - dampingForce

	-- Update velocity (v = v + a*t)
	self.Velocity += acceleration * deltaTime

	-- Update position (p = p + v*t)
	self.Position += self.Velocity * deltaTime

	return self.Position
end

return Spring