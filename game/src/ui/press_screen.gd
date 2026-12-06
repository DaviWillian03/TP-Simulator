extends Control
## Depois do GP (mockup v43-3, aprovado em 2026-11-29): três manchetes do paddock geradas pelo que aconteceu
## (PressRoom.headlines) e o duelo de companheiros de equipe (classificação, corrida, pontos, tempo médio).
## Igual na Campanha e no Campeonato Mundial (Session.press_mode). Setas ‹ › (ou ← →) trocam a equipe do duelo;
## CONTINUAR (ou Esc) segue para o painel.

const W := 1280.0
const H := 720.0
const KIND_COLOR := {"title": UiStyle.RED, "surprise": UiStyle.G_UP, "out": UiStyle.G_DIRECTOR, "win": UiStyle.G_ENGINEER,
	"comeback": UiStyle.G_UP, "team": UiStyle.G_DIRECTOR}

var season: Object
var player_team := ""
var _stage: Control
var _duel_box: VBoxContainer
var _teams: Array = []
var _team_i := 0


func _ready() -> void:
	season = Session.press_season()
	if season == null:
		Session.go_to_title.call_deferred()
		return
	player_team = String(season.player_team)
	var page := ScreenKit.garage_page(self, player_team)
	(page["backdrop"] as GarageBackdrop).set_glow(UiStyle.G_ENGINEER, 0.14)
	var layer: Control = page["layer"]
	_stage = Control.new()  # posições do mockup em 1280×720; em telas mais largas fica centralizado
	_stage.set_anchors_preset(Control.PRESET_CENTER)
	_stage.offset_left = -W / 2.0
	_stage.offset_right = W / 2.0
	_stage.offset_top = -H / 2.0
	_stage.offset_bottom = H / 2.0
	layer.add_child(_stage)
	var h: Dictionary = season.history[season.history.size() - 1] if not season.history.is_empty() else {}
	var title := UiStyle.g_label("Depois do GP · %s" % PressRoom.gp_name(String(h.get("circuit", ""))).trim_prefix("GP ").trim_prefix("da ").trim_prefix("do ").trim_prefix("de "),
		34, UiStyle.G_TEXT, "black")
	title.add_theme_font_override("font", UiStyle.italic_black())
	title.position = Vector2(40, 22)
	_stage.add_child(title)
	var sub := UiStyle.g_caption("Manchetes do paddock · rodada %d de %d" % [int(h.get("round", 0)), Session.press_rounds()])
	sub.position = Vector2(42, 74)
	_stage.add_child(sub)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	col.position = Vector2(40, 108)
	col.size = Vector2(690, 0)
	_stage.add_child(col)
	var heads := PressRoom.headlines(season, Session.press_rounds(), player_team)
	for x: Dictionary in heads:
		col.add_child(_headline(x))
	if heads.is_empty():
		col.add_child(UiStyle.g_label("Sem manchetes desta vez.", 16, UiStyle.G_TEXT_2, "bold"))
	# duelo
	for t: Dictionary in season.teams():
		_teams.append(String(t["id"]))
	_team_i = maxi(_teams.find(player_team), 0)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", ScreenKit.glass_box(18, 18, 16))
	panel.position = Vector2(750, 108)
	panel.size = Vector2(490, 440)
	panel.custom_minimum_size = panel.size
	_stage.add_child(panel)
	_duel_box = VBoxContainer.new()
	_duel_box.add_theme_constant_override("separation", 8)
	panel.add_child(_duel_box)
	_fill_duel()
	var go := CutButton.new()
	go.text = "CONTINUAR"
	go.custom_minimum_size = Vector2(240, UiStyle.TOUCH_MAIN)
	go.size = go.custom_minimum_size
	go.position = Vector2(W - 40 - 240, H - 30 - UiStyle.TOUCH_MAIN)
	go.pressed.connect(Session.press_next)
	_stage.add_child(go)
	ScreenKit.fade_in(col.get_children(), 0.15, 0.14)  # manchetes entram uma a uma (polimento, 2026-12-06)
	ScreenKit.stagger_in([panel, go], 0.35, 0.1)


