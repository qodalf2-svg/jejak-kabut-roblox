local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local story = require(Shared:WaitForChild("StoryDialogues"))
local player = Players.LocalPlayer
local sprintEvent = Remotes.GetEvent("ReportSprint")
local flashlightEvent = Remotes.GetEvent("ToggleFlashlight")

local ink = Color3.fromRGB(13, 23, 24)
local paper = Color3.fromRGB(246, 244, 228)
local brass = Color3.fromRGB(244, 199, 120)
local mint = Color3.fromRGB(131, 220, 185)
local coral = Color3.fromRGB(255, 134, 121)
local muted = Color3.fromRGB(171, 194, 190)
local touch = UserInputService.TouchEnabled

local gui = Instance.new("ScreenGui")
gui.Name = "JejakKabutHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 3
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local function block(parent: Instance, name: string, color: Color3, size: UDim2, position: UDim2)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Size = size
	frame.Position = position
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = color == ink and 0.12 or 0
	frame.Parent = parent
	return frame
end

local function label(parent: Instance, name: string, value: string, color: Color3, size: number)
	local item = Instance.new("TextLabel")
	item.Name = name
	item.BackgroundTransparency = 1
	item.Font = Enum.Font.GothamMedium
	item.TextColor3 = color
	item.Text = value
	item.TextSize = size
	item.TextXAlignment = Enum.TextXAlignment.Left
	item.Size = UDim2.fromScale(1, 1)
	item.Parent = parent
	return item
end

local function button(name: string, caption: string, width: number, height: number)
	local control = Instance.new("TextButton")
	control.Name = name
	control.Text = caption
	control.Font = Enum.Font.GothamBold
	control.TextColor3 = paper
	control.TextSize = 13
	control.Size = UDim2.fromOffset(width, height)
	control.BackgroundColor3 = ink
	control.BackgroundTransparency = 0.1
	control.BorderSizePixel = 0
	control.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = control
	return control
end

local acts = {
	BasecampBriefing = "01   /   BASECAMP",
	PineForestSearch = "02   /   HUTAN PINUS",
	FogDimensionEscape = "03   /   ZONA KABUT",
	SarRadioCliffhanger = "04   /   SINYAL SAR",
}

local mission = block(gui, "Mission", ink, UDim2.new(), UDim2.fromOffset(10, 10))
local act = label(mission, "Act", "JEJAK KABUT", brass, 12)
act.Font = Enum.Font.GothamBold
act.Position = UDim2.fromOffset(12, 4)
act.Size = UDim2.new(1, -72, 0, 18)
local count = label(mission, "Count", "", brass, 13)
count.Position = UDim2.new(1, -64, 0, 4)
count.Size = UDim2.fromOffset(52, 18)
count.TextXAlignment = Enum.TextXAlignment.Right
local objective = label(mission, "Objective", "Menunggu kabar dari pos…", paper, 14)
objective.Position = UDim2.fromOffset(12, 21)
objective.Size = UDim2.new(1, -24, 1, -27)
objective.TextWrapped = true
local progress = block(mission, "Progress", brass, UDim2.fromOffset(0, 3), UDim2.new(0, 0, 1, -3))

local vitals = block(gui, "Vitals", ink, UDim2.new(), UDim2.new())

local function meter(name: string, caption: string, row: number, color: Color3, maxValue: number)
	local line = block(vitals, name, ink, UDim2.new(1, -20, 1 / 3, 0), UDim2.new(0, 10, row / 3, 0))
	line.BackgroundTransparency = 1
	local heading = label(line, "Heading", caption, paper, 12)
	local amount = label(line, "Value", "–", color, 12)
	amount.TextXAlignment = Enum.TextXAlignment.Right
	local track = block(line, "Track", Color3.fromRGB(53, 67, 67), UDim2.new(1, -120, 0, 5), UDim2.new(0, 76, 0.5, -2))
	local fill = block(track, "Fill", color, UDim2.fromScale(0, 1), UDim2.new())
	return function(value: number, description: string?)
		local ratio = math.clamp(value / maxValue, 0, 1)
		local low = row < 2 and ratio <= 0.2
		heading.Text = description or caption
		fill.Size = UDim2.fromScale(ratio, 1)
		fill.BackgroundColor3 = low and coral or color
		amount.TextColor3 = fill.BackgroundColor3
		amount.Text = string.format("%d%%", math.round(ratio * 100))
	end
