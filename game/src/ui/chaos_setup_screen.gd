extends Control
## Corrida Caótica · escolha (mockup v43-1, aprovado em 2026-11-29): variante pronta (Caos total, Só chuva, Embaralhado)
## ou Personalizada; liga/desliga cada evento da roleta; cartas de caos; pista, voltas e equipe; LARGAR NO CAOS.
## Mexer num evento passa a variante para Personalizada. Esc volta ao menu.

const W := 1280.0
const H := 720.0
const LAPS := [10, 15, 20]

var _variant := "total"
var _events: Array = []
var _circuit := "interlagos"
var _laps := 15
var _team := "williams"
var _stage: Control
var _tiles: HBoxContainer
var _tiles2: HBoxContainer
var _ev_list: VBoxContainer
var _sub: Label


func _ready() -> void:
	_team = Session.player_team if Session.player_team != "" else "williams"
	_circuit = Session.circuit_id if Session.circuit_id != "" else "interlagos"
	_events = (ChaosMode.VARIANTS["total"]["events"] as Array).duplicate()
	var page := ScreenKit.garage_page(self, _team)
	(page["backdrop"] as GarageBackdrop).set_glow(UiStyle.SECTION["staff"], 0.2)
	var layer: Control = page["layer"]
	_stage = Control.new()
	_stage.set_anchors_preset(Control.PRESET_CENTER)
	_stage.offset_left = -W / 2.0
	_stage.offset_right = W / 2.0
	_stage.offset_top = -H / 2.0
	_stage.offset_bottom = H / 2.0
	layer.add_child(_stage)
	var t := UiStyle.g_label("Corrida Caótica", 34, UiStyle.G_TEXT, "black")
	t.add_theme_font_override("font", UiStyle.italic_black())
	t.position = Vector2(40, 22)
	_stage.add_child(t)
	_sub = UiStyle.g_caption("")
	_sub.position = Vector2(42, 74)
	_stage.add_child(_sub)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	col.position = Vector2(40, 108)
	col.size = Vector2(540, 0)
	_stage.add_child(col)
	_tiles = HBoxContainer.new()
	_tiles.add_theme_constant_override("separation", 16)
	col.add_child(_tiles)
	_tiles2 = HBoxContainer.new()
	_tiles2.add_theme_constant_override("separation", 16)
	col.add_child(_tiles2)
	var cards := PanelContainer.new()
	cards.add_theme_stylebox_override("panel", ScreenKit.glass_box(18, 16, 14))
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 6)
	cards.add_child(cv)
	cv.add_child(UiStyle.g_caption("Cartas de caos"))
	cv.add_child(_row("Começa com", "%d cartas" % ChaosMode.START_CARDS))
	cv.add_child(_row("Ganha mais", "a cada ultrapassagem e 5 voltas"))
	cv.add_child(_row("A IA também usa", "sim"))
	cv.add_child(_row("Cartas", " · ".join(ChaosMode.CARD_ORDER.map(func(k: String) -> String: return String(ChaosMode.CARDS[k]["name"])))))
	col.add_child(cards)
	var ep := PanelContainer.new()
	ep.add_theme_stylebox_override("panel", ScreenKit.glass_box(18, 16, 14))
	ep.position = Vector2(620, 108)
	ep.size = Vector2(620, 510)
	ep.custom_minimum_size = ep.size
	_stage.add_child(ep)
	var ev := VBoxContainer.new()
	ev.add_theme_constant_override("separation", 8)
	ep.add_child(ev)
	ev.add_child(UiStyle.g_caption("Eventos da roleta"))
	_ev_list = VBoxContainer.new()
	_ev_list.add_theme_constant_override("separation", 6)
	_ev_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var scroll := DragScroll.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(_ev_list)
	ev.add_child(scroll)
	var back := ScreenKit.glass_pill_button("‹ Voltar")
	back.position = Vector2(40, H - 30 - UiStyle.TOUCH_MIN - 6)
	back.pressed.connect(Session.go_to_title)
	_stage.add_child(back)
	var opts := ScreenKit.glass_pill_button("Pista · voltas · equipe")
	opts.position = Vector2(180, H - 30 - UiStyle.TOUCH_MIN - 6)
	opts.pressed.connect(_open_options)
	_stage.add_child(opts)
	var go := CutButton.new()
	go.text = "LARGAR NO CAOS"
	go.custom_minimum_size = Vector2(300, UiStyle.TOUCH_MAIN)
	go.size = go.custom_minimum_size
	go.position = Vector2(W - 40 - 300, H - 30 - UiStyle.TOUCH_MAIN)
	go.pressed.connect(_start)
	_stage.add_child(go)
	_refresh()
	ScreenKit.stagger_in([col, ep, back, opts, go], 0.08, 0.06)


