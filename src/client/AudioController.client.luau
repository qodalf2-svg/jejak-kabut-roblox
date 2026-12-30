local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Remotes"))
local player = Players.LocalPlayer

local folder = Instance.new("Folder")
folder.Name = "JejakKabutAudio"
folder.Parent = SoundService

local source = Instance.new("Attachment")
source.Name = "KiLingsirWhisper"
source.Parent = workspace.Terrain

local sounds = {}
local function createSound(name: string, id: string, volume: number, looped: boolean): Sound
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = "rbxassetid://" .. id
	sound.Volume = volume
	sound.Looped = looped
	sound.Parent = folder
	table.insert(sounds, sound)
	return sound
end

local forest = createSound("Forest", "9112826124", 0, true)
local whisper = createSound("Whisper", "9117119031", 0, true)
local heart = createSound("Heartbeat", "176554627", 0, true)
local radio = createSound("RadioStatic", "9117060061", 0.26, false)
local chime = createSound("TabooChime", "9125485916", 0.27, false)
local impact = createSound("Impact", "9120906684", 0.45, false)

whisper.Parent = source
whisper.RollOffMinDistance = 5
whisper.RollOffMaxDistance = 28
whisper.RollOffMode = Enum.RollOffMode.Linear
chime.PlaybackSpeed = 0.53
impact.PlaybackSpeed = 0.78

local function fade(sound: Sound, volume: number, duration: number)
	if volume > 0 and not sound.IsPlaying then
		sound:Play()
	end
	local tween = TweenService:Create(sound, TweenInfo.new(duration), { Volume = volume })
	if volume == 0 then
		tween.Completed:Once(function(state)
			if state == Enum.PlaybackState.Completed then
				sound:Stop()
			end
		end)
	end
	tween:Play()
end

local entityState = "Dormant"
local entityPosition: Vector3? = nil
local targeted = false
local inFog = false
local downed = false

local function positionWhisper()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local origin = camera.CFrame.Position
	local offset = entityPosition and entityPosition - origin or camera.CFrame:VectorToWorldSpace(Vector3.new(-4, 0, 3))
	source.WorldPosition = origin + offset * math.min(1, 10 / math.max(offset.Magnitude, 1))
end

local function updateMix()
	local hunting = entityState == "Hunting" and not downed
	local whispering = entityState == "WhisperPhase"
	if whispering then
		positionWhisper()
	end
	heart.PlaybackSpeed = targeted and 1.65 or 1.22
	fade(heart, hunting and (targeted and 0.5 or 0.15) or 0, 0.45)
	fade(whisper, whispering and 0.55 or 0, 0.3)
	fade(forest, (hunting or whispering) and 0.055 or (inFog and 0.12 or 0.23), 1.2)
end

RunService.Heartbeat:Connect(function()
	if entityState == "WhisperPhase" then
		positionWhisper()
	end
end)

Remotes.GetEvent("EntityEvent").OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	entityState = payload.state
	targeted = payload.targetUserId == player.UserId
	entityPosition = if typeof(payload.position) == "Vector3" then payload.position else nil
	updateMix()
end)

Remotes.GetEvent("ChapterStateChanged").OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	inFog = payload.act == "FogDimensionEscape"
	if payload.act == "SarRadioCliffhanger" then
		entityState = "Dormant"
	end
	updateMix()
end)

Remotes.GetEvent("PlayerStatsSync").OnClientEvent:Connect(function(payload)
	if typeof(payload) == "table" and downed ~= payload.downed then
		downed = payload.downed == true
		updateMix()
	end
end)

Remotes.GetEvent("DialogueEvent").OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	local speaker = string.upper(tostring(payload.speaker or ""))
	if string.match(speaker, "%f[%a]HT%f[%A]") or string.match(speaker, "%f[%a]SAR%f[%A]") then
		radio:Play()
	end
end)

local lastWarning = -math.huge
Remotes.GetEvent("TabooWarning").OnClientEvent:Connect(function()
	if os.clock() - lastWarning >= 1.5 then
		lastWarning = os.clock()
		chime:Play()
	end
end)

Remotes.GetEvent("JumpscareEvent").OnClientEvent:Connect(function(payload)
	if typeof(payload) == "table" then
		impact.Volume = 0.45 * math.clamp(tonumber(payload.intensity) or 1, 0, 1)
		impact:Play()
	end
end)

script.Destroying:Connect(function()
	source:Destroy()
	folder:Destroy()
end)

updateMix()
task.spawn(function()
	ContentProvider:PreloadAsync(sounds, function(assetId, status)
		if status ~= Enum.AssetFetchStatus.Success then
			warn("Jejak Kabut: audio gagal dimuat", assetId, status)
		end
	end)
end)
