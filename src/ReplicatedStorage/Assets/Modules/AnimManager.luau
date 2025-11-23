local AnimationController = {}
AnimationController.__index = AnimationController

export type Controller = {
	character: Model,
	animator: Animator,
	tracks: {[string]: AnimationTrack},
	currentLoopingTrack: AnimationTrack?,

	PlayAnimation: (self: Controller, animationName: string, fadeTime: number?) -> (),
	StopAnimation: (self: Controller, animationName: string, fadeTime: number?) -> (),
}

function AnimationController.new(character: Model): Controller?
	local self = setmetatable({}, AnimationController)

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		warn(`AnimManager: No Humanoid found in '{character.Name}'. Cannot create controller.`)
		return nil
	end

	self.animator = humanoid:FindFirstChildOfClass("Animator")
	if not self.animator then
		warn(`AnimManager: No Animator found in '{character.Name}'. Cannot create controller.`)
		return nil
	end

	self.character = character
	self.tracks = {}
	self.currentLoopingTrack = nil
	self:_loadTracks()

	print(`AnimManager: New controller created for '{character.Name}'.`)
	return self
end

function AnimationController:_loadTracks()
	local animationsFolder = self.character:FindFirstChild("Animations")
	if not animationsFolder then
		warn(`AnimManager: No 'Animations' folder found in '{self.character.Name}'.`)
		return
	end
	
	for _, anim in animationsFolder:GetChildren() do
		if not anim:IsA("Animation") then continue end
		local tr = self.animator:LoadAnimation(anim)
		self.tracks[anim.Name] = tr
		print("Loaded", tr)
	end
end

function AnimationController:PlayAnimation(animationName: string, fadeTime: number?)
	local track = self.tracks[animationName]

	if not track then
		self:_loadTracks()
		if not self.tracks[animationName] then
			warn(`AnimManager: Attempted to play unknown animation '{animationName}' on '{self.character.Name}'.`)
			return
		end
	end
	
	if self.currentLoopingTrack then
		--print("Previously playing:", self.currentLoopingTrack, "Now playing:", track)
		if self.currentLoopingTrack.Name == animationName and self.currentLoopingTrack.IsPlaying then return print("Already playing.") end
		self:StopAnimation(self.currentLoopingTrack.Name, fadeTime)
	end
	
	track:Play(fadeTime or 0.35)
	self.currentLoopingTrack = track
	
	--print("Playing", track)
end

function AnimationController:StopAnimation(animationName: string, fadeTime: number?)
	local track = self.tracks[animationName]
	if track and track.IsPlaying then
		track:Stop(fadeTime or 0.3)

		if self.currentLoopingTrack == track then
			self.currentLoopingTrack = nil
		end
	end
end


local AnimManager = {
	new = AnimationController.new
}

return AnimManager