local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Remotes"))

local chapterEvent = Remotes.GetEvent("ChapterStateChanged")
local entityEvent = Remotes.GetEvent("EntityEvent")
local tabooEvent = Remotes.GetEvent("TabooWarning")
local statsSyncEvent = Remotes.GetEvent("PlayerStatsSync")
local clueEvent = Remotes.GetEvent("ClueCollected")

local localPlayer = Players.LocalPlayer

local function getOrCreate(parent: Instance, className: string, name: string): Instance
	local existing = parent:FindFirstChild(name)
	if existing and existing.ClassName == className then
		return existing
	end
	local byClass = parent:FindFirstChildOfClass(className)
	if byClass then
		byClass.Name = name
		return byClass
	end
	local created = Instance.new(className)
	created.Name = name
	created.Parent = parent
	return created
end

local atmosphere = getOrCreate(Lighting, "Atmosphere", "JK_Atmosphere") :: Atmosphere
local colorCorrection = getOrCreate(Lighting, "ColorCorrectionEffect", "JK_ColorCorrection") :: ColorCorrectionEffect
local bloom = getOrCreate(Lighting, "BloomEffect", "JK_Bloom") :: BloomEffect
local blur = getOrCreate(Lighting, "BlurEffect", "JK_Blur") :: BlurEffect
local sunRays = getOrCreate(Lighting, "SunRaysEffect", "JK_SunRays") :: SunRaysEffect
local sky = getOrCreate(Lighting, "Sky", "JK_Sky") :: Sky

sky.CelestialBodiesShown = true
sky.StarCount = 2400
sky.MoonAngularSize = 14
sky.SunAngularSize = 16

colorCorrection.Enabled = true
bloom.Enabled = true
bloom.Intensity = 0.35
bloom.Size = 22
bloom.Threshold = 1.15

blur.Enabled = true
blur.Size = 0
sunRays.Enabled = true
sunRays.Intensity = 0.04
sunRays.Spread = 0.65

Lighting.GlobalShadows = true
Lighting.EnvironmentDiffuseScale = 0.35
Lighting.EnvironmentSpecularScale = 0.25

type AtmospherePreset = {
	clockTime: number,
	brightness: number,
	exposure: number,
	ambient: Color3,
	outdoorAmbient: Color3,
	density: number,
	offset: number,
	fogColor: Color3,
	decay: Color3,
	glare: number,
	haze: number,
	saturation: number,
	contrast: number,
	tint: Color3,
	sunRays: number,
}

local ACT_PRESETS: { [string]: AtmospherePreset } = {
	BasecampBriefing = {
		clockTime = 18.25,
		brightness = 1.15,
		exposure = 0.05,
		ambient = Color3.fromRGB(34, 38, 46),
		outdoorAmbient = Color3.fromRGB(54, 62, 74),
		density = 0.36,
		offset = 0.15,
		fogColor = Color3.fromRGB(132, 144, 156),
		decay = Color3.fromRGB(48, 52, 62),
		glare = 0.1,
		haze = 2.8,
		saturation = -0.08,
		contrast = 0.06,
		tint = Color3.fromRGB(246, 240, 234),
		sunRays = 0.08,
	},
	PineForestSearch = {
		clockTime = 20.6,
		brightness = 0.68,
		exposure = -0.08,
		ambient = Color3.fromRGB(20, 26, 34),
		outdoorAmbient = Color3.fromRGB(30, 40, 50),
		density = 0.49,
		offset = 0.08,
		fogColor = Color3.fromRGB(78, 94, 108),
		decay = Color3.fromRGB(18, 26, 34),
		glare = 0,
		haze = 4.2,
		saturation = -0.18,
		contrast = 0.12,
		tint = Color3.fromRGB(224, 234, 244),
		sunRays = 0,
	},
	FogDimensionEscape = {
		clockTime = 23.35,
		brightness = 0.42,
		exposure = -0.22,
		ambient = Color3.fromRGB(16, 22, 28),
		outdoorAmbient = Color3.fromRGB(24, 34, 42),
		density = 0.67,
		offset = 0.02,
		fogColor = Color3.fromRGB(52, 68, 80),
		decay = Color3.fromRGB(14, 22, 28),
		glare = 0,
		haze = 6.2,
		saturation = -0.34,
		contrast = 0.18,
		tint = Color3.fromRGB(204, 222, 232),
		sunRays = 0,
	},
	SarRadioCliffhanger = {
		clockTime = 5.65,
		brightness = 1.45,
		exposure = 0.14,
		ambient = Color3.fromRGB(56, 62, 70),
		outdoorAmbient = Color3.fromRGB(88, 96, 108),
		density = 0.30,
		offset = 0.22,
		fogColor = Color3.fromRGB(178, 186, 194),
		decay = Color3.fromRGB(110, 104, 98),
		glare = 0.35,
		haze = 2.2,
		saturation = 0.04,
		contrast = 0.06,
		tint = Color3.fromRGB(255, 244, 232),
		sunRays = 0.24,
	},
}