func _headline(x: Dictionary) -> Control:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", ScreenKit.glass_box(18, 18, 14))
	p.custom_minimum_size = Vector2(690, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	p.add_child(v)
	var col: Color = KIND_COLOR.get(String(x.get("kind", "")), UiStyle.G_DIRECTOR)
	if String(x.get("kind", "")) == "team" and String(x.get("tag", "")) == "Sua equipe":
		col = UiStyle.team_accent(GameData.team_by_id(season.teams(), player_team))
	var tag := PanelContainer.new()
	tag.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tag.add_theme_stylebox_override("panel", UiStyle.g_box(col, 8, 10, 3))
	tag.add_child(UiStyle.g_label(String(x.get("tag", "")), 12, UiStyle.ink_on(col), "black"))
	v.add_child(tag)
	var t := UiStyle.g_label(String(x.get("title", "")), 25, UiStyle.G_TEXT, "black")
	t.add_theme_font_override("font", UiStyle.italic_black())
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size = Vector2(654, 0)
	v.add_child(t)
	var d := UiStyle.g_label(String(x.get("text", "")), 13, UiStyle.G_TEXT_2, "bold")
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.custom_minimum_size = Vector2(654, 0)
	v.add_child(d)
	return p


func _fill_duel() -> void:
	for c in _duel_box.get_children():
		c.queue_free()
	var tid := String(_teams[_team_i])
	var team := GameData.team_by_id(season.teams(), tid)
	var accent := UiStyle.team_accent(team)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	var prev := ScreenKit.round_button("back", UiStyle.TOUCH_MIN, "Equipe anterior")
	prev.pressed.connect(_cycle.bind(-1))
	head.add_child(prev)
	var cap := UiStyle.g_caption("Duelo de companheiros · %s" % String(team.get("name", tid)))
	cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(cap)
	var nxt := ScreenKit.round_button("chevron", UiStyle.TOUCH_MIN, "Próxima equipe")
	nxt.pressed.connect(_cycle.bind(1))
	head.add_child(nxt)
	_duel_box.add_child(head)
	var d := PressRoom.duel(season, tid)
	if d.is_empty():
		_duel_box.add_child(UiStyle.g_label("A equipe não tem dois pilotos no momento.", 14, UiStyle.G_TEXT_2, "bold"))
		return
	var names := HBoxContainer.new()
	names.add_child(_who(String(d["a"]), accent, false))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.add_child(sp)
	names.add_child(_who(String(d["b"]), accent, true))
	_duel_box.add_child(names)
	_duel_box.add_child(_bar("Classificação", int(d["quali"][0]), int(d["quali"][1]), str(d["quali"][0]), str(d["quali"][1]), accent))
	_duel_box.add_child(_bar("Corrida (terminou à frente)", int(d["race"][0]), int(d["race"][1]), str(d["race"][0]), str(d["race"][1]), accent))
	_duel_box.add_child(_bar("Pontos", int(d["points"][0]), int(d["points"][1]), str(d["points"][0]), str(d["points"][1]), accent))
	if int(d["gap_n"]) > 0:
		var g := float(d["gap"])
		var la := ("−" if g >= 0.0 else "+") + "%s s" % ProjectNotes.num(absf(g), 3)
		var lb := ("+" if g >= 0.0 else "−") + "%s s" % ProjectNotes.num(absf(g), 3)
		var share := clampf(0.5 + g * 2.0, 0.08, 0.92)  # 0,1 s de vantagem = 70% da barra
		_duel_box.add_child(_bar_frac("Média na classificação", share, la, lb, accent))


func _who(id: String, accent: Color, right: bool) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var name := PressRoom.surname(season, id)
	var av := PanelContainer.new()
	av.custom_minimum_size = Vector2(52, 52)
	var st := UiStyle.g_box(UiStyle.G_SURFACE, 26, 0, 0)
	st.set_border_width_all(3)
	st.border_color = accent
	av.add_theme_stylebox_override("panel", st)
	var code := UiStyle.g_label(Campaign.driver_code(String(PressRoom.driver(season, id).get("name", id))), 14, UiStyle.G_TEXT, "black")
	code.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	code.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	av.add_child(code)
	var l := UiStyle.g_label(name, 16, UiStyle.G_TEXT, "black")
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if right:
		h.add_child(l)
		h.add_child(av)
	else:
		h.add_child(av)
		h.add_child(l)
	return h


func _bar(caption: String, a: int, b: int, la: String, lb: String, accent: Color) -> Control:
	var total := a + b
	return _bar_frac(caption, 0.5 if total == 0 else float(a) / float(total), la, lb, accent)


func _bar_frac(caption: String, share: float, la: String, lb: String, accent: Color) -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.add_child(UiStyle.g_caption(caption))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var l1 := UiStyle.g_label(la, 15, UiStyle.G_TEXT, "black")
	l1.custom_minimum_size = Vector2(70, 0)
	h.add_child(l1)
	var bar := _DuelBar.new()
	bar.share = share
	bar.color = accent
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(bar)
	var l2 := UiStyle.g_label(lb, 15, UiStyle.G_TEXT, "black")
	l2.custom_minimum_size = Vector2(70, 0)
	l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(l2)
	v.add_child(h)
	return v


func _cycle(step: int) -> void:
	_team_i = posmod(_team_i + step, _teams.size())
	_fill_duel()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left"):
		_cycle(-1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_right"):
		_cycle(1)
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Session.press_next()


## Barra dividida: parte do piloto da esquerda na cor da equipe, o resto cinza.
class _DuelBar:
	extends Control
	var share := 0.5
	var color := Color.WHITE

	func _init() -> void:
		custom_minimum_size = Vector2(0, 14)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_style_box(UiStyle.g_box(Color(1, 1, 1, 0.16), 7, 0, 0), Rect2(Vector2.ZERO, size))
		draw_style_box(UiStyle.g_box(color, 7, 0, 0), Rect2(Vector2.ZERO, Vector2(size.x * clampf(share, 0.04, 1.0), size.y)))
