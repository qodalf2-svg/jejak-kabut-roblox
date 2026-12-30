local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local StoryDialogues = require(ReplicatedStorage.Shared.StoryDialogues)

local Chapter1Flow = {}
Chapter1Flow.__index = Chapter1Flow

local CLUE_DEFS = {
	{ id = "clue_scarf", title = "Syal Pudar milik Saras", marker = "Clue_1" },
	{ id = "clue_logbook", title = "Buku Catatan Pos 1", marker = "Clue_2" },
	{ id = "clue_photo", title = "Foto Lama di Hutan Pinus", marker = "Clue_3" },
	{ id = "clue_compass", title = "Kompas Retak Pos 2", marker = "Clue_4" },
}

local BEACON_MARKERS = { "Beacon_1", "Beacon_2", "Beacon_3" }

function Chapter1Flow.new(tabooSystem: any, entityAI: any)
	local self = setmetatable({}, Chapter1Flow)
	self.tabooSystem = tabooSystem
	self.entityAI = entityAI
	self.act = "BasecampBriefing"
	self.currentObjective = "Baca papan pantangan dan bersiap di Basecamp"
	self.currentProgress = 0
	self.currentTarget = 1
	self.cluesFound = {} :: { [string]: boolean }
	self.clueCount = 0
	self.beaconsActivated = {} :: { [string]: boolean }
	self.beaconCount = 0
	self.chapterEvent = Remotes.GetEvent("ChapterStateChanged")
	self.clueEvent = Remotes.GetEvent("ClueCollected")
	self.dialogueEvent = Remotes.GetEvent("DialogueEvent")
	return self
end

function Chapter1Flow:BroadcastState(objective: string, progress: number, target: number)
	self.currentObjective = objective
	self.currentProgress = progress
	self.currentTarget = target
	self.chapterEvent:FireAllClients({
		act = self.act,
		objective = objective,
		progress = progress,
		target = target,
	})
end

function Chapter1Flow:SyncPlayer(player: Player)
	self.chapterEvent:FireClient(player, {
		act = self.act,
		objective = self.currentObjective,
		progress = self.currentProgress,
		target = self.currentTarget,
	})
end

function Chapter1Flow:PlayDialogue(key: string)
	local lines = StoryDialogues[key]
	if not lines then
		return
	end
	task.spawn(function()
		for _, line in ipairs(lines) do
			self.dialogueEvent:FireAllClients(line)
			task.wait(line.duration + 0.5)
		end
	end)
end

function Chapter1Flow:BindMarkers()
	local markers = workspace:FindFirstChild("WorldMarkers")
	if not markers then
		return
	end

	for _, def in ipairs(CLUE_DEFS) do
		local part = markers:FindFirstChild(def.marker)
		if part and part:IsA("BasePart") then
			local prompt = part:FindFirstChildOfClass("ProximityPrompt") or Instance.new("ProximityPrompt")
			prompt.ActionText = "Periksa"
			prompt.ObjectText = def.title
			prompt.HoldDuration = 1.2
			prompt.MaxActivationDistance = 10
			prompt.Parent = part

			prompt.Triggered:Connect(function()
				if self.act ~= "PineForestSearch" or self.cluesFound[def.id] then
					return
				end
				self.cluesFound[def.id] = true
				self.clueCount += 1
				prompt.Enabled = false
				part.Transparency = 0.7

				self.clueEvent:FireAllClients({
					clueId = def.id,
					title = def.title,
					collected = self.clueCount,
					total = Config.Chapter1.RequiredClues,
				})

				if self.clueCount >= Config.Chapter1.RequiredClues then
					self:EnterFogDimension()
				else
					self:BroadcastState("Cari jejak Saras di jalur hutan pinus", self.clueCount, Config.Chapter1.RequiredClues)
				end
			end)
		end
	end

	local offeringPart = markers:FindFirstChild("StrangerOffering")
	if offeringPart and offeringPart:IsA("BasePart") then
		local prompt = offeringPart:FindFirstChildOfClass("ProximityPrompt") or Instance.new("ProximityPrompt")
		prompt.ActionText = "Terima Pemberian"
		prompt.ObjectText = "Bungkusan Daun Asing"
		prompt.HoldDuration = 0.5
		prompt.MaxActivationDistance = 9
		prompt.Parent = offeringPart

		prompt.Triggered:Connect(function(player)
			prompt.Enabled = false
			self.tabooSystem:ReportStrangerOffering(player)
			self.entityAI:TriggerHunt(player, offeringPart.Position + Vector3.new(20, 3, 20))
		end)
	end

	for _, markerName in ipairs(BEACON_MARKERS) do
		local part = markers:FindFirstChild(markerName)
		if part and part:IsA("BasePart") then
			local prompt = part:FindFirstChildOfClass("ProximityPrompt") or Instance.new("ProximityPrompt")
			prompt.ActionText = "Nyalakan Pemancar"
			prompt.ObjectText = "Relay Sinyal Darurat"
			prompt.HoldDuration = 2.5
			prompt.MaxActivationDistance = 10
			prompt.Enabled = false
			prompt.Parent = part

			prompt.Triggered:Connect(function()
				if self.act ~= "FogDimensionEscape" or self.beaconsActivated[markerName] then
					return
				end
				self.beaconsActivated[markerName] = true
				self.beaconCount += 1
				prompt.Enabled = false
				part.Color = Color3.fromRGB(70, 220, 120)

				if self.beaconCount >= Config.Chapter1.RequiredBeacons then
					self:FinishChapter1()
				else
					self:BroadcastState("Aktifkan pemancar darurat di zona kabut", self.beaconCount, Config.Chapter1.RequiredBeacons)
				end
			end)
		end
	end
end

function Chapter1Flow:Start()
	self:BindMarkers()
	self.act = "BasecampBriefing"
	self:BroadcastState("Baca papan pantangan dan bersiap di Basecamp", 0, 1)
	self:PlayDialogue("Act1_Basecamp")

	task.delay(Config.Chapter1.BasecampPrepSeconds, function()
		if self.act == "BasecampBriefing" then
			self.act = "PineForestSearch"
			self:BroadcastState("Cari jejak Saras di jalur hutan pinus", 0, Config.Chapter1.RequiredClues)
			self:PlayDialogue("Act2_Forest")
		end
	end)
end

function Chapter1Flow:EnterFogDimension()
	self.act = "FogDimensionEscape"
	self:BroadcastState("Aktifkan pemancar darurat di zona kabut", 0, Config.Chapter1.RequiredBeacons)
	self:PlayDialogue("Act3_FogDimension")

	local markers = workspace:FindFirstChild("WorldMarkers")
	if markers then
		for _, markerName in ipairs(BEACON_MARKERS) do
			local part = markers:FindFirstChild(markerName)
			local prompt = part and part:FindFirstChildOfClass("ProximityPrompt")
			if prompt then
				prompt.Enabled = true
			end
		end
	end

	task.spawn(function()
		while self.act == "FogDimensionEscape" do
			task.wait(22)
			if self.act ~= "FogDimensionEscape" then
				break
			end
			self.entityAI:StartWhisper(function(active)
				self.tabooSystem:SetWhisperActive(active)
			end)
		end
	end)
end

function Chapter1Flow:FinishChapter1()
	self.act = "SarRadioCliffhanger"
	self.tabooSystem:SetWhisperActive(false)
	self:BroadcastState("Sinyal darurat terhubung ke Tim SAR — Chapter 1 Selesai", 1, 1)
	self:PlayDialogue("Act4_Ending")
end

return Chapter1Flow