local currentAct = "BasecampBriefing"
local actProgress = 0
local actTarget = 1
local entityState = "Dormant"
local curseLevel = 0
local isDowned = false
local shockUntil = 0
local shockColor = Color3.fromRGB(255, 180, 180)

local activeTweens: { Tween } = {}
local baseContrast = 0.06
local baseExposure = 0.05
local baseBlur = 0

local function cancelTweens()
	for _, tw in ipairs(activeTweens) do
		tw:Cancel()
	end
	table.clear(activeTweens)
end

local function trackTween(instance: Instance, duration: number, props: { [string]: any })
	local tw = TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), props)
	table.insert(activeTweens, tw)
	tw:Play()
end

local function applyAtmosphereState(duration: number)
	local preset = ACT_PRESETS[currentAct] or ACT_PRESETS.BasecampBriefing
	local curseRatio = math.clamp(curseLevel / 100, 0, 1)

	local targetDensity = preset.density + curseRatio * 0.07
	local targetFogColor = preset.fogColor
	local targetDecay = preset.decay
	local targetHaze = preset.haze + curseRatio * 1.2
	local targetSaturation = preset.saturation - curseRatio * 0.16
	local targetContrast = preset.contrast + curseRatio * 0.08
	local targetTint = preset.tint
	local targetExposure = preset.exposure - curseRatio * 0.08
	local targetBrightness = preset.brightness
	local targetBlur = 0

	if currentAct == "PineForestSearch" and actTarget > 0 then
		local clueRatio = math.clamp(actProgress / actTarget, 0, 1)
		targetDensity += clueRatio * 0.08
		targetHaze += clueRatio * 0.9
		targetBrightness = math.max(0.48, targetBrightness - clueRatio * 0.14)
	elseif currentAct == "FogDimensionEscape" and actTarget > 0 then
		local beaconRatio = math.clamp(actProgress / actTarget, 0, 1)
		targetDensity = math.max(0.56, targetDensity - beaconRatio * 0.06)
	end

	if entityState == "WhisperPhase" then
		targetFogColor = Color3.fromRGB(92, 48, 56)
		targetDecay = Color3.fromRGB(36, 16, 22)
		targetDensity = math.clamp(math.max(targetDensity + 0.08, 0.72), 0, 0.85)
		targetHaze = 7.2
		targetSaturation = -0.48
		targetContrast = 0.24
		targetTint = Color3.fromRGB(228, 198, 206)
		targetExposure = -0.28
		targetBlur = 2.5
	elseif entityState == "Hunting" then
		targetFogColor = Color3.fromRGB(118, 28, 34)
		targetDecay = Color3.fromRGB(42, 10, 14)
		targetDensity = math.clamp(math.max(targetDensity + 0.12, 0.76), 0, 0.88)
		targetHaze = 8.0
		targetSaturation = -0.55
		targetContrast = 0.30
		targetTint = Color3.fromRGB(244, 184, 186)
		targetExposure = -0.34
		targetBlur = 3.2
	end

	if isDowned then
		targetSaturation = -0.78
		targetExposure -= 0.28
		targetBlur = math.max(targetBlur, 7)
		targetTint = Color3.fromRGB(215, 175, 175)
	end

	baseContrast = targetContrast
	baseExposure = targetExposure
	baseBlur = targetBlur

	cancelTweens()
	trackTween(Lighting, duration, {
		ClockTime = preset.clockTime,
		Brightness = targetBrightness,
		ExposureCompensation = targetExposure,
		Ambient = preset.ambient,
		OutdoorAmbient = preset.outdoorAmbient,
	})
	trackTween(atmosphere, duration, {
		Density = targetDensity,
		Offset = preset.offset,
		Color = targetFogColor,
		Decay = targetDecay,
		Glare = preset.glare,
		Haze = targetHaze,
	})
	trackTween(colorCorrection, duration, {
		Saturation = targetSaturation,
		Contrast = targetContrast,
		TintColor = targetTint,
	})
	trackTween(blur, duration, {
		Size = targetBlur,
	})
	trackTween(sunRays, duration, {
		Intensity = preset.sunRays,
	})
