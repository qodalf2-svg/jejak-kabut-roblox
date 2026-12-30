local ReplicatedStorage = game:GetService("ReplicatedStorage")

local StoryDialogues = require(ReplicatedStorage.Shared.StoryDialogues)

local MapBuilder = {}

local GROUND_Y = 1

local function makePart(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, canCollide: boolean?): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cf
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.CanCollide = if canCollide == nil then true else canCollide
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function makeWedge(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, canCollide: boolean?): WedgePart
	local wedge = Instance.new("WedgePart")
	wedge.Name = name
	wedge.Size = size
	wedge.CFrame = cf
	wedge.Color = color
	wedge.Material = material
	wedge.Anchored = true
	wedge.CanCollide = if canCollide == nil then true else canCollide
	wedge.TopSurface = Enum.SurfaceType.Smooth
	wedge.BottomSurface = Enum.SurfaceType.Smooth
	wedge.Parent = parent
	return wedge
end

local function addPointLight(parent: Instance, color: Color3, range: number, brightness: number, shadows: boolean?): PointLight
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = range
	light.Brightness = brightness
	light.Shadows = if shadows == nil then true else shadows
	light.Parent = parent
	return light
end

local function attachSignText(board: BasePart, text: string, face: Enum.NormalId, textColor: Color3, bgColor: Color3?, font: Enum.Font?, textSize: number?)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 38
	gui.LightInfluence = 0.3
	gui.Adornee = board
	gui.Parent = board

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = bgColor or Color3.fromRGB(36, 26, 20)
	frame.BackgroundTransparency = if bgColor then 0.05 else 1
	frame.BorderSizePixel = 0
	frame.Parent = gui

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0.08, 0)
	padding.PaddingBottom = UDim.new(0.08, 0)
	padding.PaddingLeft = UDim.new(0.08, 0)
	padding.PaddingRight = UDim.new(0.08, 0)
	padding.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = textColor
	label.Font = font or Enum.Font.GothamBold
	label.TextScaled = true
	label.TextWrapped = true
	if textSize then
		label.TextScaled = false
		label.TextSize = textSize
	end
	label.Parent = frame
end

local function buildSignpost(parent: Instance, name: string, pos: Vector3, yawDeg: number, text: string, accentColor: Color3?)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent

	local baseCf = CFrame.new(pos) * CFrame.Angles(0, math.rad(yawDeg), 0)
	makePart(model, "Post", Vector3.new(0.45, 3.6, 0.45), baseCf * CFrame.new(0, 1.8, 0), Color3.fromRGB(78, 56, 38), Enum.Material.Wood)

	local board = makePart(model, "Board", Vector3.new(5.4, 2.1, 0.32), baseCf * CFrame.new(0, 4.45, 0), Color3.fromRGB(54, 38, 26), Enum.Material.WoodPlanks)
	attachSignText(board, text, Enum.NormalId.Front, accentColor or Color3.fromRGB(238, 230, 210), Color3.fromRGB(40, 29, 20))
	attachSignText(board, text, Enum.NormalId.Back, accentColor or Color3.fromRGB(238, 230, 210), Color3.fromRGB(40, 29, 20))
end

local function buildLantern(parent: Instance, name: string, pos: Vector3, lightColor: Color3, range: number, brightness: number): Part
	local housing = makePart(parent, name .. "_Cap", Vector3.new(0.7, 0.25, 0.7), CFrame.new(pos + Vector3.new(0, 0.45, 0)), Color3.fromRGB(38, 38, 42), Enum.Material.Metal, false)
	local bulb = makePart(parent, name, Vector3.new(0.55, 0.75, 0.55), CFrame.new(pos), lightColor, Enum.Material.Neon, false)
	bulb.CastShadow = false
	addPointLight(bulb, lightColor, range, brightness, true)
	housing.CastShadow = false
	return bulb
end

local function buildTrailRibbon(parent: Instance, pos: Vector3, yawDeg: number)
	local cf = CFrame.new(pos) * CFrame.Angles(0, math.rad(yawDeg), 0)
	makePart(parent, "TrailStake", Vector3.new(0.24, 2.8, 0.24), cf * CFrame.new(0, 1.4, 0), Color3.fromRGB(82, 62, 42), Enum.Material.Wood, false)
	local ribbon = makePart(parent, "TrailRibbon", Vector3.new(0.18, 0.9, 0.08), cf * CFrame.new(0.2, 2.35, 0) * CFrame.Angles(0, 0, math.rad(-14)), Color3.fromRGB(205, 42, 42), Enum.Material.Neon, false)
	ribbon.CastShadow = false
end

local function buildTrailSegment(parent: Instance, fromPos: Vector2, toPos: Vector2, width: number, color: Color3, material: Enum.Material)
	local delta = toPos - fromPos
	local length = delta.Magnitude
	if length < 0.5 then
		return
	end
	local mid = (fromPos + toPos) * 0.5
	local angle = math.atan2(delta.X, delta.Y)
	local cf = CFrame.new(mid.X, GROUND_Y + 0.03, mid.Y) * CFrame.Angles(0, angle, 0)
	makePart(parent, "TrailPath", Vector3.new(width, 0.08, length + width * 0.45), cf, color, material, false)
end

local function buildGroundMist(parent: Instance, name: string, pos: Vector3, size: Vector3, tint: Color3, rate: number)
	local pad = makePart(parent, name, size, CFrame.new(pos), Color3.fromRGB(200, 210, 220), Enum.Material.SmoothPlastic, false)
	pad.Transparency = 1
	pad.CastShadow = false

	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "MistEmitter"
	emitter.Color = ColorSequence.new(tint)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 9),
		NumberSequenceKeypoint.new(0.5, 16),
		NumberSequenceKeypoint.new(1, 20),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.35, 0.84),
		NumberSequenceKeypoint.new(0.7, 0.88),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = NumberRange.new(6, 10)
	emitter.Rate = rate
	emitter.Speed = NumberRange.new(0.4, 1.4)
	emitter.SpreadAngle = Vector2.new(85, 85)
	emitter.RotSpeed = NumberRange.new(-6, 6)
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.LightEmission = 0.05
	emitter.Parent = pad
end

