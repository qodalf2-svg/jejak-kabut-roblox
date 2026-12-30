local StoryDialogues = {
	Act1_Basecamp = {
		{
			speaker = "Dara",
			text = "Tujuh tahun lalu ibu menghilang di jalur Gunung Saringan ini. Kita cuma susuri sampai Pos 2 buat cari jejaknya.",
			duration = 3.6,
		},
		{
			speaker = "Penjaga Pos",
			text = "Baca papan pantangan sebelum naik: jangan pisah rombongan, jangan terima apa pun dari sosok asing di tengah hutan.",
			duration = 3.6,
		},
		{
			speaker = "Penjaga Pos",
			text = "Satu lagi—kalau kabut turun dan kalian dengar bisikan, matikan senter lalu diam. Jangan sekali-kali lari.",
			duration = 3.2,
		},
	},

	Act2_Forest = {
		{
			speaker = "Raka",
			text = "Matahari udah tenggelam, kabut mulai turun ke jalur pinus. Rapatkan barisan dan nyalakan senter kalau gelap.",
			duration = 4.0,
		},
		{
			speaker = "Dara",
			text = "Ikuti pita merah di batang pohon menuju Pos 1 dan Pos 2. Periksa setiap tanda yang mungkin ditinggalkan ibu.",
			duration = 4.2,
		},
		{
			speaker = "Nadia",
			text = "Tunggu... di depan ada cahaya lampu minyak di balik kabut. Bukannya jalur ini nggak ada warung?",
			duration = 4.0,
		},
	},

	Act3_FogDimension = {
		{
			speaker = "HT (Kresek)",
			text = "Krrshh—jalur turun hilang ketutup kabut! Jarum kompas berputar terus, kita kejebak di dimensi lain!",
			duration = 4.4,
		},
		{
			speaker = "Raka",
			text = "Di lereng utara ada tiga pemancar relay darurat! Nyalakan semuanya biar sinyal HT tembus ke Pos SAR!",
			duration = 4.4,
		},
		{
			speaker = "Dara",
			text = "Hawa dinginnya makin menusuk... Ki Lingsir sudah bangun. Kalau dengar bisikan, langsung matikan senter!",
			duration = 4.4,
		},
	},

	Act4_Ending = {
		{
			speaker = "HT (Sinyal Jernih)",
			text = "Krrshh—...halo?! Ini Pos SAR Gunung Saringan! Sinyal pemancar darurat kalian baru saja tertangkap di radar!",
			duration = 4.6,
		},
		{
			speaker = "Dara",
			text = "Tolong! Kami terjebak di lereng barat dekat menara relay! Ada sosok di dalam kabut yang mengejar kami!",
			duration = 4.6,
		},
		{
			speaker = "Pos SAR",
			text = "Koordinat terkunci di 2.150 mdpl! Bertahan di dekat menara sinyal, tim penyelamat segera bergerak naik!",
			duration = 4.6,
		},
		{
			speaker = "Narator",
			text = "Fajar perlahan menembus kabut Gunung Saringan, namun jejak Saras masih mengarah lebih tinggi ke puncak...",
			duration = 4.8,
		},
		{
			speaker = "Narator",
			text = "Akhir Chapter 1 — Pencarian berlanjut bersama Tim SAR di Chapter 2.",
			duration = 5.0,
		},
	},

	TabooBoard = {
		title = "PANTANGAN GUNUNG SARINGAN",
		subtitle = "POS BASECAMP — 1.450 MDPL",
		rules = {
			"1. DILARANG PISAH DARI ROMBONGAN DI JALUR KABUT.",
			"2. DILARANG MENERIMA BARANG DARI SOSOK / WARUNG ASING.",
			"3. SAAT TERDENGAR BISIKAN: MATIKAN SENTER [F] & JANGAN LARI.",
		},
		footer = "PELANGGARAN MEMBANGUNKAN KI LINGSIR",
	},

	ClueNotes = {
		clue_scarf = {
			title = "Syal Pudar milik Saras",
			location = "Tikungan Awal Jalur Pinus",
			excerpt = "Kain syal merah marun tersangkut di ranting basah. Di ujung jahitannya masih terbaca inisial 'S'.",
		},
		clue_logbook = {
			title = "Buku Catatan Pos 1",
			location = "Shelter Pos 1 — Gerbang Pinus",
			excerpt = "Catatan terakhir 7 tahun lalu: 'Kabut turun terlalu cepat. Ada warung menyala di depan, padahal peta kosong.'",
		},
		clue_photo = {
			title = "Foto Lama di Hutan Pinus",
			location = "Bekas Bivak Hutan Pinus Dalam",
			excerpt = "Foto Dara dan Saras di kaki gunung. Di balik kertas tertulis terburu-buru: 'JANGAN MENOLEH SAAT DIPANGGIL.'",
		},
		clue_compass = {
			title = "Kompas Retak Pos 2",
			location = "Shelter Pos 2 — Lembah Kabut",
			excerpt = "Kaca kompas retak dan jarumnya berputar liar ke arah menara utara. Di dekatnya ada goresan cakar pada kayu.",
		},
	},

	Signposts = {
		BasecampGate = "JALUR PENDAKIAN GUNUNG SARINGAN\nBASECAMP 1.450 MDPL",
		Pos1 = "POS 1 — GERBANG PINUS\n1.680 MDPL  |  POS 2 ->",
		WarungWarning = "HUTAN PINUS DALAM\nJALUR RESMI — TIDAK ADA WARUNG",
		Pos2 = "POS 2 — LEMBAH KABUT\n1.920 MDPL  |  BATAS AMAN",
		FogThreshold = "PERINGATAN KABUT TEBAL\nKOMPAS TIDAK STABIL DI DEPAN",
		SignalTower = "MENARA RELAY DARURAT SAR\n2.150 MDPL",
	},

	EndingCutscene = {
		chapterTitle = "CHAPTER 1 SELESAI",
		nextChapterTeaser = "Chapter 2: Misi Penyelamatan Tim SAR",
		beats = {
			"Tiga pemancar darurat menyala menembus kabut pekat.",
			"Frekuensi HT akhirnya terhubung ke Pos SAR Gunung Saringan.",
			"Di kejauhan puncak, bayangan Ki Lingsir mundur ke balik kabut pagi...",
		},
	},
}

return StoryDialogues