end

local setStamina = meter("Stamina", touch and "Stamina" or "Lari [Shift]", 0, mint, Config.Movement.MaxStamina)
local setBattery = meter("Battery", "Senter", 1, brass, Config.Flashlight.MaxBattery)
local setCurse = meter("Curse", "Kutukan", 2, coral, Config.Taboo.MaxCurseLevel)

local rosterButton = button("RosterToggle", "Rombongan", 170, 30)
local roster = block(gui, "Team", ink, UDim2.new(), UDim2.new())
roster.ZIndex = 2
local rosterLayout = Instance.new("UIListLayout")
rosterLayout.SortOrder = Enum.SortOrder.LayoutOrder
rosterLayout.Parent = roster
local rows = {}
local expanded = not touch

local function addMember(member: Player)
	if member == player or rows[member] then
		return
	end
	local row = block(roster, member.Name, ink, UDim2.new(1, 0, 0, 24), UDim2.new())
	row.BackgroundTransparency = 1
	local name = label(row, "DisplayName", member.DisplayName, paper, 12)
	name.TextTruncate = Enum.TextTruncate.AtEnd
	name.Position = UDim2.fromOffset(8, 0)
	name.Size = UDim2.new(1, -77, 1, 0)
	local health = label(row, "Health", "–", mint, 12)
	health.Size = UDim2.new(1, -8, 1, 0)
	health.TextXAlignment = Enum.TextXAlignment.Right
	rows[member] = health
end

local function refreshTeam()
	local total, fallen = 0, 0
	for member, health in pairs(rows) do
		total += 1
		local character = member.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root and root:FindFirstChild("RevivePrompt") then
			fallen += 1
			health.Text = "JATUH"
			health.TextColor3 = coral
		elseif humanoid and humanoid.MaxHealth > 0 then
			local ratio = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
			health.Text = string.format("%d%% HP", math.round(ratio * 100))
			health.TextColor3 = ratio > 0.25 and mint or coral
		else
			health.Text = "–"
			health.TextColor3 = muted
		end
	end
	local summary = fallen > 0 and string.format("%d teman jatuh", fallen) or string.format("Rombongan   %d", total + 1)
	rosterButton.Text = summary .. (expanded and "    −" or "    +")
	rosterButton.TextColor3 = fallen > 0 and coral or paper
	rosterButton.Visible = total > 0
	roster.Visible = total > 0 and expanded
	roster.Size = UDim2.fromOffset(170, total * 24)
end

Players.PlayerAdded:Connect(addMember)
Players.PlayerRemoving:Connect(function(member)
	if rows[member] then
		rows[member].Parent:Destroy()
		rows[member] = nil
		refreshTeam()
	end
end)
for _, member in ipairs(Players:GetPlayers()) do
	addMember(member)
end
rosterButton.Activated:Connect(function()
	expanded = not expanded
	refreshTeam()
end)
refreshTeam()

local alerts = block(gui, "Alerts", ink, UDim2.new(), UDim2.new())
alerts.BackgroundTransparency = 1
alerts.AnchorPoint = Vector2.new(0.5, 0)
alerts.AutomaticSize = Enum.AutomaticSize.Y
local stack = Instance.new("UIListLayout")
stack.SortOrder = Enum.SortOrder.LayoutOrder
stack.Padding = UDim.new(0, 5)
stack.Parent = alerts

local function message(parent: Instance, name: string, color: Color3, size: number)
	local item = label(parent, name, "", color, size)
	item.Visible = false
	item.TextWrapped = true
	item.TextXAlignment = Enum.TextXAlignment.Center
	item.BackgroundColor3 = ink
	item.BackgroundTransparency = 0.08
	item.BorderSizePixel = 0
	item.Size = UDim2.fromScale(1, 0)
	item.AutomaticSize = Enum.AutomaticSize.Y
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 9)
	padding.PaddingRight = UDim.new(0, 9)
	padding.PaddingTop = UDim.new(0, 6)
	padding.PaddingBottom = UDim.new(0, 6)
	padding.Parent = item
	return item
