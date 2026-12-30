# Pembagian Tugas & Kontrak API Tim

Aturan kerja biar tidak saling tabrak file: tiap dev hanya mengedit file milik divisinya, kecuali perubahan kontrak `src/shared/Remotes.luau` atau `src/shared/Config.luau` yang disepakati bersama.

## 1. Fauzan — Core Systems & AI
File milik Fauzan (sudah ready di commit awal):
- `src/shared/Config.luau` — konstanta gameplay (stamina, baterai, pantangan, AI, durasi babak)
- `src/shared/Remotes.luau` — kontrak seluruh `RemoteEvent` & `RemoteFunction`
- `src/server/GameManager.server.luau` — bootstrap server, state pemain, revive, sinkronisasi HUD
- `src/server/TabooSystem.luau` — deteksi 3 pantangan (ambil barang asing, nyalakan senter/lari saat bisikan, pisah dari rombongan)
- `src/server/EntityAI.luau` — state machine Ki Lingsir (`Dormant`, `Stalking`, `WhisperPhase`, `Hunting`) + PathfindingService
- `src/server/Chapter1Flow.luau` — flow 4 babak Chapter 1, ProximityPrompt petunjuk, jebakan pantangan, pemancar darurat
- `src/client/SurvivalController.client.luau` — kontrol lari (Shift), senter (F), stamina, baterai, FOV gerak

## 2. Akira — World, Atmosphere & Story
File milik Akira (starter stub sudah disiapkan, silakan kembangkan):
- `src/server/MapBuilder.luau` — bangun map Basecamp, Pos 1, Hutan Pinus, Pos 2, Warung Gaib, Zona Dimensi Lain, Menara Sinyal, plus marker spawn & clue di `Workspace/WorldMarkers`
- `src/client/AtmosphereController.client.luau` — kontrol `Lighting`, `Atmosphere`, kabut tebal, transisi warna dimensi lain saat `ChapterStateChanged` & `EntityEvent`
- `src/shared/StoryDialogues.luau` — naskah dialog radio HT, catatan petunjuk, papan pantangan, dan teks cutscene ending

## 3. Kaira — UI/UX, Audio & QA
File milik Kaira (starter stub sudah disiapkan, silakan kembangkan):
- `src/client/HudController.client.luau` — HUD bar stamina, baterai senter, daftar objektif Chapter 1, peringatan pantangan, status HP/downed teman, tombol mobile (sprint & senter)
- `src/client/AudioController.client.luau` — ambient hutan pinus, suara bisikan spasial Ki Lingsir, HT kresek-kresek, heartbeat saat dikejar
- `src/client/JumpscareController.client.luau` — efek layar jumpscare, camera shake, efek vignette panik

## Kontrak RemoteEvent (`ReplicatedStorage/Remotes`)
- `ToggleFlashlight` (C -> S): `(isOn: boolean)`
- `ReportSprint` (C -> S): `(isSprinting: boolean)`
- `PlayerStatsSync` (S -> C): `{ stamina, battery, flashlightOn, downed, curseLevel }`
- `ChapterStateChanged` (S -> C): `{ act: string, objective: string, progress: number, target: number }`
- `TabooWarning` (S -> C): `{ tabooId: string, violator: string, curseLevel: number, message: string }`
- `EntityEvent` (S -> C): `{ state: string, targetUserId: number?, position: Vector3? }`
- `DialogueEvent` (S -> C): `{ speaker: string, text: string, duration: number }`
- `JumpscareEvent` (S -> C): `{ entityName: string, intensity: number }`
- `ClueCollected` (S -> C): `{ clueId: string, title: string, collected: number, total: number }`
- `ReviveRequest` (C -> S): `(targetUserId: number)`
