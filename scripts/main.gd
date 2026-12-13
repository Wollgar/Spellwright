extends Control

const SCHOOLS := {
	"incendium": {"name": "Incendium", "color": Color(1.0, 0.35, 0.2)},
	"rimeweave": {"name": "Rimevæv", "color": Color(0.5, 0.8, 1.0)},
	"tempest": {"name": "Tempest", "color": Color(0.95, 0.9, 0.4)},
	"lumin": {"name": "Lumin", "color": Color(1.0, 0.95, 0.55)},
	"gloom": {"name": "Skumring", "color": Color(0.45, 0.3, 0.75)},
	"kraft": {"name": "Kraft", "color": Color(0.9, 0.5, 0.2)},
	"sten": {"name": "Stenværk", "color": Color(0.65, 0.6, 0.55)},
	"natur": {"name": "Natur", "color": Color(0.35, 0.85, 0.4)},
	"liv": {"name": "Liv", "color": Color(0.9, 0.5, 0.7)},
	"død": {"name": "Død", "color": Color(0.45, 0.45, 0.55)},
}

const SIZES := {
	"punkt": {"name": "Punkt", "color": Color(0.9, 0.4, 0.4)},
	"lille": {"name": "Lille område", "color": Color(0.95, 0.7, 0.3)},
	"stort": {"name": "Stort område", "color": Color(0.8, 0.4, 0.85)},
	"linje": {"name": "Linje", "color": Color(0.4, 0.8, 0.95)},
	"selv": {"name": "Selv", "color": Color(0.6, 0.9, 0.6)},
}

const DELIVERIES := {
	"berøring": {"name": "Berøring", "color": Color(0.75, 0.75, 0.8)},
	"kast": {"name": "Kort kast", "color": Color(0.5, 0.7, 1.0)},
	"sigtslinje": {"name": "Sigtslinje", "color": Color(0.6, 0.9, 1.0)},
	"lang": {"name": "Lang rækkevidde", "color": Color(0.9, 0.6, 1.0)},
}

const DURATIONS := {
	"øjeblik": {"name": "Øjeblikkelig", "color": Color(0.85, 0.85, 0.9)},
	"kort": {"name": "Kort", "color": Color(0.5, 0.8, 0.6)},
	"lang": {"name": "Lang", "color": Color(0.4, 0.6, 0.95)},
	"vedvarende": {"name": "Vedvarende", "color": Color(0.9, 0.5, 0.9)},
}

const CATEGORY_NAMES := {
	"skole": "Skole",
	"størrelse": "Størrelse",
	"levering": "Levering",
	"varighed": "Varighed",
}

const ORDERS := [
	{"name": "Ildkugle", "quote": "Jeg skal brænde én fjende af!", "recipe": {"skole": "incendium", "størrelse": "punkt", "levering": "kast", "varighed": "øjeblik"}},
	{"name": "Ildstorm", "quote": "Jeg skal brænde hele lejren ned!", "recipe": {"skole": "incendium", "størrelse": "stort", "levering": "lang", "varighed": "lang"}},
	{"name": "Lynspyd", "quote": "Slå ham ned fra sikker afstand!", "recipe": {"skole": "tempest", "størrelse": "punkt", "levering": "sigtslinje", "varighed": "øjeblik"}},
	{"name": "Frostskud", "quote": "Frys banditten fast!", "recipe": {"skole": "rimeweave", "størrelse": "punkt", "levering": "kast", "varighed": "kort"}},
	{"name": "Helerberøring", "quote": "Gør mig kampklar igen!", "recipe": {"skole": "liv", "størrelse": "punkt", "levering": "berøring", "varighed": "kort"}},
	{"name": "Kraftstød", "quote": "Skub vægten væk!", "recipe": {"skole": "kraft", "størrelse": "punkt", "levering": "berøring", "varighed": "øjeblik"}},
	{"name": "Skyggekappe", "quote": "Jeg skal forsvinde nu!", "recipe": {"skole": "gloom", "størrelse": "selv", "levering": "berøring", "varighed": "lang"}},
	{"name": "Lysglimt", "quote": "Blænd fjenden!", "recipe": {"skole": "lumin", "størrelse": "punkt", "levering": "sigtslinje", "varighed": "øjeblik"}},
	{"name": "Vildnis", "quote": "Få planterne til at kvæle dem!", "recipe": {"skole": "natur", "størrelse": "lille", "levering": "lang", "varighed": "lang"}},
	{"name": "Jordskælv", "quote": "Ryst borgen!", "recipe": {"skole": "sten", "størrelse": "stort", "levering": "lang", "varighed": "øjeblik"}},
	{"name": "Stormkald", "quote": "Kald lynene ned over marken!", "recipe": {"skole": "tempest", "størrelse": "stort", "levering": "sigtslinje", "varighed": "øjeblik"}},
	{"name": "Dødens kulde", "quote": "Lad kulde tage hele flokken!", "recipe": {"skole": "død", "størrelse": "stort", "levering": "lang", "varighed": "vedvarende"}},
]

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
var order: Dictionary = {}
var categories: Array[String] = []
var input_index := 0
var patience := 0.0
var patience_max := 1.0
var available_schools: Array[String] = []

