local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Remotes"))

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local statsSyncEvent = Remotes.GetEvent("PlayerStatsSync")
local chapterEvent = Remotes.GetEvent("ChapterStateChanged")
local tabooEvent = Remotes.GetEvent("TabooWarning")
local dialogueEvent = Remotes.GetEvent("DialogueEvent")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "JejakKabutHUD"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local objectiveLabel = Instance.new("TextLabel")
objectiveLabel.Name = "ObjectiveLabel"
objectiveLabel.Size = UDim2.new(0, 440, 0, 36)
objectiveLabel.Position = UDim2.new(0.5, -220, 0, 16)
objectiveLabel.BackgroundColor3 = Color3.fromRGB(14, 16, 20)
objectiveLabel.BackgroundTransparency = 0.3
objectiveLabel.TextColor3 = Color3.fromRGB(235, 240, 245)
objectiveLabel.Font = Enum.Font.GothamMedium
objectiveLabel.TextSize = 16
objectiveLabel.Text = "Memuat Chapter 1..."
objectiveLabel.Parent = screenGui

local statsLabel = Instance.new("TextLabel")
statsLabel.Name = "StatsLabel"
statsLabel.Size = UDim2.new(0, 320, 0, 52)
statsLabel.Position = UDim2.new(0, 16, 1, -68)
statsLabel.BackgroundColor3 = Color3.fromRGB(14, 16, 20)
statsLabel.BackgroundTransparency = 0.35
statsLabel.TextColor3 = Color3.fromRGB(220, 230, 235)
statsLabel.Font = Enum.Font.Gotham
statsLabel.TextSize = 14
statsLabel.TextXAlignment = Enum.TextXAlignment.Left
statsLabel.Text = "Stamina: 100% | Baterai: 100% | Kutukan: 0%"
statsLabel.Parent = screenGui

local warningLabel = Instance.new("TextLabel")
warningLabel.Name = "WarningLabel"
warningLabel.Size = UDim2.new(0, 520, 0, 34)
warningLabel.Position = UDim2.new(0.5, -260, 0, 62)
warningLabel.BackgroundColor3 = Color3.fromRGB(115, 22, 26)
warningLabel.BackgroundTransparency = 0.25
warningLabel.TextColor3 = Color3.fromRGB(255, 230, 230)
warningLabel.Font = Enum.Font.GothamBold
warningLabel.TextSize = 15
warningLabel.Visible = false
warningLabel.Parent = screenGui

local subtitleLabel = Instance.new("TextLabel")
subtitleLabel.Name = "SubtitleLabel"
subtitleLabel.Size = UDim2.new(0.7, 0, 0, 56)
subtitleLabel.Position = UDim2.new(0.15, 0, 1, -135)
subtitleLabel.BackgroundColor3 = Color3.fromRGB(10, 12, 16)
subtitleLabel.BackgroundTransparency = 0.35
subtitleLabel.TextColor3 = Color3.fromRGB(245, 245, 245)
subtitleLabel.TextWrapped = true
subtitleLabel.Font = Enum.Font.Gotham
subtitleLabel.TextSize = 16
subtitleLabel.Visible = false
subtitleLabel.Parent = screenGui

statsSyncEvent.OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	local status = payload.downed and " [TERJATUH]" or ""
	statsLabel.Text = string.format(
		"  Stamina: %d%% | Baterai: %d%% | Kutukan: %d%%%s",
		math.floor(payload.stamina or 0),
		math.floor(payload.battery or 0),
		math.floor(payload.curseLevel or 0),
		status
	)
end)

chapterEvent.OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	objectiveLabel.Text = string.format("%s (%d/%d)", payload.objective or "", payload.progress or 0, payload.target or 1)
end)

tabooEvent.OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	warningLabel.Text = "PANTANGAN DILANGGAR: " .. tostring(payload.message or "")
	warningLabel.Visible = true
	task.delay(4.5, function()
		warningLabel.Visible = false
	end)
end)

dialogueEvent.OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	subtitleLabel.Text = string.format("[%s] %s", tostring(payload.speaker or ""), tostring(payload.text or ""))
	subtitleLabel.Visible = true
	task.delay(payload.duration or 4, function()
		subtitleLabel.Visible = false
	end)
end)
