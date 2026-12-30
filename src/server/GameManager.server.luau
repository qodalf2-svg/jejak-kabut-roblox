local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local MapBuilder = require(script.Parent.MapBuilder)
local TabooSystem = require(script.Parent.TabooSystem)
local EntityAI = require(script.Parent.EntityAI)
local Chapter1Flow = require(script.Parent.Chapter1Flow)

Remotes.GetFolder()
MapBuilder.BuildStarterBlockout()

local toggleFlashlightEvent = Remotes.GetEvent("ToggleFlashlight")
local reportSprintEvent = Remotes.GetEvent("ReportSprint")
local statsSyncEvent = Remotes.GetEvent("PlayerStatsSync")
local reviveRequestEvent = Remotes.GetEvent("ReviveRequest")

local playerStates: { [Player]: {
	stamina: number,
	battery: number,
	flashlightOn: boolean,
	sprinting: boolean,
	downed: boolean,
} } = {}

local function getEntitySpawnPos(): Vector3
	local markers = workspace:FindFirstChild("WorldMarkers")
	local part = markers and markers:FindFirstChild("EntitySpawn")
	if part and part:IsA("BasePart") then
		return part.Position + Vector3.new(0, 3, 0)
	end
	return Vector3.new(0, 5, -180)
end

local function attachFlashlight(character: Model): SpotLight?
	local head = character:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then
		return nil
	end
	local light = head:FindFirstChild("PlayerFlashlight")
	if light and light:IsA("SpotLight") then
		return light
	end
	local created = Instance.new("SpotLight")
	created.Name = "PlayerFlashlight"
	created.Face = Enum.NormalId.Front
	created.Range = Config.Flashlight.Range
	created.Angle = Config.Flashlight.Angle
	created.Brightness = Config.Flashlight.Brightness
	created.Enabled = false
	created.Parent = head
	return created
end

local function applySpeed(player: Player)
	local state = playerStates[player]
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not state or not hum then
		return
	end
	if state.downed then
		hum.WalkSpeed = Config.Movement.DownedWalkSpeed
	elseif state.sprinting and state.stamina > Config.Movement.MinSprintStamina then
		hum.WalkSpeed = Config.Movement.SprintSpeed
	else
		hum.WalkSpeed = Config.Movement.WalkSpeed
	end
end

local function setFlashlightEnabled(player: Player, enabled: boolean)
	local state = playerStates[player]
	if not state then
		return
	end
	local finalEnabled = enabled and not state.downed and state.battery > 0
	state.flashlightOn = finalEnabled
	local char = player.Character
	local light = char and attachFlashlight(char)
	if light then
		light.Enabled = finalEnabled
	end
end

local function setDowned(player: Player, downed: boolean)
	local state = playerStates[player]
	if not state then
		return
	end
	state.downed = downed
	if downed then
		state.sprinting = false
		setFlashlightEnabled(player, false)
	end
	applySpeed(player)

	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		local existing = root:FindFirstChild("RevivePrompt")
		if downed then
			if not existing then
				local prompt = Instance.new("ProximityPrompt")
				prompt.Name = "RevivePrompt"
				prompt.ActionText = "Tolong"
				prompt.ObjectText = player.DisplayName
				prompt.HoldDuration = Config.Chapter1.ReviveDuration
				prompt.MaxActivationDistance = 8
				prompt.Parent = root
				prompt.Triggered:Connect(function(rescuer)
					if rescuer ~= player and playerStates[rescuer] and not playerStates[rescuer].downed then
						setDowned(player, false)
					end
				end)
			end
		elseif existing then
			existing:Destroy()
		end
	end
end

local entityAI = EntityAI.new(playerStates, function(caughtPlayer)
	setDowned(caughtPlayer, true)
end)

local tabooSystem = TabooSystem.new(playerStates, function(violator)
	entityAI:TriggerHunt(violator, getEntitySpawnPos())
end)

local chapter1 = Chapter1Flow.new(tabooSystem, entityAI)

local function onPlayerAdded(player: Player)
	playerStates[player] = {
		stamina = Config.Movement.MaxStamina,
		battery = Config.Flashlight.MaxBattery,
		flashlightOn = false,
		sprinting = false,
		downed = false,
	}

	local function onCharacterAdded(character: Model)
		local state = playerStates[player]
		if state then
			state.stamina = Config.Movement.MaxStamina
			state.downed = false
			state.sprinting = false
			state.flashlightOn = false
		end
		attachFlashlight(character)
		setFlashlightEnabled(player, false)
		applySpeed(player)
	end

	player.CharacterAdded:Connect(onCharacterAdded)
	if player.Character then
		onCharacterAdded(player.Character)
	end
	task.defer(function()
		chapter1:SyncPlayer(player)
	end)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, existingPlayer in ipairs(Players:GetPlayers()) do
	onPlayerAdded(existingPlayer)
end

Players.PlayerRemoving:Connect(function(player)
	playerStates[player] = nil
	tabooSystem:RemovePlayer(player)
end)

toggleFlashlightEvent.OnServerEvent:Connect(function(player, wantsOn)
	local state = playerStates[player]
	if not state or state.downed then
		return
	end
	setFlashlightEnabled(player, wantsOn == true)
end)

reportSprintEvent.OnServerEvent:Connect(function(player, wantsSprint)
	local state = playerStates[player]
	if not state or state.downed then
		return
	end
	state.sprinting = wantsSprint == true and state.stamina > Config.Movement.MinSprintStamina
	applySpeed(player)
end)

reviveRequestEvent.OnServerEvent:Connect(function(rescuer, targetUserId)
	local rescuerState = playerStates[rescuer]
	if not rescuerState or rescuerState.downed then
		return
	end
	local target = Players:GetPlayerByUserId(targetUserId)
	local targetState = target and playerStates[target]
	if not target or not targetState or not targetState.downed then
		return
	end
	local rRoot = rescuer.Character and rescuer.Character:FindFirstChild("HumanoidRootPart")
	local tRoot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
	if rRoot and tRoot and rRoot:IsA("BasePart") and tRoot:IsA("BasePart") then
		if (rRoot.Position - tRoot.Position).Magnitude <= 10 then
			setDowned(target, false)
		end
	end
end)

local syncAccumulator = 0
RunService.Heartbeat:Connect(function(dt)
	for player, state in pairs(playerStates) do
		if state.sprinting and not state.downed then
			state.stamina = math.max(0, state.stamina - Config.Movement.StaminaDrainPerSec * dt)
			if state.stamina <= 1 then
				state.sprinting = false
				applySpeed(player)
			end
		elseif not state.downed then
			state.stamina = math.min(Config.Movement.MaxStamina, state.stamina + Config.Movement.StaminaRegenPerSec * dt)
		end

		if state.flashlightOn then
			state.battery = math.max(0, state.battery - Config.Flashlight.DrainPerSec * dt)
			if state.battery <= 0 then
				setFlashlightEnabled(player, false)
			end
		end
	end

	tabooSystem:Step(dt)
	entityAI:Step(dt)

	syncAccumulator += dt
	if syncAccumulator >= 0.15 then
		syncAccumulator = 0
		local curse = tabooSystem:GetCurseLevel()
		for player, state in pairs(playerStates) do
			statsSyncEvent:FireClient(player, {
				stamina = state.stamina,
				battery = state.battery,
				flashlightOn = state.flashlightOn,
				downed = state.downed,
				curseLevel = curse,
			})
		end
	end
end)

task.defer(function()
	chapter1:Start()
end)