var palette_buttons := []
var slot_nodes: Array[ColorRect] = []

var game_layer: Control
var score_label: Label
var status_label: Label
var order_name_label: Label
var order_quote_label: Label
var customer_name_label: Label
var customer_poly: Polygon2D
var patience_fg: ColorRect
var palette_header: Label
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

	customer_name_label = _make_label("", 28, Color(0.85, 0.75, 1.0), Vector2(0, 188), Vector2(720, 40))
	game_layer.add_child(customer_name_label)

	customer_poly = Polygon2D.new()
	customer_poly.position = Vector2(360, 310)
	game_layer.add_child(customer_poly)

	var bar_bg := ColorRect.new()
	bar_bg.color = Color(0.2, 0.18, 0.3)
	bar_bg.position = Vector2(160, 420)
	bar_bg.size = Vector2(BAR_WIDTH, 26)
	game_layer.add_child(bar_bg)

	patience_fg = ColorRect.new()
	patience_fg.color = Color(0.4, 0.9, 0.4)
	patience_fg.position = Vector2(160, 420)
	patience_fg.size = Vector2(BAR_WIDTH, 26)
	game_layer.add_child(patience_fg)

	order_name_label = _make_label("", 44, Color(1.0, 0.85, 0.4), Vector2(0, 478), Vector2(720, 56))
	game_layer.add_child(order_name_label)

	order_quote_label = _make_label("", 24, Color(0.8, 0.85, 1.0), Vector2(40, 540), Vector2(640, 36))
	game_layer.add_child(order_quote_label)

	status_label = _make_label("", 26, Color(0.95, 0.9, 0.6), Vector2(0, 588), Vector2(720, 38))
	game_layer.add_child(status_label)

	palette_header = _make_label("", 28, Color(0.8, 0.8, 0.9), Vector2(0, 760), Vector2(720, 40))
	game_layer.add_child(palette_header)

	overlay = ColorRect.new()
	overlay.color = Color(0.0, 0.0, 0.0, 0.85)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	add_child(overlay)

	var go_title := _make_label("SPIL SLUT", 56, Color(1.0, 0.4, 0.35), Vector2(0, 340), Vector2(720, 80))
	overlay.add_child(go_title)

	overlay_reason = _make_label("", 28, Color(0.95, 0.95, 0.95), Vector2(0, 440), Vector2(720, 44))
	overlay.add_child(overlay_reason)

	overlay_score = _make_label("", 34, Color(1.0, 0.85, 0.4), Vector2(0, 520), Vector2(720, 50))
	overlay.add_child(overlay_score)

	restart_node = ColorRect.new()
	restart_node.color = Color(0.2, 0.6, 0.3)
	restart_node.position = Vector2(210, 660)
	restart_node.size = Vector2(300, 90)
	overlay.add_child(restart_node)

	var restart_label := _make_label("START FORFRA", 30, Color(1, 1, 1), Vector2(210, 660), Vector2(300, 90))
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
	available_schools = SCHOOLS.keys().slice(0, mini(4 + (level - 1) / 2, SCHOOLS.size()))
	var pool := ORDERS.filter(func(o): return o["recipe"]["skole"] in available_schools)
	order = pool[randi() % pool.size()]
	categories = ["skole", "størrelse", "levering"]
	if level >= 3:
		categories.append("varighed")
	patience_max = maxf(8.0, 18.0 - 1.0 * level)
	patience = patience_max
	_make_customer()
	_build_slots()
	_build_palette()
	_update_score_label()
	_update_order_label()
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
	var slot_size := 150.0
	var slot_h := 104.0
	var gap := 16.0
	var total := categories.size() * slot_size + (categories.size() - 1) * gap
	var x := (720.0 - total) / 2.0
	for cat in categories:
		var slot := ColorRect.new()
		slot.color = SLOT_COLOR
		slot.position = Vector2(x, 640)
		slot.size = Vector2(slot_size, slot_h)
		game_layer.add_child(slot)
		slot_nodes.append(slot)
		var lbl := Label.new()
		lbl.text = CATEGORY_NAMES[cat] + ": ?"
		lbl.add_theme_font_size_override("font_size", 24)
		lbl.add_theme_color_override("font_color", Color(0.95, 0.95, 1.0))
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.size = slot.size
		slot.add_child(lbl)
		x += slot_size + gap


