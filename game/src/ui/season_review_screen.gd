extends Control
## Retrospectiva do ano e cerimônia de premiação (mockups v43-4 e v43-5, aprovados em 2026-11-29), na Campanha e no
## Campeonato Mundial (Session.press_mode). Página 1: o ano em números (PressRoom.season_review) — maior virada, maior
## surpresa, mais vitórias, estreante, sua temporada e o destaque de cada equipe. Página 2: pódio do campeonato de
## pilotos ou de construtores, com o troféu. ← → (ou os botões) trocam a página; Esc volta / segue.

const W := 1280.0
const H := 720.0

var season: Object
var player_team := ""
var review: Dictionary = {}
var _stage: Control
var _page := 0
var _teams_view := false  ## premiação: pilotos (false) ou construtores (true)


func _ready() -> void:
	season = Session.press_season()
	if season == null:
		Session.go_to_title.call_deferred()
		return
	player_team = String(season.player_team)
	review = PressRoom.season_review(season, player_team)
	_page = clampi(Session.season_review_page, 0, 1)
	var page := ScreenKit.garage_page(self, player_team)
	(page["backdrop"] as GarageBackdrop).set_glow(UiStyle.G_SUN, 0.18)
	var layer: Control = page["layer"]
	_stage = Control.new()
	_stage.set_anchors_preset(Control.PRESET_CENTER)
	_stage.offset_left = -W / 2.0
	_stage.offset_right = W / 2.0
	_stage.offset_top = -H / 2.0
	_stage.offset_bottom = H / 2.0
	layer.add_child(_stage)
	_build()


func _build() -> void:
	for c in _stage.get_children():
		c.queue_free()
	if _page == 0:
		_build_review()
	else:
		_build_ceremony()
	var anim: Array = []
	for c in _stage.get_children():
		if c is Control and not (c is _Step) and not (c is _Trophy) and not c.has_meta("podium"):
			anim.append(c)
	ScreenKit.stagger_in(anim, 0.05, 0.04)


func _title(text: String, sub: String) -> void:
	var t := UiStyle.g_label(text, 34, UiStyle.G_TEXT, "black")
	t.add_theme_font_override("font", UiStyle.italic_black())
	t.position = Vector2(40, 22)
	_stage.add_child(t)
	var s := UiStyle.g_caption(sub)
	s.position = Vector2(42, 74)
	_stage.add_child(s)


func _panel(r: Rect2) -> VBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", ScreenKit.glass_box(18, 16, 14))
	p.position = r.position
	p.size = r.size
	p.custom_minimum_size = r.size
	p.clip_contents = true
	_stage.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	return v


func _name(id: String) -> String:
	return PressRoom.surname(season, id)


# --- página 1: retrospectiva -------------------------------------------------------------------------

