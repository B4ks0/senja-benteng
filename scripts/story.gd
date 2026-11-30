extends RefCounted

const CHAPTERS := [
	[
		"Surat dari menara",
		"Di telapak tanganmu, Keping Surya terasa hangat. Aki Sura menyerahkan surat bersegel istana. Putri Larasati hilang sejak senja berhenti bergerak tiga hari lalu.",
		"Di balik gapura, kau membuka surat itu. Tulisannya milik Larasati. «Jika kau mencariku, ikuti pelita. Dan bila lonceng berbunyi tiga kali, jangan jawab suara yang memanggil namamu.»"
	],
	[
		"Suara di bawah titian",
		"Titian Bambu berderit. Dari bawah, terdengar suara Larasati meminta tolong. Di seberang, seekor kunang-kunang menyala tepat di atas pelita yang sudah padam.",
		"Tiga dentang memecah sunyi. Suara di bawah titian memanggil namamu. Kau menahan napas dan terus berjalan. Di seberang, kau menemukan pita Larasati diikat pada pelita."
	],
	[
		"Pesan di akar beringin",
		"Pita itu menyimpan secarik kain bertulisan arang. «Cari akar yang memeluk batu. Di sana kau akan tahu kenapa aku pergi.»",
		"Di bawah akar, kau menemukan cap istana pada perintah lama. Setiap panen gagal, desa harus menyerahkan satu kenangan agar pusaka terus menyalakan matahari."
	],
	[
		"Penjaga yang lupa",
		"Di Gardu Rimba, seorang penjaga memandangi gambar anak kecil. «Aku tahu aku menggambar ini,» katanya, «tapi aku lupa siapa yang kupeluk.»",
		"Di balik gambar ada catatan Larasati. «Besok giliran seluruh desa. Aku mengambil kunci menara malam ini.» Kau membawa gambar itu. Di sudutnya tertulis satu nama, Banyu."
	],
	[
		"Bayangan dalam air",
		"Di Jejak Rembulan, air memantulkan malam, meski langit masih jingga. Di permukaan air, kau melihat Larasati berlari menuju menara sambil membawa kunci.",
		"Pantulan itu memperlihatkan apa yang terjadi sesudahnya. Larasati mengunci pintu dari dalam agar pusaka berhenti mengambil kenangan. Sesuatu di menara kemudian memadamkan semua jendela."
	],
	[
		"Pasar yang ditinggalkan",
		"Meja-meja Pelataran Bata masih penuh dagangan. Pada papan harga tertulis nama orang, tanggal lahir, dan lagu. Semua itu tercatat sebagai pembayaran untuk pusaka.",
		"Dari buku pasar kau tahu nama benda itu, Mahkota Surya. Di halaman terakhir, seorang perajin menulis bahwa mahkota dahulu dibunyikan dengan dua pelita yang dijaga bersama, tanpa satu pun tumbal."
	],
	[
		"Pelita pertama",
		"Arang di Tebing Bara masih menyala. Di antara jejak kaki para perajin, kau menemukan pelita tembaga yang menyimpan api meski tak berisi minyak.",
		"Saat kau mengangkat pelita, terdengar suara tawa seorang anak. Pada pegangannya terukir pesan, «Bawakan aku sesuatu yang ingin kau ingat.» Kau teringat gambar yang kau bawa."
	],
	[
		"Surat sang raja",
		"Di Benteng Tanah Merah, cap kerajaan pecah menutupi pintu arsip. Kau mencari tahu mengapa pelita kedua tidak pernah dinyalakan.",
		"Di arsip kau menemukan pengakuan ayah Larasati. Saat paceklik, ia mengganti aturan mahkota karena desa-desa tak lagi sanggup berkumpul. Senja kembali bergerak hari itu. Sejak itu, ia menyembunyikan harganya."
	],
	[
		"Api di dalam kabut",
		"Di Puncak Kabut, pelita pertama menyala lebih terang dekat sebuah batu berlubang. Dari balik kabut, suara Larasati kembali meminta kunci. Kali ini suaranya memakai kata-kata dari suratmu.",
		"Kau memilih mengikuti api. Di balik batu ada pelita perak, dan di dalamnya terdengar bisikan, «Banyu.» Suara palsu itu terdiam. Sekarang kau tahu apa yang dicuri mahkota dari sang penjaga."
	],
	[
		"Desa yang menyalakan jalan",
		"Warga berdiri di Jalan Pelita. Setelah mendengar apa yang terjadi di menara, mereka membawa benda yang tak ingin mereka lupakan. Ada sisir kayu, layang-layang, dan mangkuk yang sudah retak.",
		"Penjaga gardu itu datang paling akhir. Kau mengembalikan gambarnya. Ia mengeja nama di sudut kertas pelan-pelan. Lalu dari kerumunan terdengar seorang anak menjawab, «Aku di sini, Ayah.»"
	],
	[
		"Putri di balik pintu",
		"Di Menara Pusaka, dua pelita membuat pintu terbuka. Larasati masih di dalam. Telapak tangannya menahan dudukan mahkota agar lonceng tak berdentang lagi.",
		"Kau mengulurkan tangan. Larasati mau keluar, tapi ia mendengar ribuan nama di dalam mahkota. «Kalau kita pecahkan, mereka kehilangan semuanya.» Ia mengambil pelita perak. Kalian membawa mahkota ke pelataran tertinggi."
	],
	[
		"Fajar yang dikembalikan",
		"Larasati menjaga satu pelita di kejauhan, kau membawa yang lain menuju mahkota. Bayangan menjanjikan matahari akan terbit jika kau menyerahkan satu kenangan saja. Dari bawah, warga mulai menyebut nama mereka.",
		"Kau menaruh pelita di sisi mahkota. Larasati menaruh miliknya di sisi lain. Setiap nama yang diucapkan warga melepas satu cahaya dari mahkota. Lalu lonceng berdentang sekali, dan langit mulai gelap."
	]
]

