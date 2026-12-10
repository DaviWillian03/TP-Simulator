extends Control
## Novo projeto (mockup v42-2, 2026-11-19): escolhe a ÁREA (asa dianteira, asa traseira, assoalho, suspensão, motor) e o
## TAMANHO (pequeno, médio, grande). Mostra custo, prazo, ganho esperado em s/volta no tipo de pista em que a área
## ajuda, a faixa do resultado (60–120%, o piso sobe com a equipe técnica e a fábrica) e quem aperta essa faixa.
## Teclado/mouse: clique nos blocos; Esc volta para a tela Carro.

var campaign: Campaign
var _layer: Control
var _area := ""
var _size := "M"
var _area_row: HBoxContainer
var _left: VBoxContainer
var _right: VBoxContainer
var _size_row: HBoxContainer
var _go: CutButton
var _why: Label


func _ready() -> void:
	campaign = Session.campaign
	if campaign == null:
		Session.open_campaign.call_deferred()
		return
	var page := ScreenKit.garage_page(self, campaign.player_team)
	_layer = page["layer"]
	var R := CampaignFrame.CONTENT
	var cp := campaign.my_parts()
	for a: Dictionary in CarParts.areas():  # primeira área livre como escolha inicial
		if cp.project_info(campaign, a["id"], "M")["reason"] not in ["engine", "now"]:
			_area = a["id"]
			break
	if Session.project_area != "" and cp.project_info(campaign, Session.project_area, "M")["reason"] not in ["engine", "now"]:
		_area = Session.project_area  # veio de uma peça tocada no carro (v44)
	Session.project_area = ""
	# v44 Novo projeto B (2026-12-10): antes × depois. Em cima, o carro com a peça escolhida brilhando e o ganho em
	# s/volta; ao lado, as 4 barras do carro com a parte verde que a peça soma e o risco do melhor rival. Embaixo, as
	# peças (ícone, dias, custo) e o tamanho. Faixa do resultado e quem a aperta ficam em DETALHES.
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 14)
	var back := ScreenKit.round_button("back", 48, "Voltar ao carro")
	back.pressed.connect(Session.open_campaign_car)
	head.add_child(back)
	head.add_child(UiStyle.g_label("Novo projeto", 28, UiStyle.G_TEXT, "black"))
	ScreenKit.place(head, _layer, Control.PRESET_TOP_LEFT, R.position)
	var lp := PanelContainer.new()
	lp.add_theme_stylebox_override("panel", ScreenKit.glass_box(18, 18, 14))
	_left = VBoxContainer.new()
	lp.add_child(_left)
	ScreenKit.place(lp, _layer, Control.PRESET_TOP_LEFT, R.position + Vector2(0, 60), Vector2(560, 262))
	var rp := PanelContainer.new()
	rp.add_theme_stylebox_override("panel", ScreenKit.glass_box(18, 20, 12))
	_right = VBoxContainer.new()
	_right.add_theme_constant_override("separation", 0)
	rp.add_child(_right)
	ScreenKit.place(rp, _layer, Control.PRESET_TOP_LEFT, R.position + Vector2(576, 60), Vector2(R.size.x - 576, 262))
	_area_row = HBoxContainer.new()
	_area_row.add_theme_constant_override("separation", 10)
	ScreenKit.place(_area_row, _layer, Control.PRESET_TOP_LEFT, R.position + Vector2(0, 338), Vector2(R.size.x, 112))
	var bp := PanelContainer.new()
	bp.add_theme_stylebox_override("panel", ScreenKit.glass_box(18, 20, 14))
	_size_row = HBoxContainer.new()
	_size_row.add_theme_constant_override("separation", 10)
	bp.add_child(_size_row)
	ScreenKit.place(bp, _layer, Control.PRESET_TOP_LEFT, R.position + Vector2(0, 466), Vector2(R.size.x, 146))
	_go = CutButton.new()
	_go.custom_minimum_size = Vector2(360, 56)
	_go.add_theme_font_size_override("font_size", UiStyle.fs(18))
	_go.pressed.connect(_on_start)
	ScreenKit.place(_go, _layer, Control.PRESET_TOP_LEFT, Vector2(R.end.x - 380, R.end.y - 76))
	_why = UiStyle.g_label("", 13, UiStyle.G_DOWN, "bold")
	_why.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ScreenKit.place(_why, _layer, Control.PRESET_TOP_LEFT, Vector2(R.end.x - 700, R.end.y - 130), Vector2(680, 0))
	CampaignFrame.apply(_layer, "car", true, "CARRO · NOVO PROJETO")
	_refresh()


