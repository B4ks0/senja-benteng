extends Control
const Story = preload("res://scripts/story.gd")
var column: VBoxContainer
var name_field: LineEdit
var avatar_choice: OptionButton
var preview: Node2D
var page := "home"
func _ready() -> void:
	Input.emulate_mouse_from_touch = true
	build_shell()
	show_home()
func build_shell() -> void:
	column = $Frame/Scroll/Column
func clear_page(title: String) -> void:
	for child in column.get_children():
		column.remove_child(child)
		child.queue_free()
	label(title,23)
func label(text: String, size: int = 13) -> Label:
	var item := Label.new()
	item.text = text
	item.add_theme_font_size_override("font_size",size)
	item.add_theme_color_override("font_color",Color("f1dab3"))
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(item)
	return item
func button(text: String, action: Callable, parent: Node = null) -> Button:
	var item := Button.new()
	item.text = text
	item.custom_minimum_size.y = 34
	item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	item.add_theme_font_size_override("font_size",14)
	item.focus_mode = Control.FOCUS_NONE
	var style := StyleBoxFlat.new()
	style.bg_color = Color("394459")
	style.border_color = Color("877b71")
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	item.add_theme_stylebox_override("normal",style)
	item.pressed.connect(action)
	(parent if parent != null else column).add_child(item)
	return item
func row() -> HBoxContainer:
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation",6)
	column.add_child(box)
	return box
func show_home() -> void:
	page = "home"
	clear_page("SENJA BENTENG")
	label("Petualangan senja dengan sentuhan Nusantara",12)
	if Save.data.name.is_empty():
		label("Buat nama dan pilih kesatriamu untuk memulai.")
		button("BUAT PETUALANG",show_profile)
	else:
		label("%s  |  %s\nBintang %d/36 • Level terbuka %d/12" % [Save.data.name,Save.AVATARS[int(Save.data.avatar)],Save.total_stars(),Save.data.unlocked])
		if not Save.data.run.is_empty():
			button("LANJUTKAN LEVEL %d" % int(Save.data.run.get("level",1)),func(): Save.start_level(int(Save.data.run.get("level",1)),true))
		else:
			button("MAIN LEVEL %d" % int(Save.data.unlocked),func(): Save.start_level(int(Save.data.unlocked)))
		var actions := row()
		button("PILIH LEVEL",show_levels,actions)
		button("PROFIL",show_profile,actions)
		button("REKOR & LENCANA",show_records)
	var options := row()
	button("PENGATURAN",show_settings,options)
	button("PANDUAN",show_help,options)
	button("JURNAL CERITA", show_story_journal)
	button("KENALI DUNIA",show_lore)
	button("ADAPTASI & DATA",show_ml)
	if not Save.status.is_empty(): label(Save.status,11)
func show_profile() -> void:
	page = "profile"
	clear_page("PILIH PETUALANG")
	name_field = LineEdit.new()
	name_field.placeholder_text = "Nama kamu (maks. 18 huruf)"
	name_field.max_length = 18
	name_field.text = Save.data.name
	name_field.custom_minimum_size.y = 32
	column.add_child(name_field)
	avatar_choice = OptionButton.new()
	avatar_choice.custom_minimum_size.y = 32
	for avatar in Save.AVATARS: avatar_choice.add_item(avatar)
	avatar_choice.select(int(Save.data.avatar))
	column.add_child(avatar_choice)
	var space := Control.new()
	space.custom_minimum_size.y = 63
	column.add_child(space)
	# Reuse the actual player art, without running any gameplay script.
	var source = load("res://scenes/world.tscn").instantiate()
	preview = source.get_node("Player/Art").duplicate()
	source.free()
	preview.position = Vector2(185,61)
	preview.scale = Vector2(1.5,1.5)
	space.add_child(preview)
	avatar_choice.item_selected.connect(func(index: int): tint_preview(index))
	tint_preview(int(Save.data.avatar))
	var actions := row()
	button("SIMPAN",func():
		var entered := name_field.text.strip_edges()
		if entered.is_empty():
			name_field.placeholder_text = "Isi nama terlebih dahulu"
			name_field.grab_focus()
			return
		Save.data.name = entered
		Save.data.avatar = avatar_choice.selected
		Save.save_profile()
		show_home(),actions)
	button("KEMBALI",show_home,actions)