const EPILOGUE := [
	"Untuk pertama kalinya dalam tiga hari, anak-anak melihat bintang. Larasati turun dari menara bersama warga. Di kaki tangga, penjaga gardu mendengar Banyu bersenandung dan ikut menyanyikan bait yang selama ini ia lupakan.",
	"Esok paginya, matahari terbit. Larasati membacakan surat ayahnya di pasar dan membuka arsip bagi semua orang. Warga membawa kedua pelita pulang bergantian. Di gardu, gambar Banyu kini punya satu tambahan, nama ayahnya di bawah nama Banyu."
]

# Per bab: tokoh, pembuka, dua pertanyaan pemain beserta jawaban tokoh.
const ENCOUNTERS := [
	[0, "Berhenti sebentar. Surat yang kau bawa itu ditulis Larasati sendiri, tapi segelnya dipatahkan seseorang sebelum sampai padaku.",
		"Kenapa memilih aku?", "Karena tadi kau masih ingat warna langit pagi. Orang-orang di pasar sudah mulai lupa.",
		"Apa yang harus kubawa?", "Surat itu dan keberanian untuk meragukan apa yang kau dengar."],
	[5, "Ada yang merangkak di bawah titian. Lihatlah ke bawah. Aku Larasati. Aku bisa memegang tanganmu.",
		"Siapa yang memberimu suratku?", "Tidak ada surat. Tidak pernah ada surat. Berhentilah bertanya dan turunlah.",
		"Ke mana pelita berikutnya?", "Tidak usah ikuti pelita. Tetap di sini. Aku tahu namamu."],
	[4, "Dulu orang menaruh sesaji di bawah beringin. Sekarang aku menyembunyikan surat-surat supaya istana tidak mengambil semuanya.",
		"Apa yang hilang darimu?", "Resep bubur dari ibuku. Aku masih punya takaran, tapi lupa kapan ia menyuruhku mematikan api.",
		"Putri pernah ke sini?", "Ia membaca semua surat. Saat bangun, kakinya begitu kebas sampai kubantu berdiri."],
	[2, "Aku Jatmika. Ada nama di pinggir gambar ini. Setiap kali kucoba mengingatnya, kepalaku seperti dipenuhi bunyi lonceng.",
		"Aku boleh membawa gambarnya?", "Boleh. Kalau kau bertemu anak itu, katakan aku masih menggambar wajahnya setiap pagi.",
		"Apa yang dijaga di gardu?", "Dulu jalan menuju desa. Belakangan aku malah menjaga petugas istana yang datang menagih."],
	[5, "Lihat ke air. Dia memutar kunci. Kalau kubiarkan kau menoleh, kau akan melihat siapa yang memadamkan menara.",
		"Kenapa suaramu seperti Larasati?", "Air menyimpan jejak orang yang pernah menyeberang. Aku tinggal memilih jejak yang akan kaudengar.",
		"Apa yang kauinginkan?", "Pagi yang tertib. Satu kenangan, satu fajar. Sebelum dia datang, semuanya semudah itu."],
	[4, "Aku dulu membuat sumbu untuk dua pelita. Di pasar inilah para penjaga pelita berkumpul sebelum naik ke menara.",
		"Bagaimana dulu upacaranya?", "Dua orang menyalakan pelita. Warga berdiri di bawah dan menyebut nama mereka, supaya tiap cahaya tahu jalan pulang.",
		"Kenapa kau berhenti?", "Saat paceklik, raja bilang ia akan mengurus semuanya. Besoknya, tungku pelitaku disegel."],
	[0, "Pelita tembaga ada di ujung tebing. Apinya sudah menyala bahkan sebelum aku sempat mengeluarkan batu api.",
		"Kenapa api itu bisa bicara?", "Mahkota punya telinga untuk nama. Pelita ini punya telinga untuk orang yang menyebutnya.",
		"Apa kau ikut ke menara?", "Aku akan ke desa dulu. Kalau kita butuh nama dari warga, aku tahu pintu mana yang harus kuketuk."],
	[4, "Aku pernah melihat raja menangis di depan pintu arsip ini. Pagi berikutnya, ia memerintahkan kami menutupnya.",
		"Apa Larasati sudah tahu?", "Ia menyalin pengakuan ayahnya dengan tangan sendiri. Surat aslinya masih di dalam.",
		"Boleh kubuka arsipnya?", "Ya. Kalau kau menemukan namaku di buku upah, ingatkan aku untuk menagihnya setelah matahari terbit."],
	[5, "Banyu. Itu nama yang selama ini kaubawa tanpa tahu bagaimana bunyinya dari mulut anak itu.",
		"Kenapa kau menyebut Banyu?", "Karena mahkota masih menyimpan ingatan ayahnya. Kau bisa merampasnya kembali kalau berani.",
		"Apa kau takut pada pelita?", "Aku tahu apa yang terjadi padaku saat nama-nama itu pulang. Kenapa menurutmu aku terus memanggilmu?"],
	[3, "Kak, penjaga di gardu itu ayahku. Kemarin aku duduk di sebelahnya. Dia memberiku bekal dan bilang, «Bawa pulang untuk ayahmu.»",
		"Kau mau bicara dengannya?", "Mau. Aku akan berdiri dekat pelita. Kalau ia menyebut namaku, aku akan menjawab.",
		"Apa yang paling kauingat?", "Lagu waktu hujan. Ayah selalu menyanyi bagian yang sama dua kali, katanya supaya hujannya cepat reda."],
	[1, "Kau membawa kedua pelita. Boleh aku lepas tangan? Sudah tiga hari aku menahan dudukan ini dan jariku hampir tak bisa bergerak.",
		"Aku bantu pegang.", "Terima kasih. Angkat pelan-pelan saat aku menghitung. Satu… dua… sekarang.",
		"Bagaimana kalau mahkota pecah?", "Nama-nama di dalamnya mungkin hilang. Kita bawa mahkota utuh dan panggil semua orang ke pelataran."],
	[1, "Aku akan membawa pelita perak. Kau bawa yang tembaga. Kalau suara dari mahkota membuatmu ragu, dengarkan warga di bawah.",
		"Siap bertemu warga?", "Aku takut mereka melihatku memakai mahkota yang sama dengan ayah. Besok aku akan membawa suratnya ke pasar.",
		"Bagaimana kalau gagal?", "Pegang pelitamu. Kalau apinya mengecil, sebut satu nama. Aku akan mulai dengan Banyu."]
]

