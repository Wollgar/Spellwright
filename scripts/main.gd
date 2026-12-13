extends Control

const ELEMENTS := {
	"ild": {"name": "Ild", "color": Color(1.0, 0.35, 0.25)},
	"vand": {"name": "Vand", "color": Color(0.25, 0.6, 1.0)},
	"jord": {"name": "Jord", "color": Color(0.75, 0.5, 0.25)},
	"luft": {"name": "Luft", "color": Color(0.8, 0.9, 1.0)},
	"arkan": {"name": "Arkan", "color": Color(0.7, 0.35, 1.0)},
	"natur": {"name": "Natur", "color": Color(0.35, 0.85, 0.4)},
}

const CUSTOMER_NAMES := [
	"Troldmanden Bram", "Elverpigen Lys", "Dragen Sortvinge",
	"Nekromanten Vex", "Dryaden Skovsyng", "Varulven Hulehjerte",
	"Giganten Stentunge", "Spøgelset Skygge",
]

const BG_COLOR := Color(0.07, 0.06, 0.12)
const SLOT_COLOR := Color(0.16, 0.14, 0.26)
const BAR_WIDTH := 400.0

var score := 0
var level := 1
var state := "playing"
var recipe: Array[String] = []
var input_index := 0
var patience := 0.0
var patience_max := 1.0

var palette_ids: Array[String] = []
var palette_nodes := {}
var slot_nodes: Array[ColorRect] = []

var game_layer: Control
var score_label: Label
var status_label: Label
var customer_name_label: Label
var customer_poly: Polygon2D
var patience_fg: ColorRect
var overlay: ColorRect
var overlay_score: Label
var overlay_reason: Label
var restart_node: ColorRect


func _ready() -> void:
	_build_ui()
	_new_round()


func _process(delta: float) -> void:
	if state != "playing":
		return
	patience -= delta
	var f := clampf(patience / patience_max, 0.0, 1.0)
	patience_fg.size.x = BAR_WIDTH * f
	patience_fg.color = Color(1.0 - f, 0.25 + 0.65 * f, 0.3)
	if patience <= 0.0:
		_game_over("Kundens tålmodighed slap op!")


func _input(event: InputEvent) -> void:
	var pos := Vector2.ZERO
	var pressed := false
	if event is InputEventScreenTouch:
		pressed = event.pressed
		pos = event.position
	elif event is InputEventScreenDrag:
		pressed = true
		pos = event.position
	elif event is InputEventMouseButton and not ProjectSettings.get_setting("input_devices/pointing/emulate_touch_from_mouse", false):
		pressed = event.pressed and event.button_index == MOUSE_BUTTON_LEFT
		pos = event.position
	else:
		return
	if pressed:
		_handle_tap(pos)


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = BG_COLOR
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	game_layer = Control.new()
	game_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	game_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(game_layer)

	var title := _make_label("SPELLWRIGHT", 52, Color(1.0, 0.85, 0.4), Vector2(0, 24), Vector2(720, 70))
	game_layer.add_child(title)

	score_label = _make_label("", 32, Color(0.9, 0.9, 0.95), Vector2(0, 100), Vector2(720, 44))
	game_layer.add_child(score_label)

	customer_name_label = _make_label("", 30, Color(0.85, 0.75, 1.0), Vector2(0, 190), Vector2(720, 40))
	game_layer.add_child(customer_name_label)

	customer_poly = Polygon2D.new()
	customer_poly.position = Vector2(360, 330)
	game_layer.add_child(customer_poly)

	var bar_bg := ColorRect.new()
	bar_bg.color = Color(0.2, 0.18, 0.3)
	bar_bg.position = Vector2(160, 450)
	bar_bg.size = Vector2(BAR_WIDTH, 26)
	game_layer.add_child(bar_bg)

	patience_fg = ColorRect.new()
	patience_fg.color = Color(0.4, 0.9, 0.4)
	patience_fg.position = Vector2(160, 450)
	patience_fg.size = Vector2(BAR_WIDTH, 26)
	game_layer.add_child(patience_fg)

	status_label = _make_label("", 28, Color(0.95, 0.9, 0.6), Vector2(0, 500), Vector2(720, 40))
	game_layer.add_child(status_label)

	var recipe_label := _make_label("Bestilling (tryk i rækkefølge):", 26, Color(0.8, 0.8, 0.9), Vector2(0, 556), Vector2(720, 40))
	game_layer.add_child(recipe_label)

	var palette_label := _make_label("Ingredienser:", 26, Color(0.8, 0.8, 0.9), Vector2(0, 752), Vector2(720, 40))
	game_layer.add_child(palette_label)

	overlay = ColorRect.new()
	overlay.color = Color(0.0, 0.0, 0.0, 0.82)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	add_child(overlay)

	var go_title := _make_label("SPIL SLUT", 56, Color(1.0, 0.4, 0.35), Vector2(0, 320), Vector2(720, 80))
	overlay.add_child(go_title)

	overlay_reason = _make_label("", 28, Color(0.95, 0.95, 0.95), Vector2(0, 420), Vector2(720, 44))
	overlay.add_child(overlay_reason)

	overlay_score = _make_label("", 34, Color(1.0, 0.85, 0.4), Vector2(0, 500), Vector2(720, 50))
	overlay.add_child(overlay_score)

	restart_node = ColorRect.new()
	restart_node.color = Color(0.2, 0.6, 0.3)
	restart_node.position = Vector2(210, 640)
	restart_node.size = Vector2(300, 90)
	overlay.add_child(restart_node)

	var restart_label := _make_label("START FORFRA", 30, Color(1, 1, 1), Vector2(210, 640), Vector2(300, 90))
	overlay.add_child(restart_label)


