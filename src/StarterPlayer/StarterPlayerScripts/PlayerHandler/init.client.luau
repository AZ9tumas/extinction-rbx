local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local Assets = ReplicatedStorage.Assets
local Remotes = Assets.Remotes
local ClientRemote = Remotes.ClientRemote
local plr = Players.LocalPlayer
--local plrremote = Remotes:WaitForChild(plr.Name.." Remote")
local PlayerModule = require(script.PlayerModule)

local CameraSet = "Scriptable"
local camera = workspace.Camera
ContentProvider:PreloadAsync(workspace.MainMenuParts:GetChildren())
local MainMenuSceneParts = workspace:WaitForChild("MainMenuParts")

camera.CameraType = Enum.CameraType.Scriptable
camera.CFrame = CFrame.new(workspace.MainMenu.Position, 
	workspace.MainMenu.CFrame.LookVector)

ClientRemote.OnClientEvent:Connect(function(Event,...)
	warn(plr.Name.."Has fired the: "..tostring(Event).." Command, Checking Security")
	if PlayerModule[Event] then
		PlayerModule[Event](plr,Event,...)
	else
		warn("Invalid Event!")
	end
end)


--game.Players.PlayerAdded:Connect(function(plr)
--	print(plr.Name)
--	local Menucamera = workspace:WaitForChild("Menucamera")
--	task.wait(1.2)
--	PlayerModule:CameraChange(MenuCamera,CameraSet)
--end)

-- Dynamically go thru scenes
local loadScenes = true

-- Create fade frame
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = plr.PlayerGui
screenGui.IgnoreGuiInset = true
local fadeFrame = Instance.new("Frame")
fadeFrame.Size = UDim2.new(1, 0, 1, 0)
fadeFrame.BackgroundColor3 = Color3.new(0, 0, 0)
fadeFrame.BackgroundTransparency = 1
fadeFrame.Parent = screenGui

local function fadeTransition(fadeIn)
	local targetTransparency = fadeIn and 1 or 0  -- Fade in: to transparent (1), fade out: to black (0)
	local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
	local tween = TweenService:Create(fadeFrame, tweenInfo, {BackgroundTransparency = targetTransparency})
	tween:Play()
	return tween.Completed:Wait()
end

local function startScenePlay()
	local currscene = 0
	local speed = 4.5 -- studs per second

	while loadScenes do
		currscene += 1
		local scenePart : BasePart? = MainMenuSceneParts:FindFirstChild("Scene"..currscene.."Start")
		local scenePartEnd : BasePart? = MainMenuSceneParts:FindFirstChild("Scene"..currscene.."End")
		local aim : BasePart? = MainMenuSceneParts:FindFirstChild("Scene" .. currscene .. "Aim")

		if not scenePart then 
			currscene = 0 
			continue 
		end

		fadeTransition(false)
		local startCframe = CFrame.new(scenePart.Position, aim.Position)
		camera.CFrame = startCframe
		camera.Focus = startCframe * CFrame.new(0, 0, -10)
		
		local value = Instance.new("NumberValue", screenGui)
		value.Value = 0
		local tweenInfo = TweenInfo.new((scenePart.Position - scenePartEnd.Position).Magnitude / speed, Enum.EasingStyle.Linear)
		local tween = TweenService:Create(value, tweenInfo, {Value = 1})
		
		local renderConnection : RBXScriptConnection
		renderConnection = RunService.RenderStepped:Connect(function()
			if not loadScenes then
				renderConnection:Disconnect()
				tween:Pause()
				tween:Destroy()
				return
			end
			camera.CFrame = CFrame.new(scenePart.Position, aim.Position):Lerp(
				CFrame.new(scenePartEnd.Position, aim.Position), value.Value
			)
		end)

		tween:Play()
		fadeTransition(true)
		tween.Completed:Wait()
		renderConnection:Disconnect()
		value:Destroy()
	end
end

local loc = string.split("PlayerGui.MainGui.GuiScript.GuiAssets.Modules.GuiHandler", ".")
local GuiHandlerModule : ModuleScript = plr
for _, v in pairs(loc) do GuiHandlerModule = GuiHandlerModule:WaitForChild(v) end
local bindable : BindableEvent = GuiHandlerModule.CameraChange
GuiHandlerModule = require(GuiHandlerModule)

bindable.Event:Connect(function(propertyName : string, newValue)
	loadScenes = false
	task.wait()
	camera[propertyName] = newValue
	
	if newValue == workspace.MainMenu then
		loadScenes = true
		startScenePlay()
	end
end)

startScenePlay()