func tint_preview(index: int) -> void:
	preview.get_node("Armor").color = Save.COLORS[index]
	preview.get_node("Cape").color = Save.COLORS[index].darkened(0.25)
func show_levels() -> void:
	page = "levels"
	clear_page("PETA PERJALANAN")
	label("Selesaikan level untuk membuka level berikutnya.",12)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation",6)
	grid.add_theme_constant_override("v_separation",6)
	column.add_child(grid)
	for number in range(1,13):
		var entry: Dictionary = Save.data.results.get(str(number),{})
		var stars := int(entry.get("stars",0))
		var item := button("%02d  %s\n%s" % [number,Save.LEVELS[number-1],"*".repeat(stars)+"-".repeat(3-stars) if number <= int(Save.data.unlocked) else "TERKUNCI"],func(): confirm_start(number),grid)
		item.custom_minimum_size = Vector2(174,48)
		item.add_theme_font_size_override("font_size",11)
		item.disabled = number > int(Save.data.unlocked)
	button("KEMBALI",show_home)
func confirm_start(number: int) -> void:
	clear_page("LEVEL %d — %s" % [number,Save.LEVELS[number-1]])
	label("1 bintang: tamat\n2 bintang: ambil minimal separuh koin\n3 bintang: semua koin, maksimal 2 kali jatuh")
	var entry: Dictionary = Save.data.results.get(str(number),{})
	if not entry.is_empty(): label("Rekor: %d bintang • %.1f detik" % [int(entry.stars),float(entry.time)])
	if not Save.data.run.is_empty(): label("Memulai level ini mengganti perjalanan aktif.\nLevel dan rekor yang sudah terbuka tetap tersimpan.",12)
	button("MULAI",func(): Save.start_level(number))
	button("KEMBALI",show_levels)
func show_settings() -> void:
	page = "settings"
	clear_page("PENGATURAN")
	for setting in [["large_controls","Tombol sentuh lebih besar"],["show_hints","Tampilkan petunjuk saat bermain"],["meteor_challenge","Tantangan hujan meteor (level 3+)"]]:
		var toggle := CheckButton.new()
		toggle.text = setting[1]
		toggle.button_pressed = bool(Save.data[setting[0]])
		toggle.custom_minimum_size.y = 34
		toggle.add_theme_font_size_override("font_size",14)
		var key: String = setting[0]
		toggle.toggled.connect(func(enabled: bool): Save.data[key] = enabled; Save.save_profile())
		column.add_child(toggle)
	button("RESET PROGRES",confirm_reset)
	button("KEMBALI",show_home)
func confirm_reset() -> void:
	clear_page("RESET PROGRES?")
	label("Semua rekor, bintang, level terbuka, dan perjalanan aktif akan dihapus. Nama dan avatar tetap disimpan.")
	button("YA, RESET",func():
		Save.data.results = {}
		Save.data.run = {}
		Save.data.unlocked = 1
		Save.save_profile()
		show_home())
	button("BATAL",show_settings)
func show_help() -> void:
	page = "help"
	clear_page("CARA BERMAIN")
	label("Panah: bergerak. LOMPAT: melompat.\nTekan lagi di udara untuk double jump.\nKomputer: A/D atau panah, Spasi/Atas, Esc untuk jeda.\nAmbil koin, hindari jurang, capai Gapura Senja.\nGardu Singgah menandai checkpoint aman.\nMulai level 3 ada hujan meteor: tanda merah\ndi tanah = tempat jatuhnya, segera menghindar.\nProgres otomatis disimpan saat checkpoint, ambil koin, jeda, dan tamat.\nTombol jeda menyediakan simpan, ulang, dan beranda.",13)
	button("KEMBALI",show_home)
func show_records() -> void:
	page = "records"
	clear_page("REKOR & LENCANA")
	label("%s • %d/36 bintang" % [Save.data.name,Save.total_stars()])
	var perfect := 0
	var no_fall := false
	for entry in Save.data.results.values():
		if int(entry.get("stars",0)) == 3: perfect += 1
		if int(entry.get("deaths",99)) == 0: no_fall = true
	for badge in [["Langkah Pertama",not Save.data.results.is_empty()],["Pemburu Keping Surya",perfect > 0],["Tanpa Jatuh",no_fall],["Penakluk Kerajaan",Save.data.results.has("12")],["Legenda Senja",Save.total_stars() == 36]]:
		label(("[TERBUKA] " if badge[1] else "[TERKUNCI] ")+badge[0],13)
	label("Rekor setiap level tersedia di Pilih Level.",12)
	button("KEMBALI",show_home)