func _refresh() -> void:
	for box: Control in [_area_row, _left, _right, _size_row]:
		for c in box.get_children():
			c.queue_free()
	var cp := campaign.my_parts()
	for a: Dictionary in CarParts.areas():
		_area_row.add_child(_area_tile(a, cp.project_info(campaign, a["id"], _size)))
	if _area == "":
		_left.add_child(UiStyle.g_label("Todas as áreas já têm projeto em andamento.", 15, UiStyle.G_TEXT_2, "bold"))
		_go.disabled = true
		_go.text = "SEM ÁREA LIVRE"
		return
	var info := cp.project_info(campaign, _area, _size)
	_build_left(info)
	_build_right(info)
	_build_sizes()
	_go.disabled = not bool(info["ok"])
	_go.text = "COMEÇAR · US$ %s MI" % ProjectNotes.num(float(info["cost"]), 1) if info["ok"] else "INDISPONÍVEL"
	_why.text = {"slots": "Todas as vagas da fábrica estão ocupadas.", "cash": "Caixa insuficiente (a reserva mínima é de US$ %d mi)." % int(CarDevelopment.RESERVE_MUSD),
		"cap": "O teto de gastos do ano não comporta este projeto.", "now": "Esta área já tem um projeto em andamento.",
		"engine": "Equipe cliente: o motor é do fornecedor."}.get(info["reason"], "")


const ICONS := {"fwing": "p_fwing", "rwing": "p_rwing", "floor": "p_floor", "susp": "p_susp", "power": "p_pu", "rel": "p_gear"}
## Onde a peça fica no desenho do carro (lado; nariz à esquerda), em fração da largura.
const GLOW_X := {"fwing": 0.09, "susp": 0.27, "floor": 0.47, "power": 0.6, "rel": 0.68, "rwing": 0.9}


func _area_tile(a: Dictionary, info: Dictionary) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(0, 112)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.tooltip_text = String(a["helps"])
	var on: bool = a["id"] == _area
	var off: bool = info["reason"] in ["engine", "now"]
	var accent: Color = UiStyle.SECTION["car"]
	for s: String in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		var st := UiStyle.g_box(Color(accent, 0.16) if on else (UiStyle.G_SURFACE_HOVER if s.begins_with("hover") else UiStyle.G_SURFACE), 16, 12, 10)
		st.set_border_width_all(2)
		st.border_color = accent if on else (Color(1, 1, 1, 0.5) if s == "focus" else Color(0, 0, 0, 0))
		b.add_theme_stylebox_override(s, st)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 14
	v.offset_top = 12
	v.offset_right = -10
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	top.add_child(ScreenKit.icon(String(ICONS.get(a["id"], "wrench")), 24, UiStyle.G_TEXT_OFF if off else accent))
	var n := UiStyle.g_label(String(a["name"]).replace("Motor · ", ""), 15, UiStyle.G_TEXT_OFF if off else UiStyle.G_TEXT, "black")
	n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(n)
	v.add_child(top)
	if off:
		v.add_child(UiStyle.g_label("em andamento" if info["reason"] == "now" else "motor do fornecedor", 13, UiStyle.G_WARN, "black"))
	else:
		var facts := HBoxContainer.new()
		facts.add_theme_constant_override("separation", 6)
		facts.add_child(ScreenKit.icon("clock", 16, UiStyle.G_TEXT_2))
		facts.add_child(UiStyle.g_label("%dD" % int(info["days"]), 15, UiStyle.G_TEXT, "black"))
		var sp := Control.new()
		sp.custom_minimum_size = Vector2(6, 0)
		facts.add_child(sp)
		facts.add_child(ScreenKit.icon("money", 16, UiStyle.SECTION["money"]))
		facts.add_child(UiStyle.g_label("%s MI" % ProjectNotes.num(float(info["cost"]), 1), 15, UiStyle.G_TEXT, "black"))
		v.add_child(facts)
	b.add_child(v)
	b.disabled = off
	b.pressed.connect(func() -> void:
		_area = String(a["id"])
		_refresh())
	ScreenKit.press_feedback(b)
	return b