end

local danger = message(alerts, "Danger", paper, 14)
danger.BackgroundColor3 = Color3.fromRGB(110, 31, 32)
danger.Font = Enum.Font.GothamBold
local warning = message(alerts, "Taboo", coral, 13)
warning.LayoutOrder = 1
local clue = message(alerts, "Clue", brass, 13)
clue.LayoutOrder = 2
local subtitle = message(gui, "Subtitle", paper, 16)
subtitle.AnchorPoint = Vector2.new(0.5, 1)

local timers = {}
local function prioritizeAlerts()
	local compact = gui.AbsoluteSize.Y < 460 or gui.AbsoluteSize.X < 510
	warning.Visible = timers[warning] ~= nil and not (compact and danger.Visible)
	clue.Visible = timers[clue] ~= nil and not (compact and (danger.Visible or warning.Visible))
end

local function showFor(item: TextLabel, value: string, duration: number)
	if timers[item] then
		task.cancel(timers[item])
	end
	item.Text = value
	item.Visible = true
	timers[item] = task.delay(duration, function()
		item.Visible = false
		timers[item] = nil
		prioritizeAlerts()
	end)
	prioritizeAlerts()
end

local sprint = button("Sprint", "Lari", 62, 50)
local light = button("Flashlight", "Senter", 68, 50)
sprint.Visible = touch
light.Visible = touch

local function layout()
	local size = gui.AbsoluteSize
	if size.X < 1 or size.Y < 1 then
		return
	end
	local portrait = size.X < 510
	local short = size.Y < 460
	local compact = touch or short or portrait
	local missionWidth = portrait and size.X - 20 or math.min(350, size.X - 230)
	mission.Size = UDim2.fromOffset(missionWidth, 68)
	vitals.Size = UDim2.fromOffset(portrait and size.X - 20 or (compact and 202 or 266), compact and 68 or 86)
	if portrait then
		vitals.Position = UDim2.fromOffset(10, 84)
	elseif compact then
		vitals.Position = UDim2.new(1, -212, 0, 10)
	else
		vitals.Position = UDim2.new(0, 10, 1, -96)
	end
	local top = portrait and 158 or 84
	rosterButton.Position = UDim2.fromOffset(10, top)
	roster.Position = UDim2.fromOffset(10, top + 34)
	local actionY = short and 84 or size.Y - (portrait and 228 or 285)
	sprint.Position = UDim2.new(1, -148, 0, actionY)
	light.Position = UDim2.new(1, -78, 0, actionY)
	if portrait then
		alerts.Position = UDim2.new(0.5, 0, 0, top + 36)
		alerts.Size = UDim2.fromOffset(size.X - 20, 0)
	elseif size.X >= 1100 then
		alerts.Position = UDim2.new(0.5, 0, 0, 10)
		alerts.Size = UDim2.fromOffset(math.min(520, size.X - 748), 0)
	else
		alerts.Position = UDim2.new(0.5, 12, 0, top)
		alerts.Size = UDim2.fromOffset(math.min(475, size.X - 356), 0)
	end
	local inset = portrait and 20 or (touch and 236 or 32)
	subtitle.Size = UDim2.fromOffset(math.min(640, size.X - inset), 0)
	subtitle.Position = UDim2.new(0.5, 0, 1, -(portrait and 238 or (compact and 14 or 112)))
	subtitle.TextSize = compact and 14 or 16
	prioritizeAlerts()
end

gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
layout()

local downed = false
local flashlightOn = false
local stamina = Config.Movement.MaxStamina
local battery = Config.Flashlight.MaxBattery
local sprintInput: InputObject? = nil
local threat = ""

local function refreshDanger()
	local fallen = next(rows) and "Kamu jatuh. Tunggu bantuan teman." or "Kamu jatuh sendirian."
	danger.Text = downed and fallen or threat
	danger.Visible = danger.Text ~= ""
	prioritizeAlerts()
end

