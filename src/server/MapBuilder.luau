local MapBuilder = {}

local function makePart(parent: Instance, name: string, size: Vector3, pos: Vector3, color: Color3, material: Enum.Material): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = pos
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.Parent = parent
	return part
end

function MapBuilder.BuildStarterBlockout()
	if workspace:FindFirstChild("WorldMarkers") then
		return
	end

	local mapFolder = Instance.new("Folder")
	mapFolder.Name = "GunungSaringanMap"
	mapFolder.Parent = workspace

	local markers = Instance.new("Folder")
	markers.Name = "WorldMarkers"
	markers.Parent = workspace

	makePart(mapFolder, "TrailGround", Vector3.new(260, 2, 320), Vector3.new(0, 0, -100), Color3.fromRGB(48, 56, 44), Enum.Material.Grass)
	makePart(mapFolder, "BasecampDeck", Vector3.new(36, 1, 28), Vector3.new(0, 1.5, 20), Color3.fromRGB(92, 68, 48), Enum.Material.WoodPlanks)

	local spawnLocation = Instance.new("SpawnLocation")
	spawnLocation.Name = "BasecampSpawn"
	spawnLocation.Size = Vector3.new(8, 1, 8)
	spawnLocation.Position = Vector3.new(0, 2.5, 20)
	spawnLocation.Anchored = true
	spawnLocation.CanCollide = false
	spawnLocation.Neutral = true
	spawnLocation.Transparency = 1
	spawnLocation.Parent = mapFolder

	local cluePositions = {
		Clue_1 = Vector3.new(-18, 2.5, -25),
		Clue_2 = Vector3.new(22, 2.5, -65),
		Clue_3 = Vector3.new(-30, 2.5, -110),
		Clue_4 = Vector3.new(18, 2.5, -155),
	}
	for name, pos in pairs(cluePositions) do
		makePart(markers, name, Vector3.new(2, 2, 2), pos, Color3.fromRGB(235, 195, 95), Enum.Material.Neon)
	end

	makePart(markers, "StrangerOffering", Vector3.new(2.2, 1.2, 2.2), Vector3.new(0, 2, -88), Color3.fromRGB(165, 52, 52), Enum.Material.SmoothPlastic)

	local beaconPositions = {
		Beacon_1 = Vector3.new(-42, 4, -185),
		Beacon_2 = Vector3.new(40, 4, -205),
		Beacon_3 = Vector3.new(0, 4, -235),
	}
	for name, pos in pairs(beaconPositions) do
		makePart(markers, name, Vector3.new(2.5, 6, 2.5), pos, Color3.fromRGB(210, 80, 60), Enum.Material.Metal)
	end

	makePart(markers, "EntitySpawn", Vector3.new(4, 1, 4), Vector3.new(0, 2, -195), Color3.fromRGB(30, 30, 30), Enum.Material.Slate).Transparency = 1
end

return MapBuilder