func show_ml() -> void:
	page = "ml"
	clear_page("ADAPTASI PEMAIN")
	label("Regresi logistik online • model belajar dari hasil lompatan",12)
	label(AdaptiveML.summary(),12)
	var toggle := CheckButton.new()
	toggle.text = "Mode adaptif (berlaku mulai run baru)"
	toggle.button_pressed = bool(Save.data.adaptive_mode)
	toggle.custom_minimum_size.y = 34
	toggle.add_theme_font_size_override("font_size",12)
	toggle.toggled.connect(func(value: bool): Save.data.adaptive_mode = value; Save.save_profile())
	column.add_child(toggle)
	label("Matikan untuk mode pembanding: susunan tetap, model tetap mengamati. Mode run yang dilanjutkan tidak berubah.",11)
	var record := CheckButton.new()
	record.text = "Catat data penelitian lokal (tanpa nama)"
	record.button_pressed = bool(Save.data.record_research)
	record.custom_minimum_size.y = 34
	record.add_theme_font_size_override("font_size",12)
	record.toggled.connect(func(value: bool): Save.data.record_research = value; AdaptiveML.recording = value; Save.save_profile())
	column.add_child(record)
	label("Tidak ada unggahan internet. Model tetap belajar meskipun pencatatan dimatikan. Prediksi adalah perkiraan, bukan penilaian bakat pemain.",11)
	button("EKSPOR CSV + MODEL",func():
		var result := AdaptiveML.export_data()
		clear_page("EKSPOR DATA")
		label(result,12)
		button("KEMBALI",show_ml))
	button("RESET MODEL PEMBELAJARAN",confirm_ml_reset)
	button("KEMBALI",show_home)
func confirm_ml_reset() -> void:
	clear_page("RESET MODEL?")
	label("Bobot dan riwayat kemampuan kembali ke awal. Rekor game tetap ada; log lama tetap tersimpan dengan penanda versi model baru. Untuk peserta lain, gunakan profil data aplikasi terpisah.",12)
	button("YA, RESET MODEL",func(): AdaptiveML.reset_model(); show_ml())
	button("BATAL",show_ml)

func show_lore() -> void:
	page = "lore"
	clear_page("KENALI DUNIA")
	label("Fantasi Nusantara • nama objek dan perannya",12)
	for entry in [
		["Satria Fajar / Wira Rimba / Sekar Senja / Jaga Bara", "Empat avatar dengan kemampuan gerak yang sama."],
		["Selendang Senja", "Aksen kain dengan pola geometris terinspirasi batik."],
		["Ikat Kepala Senja", "Aksen kain pada kepala petualang."],
		["Pijakan Bata", "Balok tempat berdiri dan melompat."],
		["Keping Surya", "Koin emas yang dikumpulkan untuk bintang."],
		["Gardu Singgah", "Atap kecil pada dua checkpoint aman."],
		["Umbul Senja", "Panji hias di sepanjang jalur; bukan pijakan."],
		["Gapura Senja", "Gerbang benteng yang menjadi tujuan level."],
		["Pelita Penuntun", "Api hias yang menerangi perjalanan."],
		["Jurang Kabut", "Area jatuh; kembali ke checkpoint terakhir."]
	]:
		label(entry[0],15)
		label(entry[1],12)
	label("Nama tempat dan tokoh bersifat fiktif. Motif merupakan interpretasi pixel art, bukan salinan motif tradisional tertentu.",11)
	button("KEMBALI",show_home)

func show_story_journal() -> void:
	clear_page("JURNAL CERITA")
	$Frame/Scroll.scroll_vertical = 0
	for number in range(1, int(Save.data.unlocked) + 1):
		var chapter: Array = Story.CHAPTERS[number - 1]
		button("Bab %d · %s" % [number, chapter[0]], show_story_chapter.bind(number))
	button("KEMBALI", show_home)

func show_story_chapter(number: int) -> void:
	var chapter: Array = Story.CHAPTERS[number - 1]
	clear_page(chapter[0])
	$Frame/Scroll.scroll_vertical = 0
	label(chapter[1])
	if Save.data.results.has(str(number)):
		label(chapter[2])
		if number == Save.LEVEL_COUNT:
			for passage in Story.EPILOGUE:
				label(passage)
	button("KEMBALI KE JURNAL", show_story_journal)