end

applyAtmosphereState(0.2)

chapterEvent.OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	local actChanged = payload.act ~= nil and payload.act ~= currentAct
	if payload.act then
		currentAct = tostring(payload.act)
	end
	if typeof(payload.progress) == "number" then
		actProgress = payload.progress
	end
	if typeof(payload.target) == "number" then
		actTarget = payload.target
	end
	applyAtmosphereState(if actChanged then 3.2 else 1.4)
end)

entityEvent.OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	if payload.state then
		entityState = tostring(payload.state)
	end
	local transitionTime = if entityState == "Hunting" then 0.8 elseif entityState == "WhisperPhase" then 1.2 else 2.2
	applyAtmosphereState(transitionTime)
end)

tabooEvent.OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	if typeof(payload.curseLevel) == "number" then
		curseLevel = payload.curseLevel
	end
	shockColor = Color3.fromRGB(255, 168, 168)
	shockUntil = os.clock() + 1.15
	cancelTweens()
	colorCorrection.TintColor = shockColor
	colorCorrection.Contrast = baseContrast + 0.25
	blur.Size = math.max(baseBlur, 5.5)
	task.delay(1.2, function()
		if os.clock() >= shockUntil - 0.05 then
			applyAtmosphereState(1.4)
		end
	end)
end)

clueEvent.OnClientEvent:Connect(function()
	shockColor = Color3.fromRGB(195, 224, 245)
	shockUntil = os.clock() + 0.65
	trackTween(colorCorrection, 0.25, {
		TintColor = shockColor,
		Contrast = baseContrast + 0.12,
	})
	task.delay(0.7, function()
		if os.clock() >= shockUntil - 0.05 then
			applyAtmosphereState(1.2)
		end
	end)
end)

statsSyncEvent.OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	local newDowned = payload.downed == true
	local newCurse = if typeof(payload.curseLevel) == "number" then payload.curseLevel else curseLevel
	local significantShift = newDowned ~= isDowned or math.abs(newCurse - curseLevel) >= 12
	isDowned = newDowned
	curseLevel = newCurse
	if significantShift then
		applyAtmosphereState(1.0)
	end
end)

local hadProximityPulse = false

RunService.RenderStepped:Connect(function()
	local now = os.clock()
	if now < shockUntil then
		return
	end

	if entityState == "WhisperPhase" then
		local pulse = (math.sin(now * 2.8) + 1) * 0.5
		blur.Size = baseBlur + pulse * 1.4
		hadProximityPulse = true
		return
	end

	if entityState ~= "Hunting" then
		if hadProximityPulse then
			hadProximityPulse = false
			colorCorrection.Contrast = baseContrast
			Lighting.ExposureCompensation = baseExposure
			blur.Size = baseBlur
		end
		return
	end

	local entityModel = workspace:FindFirstChild("KiLingsir")
	local entityRoot = entityModel and entityModel:IsA("Model") and entityModel.PrimaryPart
	local char = localPlayer.Character
	local playerRoot = char and char:FindFirstChild("HumanoidRootPart")
	if not entityRoot or not playerRoot or not playerRoot:IsA("BasePart") then
		return
	end

	local dist = (playerRoot.Position - entityRoot.Position).Magnitude
	local proximity = math.clamp(1 - (dist / 70), 0, 1)
	if proximity > 0 then
		hadProximityPulse = true
		local heartbeat = (math.sin(now * (5 + proximity * 7)) + 1) * 0.5
		colorCorrection.Contrast = baseContrast + proximity * 0.22 * heartbeat
		Lighting.ExposureCompensation = baseExposure - proximity * 0.18
		blur.Size = baseBlur + proximity * 2.8 * heartbeat
	elseif hadProximityPulse then
		hadProximityPulse = false
		colorCorrection.Contrast = baseContrast
		Lighting.ExposureCompensation = baseExposure
		blur.Size = baseBlur
	end
end)
