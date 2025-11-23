local Model = script.Parent
local Humanoid = Model.Humanoid

local idle = Humanoid.Animation

task.wait(2)
local IdleAnim = Humanoid:LoadAnimation(idle)
IdleAnim.Looped = true
IdleAnim:Play()