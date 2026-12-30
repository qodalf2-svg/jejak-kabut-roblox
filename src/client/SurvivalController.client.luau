local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Remotes"))

local localPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera

local toggleFlashlightEvent = Remotes.GetEvent("ToggleFlashlight")
local reportSprintEvent = Remotes.GetEvent("ReportSprint")
local statsSyncEvent = Remotes.GetEvent("PlayerStatsSync")

local flashlightOn = false
local sprinting = false
local downed = false

local function setSprint(active: boolean)
	if downed then
		active = false
	end
	if sprinting == active then
		return
	end
	sprinting = active
	reportSprintEvent:FireServer(active)
end

local function toggleFlashlight()
	if downed then
		return
	end
	flashlightOn = not flashlightOn
	toggleFlashlightEvent:FireServer(flashlightOn)
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.KeyCode == Enum.KeyCode.LeftShift then
		setSprint(true)
	elseif input.KeyCode == Enum.KeyCode.F then
		toggleFlashlight()
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift then
		setSprint(false)
	end
end)

statsSyncEvent.OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	flashlightOn = payload.flashlightOn == true
	downed = payload.downed == true
	if downed then
		sprinting = false
	end
end)

RunService.RenderStepped:Connect(function(dt)
	if not camera then
		camera = workspace.CurrentCamera
		return
	end
	local targetFov = sprinting and 78 or 70
	camera.FieldOfView = camera.FieldOfView + (targetFov - camera.FieldOfView) * math.min(1, dt * 8)
end)

localPlayer.CharacterAdded:Connect(function()
	sprinting = false
	flashlightOn = false
	downed = false
end)
