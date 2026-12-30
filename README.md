# Jejak Kabut — Chapter 1: Pencarian di Puncak Kabut

Game horor pendakian co-op (1-6 pemain) di Roblox bergenre **Story Co-Op**, terinspirasi dari premis pendakian dan misteri hilangnya pendaki dengan nama tokoh, lokasi, dan entitas original agar aman dari hak cipta.

## Ringkasan Chapter 1
Sekelompok pendaki muda (1-6 pemain) nekat naik ke **Gunung Saringan** untuk mencari jejak ibunya Dara yang hilang 7 tahun lalu. Di tengah jalur hutan pinus berkabut, pelanggaran pantangan gunung membangunkan **Ki Lingsir** dan menyeret rombongan masuk ke zona dimensi kabut.

### Alur 4 Babak (Chapter 1)
1. **Basecamp & Pos 1 (`BasecampBriefing`)**: Briefing singkat, ambil perlengkapan (senter, baterai, HT), baca papan pantangan gunung.
2. **Hutan Pinus & Pos 2 (`PineForestSearch`)**: Kumpulkan 4 petunjuk lama (syal, catatan pendakian, foto pudar, kompas retak) sambil menjaga pantangan (termasuk godaan warung/sosok asing di tengah hutan).
3. **Kabut Tebal & Dimensi Lain (`FogDimensionEscape`)**: Jalur berkabut menutup jalan pulang, fase bisikan aktif, Ki Lingsir mulai berburu. Tim harus mengaktifkan 3 titik pemancar darurat.
4. **Sinyal SAR (`SarRadioCliffhanger`)**: Sinyal HT tembus ke pos SAR di bawah. Menjadi pembuka untuk Chapter 2 (Misi Penyelamatan Tim SAR).

## Pembagian Tugas Tim
Lihat detail kontrak file & API di `TEAM_SPLIT.md`:
- **Fauzan**: Core Luau scripting (`Config`, `Remotes`, `GameManager`, `TabooSystem`, `EntityAI`, `Chapter1Flow`, `SurvivalController`)
- **Akira**: Map building, lighting/atmosphere berkabut, properti jalur/pos, dialog & cutscene (`MapBuilder`, `AtmosphereController`, `StoryDialogues`)
- **Kaira**: UI/UX HUD, layar jumpscare, audio/SFX horor, balancing & QA (`HudController`, `AudioController`, `JumpscareController`)

## Cara Pakai di Roblox Studio / Rojo / Rustudio
1. Clone repository ini.
2. Jalankan `rojo serve default.project.json` (atau sync folder `src/` ke `ReplicatedStorage/Shared`, `ServerScriptService/Server`, dan `StarterPlayerScripts/Client` di Studio/Rustudio).
3. Pastikan folder `Workspace/WorldMarkers` berisi part penanda (atau biarkan `MapBuilder.luau` men-generate blockout awal otomatis saat playtest).