const FAREWELLS := [
	[1, "Tadi aku dengar dentang pertama dan mengira kita gagal. Lalu kulihat bintang. Terima kasih sudah datang ke menara.",
		"Apa yang akan kau lakukan?", "Besok aku baca surat Ayah di pasar. Setelah itu, warga memilih sendiri siapa yang menjaga pelita.",
		"Apakah kau baik-baik saja?", "Jari-jariku masih gemetar. Tapi sekarang, kalau ingin keluar dari istana untuk melihat fajar, aku tinggal membuka pintu."],
	[2, "Aku ingat sekarang. Sebelum Banyu lahir, aku mengecat pintu rumah terlalu pagi. Ibunya bangun dan menemukan cat biru di lengan bajuku.",
		"Apa yang ingin kaukatakan padanya?", "Aku akan bilang aku ingat. Rasanya ia lebih butuh mendengar itu langsung dariku.",
		"Siapa yang menjaga gardu besok?", "Nyi Ratri. Aku dan Banyu akan membuat satu gambar lagi. Kali ini dari halaman rumah kami."],
	[3, "Ayah ikut menyanyi tadi. Dia masih mengulang bait yang sama dua kali. Aku membiarkannya.",
		"Apa yang ingin kaulakukan besok?", "Bangun paling pagi, supaya bisa menunjukkan padanya warna langit yang baru.",
		"Sudah siap pulang?", "Sudah. Aku akan berjalan pelan supaya Ayah bisa menyusul. Sampai jumpa, Kak."]
]