func _make_label(text: String, font_size: int, color: Color, pos: Vector2, size: Vector2) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position = pos
	label.size = size
	return label


func _new_round() -> void:
	state = "playing"
	input_index = 0
	palette_ids = ELEMENTS.keys().slice(0, mini(4 + (level - 1) / 2, ELEMENTS.size()))
	var length := mini(2 + level, 8)
	recipe.clear()
	for i in length:
		recipe.append(palette_ids[randi() % palette_ids.size()])
	patience_max = maxf(6.0, 15.0 - 0.7 * level)
	patience = patience_max
	_make_customer()
	_build_slots()
	_build_palette()
	_update_score_label()
	_update_status()


func _make_customer() -> void:
	var points := PackedVector2Array()
	var n := randi_range(5, 8)
	var radius := randf_range(70.0, 100.0)
	for i in n:
		var angle := TAU * i / n + randf_range(-0.2, 0.2)
		var r := radius * randf_range(0.75, 1.0)
		points.append(Vector2(cos(angle), sin(angle)) * r)
	customer_poly.polygon = points
	customer_poly.color = Color(randf_range(0.4, 1.0), randf_range(0.4, 1.0), randf_range(0.4, 1.0))
	customer_name_label.text = CUSTOMER_NAMES[randi() % CUSTOMER_NAMES.size()]


func _build_slots() -> void:
	for slot in slot_nodes:
		slot.queue_free()
	slot_nodes.clear()
	var slot_size := 84.0
	var gap := 14.0
	var total := recipe.size() * slot_size + (recipe.size() - 1) * gap
	var x := (720.0 - total) / 2.0
	for id in recipe:
		var slot := ColorRect.new()
		slot.color = SLOT_COLOR
		slot.position = Vector2(x, 620)
		slot.size = Vector2(slot_size, slot_size)
		game_layer.add_child(slot)
		slot_nodes.append(slot)
		var lbl := Label.new()
		lbl.text = ELEMENTS[id]["name"]
		lbl.add_theme_font_size_override("font_size", 20)
		lbl.add_theme_color_override("font_color", Color(0.95, 0.95, 1.0))
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.size = slot.size
		slot.add_child(lbl)
		x += slot_size + gap


func _build_palette() -> void:
	for node in palette_nodes.values():
		node.queue_free()
	palette_nodes.clear()
	var cols := 3
	var btn_w := 200.0
	var btn_h := 110.0
	var gap := 20.0
	var total_w := cols * btn_w + (cols - 1) * gap
	var x0 := (720.0 - total_w) / 2.0
	var y0 := 810.0
	for i in palette_ids.size():
		var id: String = palette_ids[i]
		var btn := ColorRect.new()
		btn.color = ELEMENTS[id]["color"].darkened(0.25)
		btn.position = Vector2(x0 + (i % cols) * (btn_w + gap), y0 + (i / cols) * (btn_h + gap))
		btn.size = Vector2(btn_w, btn_h)
		game_layer.add_child(btn)
		palette_nodes[id] = btn
		var lbl := Label.new()
		lbl.text = ELEMENTS[id]["name"]
		lbl.add_theme_font_size_override("font_size", 30)
		lbl.add_theme_color_override("font_color", Color(1, 1, 1))
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.size = btn.size
		btn.add_child(lbl)


func _handle_tap(pos: Vector2) -> void:
	if state == "gameover":
		if restart_node.get_global_rect().has_point(pos):
			_restart()
		return
	for id in palette_nodes:
		var node: ColorRect = palette_nodes[id]
		if node.get_global_rect().has_point(pos):
			_pick(id)
			return


func _pick(id: String) -> void:
	if state != "playing":
		return
	if id == recipe[input_index]:
		slot_nodes[input_index].color = ELEMENTS[id]["color"]
		input_index += 1
		_update_status()
		if input_index >= recipe.size():
			_success()
	else:
		_game_over("Forkert ingrediens!")


func _success() -> void:
	score += 10 * recipe.size() + int(patience)
	level += 1
	_new_round()


func _game_over(reason: String) -> void:
	state = "gameover"
	overlay_reason.text = reason
	overlay_score.text = "Point: %d   Niveau: %d" % [score, level]
	overlay.visible = true


func _restart() -> void:
	score = 0
	level = 1
	overlay.visible = false
	_new_round()


func _update_score_label() -> void:
	score_label.text = "Point: %d   Niveau: %d" % [score, level]


func _update_status() -> void:
	status_label.text = "Sammensat: %d / %d" % [input_index, recipe.size()]