## Esquerda: o carro com a peça nova brilhando + ganho em s/volta e o prazo.
func _build_left(info: Dictionary) -> void:
	var a := CarParts.area(_area)
	var root := Control.new()
	root.custom_minimum_size = Vector2(524, 236)
	_left.add_child(root)
	var cap := UiStyle.g_caption("O que muda")
	cap.position = Vector2(2, 0)
	root.add_child(cap)
	var glow := _Glow.new()
	glow.position = Vector2(20 + 480 * float(GLOW_X.get(_area, 0.5)) - 110, 118)
	glow.size = Vector2(220, 60)
	root.add_child(glow)
	var car := TextureRect.new()
	car.texture = CarArt.car_texture(campaign.team())
	car.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	car.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	car.position = Vector2(20, 30)
	car.size = Vector2(480, 140)
	car.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(car)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.position = Vector2(0, 192)
	var keep := 1.0 - float(info["share"])
	var gain := ProjectNotes.band_text(_area, info["fx"], 1.0, 1.0, keep) if _area == "rel" else ProjectNotes.sec(float(info["sec_avg"]))
	row.add_child(_badge("up", gain.split(" a ")[0], UiStyle.G_UP, true))
	row.add_child(_badge("clock", "pronta em %d dias" % int(info["days"]), UiStyle.G_TEXT, false))
	var more := ScreenKit.glass_pill_button("Detalhes")
	more.custom_minimum_size = Vector2(0, 44)
	more.pressed.connect(_open_details.bind(info))
	row.add_child(more)
	root.add_child(row)
	var nm := UiStyle.g_label((String(a["name"]) + " nova").to_upper(), 14, UiStyle.G_UP, "black")
	nm.position = Vector2(clampf(20 + 480 * float(GLOW_X.get(_area, 0.5)) - 100, 0, 324), 160)
	nm.size = Vector2(200, 20)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(nm)


func _badge(icon: String, text: String, col: Color, solid: bool) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UiStyle.g_box(col if solid else Color(1, 1, 1, 0.1), 22, 14, 8))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	var ink := UiStyle.G_INK if solid else col
	h.add_child(ScreenKit.icon(icon, 16, ink))
	h.add_child(UiStyle.g_label(text.to_upper(), 14, ink, "black"))
	p.add_child(h)
	return p


## Direita: as 4 notas do carro hoje, a parte verde que a peça soma (o esperado, na parte deste ano) e o rival.
func _build_right(info: Dictionary) -> void:
	var head := HBoxContainer.new()
	var cap := UiStyle.g_caption("Onde o carro ganha")
	cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(cap)
	var tick := ColorRect.new()
	tick.color = Color.WHITE
	tick.custom_minimum_size = Vector2(3, 14)
	head.add_child(tick)
	head.add_child(UiStyle.g_label("  melhor rival", 12, UiStyle.G_TEXT_2, "bold"))
	_right.add_child(head)
	var mine := campaign.area_ratings(campaign.player_team)
	var rival := campaign.best_rival_areas()
	var keep := 1.0 - float(info["share"])
	var fx: Dictionary = info["fx"]
	var lo := INF
	var hi := -INF
	for k: String in mine:
		lo = minf(lo, minf(float(mine[k]), float(rival.get(k, mine[k]))))
		hi = maxf(hi, maxf(float(mine[k]) + float(fx.get(k, 0.0)) * keep, float(rival.get(k, mine[k]))))
	for row: Array in [["straight", "Reta", "t_straight"], ["slow", "Lentas", "t_slow"], ["fast", "Rápidas", "t_fast"], ["rel", "Confiab.", "t_rel"]]:
		var k := String(row[0])
		var now := float(mine.get(k, 0.0))
		var add := float(fx.get(k, 0.0)) * keep
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		h.custom_minimum_size = Vector2(0, 52)
		h.add_child(ScreenKit.icon(String(row[2]), 24, Color.WHITE))
		var l := UiStyle.g_label(String(row[1]), 16, UiStyle.G_TEXT, "black")
		l.custom_minimum_size = Vector2(96, 0)
		h.add_child(l)
		var bar := _GainBar.new()
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.custom_minimum_size = Vector2(0, 18)
		bar.lo = lo - 3.0
		bar.hi = hi + 1.0
		bar.now = now
		bar.add = add
		bar.rival = float(rival.get(k, now))
		bar.color = UiStyle.team_accent(campaign.team())
		h.add_child(bar)
		var val := UiStyle.g_label(str(roundi(now + add)) if add < 0.05 else "%s" % ProjectNotes.num(now + add, 1), 18, UiStyle.G_TEXT, "black")
		val.custom_minimum_size = Vector2(48, 0)
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		h.add_child(val)
		var d := UiStyle.g_label(("+" + ProjectNotes.num(add, 1)) if add >= 0.05 else "", 14, UiStyle.G_UP, "black")
		d.custom_minimum_size = Vector2(44, 0)
		h.add_child(d)
		_right.add_child(h)


