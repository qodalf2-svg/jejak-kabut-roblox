local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local EntityAI = {}
EntityAI.__index = EntityAI

function EntityAI.new(playerStates: { [Player]: any }, onPlayerCaught: (Player) -> ())
	local self = setmetatable({}, EntityAI)
	self.playerStates = playerStates
	self.onPlayerCaught = onPlayerCaught
	self.state = "Dormant"
	self.targetPlayer = nil :: Player?
	self.stateTimer = 0
	self.cooldown = 0
	self.pathCooldown = 0
	self.computingPath = false
	self.waypoints = {} :: { PathWaypoint }
	self.waypointIndex = 2
	self.model = nil :: Model?
	self.entityEvent = Remotes.GetEvent("EntityEvent")
	self.jumpscareEvent = Remotes.GetEvent("JumpscareEvent")
	self.running = false
	return self
end

function EntityAI:EnsureModel(spawnPos: Vector3): Model
	if self.model and self.model.Parent then
		return self.model
	end

	local existing = workspace:FindFirstChild("KiLingsir")
	if existing and existing:IsA("Model") then
		self.model = existing
		return existing
	end

	local model = Instance.new("Model")
	model.Name = "KiLingsir"

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2.2, 6.2, 1.4)
	root.Position = spawnPos
	root.Color = Color3.fromRGB(220, 224, 228)
	root.Material = Enum.Material.Fabric
	root.CanCollide = true
	root.Anchored = false
	root.Parent = model

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Shape = Enum.PartType.Ball
	head.Size = Vector3.new(1.6, 1.6, 1.6)
	head.Position = spawnPos + Vector3.new(0, 3.8, 0)
	head.Color = Color3.fromRGB(18, 18, 22)
	head.Material = Enum.Material.SmoothPlastic
	head.CanCollide = false
	head.Parent = model

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = head
	weld.Parent = root

	local humanoid = Instance.new("Humanoid")
	humanoid.WalkSpeed = Config.Entity.StalkSpeed
	humanoid.HipHeight = 0
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.Parent = model

	model.PrimaryPart = root
	model.Parent = workspace
	pcall(function()
		root:SetNetworkOwner(nil)
	end)
	self.model = model
	return model
end

function EntityAI:SetState(newState: string, target: Player?)
	self.state = newState
	self.targetPlayer = target
	if newState ~= "Hunting" then
		self.waypoints = {}
		self.waypointIndex = 2
		self.pathCooldown = 0
		if self.model and self.model.PrimaryPart then
			local humanoid = self.model:FindFirstChildOfClass("Humanoid")
			if humanoid then
				humanoid:MoveTo(self.model.PrimaryPart.Position)
			end
		end
	end
	local pos = self.model and self.model.PrimaryPart and self.model.PrimaryPart.Position or nil
	self.entityEvent:FireAllClients({
		state = newState,
		targetUserId = target and target.UserId or nil,
		position = pos,
	})
end

function EntityAI:FindNearestAlivePlayer(origin: Vector3): Player?
	local bestPlayer: Player? = nil
	local bestDist = math.huge
	for _, player in ipairs(Players:GetPlayers()) do
		local state = self.playerStates[player]
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if state and not state.downed and root and root:IsA("BasePart") then
			local dist = (root.Position - origin).Magnitude
			if dist < bestDist then
				bestDist = dist
				bestPlayer = player
			end
		end
	end
	return bestPlayer
end

function EntityAI:StartWhisper(onWhisperToggle: (boolean) -> ())
	if self.state == "Hunting" or self.state == "WhisperPhase" then
		return
	end
	self:SetState("WhisperPhase", nil)
	onWhisperToggle(true)
	task.delay(Config.Entity.WhisperDuration, function()
		onWhisperToggle(false)
		if self.state == "WhisperPhase" then
			self:SetState("Stalking", nil)
		end
	end)
end

function EntityAI:TriggerHunt(target: Player?, spawnOrigin: Vector3)
	if self.state == "Hunting" or self.cooldown > 0 then
		return
	end

	local model = self:EnsureModel(spawnOrigin)
	local root = model.PrimaryPart
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid then
		return
	end

	local chosen = target or self:FindNearestAlivePlayer(root.Position)
	if not chosen then
		return
	end

	humanoid.WalkSpeed = Config.Entity.HuntSpeed
	self.stateTimer = Config.Entity.HuntDuration
	self:SetState("Hunting", chosen)
end

function EntityAI:RequestPathAsync(origin: Vector3, destination: Vector3)
	if self.computingPath or self.pathCooldown > 0 then
		return
	end
	self.computingPath = true
	self.pathCooldown = 0.45

	task.spawn(function()
		local path = PathfindingService:CreatePath({
			AgentRadius = 2,
			AgentHeight = 6,
			AgentCanJump = false,
		})
		local ok = pcall(function()
			path:ComputeAsync(origin, destination)
		end)
		if self.state == "Hunting" and ok and path.Status == Enum.PathStatus.Success then
			self.waypoints = path:GetWaypoints()
			self.waypointIndex = 2
		else
			self.waypoints = {}
			self.waypointIndex = 2
		end
		self.computingPath = false
	end)
end

function EntityAI:FollowPathOrTarget(origin: Vector3, destination: Vector3)
	local model = self.model
	if not model or not model.PrimaryPart then
		return
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	local wp = self.waypoints[self.waypointIndex]
	while wp and (wp.Position - origin).Magnitude <= 3.5 do
		self.waypointIndex += 1
		wp = self.waypoints[self.waypointIndex]
	end

	if wp then
		humanoid:MoveTo(wp.Position)
	else
		humanoid:MoveTo(destination)
	end
end

function EntityAI:Step(dt: number)
	if self.cooldown > 0 then
		self.cooldown = math.max(0, self.cooldown - dt)
	end
	if self.pathCooldown > 0 then
		self.pathCooldown = math.max(0, self.pathCooldown - dt)
	end

	if self.state ~= "Hunting" then
		return
	end

	self.stateTimer -= dt
	if self.stateTimer <= 0 then
		self.cooldown = Config.Entity.CooldownSeconds
		self:SetState("Stalking", nil)
		return
	end

	local model = self.model
	local root = model and model.PrimaryPart
	if not root then
		return
	end

	local target = self.targetPlayer
	local targetState = target and self.playerStates[target]
	local targetChar = target and target.Character
	local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")

	if not target or not targetState or targetState.downed or not targetRoot or not targetRoot:IsA("BasePart") then
		target = self:FindNearestAlivePlayer(root.Position)
		self.targetPlayer = target
		if not target then
			self.cooldown = Config.Entity.CooldownSeconds
			self:SetState("Dormant", nil)
			return
		end
		targetRoot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
		if not targetRoot or not targetRoot:IsA("BasePart") then
			return
		end
	end

	local dist = (targetRoot.Position - root.Position).Magnitude
	if dist <= Config.Entity.CatchDistance then
		self.jumpscareEvent:FireClient(target, {
			entityName = Config.Entity.Name,
			intensity = 1,
		})
		self.onPlayerCaught(target)
		self.cooldown = Config.Entity.CooldownSeconds
		self:SetState("Stalking", nil)
		return
	end

	self:RequestPathAsync(root.Position, targetRoot.Position)
	self:FollowPathOrTarget(root.Position, targetRoot.Position)
end

return EntityAI