func _build_palette() -> void:
	for btn in palette_buttons:
		btn["node"].queue_free()
	palette_buttons.clear()
	var cat: String = categories[input_index]
	palette_header.text = "Vælg " + CATEGORY_NAMES[cat].to_lower() + ":"
	var options: Dictionary
	match cat:
		"skole":
			options = {}
			for s in available_schools:
				options[s] = SCHOOLS[s]
		"størrelse":
			options = SIZES
		"levering":
			options = DELIVERIES
		"varighed":
			options = DURATIONS
	var cols := 3
	var btn_w := 200.0
	var btn_h := 88.0
	var gap := 16.0
	var total_w := cols * btn_w + (cols - 1) * gap
	var x0 := (720.0 - total_w) / 2.0
	var y0 := 816.0
	var i := 0
	for key in options:
		var btn := ColorRect.new()
		btn.color = options[key]["color"].darkened(0.25)
		btn.position = Vector2(x0 + (i % cols) * (btn_w + gap), y0 + (i / cols) * (btn_h + gap))
		btn.size = Vector2(btn_w, btn_h)
		game_layer.add_child(btn)
		palette_buttons.append({"category": cat, "value": key, "node": btn})
		var lbl := Label.new()
		lbl.text = options[key]["name"]
		lbl.add_theme_font_size_override("font_size", 26)
		lbl.add_theme_color_override("font_color", Color(1, 1, 1))
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.size = btn.size
		btn.add_child(lbl)
		i += 1


func _handle_tap(pos: Vector2) -> void:
	if state == "gameover":
		if restart_node.get_global_rect().has_point(pos):
			_restart()
		return
	for btn in palette_buttons:
		var node: ColorRect = btn["node"]
		if node.get_global_rect().has_point(pos):
			_pick(btn["category"], btn["value"])
			return


func _pick(cat: String, value: String) -> void:
	if state != "playing":
		return
	if cat != categories[input_index]:
		_game_over("Forkert komponent!")
		return
	if value == order["recipe"][cat]:
		var slot: ColorRect = slot_nodes[input_index]
		slot.color = _component_color(cat, value)
		var lbl := slot.get_child(0) as Label
		lbl.text = CATEGORY_NAMES[cat] + ": " + _component_name(cat, value)
		lbl.add_theme_color_override("font_color", Color(0.1, 0.1, 0.15))
		input_index += 1
		_update_status()
		if input_index >= categories.size():
			_success()
		else:
			_build_palette()
	else:
		_game_over("Forkert " + CATEGORY_NAMES[cat].to_lower() + "!")


func _component_color(cat: String, value: String) -> Color:
	match cat:
		"skole":
			return SCHOOLS[value]["color"]
		"størrelse":
			return SIZES[value]["color"]
		"levering":
			return DELIVERIES[value]["color"]
		_:
			return DURATIONS[value]["color"]


func _component_name(cat: String, value: String) -> String:
	match cat:
		"skole":
			return SCHOOLS[value]["name"]
		"størrelse":
			return SIZES[value]["name"]
		"levering":
			return DELIVERIES[value]["name"]
		_:
			return DURATIONS[value]["name"]


func _success() -> void:
	score += 10 * categories.size() + int(patience)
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


func _update_order_label() -> void:
	order_name_label.text = "Bestilling: " + order["name"]
	order_quote_label.text = "“" + order["quote"] + "”"


func _update_status() -> void:
	status_label.text = "Komponent %d / %d" % [input_index, categories.size()]