func _build_sizes() -> void:
	var cp := campaign.my_parts()
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	col.add_child(UiStyle.g_caption("Tamanho"))
	var seg := HBoxContainer.new()
	seg.add_theme_constant_override("separation", 10)
	for s: Dictionary in CarParts.sizes():
		var si := cp.project_info(campaign, _area, String(s["id"]))
		var b := Button.new()
		b.focus_mode = Control.FOCUS_ALL
		b.custom_minimum_size = Vector2(196, 64)
		var on: bool = s["id"] == _size
		for st_name: String in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
			var st := UiStyle.g_box(UiStyle.G_LIGHT if on else (UiStyle.G_SURFACE_HOVER if st_name.begins_with("hover") else UiStyle.G_SURFACE), 12, 8, 6)
			if st_name == "focus" and not on:
				st.set_border_width_all(2)
				st.border_color = Color(1, 1, 1, 0.5)
			b.add_theme_stylebox_override(st_name, st)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", -2)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var t := UiStyle.g_label(String(s["name"]), 17, UiStyle.G_INK if on else UiStyle.G_TEXT, "black")
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(t)
		var c := UiStyle.g_label("%dD · %s MI" % [int(si["days"]), ProjectNotes.num(float(si["cost"]), 1)], 12, UiStyle.G_INK_2 if on else UiStyle.G_TEXT_3, "bold")
		c.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(c)
		b.add_child(v)
		b.pressed.connect(func() -> void:
			_size = String(s["id"])
			_refresh())
		ScreenKit.press_feedback(b)
		seg.add_child(b)
	col.add_child(seg)
	_size_row.add_child(col)


## DETALHES: o texto que saiu da tela (faixa do resultado, onde ajuda, quem aperta a faixa e o dinheiro).
func _open_details(info: Dictionary) -> void:
	var a := CarParts.area(_area)
	var sh := ScreenKit.sheet("%s · %s" % [String(a["name"]), String(CarParts.size_of(_size)["name"])], 820)
	var body: VBoxContainer = sh["body"]
	var keep := 1.0 - float(info["share"])
	body.add_child(UiStyle.g_label(ProjectNotes.band_text(_area, info["fx"], float(info["lo"]), float(info["hi"]), keep), 24, UiStyle.G_TEXT, "black"))
	var where := ""
	if _area == "rel":
		where = "Menos quebras de motor e câmbio nos dois carros, em todas as pistas."
	else:
		where = "Em pistas de %s (%s…) · média do calendário %s" % [String(a["helps"]), ", ".join(ProjectNotes.best_tracks(_area)), ProjectNotes.sec(CarParts.fx_seconds(info["fx"]) * keep)]
	var wl := UiStyle.g_label(where, 13, UiStyle.G_TEXT_2, "bold")
	wl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(wl)
	body.add_child(UiStyle.g_caption("Faixa do resultado"))
	var band := _Band.new()
	band.lo = float(info["lo"])
	band.hi = float(info["hi"])
	body.add_child(band)
	_right_rows(body, info)
	_layer.add_child(sh["root"])


func _row(text: String, value: String, color := UiStyle.G_TEXT) -> HBoxContainer:
	var h := HBoxContainer.new()
	var l := UiStyle.g_label(text, 14, UiStyle.G_TEXT, "black")
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.add_child(l)
	h.add_child(UiStyle.g_label(value, 14, color, "black"))
	return h


func _right_rows(box: VBoxContainer, info: Dictionary) -> void:
	var dept := String(CarParts.part(String(CarParts.area(_area)["part"]))["dept"])
	var dev := campaign.dev
	var sid := CarDevelopment.struct_for(dept)
	box.add_child(UiStyle.g_caption("Quem aperta a faixa"))
	box.add_child(_row("Equipe técnica (%s)" % {"aero": "aerodinâmica", "chassis": "chassi", "engine": "motor", "durability": "confiabilidade"}.get(dept, dept),
		"+%d%%" % roundi(dev.staff_narrow(dept) * 100.0), UiStyle.G_UP))
	box.add_child(_row("%s · nível %d" % [String(CarDevelopment.structure(sid)["name"]), dev.level_of(sid)],
		"+%d%%" % roundi(CarDevelopment.narrow_at(dept, dev.level_of(sid)) * 100.0), UiStyle.G_UP))
	if dept == "aero" and absf(dev.atr - 1.0) > 0.001:
		var atr := roundi((dev.atr - 1.0) * 20.0)
		box.add_child(_row("Restrição de túnel (posição do ano passado)", ("+%d%%" if atr >= 0 else "−%d%%") % absi(atr), UiStyle.G_UP if atr >= 0 else UiStyle.G_DOWN))
	box.add_child(_row("Vagas livres", "%d de %d" % [maxi(0, dev.slots() - dev.busy()), dev.slots()]))
	box.add_child(_row("Teto de gastos restante", "US$ %d mi" % int(campaign.cap_left_rd())))
	box.add_child(_row("Caixa", "US$ %d mi" % int(campaign.budget_musd)))
	box.add_child(_row("Vai para", "Carro %d" % campaign.season if float(info["share"]) <= 0.0 else "%d%% %d · %d%% %d" % [100 - roundi(float(info["share"]) * 100.0), campaign.season, roundi(float(info["share"]) * 100.0), campaign.season + 1]))


