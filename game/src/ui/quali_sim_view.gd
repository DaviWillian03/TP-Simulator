class_name QualiSimView
extends Control
## Classificação simulada — mockup v51 opção C (aprovada em 2026-12-17): pole em destaque com seus pilotos embaixo,
## e o grid em duas colunas com os cortes do Q1/Q2 (F2/F3: classificação única, sem cortes). Abre no painel do fim de
## semana depois de SIMULAR uma classificação.

signal continue_pressed

const W := 1280.0
const H := 720.0

var weekend: WeekendSim
var session := "quali"  ## "quali" ou "sprint_quali"
var _stage: Control
var _order: Array = []
var _times: Dictionary = {}


func setup(w: WeekendSim, session_id: String) -> QualiSimView:
	weekend = w
	session = session_id
	var key := "sprint" if session_id == "sprint_quali" else "race"
	_times = w.quali_times.get(key, {})
	_order = w.grids.get(key, w.results.get(session_id, []))
	return self


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = UiStyle.G_RESULT_BG
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage = Control.new()
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	_stage.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_stage.offset_left = -W / 2.0
	_stage.offset_right = W / 2.0
	_stage.offset_top = -H / 2.0
	_stage.offset_bottom = H / 2.0
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -2)
	v.position = Vector2(30, 20)
	v.add_child(UiStyle.g_caption("%s · simulada" % String(weekend.circuit.get("grand_prix", ""))))
	v.add_child(UiStyle.g_label(weekend.session_name(session), 30, UiStyle.G_TEXT, "black"))
	_stage.add_child(v)
	if not _order.is_empty():
		_pole_card()
		_grid_card()
	var go := CutButton.new()
	go.name = "ContinueButton"
	go.text = "CONTINUAR"
	go.custom_minimum_size = Vector2(240, UiStyle.TOUCH_MAIN)
	go.size = go.custom_minimum_size
	go.position = Vector2(W - 30 - 240, H - 18 - UiStyle.TOUCH_MAIN)
	go.pressed.connect(func() -> void: continue_pressed.emit())
	_stage.add_child(go)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.2)


func _driver(id: String) -> Dictionary:
	for d: Dictionary in weekend.drivers:
		if d["id"] == id:
			return d
	return {"id": id, "name": id, "team": ""}


func _team_color(id: String) -> Color:
	return UiStyle.team_color(String(_driver(id).get("team", "")))


func _time(id: String) -> float:
	return float((_times.get(id, {}) as Dictionary).get("time", INF))


func _part(id: String) -> String:
	return String((_times.get(id, {}) as Dictionary).get("part", ""))


func _gap_text(id: String) -> String:
	var t := _time(id)
	var pole := _time(String(_order[0]))
	if t == INF:
		return "sem tempo"
	return UiStyle.format_time(t) if id == String(_order[0]) else "+%.3f" % (t - pole)


func _card(r: Rect2, fill: Color) -> Panel:
	var c := Panel.new()
	c.position = r.position
	c.size = r.size
	c.clip_contents = true
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := UiStyle.g_box(fill, 22, 0, 0)
	st.set_border_width_all(1)
	st.border_color = Color(1, 1, 1, 0.08)
	c.add_theme_stylebox_override("panel", st)
	_stage.add_child(c)
	return c


func _pole_card() -> void:
	var pid := String(_order[0])
	var d := _driver(pid)
	var tc := _team_color(pid)
	var card := _card(Rect2(30, 96, 400, 534), UiStyle.G_GLASS.lerp(Color(tc, 1.0), 0.16))
	card.name = "PoleCard"
	var cap := UiStyle.g_caption("Pole position")
	cap.position = Vector2(24, 18)
	card.add_child(cap)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.position = Vector2(0, 52)
	v.size = Vector2(400, 300)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(v)
	var avc := CenterContainer.new()
	avc.add_child(DriverPhotos.make_avatar(d, tc, 120))
	v.add_child(avc)
	for l: Label in [UiStyle.g_label(String(d.get("name", "")), 30, UiStyle.G_TEXT, "black"),
			UiStyle.g_caption(String(GameData.team_by_id(weekend.teams, String(d.get("team", ""))).get("name", ""))),
			UiStyle.g_label(_gap_text(pid), 42, UiStyle.G_GOLD, "black")]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.clip_text = true
		v.add_child(l)
	var mine := VBoxContainer.new()
	mine.add_theme_constant_override("separation", 8)
	mine.position = Vector2(20, 534 - 20 - 104)
	mine.size = Vector2(360, 104)
	mine.alignment = BoxContainer.ALIGNMENT_END
	card.add_child(mine)
	for i in _order.size():
		var id := String(_order[i])
		if String(_driver(id).get("team", "")) != weekend.player_team:
			continue
		var part := _part(id)
		var how := "%dº no grid" % (i + 1)
		if part != "" and part != _part(pid):
			how = "%dº · fora no %s" % [i + 1, part]
		mine.add_child(_mine_row(id, how))


