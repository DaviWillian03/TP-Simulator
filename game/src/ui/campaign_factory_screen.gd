extends Control
## Fábrica (mockup v42-3, 2026-11-19): as quatro estruturas em cartões 2×2, cada uma com o nível, o efeito de AGORA e o
## do PRÓXIMO nível escritos em números (antes/depois), o custo e os dias da obra e o botão AMPLIAR. Uma obra por vez
## em cada estrutura. Efeitos: data/factory.json via CarDevelopment.effect_lines.

var campaign: Campaign
var dev: CarDevelopment
var _layer: Control
var _sel := "wind"
var _side: PanelContainer
var _campus: _Campus

## Centro da base de cada prédio no campus (área de 760×612).
const SPOTS := {"wind": Vector2(200, 330), "parts": Vector2(385, 225), "sim": Vector2(570, 330), "media": Vector2(385, 440)}
const FOOT := Vector2(86, 44)  ## meia largura e meia altura do losango da base
const STOREY := 26.0  ## altura de um nível


func _ready() -> void:
	campaign = Session.campaign
	if campaign == null:
		Session.open_campaign.call_deferred()
		return
	dev = campaign.dev
	var page := ScreenKit.garage_page(self, campaign.player_team)
	(page["backdrop"] as GarageBackdrop).set_glow(UiStyle.SECTION["hq"], 0.16)
	_layer = page["layer"]
	# v44 Fábrica C (2026-12-10): as 4 estruturas viram prédios num campus isométrico; a altura é o nível e uma obra
	# aparece como andaime amarelo com a contagem. Tocar num prédio abre, à direita, o antes → depois em números,
	# custo, prazo e AMPLIAR (os mesmos dados de antes, sem os cartões de texto).
	var R := CampaignFrame.CONTENT
	var area := Control.new()
	area.position = R.position
	area.size = Vector2(760, R.size.y)
	_layer.add_child(area)
	_campus = _Campus.new()
	_campus.size = area.size
	area.add_child(_campus)
	var max_lv := int(CarDevelopment.factory_data()["max_level"])
	for id: String in CarDevelopment.STRUCT_ORDER:
		var st := CarDevelopment.structure(id)
		var c: Vector2 = SPOTS.get(id, Vector2(380, 300))
		var lv := dev.level_of(id)
		var work := dev.work_of(id)
		_campus.blds.append({"id": id, "c": c, "lv": lv, "color": Color(st["color"]), "works": not work.is_empty()})
		var top_y := c.y - FOOT.y - lv * STOREY - (34.0 if not work.is_empty() else 0.0)
		var hit := Button.new()  # área de toque: o prédio inteiro
		hit.flat = true
		hit.focus_mode = Control.FOCUS_ALL
		hit.tooltip_text = String(st["name"])
		hit.position = Vector2(c.x - FOOT.x, top_y)
		hit.size = Vector2(FOOT.x * 2, c.y + FOOT.y - top_y)
		var fbox := UiStyle.g_box(Color(0, 0, 0, 0), 16, 0, 0)
		fbox.set_border_width_all(2)
		fbox.border_color = Color(1, 1, 1, 0.45)
		hit.add_theme_stylebox_override("focus", fbox)
		for stn: String in ["normal", "hover", "pressed", "hover_pressed"]:
			hit.add_theme_stylebox_override(stn, StyleBoxEmpty.new())
		hit.pressed.connect(_select.bind(id))
		area.add_child(hit)
		var lab := VBoxContainer.new()
		lab.add_theme_constant_override("separation", 4)
		lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.add_child(ScreenKit.icon(String(st["icon"]), 20, Color(st["color"])))
		row.add_child(UiStyle.g_label(String(st["name"]), 14, UiStyle.G_TEXT, "black"))
		lab.add_child(row)
		var pips := Pips.new()
		pips.level = lv
		pips.max_level = max_lv
		pips.color = Color(st["color"])
		pips.building = not work.is_empty()
		lab.add_child(pips)
		if not work.is_empty():
			lab.add_child(_chip("clock", "nível %d em %d D" % [int(work["to"]), int(work["days_left"])], UiStyle.G_DIRECTOR, true))
		var below := id == "media"
		lab.position = Vector2(c.x - FOOT.x + 4, c.y + FOOT.y + 10 if below else top_y - (88.0 if not work.is_empty() else 56.0))
		area.add_child(lab)
	_side = PanelContainer.new()
	var sb := UiStyle.g_box(Color("#0e1118"), 22, 22, 20)
	sb.set_border_width_all(2)
	_side.add_theme_stylebox_override("panel", sb)
	_side.position = Vector2(R.end.x - 388, R.position.y)
	_side.size = Vector2(388, R.size.y)
	_layer.add_child(_side)
	for id: String in CarDevelopment.STRUCT_ORDER:  # abre na primeira estrutura que dá para ampliar
		if dev.upgrade_info(id, campaign.budget_musd)["reason"] == "":
			_sel = id
			break
	_select(_sel)
	CampaignFrame.apply(_layer, "hq", true, "SEDE · FÁBRICA")


