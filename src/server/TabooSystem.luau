local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local TabooSystem = {}
TabooSystem.__index = TabooSystem

export type PlayerStateMap = { [Player]: {
	stamina: number,
	battery: number,
	flashlightOn: boolean,
	sprinting: boolean,
	downed: boolean,
} }

function TabooSystem.new(playerStates: PlayerStateMap, onHuntTriggered: (Player?) -> ())
	local self = setmetatable({}, TabooSystem)
	self.playerStates = playerStates
	self.onHuntTriggered = onHuntTriggered
	self.curseLevel = 0
	self.whisperActive = false
	self.isolationTimers = {} :: { [Player]: number }
	self.whisperCooldowns = {} :: { [Player]: number }
	self.tabooWarningEvent = Remotes.GetEvent("TabooWarning")
	return self
end

function TabooSystem:SetWhisperActive(active: boolean)
	self.whisperActive = active
end

function TabooSystem:GetCurseLevel(): number
	return self.curseLevel
end

function TabooSystem:RemovePlayer(player: Player)
	self.isolationTimers[player] = nil
	self.whisperCooldowns[player] = nil
end

function TabooSystem:ReportViolation(player: Player, tabooId: string, penalty: number, message: string)
	self.curseLevel = math.clamp(self.curseLevel + penalty, 0, Config.Taboo.MaxCurseLevel)
	self.tabooWarningEvent:FireAllClients({
		tabooId = tabooId,
		violator = player.DisplayName,
		curseLevel = self.curseLevel,
		message = message,
	})
	if self.curseLevel >= Config.Entity.TriggerHuntCurse then
		self.onHuntTriggered(player)
	end
end

function TabooSystem:ReportStrangerOffering(player: Player)
	self:ReportViolation(
		player,
		"STRANGER_OFFERING",
		Config.Taboo.StrangerOfferingPenalty,
		player.DisplayName .. " menerima benda dari sosok asing di tengah hutan."
	)
end

function TabooSystem:Step(dt: number)
	if self.curseLevel > 0 and not self.whisperActive then
		self.curseLevel = math.max(0, self.curseLevel - Config.Taboo.CurseDecayPerSec * dt)
	end

	local activePlayers = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local state = self.playerStates[player]
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if state and not state.downed and root and root:IsA("BasePart") then
			table.insert(activePlayers, { player = player, state = state, pos = root.Position })
		end
	end

	if self.whisperActive then
		local now = os.clock()
		for _, entry in ipairs(activePlayers) do
			if entry.state.flashlightOn or entry.state.sprinting then
				local lastWarn = self.whisperCooldowns[entry.player] or 0
				if now - lastWarn >= 1.5 then
					self.whisperCooldowns[entry.player] = now
					self:ReportViolation(
						entry.player,
						"WHISPER_MOVEMENT",
						Config.Taboo.WhisperViolationPenalty,
						entry.player.DisplayName .. " menyalakan senter atau berlari saat bisikan terdengar."
					)
				end
			end
		end
	end

	if #activePlayers < 2 then
		return
	end

	for _, entry in ipairs(activePlayers) do
		local nearestDist = math.huge
		for _, other in ipairs(activePlayers) do
			if other.player ~= entry.player then
				local dist = (entry.pos - other.pos).Magnitude
				if dist < nearestDist then
					nearestDist = dist
				end
			end
		end

		if nearestDist > Config.Taboo.IsolationDistance then
			local elapsed = (self.isolationTimers[entry.player] or 0) + dt
			self.isolationTimers[entry.player] = elapsed
			if elapsed >= Config.Taboo.IsolationGraceSeconds then
				self.isolationTimers[entry.player] = 0
				self:ReportViolation(
					entry.player,
					"ISOLATION",
					Config.Taboo.IsolationCursePenalty,
					entry.player.DisplayName .. " terpisah terlalu jauh dari rombongan."
				)
			end
		else
			self.isolationTimers[entry.player] = 0
		end
	end
end

return TabooSystem