func _mine_row(id: String, how: String) -> Control:
	var tc := _team_color(id)
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(0, 48)
	var st := UiStyle.g_box(Color(tc, 0.2), 10, 12, 0)
	st.border_width_left = 4
	st.border_color = tc
	p.add_theme_stylebox_override("panel", st)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	p.add_child(h)
	var n := String(_driver(id).get("name", id))
	var nm := UiStyle.g_label(n.get_slice(" ", n.get_slice_count(" ") - 1), 17, UiStyle.G_TEXT, "black")
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(nm)
	h.add_child(UiStyle.g_label(how, 14, UiStyle.G_TEXT_2, "bold"))
	var g := UiStyle.g_label(_gap_text(id), 15, UiStyle.G_TEXT, "black")
	g.custom_minimum_size = Vector2(80, 0)
	g.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(g)
	return p


func _grid_card() -> void:
	var card := _card(Rect2(450, 96, 800, 534), UiStyle.G_GLASS)
	card.name = "GridCard"
	var cap := UiStyle.g_caption("Grid de largada")
	cap.position = Vector2(24, 16)
	card.add_child(cap)
	var n := _order.size()
	var per := ceili(n / 2.0)
	var cuts := 0
	for i in range(1, n):
		if _part(String(_order[i])) != _part(String(_order[i - 1])):
			cuts += 1
	var row_h := clampf((470.0 - cuts * 22.0) / per - 2.0, 18.0, 29.0)
	for col in 2:
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 2)
		v.position = Vector2(14 + col * 392, 44)
		v.size = Vector2(378, 480)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(v)
		for i in range(col * per, mini(n, (col + 1) * per)):
			var id := String(_order[i])
			if i > 0 and _part(id) != _part(String(_order[i - 1])) and _part(id) != "":
				var cut := UiStyle.g_caption("— fora no %s —" % _part(id), UiStyle.G_DOWN)
				cut.custom_minimum_size = Vector2(0, 20)
				v.add_child(cut)
			v.add_child(_grid_row(id, i, row_h))


func _grid_row(id: String, i: int, h: float) -> Control:
	var mine := String(_driver(id).get("team", "")) == weekend.player_team
	var tc := _team_color(id)
	var p := PanelContainer.new()
	p.name = "Grid_%s" % id
	p.custom_minimum_size = Vector2(0, h)
	var st := UiStyle.g_box(Color(tc, 0.2) if mine else Color(0, 0, 0, 0), 9, 10, 0)
	if mine:
		st.border_width_left = 4
		st.border_color = tc
	p.add_theme_stylebox_override("panel", st)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	p.add_child(row)
	var pos := UiStyle.g_label(str(i + 1), 15, UiStyle.G_TEXT_2, "black")
	pos.custom_minimum_size = Vector2(26, 0)
	pos.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(pos)
	var stripe := ColorRect.new()
	stripe.color = tc
	stripe.custom_minimum_size = Vector2(5, minf(18.0, h - 6.0))
	stripe.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(stripe)
	var nm := UiStyle.g_label(String(_driver(id).get("name", id)), 15, UiStyle.G_TEXT, "black")
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nm.clip_text = true
	row.add_child(nm)
	var part := UiStyle.g_caption(_part(id))
	part.custom_minimum_size = Vector2(40, 0)
	row.add_child(part)
	var g := UiStyle.g_label(_gap_text(id), 14, UiStyle.G_TEXT_2, "bold")
	g.custom_minimum_size = Vector2(80, 0)
	g.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(g)
	return p