local function endSprint()
	if sprintInput then
		sprintInput = nil
		sprint.BackgroundColor3 = ink
		sprint.TextColor3 = paper
		sprintEvent:FireServer(false)
	end
end

if touch then
	sprint.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.Touch or sprintInput or downed or stamina <= Config.Movement.MinSprintStamina then
			return
		end
		sprintInput = input
		sprint.BackgroundColor3 = mint
		sprint.TextColor3 = ink
		sprintEvent:FireServer(true)
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input == sprintInput then
			endSprint()
		end
	end)
	UserInputService.WindowFocusReleased:Connect(endSprint)
	light.Activated:Connect(function()
		if not downed and battery > 0 then
			flashlightOn = not flashlightOn
			flashlightEvent:FireServer(flashlightOn)
		end
	end)
end

local nextRosterCheck = 0
Remotes.GetEvent("PlayerStatsSync").OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	downed = payload.downed == true
	flashlightOn = payload.flashlightOn == true
	battery = payload.battery or 0
	local current = payload.stamina or 0
	if sprintInput and (downed or current <= 1) then
		endSprint()
	end
	stamina = current
	setStamina(stamina)
	setBattery(battery, flashlightOn and "Menyala" or (touch and "Senter" or "Senter [F]"))
	setCurse(payload.curseLevel or 0)
	sprint.Visible = touch and not downed
	light.Visible = touch and not downed
	light.BackgroundColor3 = flashlightOn and brass or ink
	light.TextColor3 = flashlightOn and ink or (battery > 0 and paper or muted)
	light.Text = flashlightOn and "Matikan" or (battery > 0 and "Senter" or "Habis")
	refreshDanger()
	if os.clock() >= nextRosterCheck then
		nextRosterCheck = os.clock() + 0.4
		refreshTeam()
	end
end)

Remotes.GetEvent("ChapterStateChanged").OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	local target = math.max(1, payload.target or 1)
	local current = math.clamp(payload.progress or 0, 0, target)
	act.Text = acts[payload.act] or "JEJAK KABUT"
	objective.Text = tostring(payload.objective or "")
	count.Text = string.format("%d / %d", current, target)
	progress.Size = UDim2.new(current / target, 0, 0, 3)
	if payload.act == "SarRadioCliffhanger" then
		threat = ""
		refreshDanger()
	end
end)

Remotes.GetEvent("EntityEvent").OnClientEvent:Connect(function(payload)
	if typeof(payload) ~= "table" then
		return
	end
	if payload.state == "WhisperPhase" then
		threat = "Ada bisikan! Matikan senter dan jangan lari."
	elseif payload.state == "Hunting" then
		threat = payload.targetUserId == player.UserId and "Ki Lingsir mengejarmu!" or "Ki Lingsir sedang berburu."
	else
		threat = ""
	end
	refreshDanger()
end)

Remotes.GetEvent("TabooWarning").OnClientEvent:Connect(function(payload)
	if typeof(payload) == "table" then
		showFor(warning, "Pantangan dilanggar · " .. tostring(payload.message or ""), 4.5)
	end
end)

Remotes.GetEvent("ClueCollected").OnClientEvent:Connect(function(payload)
	if typeof(payload) == "table" then
		local total = payload.total or Config.Chapter1.RequiredClues
		local messageText = string.format("Petunjuk %d/%d · %s", payload.collected or 0, total, payload.title or "")
		local note = story.ClueNotes and story.ClueNotes[payload.clueId]
		if note and note.excerpt and gui.AbsoluteSize.Y >= 460 then
			messageText ..= "\n" .. note.excerpt
		end
		showFor(clue, messageText, 5.5)
	end
end)

Remotes.GetEvent("DialogueEvent").OnClientEvent:Connect(function(payload)
	if typeof(payload) == "table" then
		local text = string.format("%s  ·  %s", payload.speaker or "", payload.text or "")
		showFor(subtitle, text, tonumber(payload.duration) or 4)
	end
end)

player.CharacterAdded:Connect(function()
	endSprint()
	downed = false
	flashlightOn = false
	refreshDanger()
end)

script.Destroying:Connect(function()
	endSprint()
	gui:Destroy()
end)
