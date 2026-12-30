local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Remotes"))

local entityEvent = Remotes.GetEvent("EntityEvent")
local tabooEvent = Remotes.GetEvent("TabooWarning")

local audioFolder = SoundService:FindFirstChild("JejakKabutAudio")
if not audioFolder then
	audioFolder = Instance.new("Folder")
	audioFolder.Name = "JejakKabutAudio"
	audioFolder.Parent = SoundService
end

local SOUND_IDS = {
	Whisper = "",
	Heartbeat = "",
	TabooChime = "",
}

local function playSound(name: string, looped: boolean)
	local assetId = SOUND_IDS[name]
	if not assetId or assetId == "" then
		return
	end
	local sound = audioFolder:FindFirstChild(name)
	if not sound then
		sound = Instance.new("Sound")
		sound.Name = name
		sound.SoundId = assetId
		sound.Parent = audioFolder
	end
	if sound:IsA("Sound") then
		sound.Looped = looped
		sound:Play()
	end
end

local function stopSound(name: string)
	local sound = audioFolder:FindFirstChild(name)
	if sound and sound:IsA("Sound") then
		sound:Stop()
	end
end

entityEvent.OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	if payload.state == "WhisperPhase" then
		playSound("Whisper", true)
	elseif payload.state == "Hunting" then
		stopSound("Whisper")
		playSound("Heartbeat", true)
	else
		stopSound("Whisper")
		stopSound("Heartbeat")
	end
end)

tabooEvent.OnClientEvent:Connect(function()
	playSound("TabooChime", false)
end)