func _build_review() -> void:
	_title("Retrospectiva %d" % int(season.season), "O ano em números")
	var tiles: Array = []
	var cb: Dictionary = review.get("comeback", {})
	if not cb.is_empty():
		tiles.append(["Maior virada", _name(String(cb["id"])), "%dº → %dº no %s" % [int(cb["from"]), int(cb["to"]), PressRoom.gp_name(String(cb["circuit"]))], UiStyle.SECTION["car"]])
	var sp: Dictionary = review.get("surprise", {})
	if not sp.is_empty():
		tiles.append(["Maior surpresa", _name(String(sp["id"])), "venceu largando em %dº no %s" % [int(sp["grid"]), PressRoom.gp_name(String(sp["circuit"]))], UiStyle.G_ENGINEER])
	var mw: Array = review.get("most_wins", [])
	if not mw.is_empty():
		var mp: Array = review.get("most_poles", [])
		tiles.append(["Mais vitórias", "%s · %d" % [_name(String(mw[0])), int(mw[1])], ("e %d poles de %s" % [int(mp[1]), _name(String(mp[0])).capitalize()]) if not mp.is_empty() else "", UiStyle.RED])
	var rk: Dictionary = review.get("rookie", {})
	if not rk.is_empty():
		tiles.append(["Estreante do ano", _name(String(rk["id"])), "%d pontos na temporada de estreia" % int(rk["points"]), UiStyle.SECTION["drivers"]])
	for i in mini(4, tiles.size()):
		var t: Array = tiles[i]
		var v := _panel(Rect2(40 + (i % 2) * 300, 110 + (i / 2) * 154, 284, 144))
		v.add_child(UiStyle.g_caption(String(t[0]), t[3]))
		var big := UiStyle.g_label(String(t[1]), 26, UiStyle.G_TEXT, "black")
		big.add_theme_font_override("font", UiStyle.italic_black())
		big.clip_text = true
		big.custom_minimum_size = Vector2(250, 0)
		v.add_child(big)
		var d := UiStyle.g_label(String(t[2]), 12, UiStyle.G_TEXT_2, "bold")
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size = Vector2(250, 0)
		v.add_child(d)
	var you: Dictionary = review.get("you", {})
	if player_team != "" and not you.is_empty():
		var v := _panel(Rect2(40, 424, 584, 186))
		v.add_child(UiStyle.g_caption("Sua temporada · %s" % PressRoom.team_name(season, player_team)))
		var goal := ""
		if season is Campaign:
			var g: int = (season as Campaign).season_goal()
			goal = " (meta %dº %s)" % [g, "✔" if int(you["position"]) <= g else "✘"]
		v.add_child(_row("Posição final", "%dº%s" % [int(you["position"]), goal]))
		v.add_child(_row("Pontos", str(int(you["points"]))))
		v.add_child(_row("Melhor resultado", ("%dº · %s" % [int(you["best"]), _name(String(you["best_driver"])).capitalize()]) if int(you["best"]) > 0 else "—"))
		if season is Campaign:
			var log: Array = (season as Campaign).rating_log.get(player_team, [])
			if log.size() >= 2:
				v.add_child(_row("Carro", "%d → %d na nota" % [roundi(float(log[0])), roundi(float(log[log.size() - 1]))]))
	var tv := _panel(Rect2(650, 110, 590, 500))
	tv.add_child(UiStyle.g_caption("Destaque de cada equipe"))
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 2)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var teams_d: Dictionary = review.get("teams", {})
	for row: Array in season.team_standings():
		var tid := String(row[0])
		var team := GameData.team_by_id(season.teams(), tid)
		var h := HBoxContainer.new()
		h.custom_minimum_size = Vector2(0, 40)
		h.add_theme_constant_override("separation", 10)
		var bar := ColorRect.new()
		bar.color = UiStyle.team_accent(team)
		bar.custom_minimum_size = Vector2(6, 24)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(bar)
		var n := UiStyle.g_label(String(team.get("name", tid)), 15, UiStyle.G_TEXT, "black")
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(n)
		h.add_child(UiStyle.g_label(String(teams_d.get(tid, "")), 12, UiStyle.G_TEXT_2, "bold"))
		list.add_child(h)
	var scroll := DragScroll.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	tv.add_child(scroll)
	var go := CutButton.new()
	go.text = "PREMIAÇÃO"
	go.custom_minimum_size = Vector2(260, UiStyle.TOUCH_MAIN)
	go.size = go.custom_minimum_size
	go.position = Vector2(W - 40 - 260, H - 30 - UiStyle.TOUCH_MAIN)
	go.pressed.connect(_go_page.bind(1))
	_stage.add_child(go)


