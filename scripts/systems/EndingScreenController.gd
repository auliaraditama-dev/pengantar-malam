extends Control

signal finished

@onready var label_epilog: Label = get_node_or_null("CenterContainer/VBoxContainer/Epilogue") as Label
@onready var label_tamat: Label = get_node_or_null("CenterContainer/VBoxContainer/EndLabel") as Label
@onready var jumpscare_akhir: ColorRect = get_node_or_null("JumpscareAkhir") as ColorRect


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	AudioManager.set_ambience("")
	if label_epilog != null:
		label_epilog.visible = true
		label_epilog.text = "03.05 WIB — Kamu berhasil berlari menuruni bukit hingga mencapai jalan raya utama.\n\nKeesokan paginya, riwayat di aplikasi kurir mencatat ketiga paket semalam berstatus:\n'DITERIMA LANGSUNG OLEH PEMESAN'.\n\nNamun di layar muncul satu orderan baru yang tidak pernah kamu ambil...\ndengan alamat kamar kosmu sendiri."
	if label_tamat != null:
		label_tamat.visible = false
		label_tamat.text = "AKHIR PROLOG\n(Bersambung ke Chapter 1)"
	if jumpscare_akhir != null:
		jumpscare_akhir.visible = false
	get_tree().create_timer(7.0).timeout.connect(_tampilkan_kartu_tamat, CONNECT_ONE_SHOT)


func _tampilkan_kartu_tamat() -> void:
	if not is_inside_tree():
		return
	if label_epilog != null:
		label_epilog.visible = false
	if label_tamat != null:
		label_tamat.visible = true
	get_tree().create_timer(3.0).timeout.connect(_mulai_fake_ending, CONNECT_ONE_SHOT)


func _mulai_fake_ending() -> void:
	if not is_inside_tree():
		return
	if jumpscare_akhir != null:
		jumpscare_akhir.visible = true
	AudioManager.play_sfx("jumpscare_stinger.ogg")
	get_tree().create_timer(0.35).timeout.connect(_akhiri_fake_ending, CONNECT_ONE_SHOT)


func _akhiri_fake_ending() -> void:
	if not is_inside_tree():
		return
	if jumpscare_akhir != null:
		jumpscare_akhir.visible = false
	get_tree().create_timer(0.6).timeout.connect(_sinyalkan_selesai, CONNECT_ONE_SHOT)


func _sinyalkan_selesai() -> void:
	if is_inside_tree():
		finished.emit()

