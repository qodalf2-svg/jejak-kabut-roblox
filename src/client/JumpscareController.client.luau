local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Remotes"))

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")
local jumpscareEvent = Remotes.GetEvent("JumpscareEvent")

local gui = Instance.new("ScreenGui")
gui.Name = "JumpscareOverlay"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.Parent = playerGui

local flashFrame = Instance.new("Frame")
flashFrame.Size = UDim2.fromScale(1, 1)
flashFrame.BackgroundColor3 = Color3.fromRGB(160, 12, 16)
flashFrame.BackgroundTransparency = 1
flashFrame.Visible = false
flashFrame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.fromScale(1, 0.2)
title.Position = UDim2.fromScale(0, 0.4)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255, 240, 240)
title.Font = Enum.Font.GothamBlack
title.TextScaled = true
title.Text = ""
title.Parent = flashFrame

jumpscareEvent.OnClientEvent:Connect(function(payload)
	local entityName = typeof(payload) == "table" and tostring(payload.entityName or "KI LINGSIR") or "KI LINGSIR"
	title.Text = string.upper(entityName)
	flashFrame.Visible = true
	flashFrame.BackgroundTransparency = 0.15

	local camera = workspace.CurrentCamera
	local baseCFrame = camera and camera.CFrame
	local elapsed = 0
	local conn: RBXScriptConnection
	conn = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		if camera and baseCFrame then
			local shake = CFrame.new(
				(math.random() - 0.5) * 0.9,
				(math.random() - 0.5) * 0.9,
				0
			)
			camera.CFrame = baseCFrame * shake
		end
		if elapsed >= 0.75 then
			conn:Disconnect()
			flashFrame.Visible = false
			flashFrame.BackgroundTransparency = 1
		end
	end)
end)