func _row(a: String, b: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	var l := UiStyle.g_label(a, 15, UiStyle.G_TEXT, "black")
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	h.add_child(UiStyle.g_label(b, 15, UiStyle.G_TEXT, "black"))
	return h


# --- página 2: premiação ------------------------------------------------------------------------------

func _build_ceremony() -> void:
	_title(("Campeã de construtores %d" if _teams_view else "Campeão do mundo %d") % int(season.season),
		"Construtores · toque para ver os pilotos" if _teams_view else "Pilotos · toque para ver os construtores")
	var seg := ScreenKit.segmented([[false, "Pilotos"], [true, "Construtores"]], _teams_view, _on_view)
	seg.position = Vector2(W - 40 - 320, 28)
	seg.size = Vector2(320, 0)
	seg.custom_minimum_size = Vector2(320, 0)
	_stage.add_child(seg)
	var trophy := _Trophy.new()
	trophy.position = Vector2(W / 2.0 - 50, 92)
	_stage.add_child(trophy)
	trophy.pivot_offset = Vector2(50, 110)
	trophy.scale = Vector2(0.2, 0.2)
	trophy.modulate.a = 0.0
	var ttw := trophy.create_tween().set_parallel(true)  # o troféu aparece depois do campeão
	ttw.tween_property(trophy, "scale", Vector2.ONE, 0.5).set_delay(0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	ttw.tween_property(trophy, "modulate:a", 1.0, 0.3).set_delay(0.9)
	var top: Array = review.get("teams_top" if _teams_view else "drivers_top", [])
	var steps := [[1, 210, 330], [0, 270, 540], [2, 170, 750]]  # [índice no top 3, altura, x]
	var floor_y := H - 120.0
	for st: Array in steps:
		var i: int = st[0]
		if i >= top.size():
			continue
		var id := String(top[i][0])
		var tid := id if _teams_view else String(season.team_of(id))
		var accent := UiStyle.team_accent(GameData.team_by_id(season.teams(), tid))
		var block := _Step.new()
		block.color = accent
		block.position = Vector2(float(st[2]), floor_y - float(st[1]))
		block.size = Vector2(200, float(st[1]))
		_stage.add_child(block)
		block.pivot_offset = Vector2(100, float(st[1]))  # o degrau sobe do chão: 3º, 2º e por último o campeão
		block.scale.y = 0.0
		var order := {2: 0, 1: 1, 0: 2}.get(i, 0) as int
		block.create_tween().tween_property(block, "scale:y", 1.0, 0.55).set_delay(0.15 + order * 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", -4)
		v.position = block.position + Vector2(0, 14)
		v.size = Vector2(200, 0)
		v.alignment = BoxContainer.ALIGNMENT_BEGIN
		_stage.add_child(v)
		var num := UiStyle.g_label(str(i + 1), 48, UiStyle.ink_on(accent), "black")
		num.add_theme_font_override("font", UiStyle.italic_black())
		num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(num)
		var nm := UiStyle.g_label(PressRoom.team_name(season, id) if _teams_view else _name(id), 16, UiStyle.ink_on(accent), "black")
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(nm)
		var pts := UiStyle.g_label("%d pts" % int(top[i][1]), 13, UiStyle.ink_on(accent), "bold")
		pts.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(pts)
		var badge: Control
		if _teams_view:
			badge = TeamEmblems.make_rect(id, 62)
		else:
			badge = _avatar(id, accent)
		badge.position = Vector2(float(st[2]) + 69, floor_y - float(st[1]) - 76)
		_stage.add_child(badge)
		for n: Control in [v, badge]:  # texto e avatar aparecem quando o degrau termina de subir
			n.set_meta("podium", true)
			n.modulate.a = 0.0
			n.create_tween().tween_property(n, "modulate:a", 1.0, 0.25).set_delay(0.55 + order * 0.25)
	var shade := ColorRect.new()
	shade.color = Color(UiStyle.G_BG, 0.6)
	shade.position = Vector2(0, floor_y)
	shade.size = Vector2(W, H - floor_y)
	_stage.add_child(shade)
	# o outro campeonato e "você"
	var other: Array = review.get("drivers_top" if _teams_view else "teams_top", [])
	var lv := _panel(Rect2(40, 140, 290, 250))
	lv.add_child(UiStyle.g_caption("Pilotos" if _teams_view else "Construtores"))
	for i in other.size():
		var oid := String(other[i][0])
		lv.add_child(_row("%dº %s" % [i + 1, _name(oid) if _teams_view else PressRoom.team_name(season, oid)], str(int(other[i][1]))))
	if player_team != "":
		var rv := _panel(Rect2(W - 40 - 290, 140, 290, 250))
		rv.add_child(UiStyle.g_caption("Você"))
		rv.add_child(_row(PressRoom.team_name(season, player_team), "%dº" % int(review.get("you", {}).get("position", 0))))
		var drows: Array = season.driver_standings()
		for i in drows.size():
			if String(season.team_of(String(drows[i][0]))) == player_team:
				rv.add_child(_row(_name(String(drows[i][0])), "%dº" % (i + 1)))
	var back := ScreenKit.glass_pill_button("‹ Retrospectiva")
	back.position = Vector2(40, H - 30 - UiStyle.TOUCH_MIN - 6)
	back.pressed.connect(_go_page.bind(0))
	_stage.add_child(back)
	var go := CutButton.new()
	go.text = "CONTINUAR"
	go.custom_minimum_size = Vector2(260, UiStyle.TOUCH_MAIN)
	go.size = go.custom_minimum_size
	go.position = Vector2(W - 40 - 260, H - 30 - UiStyle.TOUCH_MAIN)
	go.pressed.connect(Session.season_review_next)
	_stage.add_child(go)


func _avatar(id: String, accent: Color) -> Control:
	var av := PanelContainer.new()
	av.custom_minimum_size = Vector2(62, 62)
	av.size = av.custom_minimum_size
	var st := UiStyle.g_box(UiStyle.G_SURFACE_PRESS, 31, 0, 0)
	st.set_border_width_all(3)
	st.border_color = accent
	av.add_theme_stylebox_override("panel", st)
	var l := UiStyle.g_label(Campaign.driver_code(String(PressRoom.driver(season, id).get("name", id))), 15, UiStyle.G_TEXT, "black")
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	av.add_child(l)
	return av


func _on_view(v: Variant) -> void:
	_teams_view = bool(v)
	_build()


func _go_page(p: int) -> void:
	_page = p
	_build()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_right") and _page == 0:
		_go_page(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_left") and _page == 1:
		_go_page(0)
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _page == 1:
			_go_page(0)
		else:
			Session.season_review_next()


## Degrau do pódio: cor da equipe que vai escurecendo para baixo.
class _Step:
	extends Control
	var color := Color.WHITE

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var n := 24
		for i in n:
			var t := float(i) / n
			var c := color.lerp(Color(color.darkened(0.6), 0.85), t)
			var y := size.y * t
			draw_rect(Rect2(0, y, size.x, size.y / n + 1), c)
		draw_style_box(UiStyle.g_box(color, 14, 0, 0), Rect2(0, 0, size.x, 18))


## Troféu desenhado (original, sem marca), nas cores de ouro do UiStyle.
class _Trophy:
	extends Control

	func _init() -> void:
		custom_minimum_size = Vector2(100, 120)
		size = custom_minimum_size
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var gold := UiStyle.G_SUN
		var dark := UiStyle.G_SUN.darkened(0.2)
		var cup := PackedVector2Array([Vector2(25, 8), Vector2(75, 8), Vector2(75, 30), Vector2(68, 50), Vector2(50, 64), Vector2(32, 50), Vector2(25, 30)])
		draw_colored_polygon(cup, gold)
		draw_arc(Vector2(25, 26), 14, PI * 0.5, PI * 1.5, 16, gold, 6)
		draw_arc(Vector2(75, 26), 14, -PI * 0.5, PI * 0.5, 16, gold, 6)
		draw_rect(Rect2(44, 62, 12, 22), dark)
		draw_rect(Rect2(28, 84, 44, 12), dark)
		draw_rect(Rect2(22, 96, 56, 14), dark.darkened(0.15))
