local Config = {
	GameTitle = "Jejak Kabut",
	ChapterName = "Chapter 1: Pencarian di Puncak Kabut",
	MaxPlayers = 6,

	Movement = {
		WalkSpeed = 12,
		SprintSpeed = 20,
		DownedWalkSpeed = 0,
		MaxStamina = 100,
		StaminaDrainPerSec = 22,
		StaminaRegenPerSec = 14,
		MinSprintStamina = 12,
	},

	Flashlight = {
		MaxBattery = 100,
		DrainPerSec = 2.4,
		RechargePickupAmount = 45,
		Range = 48,
		Angle = 55,
		Brightness = 2.6,
	},

	Taboo = {
		MaxCurseLevel = 100,
		IsolationDistance = 55,
		IsolationGraceSeconds = 10,
		IsolationCursePenalty = 20,
		WhisperViolationPenalty = 40,
		StrangerOfferingPenalty = 60,
		CurseDecayPerSec = 1.2,
	},

	Entity = {
		Name = "Ki Lingsir",
		StalkSpeed = 11,
		HuntSpeed = 18.5,
		CatchDistance = 5.5,
		WhisperDuration = 8,
		HuntDuration = 18,
		CooldownSeconds = 14,
		TriggerHuntCurse = 60,
	},

	Chapter1 = {
		RequiredClues = 4,
		RequiredBeacons = 3,
		BasecampPrepSeconds = 12,
		ReviveDuration = 4,
	},
}

return Config
