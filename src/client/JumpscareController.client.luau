local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "JumpscareOverlay"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.None
gui.DisplayOrder = 4
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local edges = {}
local function addEdge(x: number, y: number, width: number, height: number, rotation: number)
	local edge = Instance.new("Frame")
	edge.Name = "Vignette"
	edge.BorderSizePixel = 0
	edge.BackgroundColor3 = Color3.fromRGB(91, 7, 15)
	edge.BackgroundTransparency = 1
	edge.Position = UDim2.fromScale(x, y)
	edge.Size = UDim2.fromScale(width, height)
	edge.Parent = gui

	local gradient = Instance.new("UIGradient")
	gradient.Rotation = rotation
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.44, 0.73),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Parent = edge
	table.insert(edges, edge)
end

addEdge(0, 0, 0.26, 1, 0)
addEdge(0.74, 0, 0.26, 1, 180)
addEdge(0, 0, 1, 0.34, 90)
addEdge(0, 0.66, 1, 0.34, 270)

local shadow = Instance.new("Frame")
shadow.Name = "Shadow"
shadow.BorderSizePixel = 0
shadow.Size = UDim2.fromScale(1, 1)
shadow.BackgroundColor3 = Color3.fromRGB(10, 5, 8)
shadow.Visible = false
shadow.Parent = gui

local title = Instance.new("TextLabel")
title.AnchorPoint = Vector2.new(0.5, 0.5)
title.Position = UDim2.fromScale(0.5, 0.5)
title.Size = UDim2.fromScale(0.7, 0.16)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(239, 224, 201)
title.Font = Enum.Font.Antique
title.TextScaled = true
title.Parent = shadow

local beforeCamera = "JejakKabutRestoreCamera"
local afterCamera = "JejakKabutPanic"
local lastCamera: Camera? = nil
local original: CFrame? = nil
local shifted: CFrame? = nil
local running = false
local elapsed = 0
local strength = 0
local panic = 0
local threat = 0
local downed = false

local function restoreCamera()
	if lastCamera and lastCamera.CFrame == shifted and original then
		lastCamera.CFrame = original
	end
	lastCamera = nil
end

local function stopEffect()
	RunService:UnbindFromRenderStep(beforeCamera)
	RunService:UnbindFromRenderStep(afterCamera)
	restoreCamera()
	running = false
	strength = 0
	shadow.Visible = false
	for _, edge in ipairs(edges) do
		edge.BackgroundTransparency = 1
	end
end

local function render(dt: number)
	local reduced = GuiService.ReducedMotionEnabled or UserInputService.VREnabled
	local target = downed and 0.34 or threat
	panic += (target - panic) * math.min(1, dt * 5)
	elapsed += dt
	local burst = strength * math.max(0, 1 - elapsed / 0.82)
	if burst <= 0 then
		strength = 0
	end
	local pulse = reduced and 0 or math.sin(os.clock() * 9) * 0.09
	local opacity = math.min(0.92, panic * (1 + pulse) + burst)
	for _, edge in ipairs(edges) do
		edge.BackgroundTransparency = 1 - opacity
	end

	shadow.Visible = burst > 0
	if shadow.Visible then
		shadow.BackgroundTransparency = 1 - burst * (reduced and 0.45 or 0.89)
		title.TextTransparency = 1 - math.min(1, burst * 2)
		local scale = reduced and 1 or 1 + burst * 0.32
		title.Size = UDim2.fromScale(0.7 * scale, 0.16 * scale)
		local camera = workspace.CurrentCamera
		if not reduced and camera and camera.CameraType ~= Enum.CameraType.Scriptable then
			local angle = math.rad(2.2) * burst ^ 2
			original = camera.CFrame
			camera.CFrame *= CFrame.Angles(math.sin(elapsed * 51) * angle, math.sin(elapsed * 38) * angle, 0)
			shifted = camera.CFrame
			lastCamera = camera
		end
	elseif target == 0 and panic < 0.005 then
		stopEffect()
	end
end

local function updateEffect()
	if not running and (downed or threat > 0 or strength > 0) then
		running = true
		RunService:BindToRenderStep(beforeCamera, Enum.RenderPriority.Camera.Value - 1, restoreCamera)
		RunService:BindToRenderStep(afterCamera, Enum.RenderPriority.Camera.Value + 1, render)
	end
end

Remotes.GetEvent("JumpscareEvent").OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	title.Text = string.upper(tostring(payload.entityName or Config.Entity.Name))
	strength = math.clamp(tonumber(payload.intensity) or 1, 0, 1)
	elapsed = 0
	updateEffect()
end)

Remotes.GetEvent("EntityEvent").OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	if payload.state == "Hunting" then
		threat = payload.targetUserId == player.UserId and 0.6 or 0.26
	elseif payload.state == "WhisperPhase" then
		threat = 0.18
	else
		threat = 0
	end
	updateEffect()
end)

Remotes.GetEvent("PlayerStatsSync").OnClientEvent:Connect(function(payload)
	if typeof(payload) == "table" and downed ~= payload.downed then
		downed = payload.downed == true
		updateEffect()
	end
end)

Remotes.GetEvent("ChapterStateChanged").OnClientEvent:Connect(function(payload)
	if typeof(payload) == "table" and payload.act == "SarRadioCliffhanger" then
		threat = 0
	end
end)

player.CharacterAdded:Connect(function()
	downed = false
	strength = 0
	panic = 0
	stopEffect()
	updateEffect()
end)

script.Destroying:Connect(function()
	stopEffect()
	gui:Destroy()
end)
