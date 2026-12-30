local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Remotes"))

local chapterEvent = Remotes.GetEvent("ChapterStateChanged")
local entityEvent = Remotes.GetEvent("EntityEvent")

local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
if not atmosphere then
	atmosphere = Instance.new("Atmosphere")
	atmosphere.Parent = Lighting
end

local function applyPreset(clockTime: number, density: number, fogColor: Color3, brightness: number)
	Lighting.ClockTime = clockTime
	Lighting.Brightness = brightness
	Lighting.Ambient = Color3.fromRGB(24, 28, 34)
	Lighting.OutdoorAmbient = Color3.fromRGB(36, 44, 52)
	atmosphere.Density = density
	atmosphere.Color = fogColor
	atmosphere.Decay = Color3.fromRGB(20, 26, 30)
	atmosphere.Glare = 0
	atmosphere.Haze = 4
end

applyPreset(18.5, 0.42, Color3.fromRGB(115, 130, 140), 1.0)

chapterEvent.OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	if payload.act == "PineForestSearch" then
		applyPreset(20.5, 0.52, Color3.fromRGB(82, 96, 108), 0.7)
	elseif payload.act == "FogDimensionEscape" then
		applyPreset(23.2, 0.68, Color3.fromRGB(58, 72, 86), 0.45)
	elseif payload.act == "SarRadioCliffhanger" then
		applyPreset(5.5, 0.35, Color3.fromRGB(150, 165, 175), 1.2)
	end
end)

entityEvent.OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	if payload.state == "WhisperPhase" then
		atmosphere.Color = Color3.fromRGB(96, 52, 56)
		atmosphere.Density = 0.74
	elseif payload.state == "Hunting" then
		atmosphere.Color = Color3.fromRGB(120, 32, 36)
		atmosphere.Density = 0.78
	end
end)
