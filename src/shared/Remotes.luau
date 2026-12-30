local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local REMOTE_EVENTS = {
	"ToggleFlashlight",
	"ReportSprint",
	"PlayerStatsSync",
	"ChapterStateChanged",
	"TabooWarning",
	"EntityEvent",
	"DialogueEvent",
	"JumpscareEvent",
	"ClueCollected",
	"ReviveRequest",
}

local Remotes = {}

function Remotes.GetFolder(): Folder
	local existing = ReplicatedStorage:FindFirstChild("Remotes")
	if existing and existing:IsA("Folder") then
		return existing
	end

	if RunService:IsServer() then
		local folder = Instance.new("Folder")
		folder.Name = "Remotes"
		folder.Parent = ReplicatedStorage
		for _, eventName in ipairs(REMOTE_EVENTS) do
			local ev = Instance.new("RemoteEvent")
			ev.Name = eventName
			ev.Parent = folder
		end
		return folder
	end

	return ReplicatedStorage:WaitForChild("Remotes") :: Folder
end

function Remotes.GetEvent(name: string): RemoteEvent
	local folder = Remotes.GetFolder()
	if RunService:IsServer() then
		local ev = folder:FindFirstChild(name)
		if ev and ev:IsA("RemoteEvent") then
			return ev
		end
		local created = Instance.new("RemoteEvent")
		created.Name = name
		created.Parent = folder
		return created
	end
	return folder:WaitForChild(name) :: RemoteEvent
end

return Remotes