local function buildPineTree(parent: Instance, pos: Vector3, scale: number, deadTree: boolean, rng: Random)
	local model = Instance.new("Model")
	model.Name = if deadTree then "DeadPine" else "PineTree"
	model.Parent = parent

	local trunkHeight = (15 + rng:NextNumber(0, 7)) * scale
	local trunkRadius = (1.1 + rng:NextNumber(0, 0.35)) * scale
	local yaw = rng:NextNumber(0, math.pi * 2)
	local leanX = rng:NextNumber(-0.04, 0.04)
	local leanZ = rng:NextNumber(-0.04, 0.04)
	local trunkCf = CFrame.new(pos.X, GROUND_Y + trunkHeight * 0.5 - 0.5, pos.Z) * CFrame.Angles(leanX, yaw, leanZ)

	local trunkColor = if deadTree then Color3.fromRGB(68, 66, 64) else Color3.fromRGB(68, 48, 34)
	local trunk = makePart(model, "Trunk", Vector3.new(trunkRadius, trunkHeight, trunkRadius), trunkCf, trunkColor, Enum.Material.Wood)
	trunk.Shape = Enum.PartType.Cylinder
	trunk.Size = Vector3.new(trunkHeight, trunkRadius, trunkRadius)
	trunk.CFrame = trunkCf * CFrame.Angles(0, 0, math.rad(90))

	if deadTree then
		for i = 1, 3 do
			local branchY = GROUND_Y + trunkHeight * (0.48 + i * 0.14)
			local branchAngle = yaw + i * 2.1
			local branchLen = (3.5 + rng:NextNumber(0, 2.5)) * scale
			local bCf = CFrame.new(pos.X, branchY, pos.Z)
				* CFrame.Angles(0, branchAngle, 0)
				* CFrame.new(0, 0, branchLen * 0.45)
				* CFrame.Angles(math.rad(-25), 0, 0)
			makePart(model, "Branch", Vector3.new(0.32 * scale, 0.32 * scale, branchLen), bCf, trunkColor, Enum.Material.Wood, false)
		end
		return
	end

	local foliagePalette = {
		Color3.fromRGB(24, 48, 32),
		Color3.fromRGB(28, 54, 36),
		Color3.fromRGB(20, 42, 28),
	}
	local baseLeafColor = foliagePalette[rng:NextInteger(1, #foliagePalette)]

	for tier = 1, 4 do
		local ratio = (tier - 1) / 3
		local tierY = GROUND_Y + trunkHeight * (0.42 + ratio * 0.56)
		local width = (8.8 - ratio * 5.2) * scale
		local height = (3.6 - ratio * 0.7) * scale
		local leafCf = CFrame.new(pos.X, tierY, pos.Z) * CFrame.Angles(0, yaw + tier * 0.55, 0)
		makePart(model, "Foliage_" .. tostring(tier), Vector3.new(width, height, width), leafCf, baseLeafColor, Enum.Material.Grass, false)
	end
end

local function buildBoulder(parent: Instance, pos: Vector3, size: Vector3, yawDeg: number, cursed: boolean)
	local color = if cursed then Color3.fromRGB(48, 52, 58) else Color3.fromRGB(76, 80, 74)
	local mat = if cursed then Enum.Material.Basalt else Enum.Material.Slate
	local cf = CFrame.new(pos.X, GROUND_Y + size.Y * 0.38, pos.Z) * CFrame.Angles(math.rad(6), math.rad(yawDeg), math.rad(-5))
	makePart(parent, "Boulder", size, cf, color, mat, true)
end

local function buildTabooBoard(parent: Instance, pos: Vector3, yawDeg: number)
	local model = Instance.new("Model")
	model.Name = "PapanPantangan"
	model.Parent = parent

	local cf = CFrame.new(pos) * CFrame.Angles(0, math.rad(yawDeg), 0)
	makePart(model, "LeftPost", Vector3.new(0.55, 7.6, 0.55), cf * CFrame.new(-4.4, 3.8, 0), Color3.fromRGB(68, 46, 30), Enum.Material.Wood)
	makePart(model, "RightPost", Vector3.new(0.55, 7.6, 0.55), cf * CFrame.new(4.4, 3.8, 0), Color3.fromRGB(68, 46, 30), Enum.Material.Wood)
	makePart(model, "RoofOverhang", Vector3.new(10.6, 0.45, 2.4), cf * CFrame.new(0, 7.8, -0.15) * CFrame.Angles(math.rad(-10), 0, 0), Color3.fromRGB(58, 40, 28), Enum.Material.WoodPlanks)

	local board = makePart(model, "BoardPanel", Vector3.new(8.6, 4.6, 0.35), cf * CFrame.new(0, 4.8, 0), Color3.fromRGB(36, 26, 20), Enum.Material.WoodPlanks)
	local data = StoryDialogues.TabooBoard

	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 42
	gui.LightInfluence = 0.25
	gui.Adornee = board
	gui.Parent = board

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(26, 20, 18)
	bg.BorderSizePixel = 0
	bg.Parent = gui

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(0.92, 0, 0.18, 0)
	title.Position = UDim2.new(0.04, 0, 0.04, 0)
	title.BackgroundTransparency = 1
	title.Text = data.title
	title.TextColor3 = Color3.fromRGB(235, 196, 118)
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.Parent = bg

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(0.92, 0, 0.1, 0)
	sub.Position = UDim2.new(0.04, 0, 0.22, 0)
	sub.BackgroundTransparency = 1
	sub.Text = data.subtitle
	sub.TextColor3 = Color3.fromRGB(178, 172, 160)
	sub.Font = Enum.Font.GothamMedium
	sub.TextScaled = true
	sub.Parent = bg

	local rulesText = table.concat(data.rules, "\n")
	local rules = Instance.new("TextLabel")
	rules.Size = UDim2.new(0.9, 0, 0.46, 0)
	rules.Position = UDim2.new(0.05, 0, 0.35, 0)
	rules.BackgroundTransparency = 1
	rules.Text = rulesText
	rules.TextColor3 = Color3.fromRGB(242, 236, 224)
	rules.Font = Enum.Font.GothamBold
	rules.TextXAlignment = Enum.TextXAlignment.Left
	rules.TextWrapped = true
	rules.TextScaled = true
	rules.Parent = bg

	local footer = Instance.new("TextLabel")
	footer.Size = UDim2.new(0.92, 0, 0.13, 0)
	footer.Position = UDim2.new(0.04, 0, 0.84, 0)
	footer.BackgroundTransparency = 1
	footer.Text = data.footer
	footer.TextColor3 = Color3.fromRGB(224, 78, 72)
	footer.Font = Enum.Font.GothamBlack
	footer.TextScaled = true
	footer.Parent = bg

	buildLantern(model, "TabooLantern", (cf * CFrame.new(0, 7.1, -0.9)).Position, Color3.fromRGB(255, 196, 115), 22, 1.8)
end

local function buildBasecamp(mapFolder: Folder)
	local zone = Instance.new("Folder")
	zone.Name = "Basecamp"
	zone.Parent = mapFolder

	makePart(zone, "BasecampDeck", Vector3.new(36, 0.5, 28), CFrame.new(0, GROUND_Y + 0.25, 24), Color3.fromRGB(92, 68, 48), Enum.Material.WoodPlanks)
	makeWedge(zone, "DeckRamp", Vector3.new(12, 0.5, 3.6), CFrame.new(0, GROUND_Y + 0.25, 8.2), Color3.fromRGB(86, 62, 42), Enum.Material.WoodPlanks)

	local spawnLocation = Instance.new("SpawnLocation")
	spawnLocation.Name = "BasecampSpawn"
	spawnLocation.Size = Vector3.new(10, 1, 10)
	spawnLocation.Position = Vector3.new(0, GROUND_Y + 1.0, 26)
	spawnLocation.Anchored = true
	spawnLocation.CanCollide = false
	spawnLocation.Neutral = true
	spawnLocation.Duration = 0
	spawnLocation.Transparency = 1
	spawnLocation.Parent = zone

	local cabinCf = CFrame.new(-11, GROUND_Y + 0.5, 28)
	makePart(zone, "CabinBackWall", Vector3.new(12, 8.5, 0.7), cabinCf * CFrame.new(0, 4.25, 4.5), Color3.fromRGB(84, 58, 40), Enum.Material.WoodPlanks)
	makePart(zone, "CabinLeftWall", Vector3.new(0.7, 8.5, 9), cabinCf * CFrame.new(-5.7, 4.25, 0), Color3.fromRGB(84, 58, 40), Enum.Material.WoodPlanks)
	makePart(zone, "CabinRightWall", Vector3.new(0.7, 8.5, 9), cabinCf * CFrame.new(5.7, 4.25, 0), Color3.fromRGB(84, 58, 40), Enum.Material.WoodPlanks)
	makePart(zone, "CabinRoof", Vector3.new(14, 0.5, 11.5), cabinCf * CFrame.new(0, 8.9, -0.3) * CFrame.Angles(math.rad(-8), 0, 0), Color3.fromRGB(68, 74, 78), Enum.Material.CorrodedMetal)
	makePart(zone, "RadioDesk", Vector3.new(4.8, 2.2, 2.2), cabinCf * CFrame.new(0, 1.1, 2.5), Color3.fromRGB(72, 50, 34), Enum.Material.Wood)
	makePart(zone, "RadioUnit", Vector3.new(1.2, 0.7, 0.8), cabinCf * CFrame.new(-0.8, 2.55, 2.5), Color3.fromRGB(36, 40, 44), Enum.Material.Metal)
	makePart(zone, "RadioLed", Vector3.new(0.18, 0.18, 0.18), cabinCf * CFrame.new(-0.4, 2.65, 2.08), Color3.fromRGB(75, 230, 120), Enum.Material.Neon, false)
	makePart(zone, "SupplyCrateA", Vector3.new(2.4, 2.0, 2.4), cabinCf * CFrame.new(3.8, 1.0, 2.4), Color3.fromRGB(112, 82, 48), Enum.Material.WoodPlanks)
	makePart(zone, "SupplyCrateB", Vector3.new(2.0, 1.6, 2.0), cabinCf * CFrame.new(3.9, 2.8, 2.5) * CFrame.Angles(0, math.rad(14), 0), Color3.fromRGB(102, 74, 44), Enum.Material.WoodPlanks)
	buildLantern(zone, "CabinLantern", (cabinCf * CFrame.new(0, 7.6, -2.8)).Position, Color3.fromRGB(255, 198, 126), 28, 2.2)

	local fireCenter = Vector3.new(10.5, GROUND_Y + 0.5, 22)
	for i = 1, 8 do
		local ang = (i / 8) * math.pi * 2
		local stonePos = fireCenter + Vector3.new(math.cos(ang) * 2.1, 0.35, math.sin(ang) * 2.1)
		makePart(zone, "FireStone", Vector3.new(0.95, 0.7, 0.95), CFrame.new(stonePos) * CFrame.Angles(0, ang, 0), Color3.fromRGB(72, 74, 72), Enum.Material.Slate)
	end
	makePart(zone, "FireLog1", Vector3.new(0.45, 0.45, 2.6), CFrame.new(fireCenter + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, math.rad(35), 0), Color3.fromRGB(48, 32, 22), Enum.Material.Wood, false)
	makePart(zone, "FireLog2", Vector3.new(0.45, 0.45, 2.6), CFrame.new(fireCenter + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, math.rad(-40), 0), Color3.fromRGB(48, 32, 22), Enum.Material.Wood, false)
	local emberCore = makePart(zone, "CampfireCore", Vector3.new(1.3, 0.45, 1.3), CFrame.new(fireCenter + Vector3.new(0, 0.45, 0)), Color3.fromRGB(255, 126, 42), Enum.Material.Neon, false)
	addPointLight(emberCore, Color3.fromRGB(255, 148, 66), 34, 2.6, true)

	local flame = Instance.new("Fire")
	flame.Size = 3.5
	flame.Heat = 6
	flame.Color = Color3.fromRGB(255, 140, 48)
	flame.SecondaryColor = Color3.fromRGB(255, 210, 110)
	flame.Parent = emberCore

	makePart(zone, "BenchNorth", Vector3.new(5.5, 1.2, 1.4), CFrame.new(fireCenter + Vector3.new(0, 0.6, -4.6)), Color3.fromRGB(84, 58, 38), Enum.Material.Wood)
	makePart(zone, "BenchEast", Vector3.new(1.4, 1.2, 5.5), CFrame.new(fireCenter + Vector3.new(4.6, 0.6, 0)), Color3.fromRGB(84, 58, 38), Enum.Material.Wood)

	buildTabooBoard(zone, Vector3.new(11.5, GROUND_Y + 0.5, 12.2), 156)

	local gateCf = CFrame.new(0, GROUND_Y, 6)
	makePart(zone, "GateLeftPost", Vector3.new(0.9, 10.5, 0.9), gateCf * CFrame.new(-6.8, 5.25, 0), Color3.fromRGB(68, 46, 30), Enum.Material.Wood)
	makePart(zone, "GateRightPost", Vector3.new(0.9, 10.5, 0.9), gateCf * CFrame.new(6.8, 5.25, 0), Color3.fromRGB(68, 46, 30), Enum.Material.Wood)
	local gateHeader = makePart(zone, "GateHeader", Vector3.new(15.2, 2.2, 0.65), gateCf * CFrame.new(0, 9.6, 0), Color3.fromRGB(54, 38, 26), Enum.Material.WoodPlanks)
	attachSignText(gateHeader, StoryDialogues.Signposts.BasecampGate, Enum.NormalId.Front, Color3.fromRGB(242, 224, 178), Color3.fromRGB(38, 27, 20))
	attachSignText(gateHeader, StoryDialogues.Signposts.BasecampGate, Enum.NormalId.Back, Color3.fromRGB(242, 224, 178), Color3.fromRGB(38, 27, 20))
	buildLantern(zone, "GateLanternL", (gateCf * CFrame.new(-6.2, 8.2, 0.8)).Position, Color3.fromRGB(255, 194, 118), 22, 1.8)
	buildLantern(zone, "GateLanternR", (gateCf * CFrame.new(6.2, 8.2, 0.8)).Position, Color3.fromRGB(255, 194, 118), 22, 1.8)
end

local function buildPos1(mapFolder: Folder)
	local zone = Instance.new("Folder")
	zone.Name = "Pos1_GerbangPinus"
	zone.Parent = mapFolder

	local center = Vector3.new(19, GROUND_Y, -60)
	makePart(zone, "Pos1Floor", Vector3.new(14, 0.35, 12), CFrame.new(center + Vector3.new(0, 0.175, 0)), Color3.fromRGB(84, 62, 44), Enum.Material.WoodPlanks)

	local corners = {
		Vector3.new(-6.2, 4, -5.2),
		Vector3.new(6.2, 4, -5.2),
		Vector3.new(-6.2, 4, 5.2),
		Vector3.new(6.2, 4, 5.2),
	}
	for i, offset in ipairs(corners) do
		makePart(zone, "Post_" .. tostring(i), Vector3.new(0.6, 8, 0.6), CFrame.new(center + offset), Color3.fromRGB(66, 46, 32), Enum.Material.Wood)
	end
	makePart(zone, "Pos1Roof", Vector3.new(15.6, 0.45, 13.6), CFrame.new(center + Vector3.new(0, 8.35, 0)) * CFrame.Angles(0, 0, math.rad(-6)), Color3.fromRGB(64, 72, 74), Enum.Material.CorrodedMetal)
	makePart(zone, "Pos1Table", Vector3.new(4.4, 2.0, 2.6), CFrame.new(center + Vector3.new(1.0, 1.35, 0)), Color3.fromRGB(78, 56, 38), Enum.Material.WoodPlanks)
	makePart(zone, "Pos1Bench", Vector3.new(6.4, 1.1, 1.5), CFrame.new(center + Vector3.new(-1.2, 0.9, 3.8)), Color3.fromRGB(78, 56, 38), Enum.Material.Wood)
	makePart(zone, "OldBackpack", Vector3.new(1.4, 1.8, 0.9), CFrame.new(center + Vector3.new(-4.8, 1.25, -3.5)) * CFrame.Angles(math.rad(-12), math.rad(28), 0), Color3.fromRGB(58, 72, 52), Enum.Material.Fabric)
	buildLantern(zone, "Pos1Lantern", center + Vector3.new(0.8, 7.2, 0), Color3.fromRGB(235, 188, 118), 24, 1.5)

	buildSignpost(zone, "Pos1Sign", Vector3.new(11, GROUND_Y, -53), 38, StoryDialogues.Signposts.Pos1)
end

local function buildWarungGaib(mapFolder: Folder)
	local zone = Instance.new("Folder")
	zone.Name = "WarungGaib"
	zone.Parent = mapFolder

	local center = Vector3.new(0, GROUND_Y, -91.5)
	makePart(zone, "WarungFloor", Vector3.new(11, 0.3, 8), CFrame.new(center + Vector3.new(0, 0.15, 0)), Color3.fromRGB(62, 46, 36), Enum.Material.WoodPlanks)
	makePart(zone, "WarungBack", Vector3.new(10.5, 7.2, 0.45), CFrame.new(center + Vector3.new(0, 3.75, -3.6)), Color3.fromRGB(56, 42, 32), Enum.Material.Wood)
	makePart(zone, "WarungSideL", Vector3.new(0.45, 7.2, 7.4), CFrame.new(center + Vector3.new(-5.1, 3.75, 0)), Color3.fromRGB(56, 42, 32), Enum.Material.Wood)
	makePart(zone, "WarungSideR", Vector3.new(0.45, 7.2, 7.4), CFrame.new(center + Vector3.new(5.1, 3.75, 0)), Color3.fromRGB(56, 42, 32), Enum.Material.Wood)
	makePart(zone, "WarungRoof", Vector3.new(12.6, 0.35, 10.2), CFrame.new(center + Vector3.new(0, 7.55, 0.4)) * CFrame.Angles(math.rad(8), 0, 0), Color3.fromRGB(48, 52, 46), Enum.Material.Fabric)
	makePart(zone, "WarungCounter", Vector3.new(9.6, 2.3, 1.8), CFrame.new(center + Vector3.new(0, 1.3, 3.4)), Color3.fromRGB(68, 48, 34), Enum.Material.WoodPlanks)
	makePart(zone, "WarungBench", Vector3.new(8.2, 1.1, 1.3), CFrame.new(center + Vector3.new(0, 0.7, 5.7)), Color3.fromRGB(64, 44, 30), Enum.Material.Wood)

	makePart(zone, "KettleProp", Vector3.new(0.9, 1.0, 0.9), CFrame.new(center + Vector3.new(-2.8, 2.95, 3.2)), Color3.fromRGB(130, 134, 138), Enum.Material.Metal, false)
	makePart(zone, "ShadowFigureBody", Vector3.new(1.7, 4.4, 1.0), CFrame.new(center + Vector3.new(2.2, 2.5, -1.6)), Color3.fromRGB(18, 16, 20), Enum.Material.Fabric, false)
	local shadowHead = makePart(zone, "ShadowFigureHead", Vector3.new(1.15, 1.15, 1.15), CFrame.new(center + Vector3.new(2.2, 5.3, -1.6)), Color3.fromRGB(14, 12, 16), Enum.Material.SmoothPlastic, false)
	shadowHead.Shape = Enum.PartType.Ball

	buildLantern(zone, "WarungOilLamp", center + Vector3.new(-1.8, 6.4, 3.6), Color3.fromRGB(235, 132, 56), 24, 1.7)
	buildSignpost(zone, "WarungTrailWarn", Vector3.new(-9.5, GROUND_Y, -82), -28, StoryDialogues.Signposts.WarungWarning, Color3.fromRGB(238, 180, 110))
end

local function buildForestCamp(mapFolder: Folder)
	local zone = Instance.new("Folder")
	zone.Name = "CollapsedBivouac"
	zone.Parent = mapFolder

	local center = Vector3.new(-28, GROUND_Y, -114)
	makePart(zone, "TarpLeft", Vector3.new(5.5, 0.16, 6.5), CFrame.new(center + Vector3.new(-2.8, 1.5, -2.5)) * CFrame.Angles(0, math.rad(16), math.rad(36)), Color3.fromRGB(48, 64, 72), Enum.Material.Fabric)
	makePart(zone, "TarpRight", Vector3.new(5.5, 0.16, 6.5), CFrame.new(center + Vector3.new(0.4, 1.5, -3.5)) * CFrame.Angles(0, math.rad(16), math.rad(-36)), Color3.fromRGB(48, 64, 72), Enum.Material.Fabric)
	makePart(zone, "ColdAshPit", Vector3.new(2.4, 0.25, 2.4), CFrame.new(center + Vector3.new(1.5, 0.12, 2.0)), Color3.fromRGB(36, 36, 38), Enum.Material.Slate, false)
	makePart(zone, "FallenTrunk", Vector3.new(1.4, 1.4, 9.5), CFrame.new(center + Vector3.new(-4.5, 0.65, 3.2)) * CFrame.Angles(0, math.rad(72), 0), Color3.fromRGB(64, 46, 32), Enum.Material.Wood)
	makePart(zone, "PhotoStump", Vector3.new(2.2, 0.9, 2.2), CFrame.new(center + Vector3.new(0, 0.45, 0)), Color3.fromRGB(68, 48, 34), Enum.Material.Wood)
end

local function buildPos2(mapFolder: Folder)
	local zone = Instance.new("Folder")
	zone.Name = "Pos2_LembahKabut"
	zone.Parent = mapFolder

	local center = Vector3.new(18, GROUND_Y, -152)
	makePart(zone, "Pos2Floor", Vector3.new(13, 0.3, 11), CFrame.new(center + Vector3.new(0, 0.15, 0)), Color3.fromRGB(66, 54, 44), Enum.Material.WoodPlanks)
	makePart(zone, "PostA", Vector3.new(0.55, 7.2, 0.55), CFrame.new(center + Vector3.new(-5.6, 3.6, -4.6)), Color3.fromRGB(58, 44, 34), Enum.Material.Wood)
	makePart(zone, "PostB", Vector3.new(0.55, 7.2, 0.55), CFrame.new(center + Vector3.new(5.6, 3.6, -4.6)), Color3.fromRGB(58, 44, 34), Enum.Material.Wood)
	makePart(zone, "PostC", Vector3.new(0.55, 5.8, 0.55), CFrame.new(center + Vector3.new(-5.6, 2.9, 4.6)), Color3.fromRGB(58, 44, 34), Enum.Material.Wood)
	makePart(zone, "BrokenRoof", Vector3.new(14.5, 0.4, 12.2), CFrame.new(center + Vector3.new(0.2, 6.9, -0.3)) * CFrame.Angles(math.rad(14), 0, math.rad(-10)), Color3.fromRGB(54, 58, 62), Enum.Material.CorrodedMetal)
	makePart(zone, "CompassCrate", Vector3.new(2.6, 1.6, 2.4), CFrame.new(center + Vector3.new(0, 1.1, 0)), Color3.fromRGB(76, 58, 40), Enum.Material.WoodPlanks)

	buildSignpost(zone, "Pos2Sign", Vector3.new(9, GROUND_Y, -146), 30, StoryDialogues.Signposts.Pos2, Color3.fromRGB(240, 198, 124))
end

local function buildFogDimensionAndTower(mapFolder: Folder)
	local zone = Instance.new("Folder")
	zone.Name = "ZonaDimensiKabut"
	zone.Parent = mapFolder

	makePart(zone, "CursedBasaltGround", Vector3.new(250, 0.08, 108), CFrame.new(0, GROUND_Y + 0.03, -222), Color3.fromRGB(36, 40, 44), Enum.Material.Basalt, false)

	local gateCf = CFrame.new(0, GROUND_Y, -171)
	makePart(zone, "ThresholdRockL", Vector3.new(7, 11, 6), gateCf * CFrame.new(-10.5, 5.2, 0) * CFrame.Angles(0, math.rad(18), math.rad(8)), Color3.fromRGB(48, 52, 56), Enum.Material.Slate)
	makePart(zone, "ThresholdRockR", Vector3.new(7, 12, 6), gateCf * CFrame.new(10.5, 5.6, 0) * CFrame.Angles(0, math.rad(-22), math.rad(-9)), Color3.fromRGB(48, 52, 56), Enum.Material.Slate)
	buildSignpost(zone, "FogThresholdSign", Vector3.new(-8.5, GROUND_Y, -166), -22, StoryDialogues.Signposts.FogThreshold, Color3.fromRGB(235, 112, 102))

	local monolithPositions = {
		{ pos = Vector3.new(-24, GROUND_Y, -184), size = Vector3.new(2.2, 11, 2.2), tilt = 10 },
		{ pos = Vector3.new(25, GROUND_Y, -192), size = Vector3.new(2.4, 13, 2.4), tilt = -12 },
		{ pos = Vector3.new(-22, GROUND_Y, -224), size = Vector3.new(2.6, 12, 2.6), tilt = 8 },
		{ pos = Vector3.new(24, GROUND_Y, -230), size = Vector3.new(2.2, 14, 2.2), tilt = -9 },
	}
	for i, m in ipairs(monolithPositions) do
		makePart(
			zone,
			"StoneMonolith_" .. tostring(i),
			m.size,
			CFrame.new(m.pos + Vector3.new(0, m.size.Y * 0.45, 0)) * CFrame.Angles(math.rad(m.tilt), math.rad(i * 37), math.rad(-m.tilt * 0.5)),
			Color3.fromRGB(44, 48, 54),
			Enum.Material.Basalt
		)
	end

	local towerCenter = Vector3.new(0, GROUND_Y, -248)
	makePart(zone, "TowerPad", Vector3.new(18, 0.4, 16), CFrame.new(towerCenter + Vector3.new(0, 0.2, 2)), Color3.fromRGB(84, 88, 92), Enum.Material.Concrete)
	local towerHeight = 46
	local legOffsets = {
		Vector3.new(-4.2, 0, -4.2),
		Vector3.new(4.2, 0, -4.2),
		Vector3.new(-4.2, 0, 4.2),
		Vector3.new(4.2, 0, 4.2),
	}
	for i, offset in ipairs(legOffsets) do
		local bottom = towerCenter + offset
		local top = towerCenter + Vector3.new(offset.X * 0.28, towerHeight, offset.Z * 0.28)
		local mid = (bottom + top) * 0.5
		local len = (top - bottom).Magnitude
		makePart(zone, "TowerLeg_" .. tostring(i), Vector3.new(0.65, 0.65, len), CFrame.lookAt(mid, top), Color3.fromRGB(115, 48, 44), Enum.Material.Metal)
	end

	for level = 1, 5 do
		local ratio = level / 5.5
		local y = GROUND_Y + towerHeight * ratio
		local span = 8.4 * (1 - ratio * 0.72)
		makePart(zone, "TowerBraceN_" .. tostring(level), Vector3.new(span, 0.35, 0.35), CFrame.new(towerCenter.X, y, towerCenter.Z - span * 0.5), Color3.fromRGB(130, 134, 138), Enum.Material.Metal, false)
		makePart(zone, "TowerBraceS_" .. tostring(level), Vector3.new(span, 0.35, 0.35), CFrame.new(towerCenter.X, y, towerCenter.Z + span * 0.5), Color3.fromRGB(130, 134, 138), Enum.Material.Metal, false)
		makePart(zone, "TowerBraceW_" .. tostring(level), Vector3.new(0.35, 0.35, span), CFrame.new(towerCenter.X - span * 0.5, y, towerCenter.Z), Color3.fromRGB(130, 134, 138), Enum.Material.Metal, false)
		makePart(zone, "TowerBraceE_" .. tostring(level), Vector3.new(0.35, 0.35, span), CFrame.new(towerCenter.X + span * 0.5, y, towerCenter.Z), Color3.fromRGB(130, 134, 138), Enum.Material.Metal, false)
	end

	makePart(zone, "TowerMast", Vector3.new(0.45, 11, 0.45), CFrame.new(towerCenter + Vector3.new(0, towerHeight + 5.5, 0)), Color3.fromRGB(165, 170, 176), Enum.Material.Metal, false)
	local aviationBulb = makePart(zone, "TowerAviationBeacon", Vector3.new(1.4, 1.4, 1.4), CFrame.new(towerCenter + Vector3.new(0, towerHeight + 11.2, 0)), Color3.fromRGB(255, 58, 52), Enum.Material.Neon, false)
	aviationBulb.Shape = Enum.PartType.Ball
	addPointLight(aviationBulb, Color3.fromRGB(255, 68, 60), 48, 2.8, false)

	buildSignpost(zone, "TowerSign", Vector3.new(-9, GROUND_Y, -238), -20, StoryDialogues.Signposts.SignalTower, Color3.fromRGB(145, 224, 172))
end

local function buildRelayStructure(parent: Instance, name: string, beaconCore: BasePart)
	local model = Instance.new("Model")
	model.Name = name .. "_Rig"
	model.Parent = parent

	local pos = beaconCore.Position
	local groundPos = Vector3.new(pos.X, GROUND_Y, pos.Z)
	makePart(model, "BasePedestal", Vector3.new(3.8, 0.6, 3.8), CFrame.new(groundPos + Vector3.new(0, 0.3, 0)), Color3.fromRGB(64, 68, 74), Enum.Material.Concrete)
	makePart(model, "MastPole", Vector3.new(0.45, 10.5, 0.45), CFrame.new(groundPos + Vector3.new(0, 5.4, -0.7)), Color3.fromRGB(92, 96, 102), Enum.Material.Metal)
	makePart(model, "SolarPanel", Vector3.new(2.8, 0.16, 1.6), CFrame.new(groundPos + Vector3.new(0, 8.6, -0.7)) * CFrame.Angles(math.rad(28), 0, 0), Color3.fromRGB(28, 46, 76), Enum.Material.Glass, false)
	local tipLightPart = makePart(model, "RelayTip", Vector3.new(0.95, 0.95, 0.95), CFrame.new(groundPos + Vector3.new(0, 10.8, -0.7)), Color3.fromRGB(220, 66, 58), Enum.Material.Neon, false)
	tipLightPart.Shape = Enum.PartType.Ball

	local relayLight = addPointLight(tipLightPart, Color3.fromRGB(235, 72, 64), 30, 2.0, false)

	local att0 = Instance.new("Attachment")
	att0.Position = Vector3.new(0, 0.4, 0)
	att0.Parent = tipLightPart

	local att1 = Instance.new("Attachment")
	att1.Position = Vector3.new(0, 90, 0)
	att1.Parent = tipLightPart

	local beam = Instance.new("Beam")
	beam.Attachment0 = att0
	beam.Attachment1 = att1
	beam.Width0 = 1.4
	beam.Width1 = 4.6
	beam.FaceCamera = true
	beam.LightEmission = 1
	beam.Color = ColorSequence.new(Color3.fromRGB(90, 245, 145))
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	beam.Enabled = false
	beam.Parent = tipLightPart

	beaconCore:GetPropertyChangedSignal("Color"):Connect(function()
		local c = beaconCore.Color
		if c.G > c.R then
			tipLightPart.Color = Color3.fromRGB(80, 240, 138)
			relayLight.Color = Color3.fromRGB(80, 240, 138)
			relayLight.Brightness = 3.0
			relayLight.Range = 42
			beam.Enabled = true
		end
	end)
end

local function buildPerimeterCliffs(mapFolder: Folder)
	local cliffs = Instance.new("Folder")
	cliffs.Name = "MountainPerimeter"
	cliffs.Parent = mapFolder

	local wallSpecs = {
		{ name = "WestWall", size = Vector3.new(24, 54, 340), pos = Vector3.new(-126, 26, -105) },
		{ name = "EastWall", size = Vector3.new(24, 54, 340), pos = Vector3.new(126, 26, -105) },
		{ name = "SouthWall", size = Vector3.new(276, 46, 24), pos = Vector3.new(0, 22, 56) },
		{ name = "NorthSummitRidge", size = Vector3.new(276, 68, 28), pos = Vector3.new(0, 33, -276) },
	}
	for _, spec in ipairs(wallSpecs) do
		makePart(cliffs, spec.name, spec.size, CFrame.new(spec.pos), Color3.fromRGB(42, 48, 46), Enum.Material.Slate)
	end

	local rng = Random.new(918273)
	for z = 44, -264, -20 do
		for _, side in ipairs({ -1, 1 }) do
			local x = side * (104 + rng:NextNumber(0, 14))
			local h = rng:NextNumber(22, 46)
			local w = rng:NextNumber(16, 28)
			local d = rng:NextNumber(18, 28)
			makePart(
				cliffs,
				"CliffButtress",
				Vector3.new(w, h, d),
				CFrame.new(x, h * 0.45, z) * CFrame.Angles(0, rng:NextNumber(-0.3, 0.3), math.rad(side * rng:NextNumber(6, 14))),
				Color3.fromRGB(48, 54, 50),
				Enum.Material.Rock
			)
		end
	end
end

function MapBuilder.BindDynamicEffects()
	local markers = workspace:FindFirstChild("WorldMarkers")
	local mapFolder = workspace:FindFirstChild("GunungSaringanMap")
	if not markers then
		return
	end

	for i = 1, 4 do
		local cluePart = markers:FindFirstChild("Clue_" .. tostring(i))
		local glow = cluePart and cluePart:FindFirstChildOfClass("PointLight")
		if cluePart and glow then
			cluePart:GetPropertyChangedSignal("Transparency"):Connect(function()
				if cluePart.Transparency >= 0.5 then
					glow.Enabled = false
				end
			end)
		end
	end

	local relayFolder = mapFolder and mapFolder:FindFirstChild("EmergencyRelays")
	if relayFolder then
		for i = 1, 3 do
			local name = "Beacon_" .. tostring(i)
			local core = markers:FindFirstChild(name)
			local rig = relayFolder:FindFirstChild(name .. "_Rig")
			local tip = rig and rig:FindFirstChild("RelayTip")
			local light = tip and tip:FindFirstChildOfClass("PointLight")
			local beam = tip and tip:FindFirstChildOfClass("Beam")
			if core and core:IsA("BasePart") and tip and tip:IsA("BasePart") and light and beam then
				core:GetPropertyChangedSignal("Color"):Connect(function()
					local c = core.Color
					if c.G > c.R then
						tip.Color = Color3.fromRGB(80, 240, 138)
						light.Color = Color3.fromRGB(80, 240, 138)
						light.Brightness = 3.0
						light.Range = 42
						beam.Enabled = true
					end
				end)
			end
		end
	end
end

function MapBuilder.BuildStarterBlockout()
	if workspace:FindFirstChild("WorldMarkers") then
		MapBuilder.BindDynamicEffects()
		return
	end

	local mapFolder = Instance.new("Folder")
	mapFolder.Name = "GunungSaringanMap"
	mapFolder.Parent = workspace

	local markers = Instance.new("Folder")
	markers.Name = "WorldMarkers"
	markers.Parent = workspace

	makePart(mapFolder, "TrailGround", Vector3.new(280, 2, 350), CFrame.new(0, 0, -105), Color3.fromRGB(42, 52, 38), Enum.Material.Grass)

	local trailFolder = Instance.new("Folder")
	trailFolder.Name = "TrailNetwork"
	trailFolder.Parent = mapFolder

	local mainWaypoints = {
		Vector2.new(0, 10),
		Vector2.new(0, -8),
		Vector2.new(-10, -26),
		Vector2.new(-2, -44),
		Vector2.new(12, -58),
		Vector2.new(4, -76),
		Vector2.new(-1, -86),
		Vector2.new(-16, -108),
		Vector2.new(-6, -132),
		Vector2.new(12, -150),
		Vector2.new(0, -172),
		Vector2.new(0, -205),
		Vector2.new(0, -240),
	}
	for i = 1, #mainWaypoints - 1 do
		local isFog = mainWaypoints[i].Y <= -170
		buildTrailSegment(
			trailFolder,
			mainWaypoints[i],
			mainWaypoints[i + 1],
			if isFog then 7.5 else 9.0,
			if isFog then Color3.fromRGB(52, 54, 58) else Color3.fromRGB(82, 66, 50),
			if isFog then Enum.Material.Slate else Enum.Material.Ground
		)
	end

	buildTrailSegment(trailFolder, Vector2.new(0, -205), Vector2.new(-42, -190), 6.5, Color3.fromRGB(52, 54, 58), Enum.Material.Slate)
	buildTrailSegment(trailFolder, Vector2.new(0, -205), Vector2.new(40, -210), 6.5, Color3.fromRGB(52, 54, 58), Enum.Material.Slate)

	local ribbonSpots = {
		{ pos = Vector3.new(-6, GROUND_Y, -14), yaw = 20 },
		{ pos = Vector3.new(-14, GROUND_Y, -34), yaw = -15 },
		{ pos = Vector3.new(6, GROUND_Y, -50), yaw = 30 },
		{ pos = Vector3.new(8, GROUND_Y, -72), yaw = -25 },
		{ pos = Vector3.new(-12, GROUND_Y, -100), yaw = 18 },
		{ pos = Vector3.new(-10, GROUND_Y, -126), yaw = -12 },
		{ pos = Vector3.new(6, GROUND_Y, -142), yaw = 22 },
		{ pos = Vector3.new(5, GROUND_Y, -162), yaw = -18 },
	}
	for _, r in ipairs(ribbonSpots) do
		buildTrailRibbon(trailFolder, r.pos, r.yaw)
	end

	buildBasecamp(mapFolder)
	buildPos1(mapFolder)
	buildWarungGaib(mapFolder)
	buildForestCamp(mapFolder)
	buildPos2(mapFolder)
	buildFogDimensionAndTower(mapFolder)
	buildPerimeterCliffs(mapFolder)

	local clueSpecs = {
		{
			name = "Clue_1",
			pos = Vector3.new(-15, GROUND_Y + 1.35, -26),
			size = Vector3.new(1.8, 0.55, 1.4),
			color = Color3.fromRGB(196, 62, 68),
			material = Enum.Material.Fabric,
			lightColor = Color3.fromRGB(255, 190, 120),
		},
		{
			name = "Clue_2",
			pos = Vector3.new(20, GROUND_Y + 2.55, -60),
			size = Vector3.new(1.5, 0.35, 1.1),
			color = Color3.fromRGB(224, 206, 162),
			material = Enum.Material.SmoothPlastic,
			lightColor = Color3.fromRGB(255, 224, 148),
		},
		{
			name = "Clue_3",
			pos = Vector3.new(-28, GROUND_Y + 1.0, -114),
			size = Vector3.new(1.3, 0.25, 1.6),
			color = Color3.fromRGB(220, 212, 192),
			material = Enum.Material.SmoothPlastic,
			lightColor = Color3.fromRGB(235, 210, 155),
		},
		{
			name = "Clue_4",
			pos = Vector3.new(18, GROUND_Y + 2.1, -152),
			size = Vector3.new(1.2, 0.38, 1.2),
			color = Color3.fromRGB(214, 174, 88),
			material = Enum.Material.Metal,
			lightColor = Color3.fromRGB(255, 212, 122),
		},
	}

	makePart(mapFolder, "Clue1Stake", Vector3.new(0.4, 2.2, 0.4), CFrame.new(-15, GROUND_Y + 0.9, -26) * CFrame.Angles(0, 0, math.rad(14)), Color3.fromRGB(72, 52, 36), Enum.Material.Wood, false)

	for _, spec in ipairs(clueSpecs) do
		local cluePart = makePart(markers, spec.name, spec.size, CFrame.new(spec.pos), spec.color, spec.material, false)
		local glow = addPointLight(cluePart, spec.lightColor, 14, 1.4, false)
		cluePart:GetPropertyChangedSignal("Transparency"):Connect(function()
			if cluePart.Transparency >= 0.5 then
				glow.Enabled = false
			end
		end)
	end

	local offering = makePart(markers, "StrangerOffering", Vector3.new(1.8, 0.85, 1.6), CFrame.new(0, GROUND_Y + 2.85, -88.1), Color3.fromRGB(74, 108, 56), Enum.Material.Fabric, false)
	addPointLight(offering, Color3.fromRGB(210, 74, 58), 14, 1.5, false)

	local beaconPositions = {
		Beacon_1 = Vector3.new(-42, GROUND_Y + 2.2, -190),
		Beacon_2 = Vector3.new(40, GROUND_Y + 2.2, -210),
		Beacon_3 = Vector3.new(0, GROUND_Y + 2.2, -242),
	}
	local relayFolder = Instance.new("Folder")
	relayFolder.Name = "EmergencyRelays"
	relayFolder.Parent = mapFolder

	for name, pos in pairs(beaconPositions) do
		local core = makePart(markers, name, Vector3.new(2.2, 3.6, 1.6), CFrame.new(pos), Color3.fromRGB(205, 68, 56), Enum.Material.Metal, true)
		buildRelayStructure(relayFolder, name, core)
	end

	local entitySpawn = makePart(markers, "EntitySpawn", Vector3.new(4, 1, 4), CFrame.new(0, GROUND_Y + 1, -205), Color3.fromRGB(30, 30, 30), Enum.Material.Slate, false)
	entitySpawn.Transparency = 1
	entitySpawn.CastShadow = false

	local keepClearZones = {
		{ x = 0, z = 24, r = 26 },
		{ x = 0, z = 6, r = 13 },
		{ x = 19, z = -60, r = 15 },
		{ x = 20, z = -68, r = 13 },
		{ x = 0, z = -91, r = 15 },
		{ x = -28, z = -114, r = 14 },
		{ x = 18, z = -152, r = 15 },
		{ x = 0, z = -171, r = 14 },
		{ x = 0, z = -205, r = 18 },
		{ x = -42, z = -190, r = 14 },
		{ x = 40, z = -210, r = 14 },
		{ x = 0, z = -245, r = 18 },
	}

	local function distanceToSegment(p: Vector2, a: Vector2, b: Vector2): number
		local ab = b - a
		local denom = ab:Dot(ab)
		if denom < 0.001 then
			return (p - a).Magnitude
		end
		local t = math.clamp((p - a):Dot(ab) / denom, 0, 1)
		return (p - (a + ab * t)).Magnitude
	end

	local function isClearForProp(x: number, z: number): boolean
		local p = Vector2.new(x, z)
		for _, zone in ipairs(keepClearZones) do
			if (p - Vector2.new(zone.x, zone.z)).Magnitude < zone.r then
				return false
			end
		end
		for i = 1, #mainWaypoints - 1 do
			if distanceToSegment(p, mainWaypoints[i], mainWaypoints[i + 1]) < 10.5 then
				return false
			end
		end
		if distanceToSegment(p, Vector2.new(0, -205), Vector2.new(-42, -190)) < 9.5 then
			return false
		end
		if distanceToSegment(p, Vector2.new(0, -205), Vector2.new(40, -210)) < 9.5 then
			return false
		end
		return true
	end

	local forestFolder = Instance.new("Folder")
	forestFolder.Name = "PineForestProps"
	forestFolder.Parent = mapFolder

	local rng = Random.new(4072026)
	for _ = 1, 175 do
		local x = rng:NextNumber(-98, 98)
		local z = rng:NextNumber(-256, 36)
		if isClearForProp(x, z) then
			local inFogZone = z < -168
			local isDead = inFogZone or (z < -125 and rng:NextNumber() < 0.35)
			local scale = rng:NextNumber(0.85, 1.38)
			buildPineTree(forestFolder, Vector3.new(x, GROUND_Y, z), scale, isDead, rng)
		end
	end

	for _ = 1, 48 do
		local x = rng:NextNumber(-94, 94)
		local z = rng:NextNumber(-254, 28)
		if isClearForProp(x, z) then
			local bSize = Vector3.new(rng:NextNumber(2.8, 6.2), rng:NextNumber(2.0, 4.6), rng:NextNumber(2.8, 6.0))
			buildBoulder(forestFolder, Vector3.new(x, GROUND_Y, z), bSize, rng:NextNumber(0, 360), z < -168)
		end
	end

	local mistFolder = Instance.new("Folder")
	mistFolder.Name = "GroundMistEmitters"
	mistFolder.Parent = mapFolder

	buildGroundMist(mistFolder, "ForestMistA", Vector3.new(-4, GROUND_Y + 1.5, -45), Vector3.new(45, 1, 35), Color3.fromRGB(165, 178, 190), 5)
	buildGroundMist(mistFolder, "WarungMist", Vector3.new(0, GROUND_Y + 1.5, -92), Vector3.new(36, 1, 30), Color3.fromRGB(150, 162, 172), 6)
	buildGroundMist(mistFolder, "Pos2Mist", Vector3.new(8, GROUND_Y + 1.5, -148), Vector3.new(48, 1, 36), Color3.fromRGB(132, 146, 160), 7)
	buildGroundMist(mistFolder, "DimensionMistCenter", Vector3.new(0, GROUND_Y + 1.8, -206), Vector3.new(88, 1, 70), Color3.fromRGB(110, 128, 142), 10)
	buildGroundMist(mistFolder, "TowerMist", Vector3.new(0, GROUND_Y + 1.8, -244), Vector3.new(54, 1, 34), Color3.fromRGB(102, 120, 134), 9)
end

return MapBuilder