func _on_start() -> void:
	if campaign.my_parts().start_project(campaign, _area, _size):
		campaign.save()
		Session.open_campaign_car()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Session.open_campaign_car()


## Faixa do resultado: escala de 50% a 130%, faixa piso..teto e o risco do esperado (100%).
class _Band:
	extends Control
	var lo := 0.6
	var hi := 1.2
	const A := 0.5
	const B := 1.3

	func _init() -> void:
		custom_minimum_size = Vector2(0, 42)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _x(v: float) -> float:
		return size.x * clampf((v - A) / (B - A), 0.0, 1.0)

	func _draw() -> void:
		draw_style_box(UiStyle.g_box(Color(1, 1, 1, 0.1), 8, 0, 0), Rect2(0, 2, size.x, 16))
		var grad := Gradient.new()
		grad.colors = PackedColorArray([UiStyle.G_WARN, UiStyle.G_UP])
		var r := Rect2(_x(lo), 2, _x(hi) - _x(lo), 16)
		var steps := 24
		for i in steps:
			var c := grad.sample(float(i) / (steps - 1))
			draw_rect(Rect2(r.position.x + r.size.x * i / steps, r.position.y, r.size.x / steps + 1, r.size.y), c)
		draw_rect(Rect2(_x(1.0) - 1.5, 0, 3, 20), Color.WHITE)
		var font := UiStyle.G_BOLD
		var fs := UiStyle.fs(12)
		draw_string(font, Vector2(_x(lo) - 20, 38), "%d%%" % roundi(lo * 100.0), HORIZONTAL_ALIGNMENT_CENTER, 40, fs, UiStyle.G_TEXT_2)
		draw_string(font, Vector2(_x(1.0) - 40, 38), "ESPERADO", HORIZONTAL_ALIGNMENT_CENTER, 80, fs, UiStyle.G_TEXT)
		draw_string(font, Vector2(_x(hi) - 20, 38), "%d%%" % roundi(hi * 100.0), HORIZONTAL_ALIGNMENT_CENTER, 40, fs, UiStyle.G_TEXT_2)


## Brilho verde sob a peça escolhida.
class _Glow:
	extends Control

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size * 0.5
		for i in 8:
			var t := 1.0 - i / 8.0
			draw_set_transform(c, 0.0, Vector2(1.0, size.y / size.x))
			draw_circle(Vector2.ZERO, size.x * 0.5 * t, Color(UiStyle.G_UP, 0.07))
		draw_set_transform(Vector2.ZERO)


## Barra antes × depois: nota de hoje (cor da equipe), o que a peça soma (verde) e o risco do melhor rival.
class _GainBar:
	extends Control
	var lo := 70.0
	var hi := 90.0
	var now := 80.0
	var add := 0.0
	var rival := 80.0
	var color := Color.WHITE

	func _x(v: float) -> float:
		return size.x * clampf((v - lo) / (hi - lo), 0.0, 1.0)

	func _draw() -> void:
		draw_style_box(UiStyle.g_box(Color(1, 1, 1, 0.08), 9, 0, 0), Rect2(Vector2.ZERO, size))
		draw_style_box(UiStyle.g_box(color, 9, 0, 0), Rect2(0, 0, maxf(18.0, _x(now)), size.y))
		if add > 0.0:
			draw_rect(Rect2(_x(now), 0, maxf(4.0, _x(now + add) - _x(now)), size.y), UiStyle.G_UP)
		draw_rect(Rect2(_x(rival) - 1.5, -4, 3, size.y + 8), Color.WHITE)