func _chip(icon: String, text: String, col: Color, solid: bool) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UiStyle.g_box(col if solid else Color(1, 1, 1, 0.08), 14, 10, 4))
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	var ink := UiStyle.G_INK if solid else col
	h.add_child(ScreenKit.icon(icon, 14, ink))
	h.add_child(UiStyle.g_label(text.to_upper(), 13, ink, "black"))
	p.add_child(h)
	return p


## Folha da direita: nome, AGORA → DEPOIS (nível), as linhas que mudam em números, custo, prazo e AMPLIAR.
func _select(id: String) -> void:
	_sel = id
	_campus.sel = id
	_campus.queue_redraw()
	for c in _side.get_children():
		c.queue_free()
	var st := CarDevelopment.structure(id)
	var col := Color(st["color"])
	(_side.get_theme_stylebox("panel") as StyleBoxFlat).border_color = Color(col, 0.45)
	var lv := dev.level_of(id)
	var max_lv := int(CarDevelopment.factory_data()["max_level"])
	var work := dev.work_of(id)
	var info := dev.upgrade_info(id, campaign.budget_musd)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	_side.add_child(v)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	head.add_child(ScreenKit.icon(String(st["icon"]), 26, col))
	var nm := UiStyle.g_label(String(st["name"]), 20, UiStyle.G_TEXT, "black")
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nm.custom_minimum_size = Vector2(300, 0)
	head.add_child(nm)
	v.add_child(head)
	var nxt := mini(lv + 1, max_lv)
	var lv_row := HBoxContainer.new()
	lv_row.alignment = BoxContainer.ALIGNMENT_CENTER
	lv_row.add_theme_constant_override("separation", 28)
	lv_row.add_child(_big_num("Agora", str(lv), UiStyle.G_TEXT))
	if lv < max_lv:
		var arrow := ScreenKit.icon("arrow", 30, UiStyle.G_TEXT_2)
		arrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lv_row.add_child(arrow)
		lv_row.add_child(_big_num("Depois", str(nxt), UiStyle.G_UP))
	v.add_child(lv_row)
	var now_l := CarDevelopment.effect_lines(id, lv)
	var next_l := CarDevelopment.effect_lines(id, nxt)
	var rx := RegEx.create_from_string("[+−-]?\\d+%?")
	for i in next_l.size():
		var a := rx.search(now_l[i]) if i < now_l.size() else null
		var b := rx.search(next_l[i])
		var tile := PanelContainer.new()
		tile.add_theme_stylebox_override("panel", UiStyle.g_box(UiStyle.G_GLASS_TILE, 14, 14, 8))
		var tv := VBoxContainer.new()
		tv.add_theme_constant_override("separation", 0)
		var txt := next_l[i] if b == null else next_l[i].replace(b.get_string(), "").replace("  ", " ").replace(": de ", ": ").strip_edges()
		var tl := UiStyle.g_label(txt, 12, UiStyle.G_TEXT_2, "bold")
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tl.custom_minimum_size = Vector2(316, 0)
		tv.add_child(tl)
		var changed := a != null and b != null and a.get_string() != b.get_string()
		var val := (a.get_string() + "  →  " + b.get_string()) if changed else (b.get_string() if b != null else "")
		tv.add_child(UiStyle.g_label(val, 20, UiStyle.G_UP if changed else UiStyle.G_TEXT, "black"))
		tile.add_child(tv)
		v.add_child(tile)
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	if not work.is_empty():
		v.add_child(_chip("clock", "em obras · nível %d em %d dias" % [int(work["to"]), int(work["days_left"])], UiStyle.G_DIRECTOR, true))
		var bar := _Bar.new()
		bar.value = 1.0 - float(work["days_left"]) / maxf(float(work["days_total"]), 1.0)
		bar.color = UiStyle.G_DIRECTOR
		v.add_child(bar)
		return
	if info["reason"] != "max":
		var facts := HBoxContainer.new()
		facts.add_theme_constant_override("separation", 8)
		facts.add_child(ScreenKit.icon("money", 20, UiStyle.SECTION["money"]))
		facts.add_child(UiStyle.g_label("%d MI" % int(info["cost"]), 18, UiStyle.G_TEXT, "black"))
		var gap := Control.new()
		gap.custom_minimum_size = Vector2(12, 0)
		facts.add_child(gap)
		facts.add_child(ScreenKit.icon("clock", 20, UiStyle.G_TEXT_2))
		facts.add_child(UiStyle.g_label("%d D" % int(info["days"]), 18, UiStyle.G_TEXT, "black"))
		v.add_child(facts)
		v.add_child(UiStyle.g_label("manutenção +US$ %s mi por corrida" % ProjectNotes.num(float(st["upkeep_per_level"])), 12, UiStyle.G_TEXT_3, "bold"))
	var go := CutButton.new()
	go.custom_minimum_size = Vector2(0, 56)
	go.add_theme_font_size_override("font_size", UiStyle.fs(18))
	go.text = "AMPLIAR"
	if info["reason"] == "max":
		go.text = "NÍVEL MÁXIMO"
		go.disabled = true
	elif info["reason"] == "cash":
		go.text = "SEM CAIXA"
		go.disabled = true
	else:
		go.pressed.connect(_on_upgrade.bind(id))
	v.add_child(go)