func _row(a: String, b: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	var l := UiStyle.g_label(a, 14, UiStyle.G_TEXT, "black")
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	var r := UiStyle.g_label(b, 13, UiStyle.G_TEXT_2, "black")
	r.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.custom_minimum_size = Vector2(300, 0)
	h.add_child(r)
	return h


func _refresh() -> void:
	var team := GameData.team_by_id(GameData.teams(), _team)
	_sub.text = "Roleta do caos · %s · %d voltas · %s" % [String(GameData.circuit(_circuit).get("short_name", _circuit)), _laps, String(team.get("name", _team))]
	for c in _tiles.get_children():
		c.queue_free()
	for c in _tiles2.get_children():
		c.queue_free()
	var ids := ["total", "rain", "shuffle", "custom"]
	for i in ids.size():
		(_tiles if i < 2 else _tiles2).add_child(_tile(ids[i]))
	for c in _ev_list.get_children():
		c.queue_free()
	for id: String in ChaosMode.EVENT_ORDER:
		_ev_list.add_child(_event_row(id))


func _tile(id: String) -> Button:
	var v: Dictionary = ChaosMode.VARIANTS[id]
	var on := id == _variant
	var b := Button.new()
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(262, 132)
	for s: String in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		var st := UiStyle.g_box(UiStyle.G_LIGHT if on else (UiStyle.G_SURFACE_HOVER if s.begins_with("hover") else UiStyle.G_SURFACE), 18, 16, 14)
		if s == "focus":
			st = UiStyle.g_box(Color(0, 0, 0, 0), 18, 16, 14)
			st.set_border_width_all(2)
			st.border_color = Color(1, 1, 1, 0.5)
		b.add_theme_stylebox_override(s, st)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.offset_left = 16
	col.offset_top = 14
	col.offset_right = -12
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(UiStyle.g_label(String(v["name"]), 21, UiStyle.G_INK if on else UiStyle.G_TEXT, "black"))
	var d := UiStyle.g_label(String(v["desc"]), 12, UiStyle.G_INK_2 if on else UiStyle.G_TEXT_3, "bold")
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.custom_minimum_size = Vector2(230, 0)
	col.add_child(d)
	b.add_child(col)
	b.pressed.connect(_on_variant.bind(id))
	ScreenKit.press_feedback(b)
	return b


func _event_row(id: String) -> Button:
	var on := _events.has(id)
	var b := Button.new()
	b.focus_mode = Control.FOCUS_ALL
	b.toggle_mode = true
	b.button_pressed = on
	b.custom_minimum_size = Vector2(0, 50)
	b.tooltip_text = String(ChaosMode.EVENTS[id]["desc"])
	for s: String in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		var st := UiStyle.g_box(UiStyle.G_SURFACE_HOVER if s.begins_with("hover") else UiStyle.G_GLASS_TILE, 12, 12, 6)
		if s == "focus":
			st = UiStyle.g_box(Color(0, 0, 0, 0), 12, 12, 6)
			st.set_border_width_all(2)
			st.border_color = Color(1, 1, 1, 0.5)
		b.add_theme_stylebox_override(s, st)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 12
	h.offset_right = -12
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(ScreenKit.icon(String(ChaosMode.EVENTS[id]["icon"]), 22, UiStyle.G_DIRECTOR))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -3)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(UiStyle.g_label(String(ChaosMode.EVENTS[id]["name"]), 15, UiStyle.G_TEXT, "black"))
	var d := UiStyle.g_label(String(ChaosMode.EVENTS[id]["desc"]), 11, UiStyle.G_TEXT_3, "bold")
	d.clip_text = true
	d.custom_minimum_size = Vector2(440, 0)
	v.add_child(d)
	h.add_child(v)
	var sw := _Switch.new()
	sw.on = on
	sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(sw)
	b.add_child(h)
	b.toggled.connect(_on_event.bind(id))
	return b


func _on_variant(id: String) -> void:
	_variant = id
	if id != "custom":
		_events = (ChaosMode.VARIANTS[id]["events"] as Array).duplicate()
	_refresh()


func _on_event(on: bool, id: String) -> void:
	if on and not _events.has(id):
		_events.append(id)
	elif not on:
		_events.erase(id)
	_variant = "custom"
	_refresh()


func _open_options() -> void:
	var sh := ScreenKit.sheet("Pista, voltas e equipe", 820)
	var body: VBoxContainer = sh["body"]
	body.add_child(UiStyle.g_caption("Voltas"))
	body.add_child(ScreenKit.segmented(LAPS.map(func(n: int) -> Array: return [n, "%d voltas" % n]), _laps, func(n: Variant) -> void:
		_laps = int(n)
		_refresh()))
	body.add_child(UiStyle.g_caption("Pista"))
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	for rd: Dictionary in Campaign.calendar():
		var cid := String(rd["id"])
		var b := ScreenKit.light_button(String(GameData.circuit(cid).get("short_name", cid))) if cid == _circuit else ScreenKit.glass_pill_button(String(GameData.circuit(cid).get("short_name", cid)))
		b.custom_minimum_size = Vector2(180, UiStyle.TOUCH_MIN)
		b.pressed.connect(func() -> void:
			_circuit = cid
			_refresh()
			(sh["root"] as Control).queue_free())
		grid.add_child(b)
	var scroll := DragScroll.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(760, 300)
	scroll.add_child(grid)
	body.add_child(scroll)
	var team_b := ScreenKit.glass_pill_button("Trocar equipe")
	team_b.pressed.connect(func() -> void:
		(sh["root"] as Control).queue_free()
		ScreenKit.open_team_picker(self, func(tid: String) -> void:
			_team = tid
			_refresh()))
	body.add_child(team_b)
	add_child(sh["root"])


func _start() -> void:
	if _events.is_empty():
		_events = (ChaosMode.VARIANTS["total"]["events"] as Array).duplicate()
	var interval := int(ChaosMode.VARIANTS[_variant]["interval"])
	if _laps <= 10:
		interval = mini(interval, 3)  # corrida curta: a roleta gira mais vezes
	Session.start_chaos({"variant": _variant, "events": _events.duplicate(), "interval": interval}, _circuit, _team, _laps)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Session.go_to_title()


## Chave liga/desliga desenhada.
class _Switch:
	extends Control
	var on := true

	func _init() -> void:
		custom_minimum_size = Vector2(44, 24)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_style_box(UiStyle.g_box(UiStyle.G_UP if on else Color(1, 1, 1, 0.15), 12, 0, 0), Rect2(Vector2.ZERO, size))
		var x := size.x - 21.0 if on else 3.0
		draw_circle(Vector2(x + 9, 12), 9, UiStyle.G_INK if on else UiStyle.G_TEXT_OFF)