func _big_num(cap: String, n: String, col: Color) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -6)
	var c := UiStyle.g_caption(cap, col if col != UiStyle.G_TEXT else UiStyle.G_TEXT_3)
	c.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(c)
	var l := UiStyle.g_label(n, 56, col, "black")
	l.add_theme_font_override("font", UiStyle.italic_black())
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	return v


func _on_upgrade(id: String) -> void:
	if dev.start_upgrade(campaign, id):
		campaign.save()
		Session.open_campaign_factory()  # recarrega a tela com o caixa e as obras novos


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Session.open_campaign_hq()


## Cinco marcas de nível (cheias até o nível atual; a próxima amarela se está em obras).
class Pips:
	extends Control

	var level := 1
	var max_level := 5
	var building := false
	var color := UiStyle.G_UP

	func _init() -> void:
		custom_minimum_size = Vector2(5 * 22 + 4 * 5, 10)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		for i in max_level:
			var r := Rect2(i * 27.0, 0.0, 22.0, 10.0)
			var col := Color(1, 1, 1, 0.14)
			if i < level:
				col = color
			elif i == level and building:
				col = UiStyle.G_DIRECTOR
			draw_style_box(UiStyle.g_box(col, 4, 0, 0), r)


class _Bar:
	extends Control
	var value := 0.5
	var color := Color.WHITE

	func _init() -> void:
		custom_minimum_size = Vector2(0, 10)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_style_box(UiStyle.g_box(Color(1, 1, 1, 0.1), 5, 0, 0), Rect2(Vector2.ZERO, size))
		draw_style_box(UiStyle.g_box(color, 5, 0, 0), Rect2(Vector2.ZERO, Vector2(size.x * clampf(value, 0.03, 1.0), size.y)))


## Campus isométrico: gramado em losango, caminhos e os prédios (altura = nível; andaime amarelo se em obras).
class _Campus:
	extends Control
	var blds: Array[Dictionary] = []
	var sel := ""

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := Vector2(385, 335)
		var ground := PackedVector2Array([c + Vector2(-370, 0), c + Vector2(0, -200), c + Vector2(370, 0), c + Vector2(0, 200)])
		draw_colored_polygon(ground, Color("#15291f"))
		var inner := PackedVector2Array([c + Vector2(-330, 0), c + Vector2(0, -178), c + Vector2(330, 0), c + Vector2(0, 178)])
		draw_colored_polygon(inner, Color("#1b3628"))
		# caminhos entre os prédios
		var road := Color("#2c3a33")
		for b: Dictionary in blds:
			draw_line(c, b["c"], road, 14.0)
		draw_circle(c, 22.0, road)
		var order := blds.duplicate()
		order.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x["c"].y < y["c"].y)
		for b: Dictionary in order:
			_building(b)

	func _building(b: Dictionary) -> void:
		var p: Vector2 = b["c"]
		var hx := 86.0
		var hy := 44.0
		var h := int(b["lv"]) * 26.0
		var col: Color = b["color"]
		var L := p + Vector2(-hx, 0)
		var Rr := p + Vector2(hx, 0)
		var F := p + Vector2(0, hy)
		var up := Vector2(0, -h)
		if b["id"] == sel:  # halo do prédio escolhido
			draw_colored_polygon(PackedVector2Array([L + Vector2(-12, 0), p + Vector2(0, -hy - 6), Rr + Vector2(12, 0), F + Vector2(0, 6)]), Color(col, 0.35))
		draw_colored_polygon(PackedVector2Array([L, F, F + up, L + up]), col.darkened(0.25))
		draw_colored_polygon(PackedVector2Array([F, Rr, Rr + up, F + up]), col.darkened(0.45))
		draw_colored_polygon(PackedVector2Array([L + up, p + Vector2(0, -hy) + up, Rr + up, F + up]), col)
		for k in range(1, int(b["lv"])):  # linhas dos andares
			var o := Vector2(0, -26.0 * k)
			draw_polyline(PackedVector2Array([L + o, F + o, Rr + o]), Color(0, 0, 0, 0.22), 2.0)
		for k in int(b["lv"]):  # janelas
			var o := Vector2(0, -26.0 * k - 13.0)
			for t: float in [0.3, 0.6]:
				draw_line(L.lerp(F, t) + o + Vector2(-6, -3), L.lerp(F, t) + o + Vector2(6, 3), Color(1, 1, 1, 0.35), 4.0)
				draw_line(F.lerp(Rr, t) + o + Vector2(-6, 3), F.lerp(Rr, t) + o + Vector2(6, -3), Color(1, 1, 1, 0.22), 4.0)
		if b["works"]:  # andaime da obra
			var y := UiStyle.G_DIRECTOR
			var top := -h - 34.0
			for x: Vector2 in [L + Vector2(10, 0), Rr + Vector2(-10, 0)]:
				draw_line(x, x + Vector2(0, top), y, 3.0)
			draw_line(L + Vector2(10, top), Rr + Vector2(-10, top), y, 3.0)
			draw_line(L + Vector2(10, -h), Rr + Vector2(-10, top), y, 3.0)
