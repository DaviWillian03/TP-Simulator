class_name RaceResultView
extends Control
## Resultado da corrida/sprint — mockup v51 opção A (aprovada em 2026-12-17): pódio grande à esquerda e a
## classificação à direita (grid ▲▼, pneus usados, tempo e pontos; arrastar rola), seus pilotos resumidos embaixo.
## Lê a folha de dados de WeekendSim.race_sheet; serve ao fim da corrida jogada e à corrida simulada no painel.

signal continue_pressed
signal menu_pressed

const W := 1280.0
const H := 720.0
const ROW_H := 30.0

var sheet: Dictionary
var drivers: Dictionary = {}  ## id -> ficha do piloto (foto)
var tyres: TyreModel
var continue_text := "CONTINUAR"
var show_menu := true
var _stage: Control


## `driver_list`: os pilotos do fim de semana (para as fotos); `tyre_model`: cores e letras dos compostos.
func setup(p_sheet: Dictionary, driver_list: Array, tyre_model: TyreModel) -> RaceResultView:
	sheet = p_sheet
	tyres = tyre_model
	for d: Dictionary in driver_list:
		drivers[String(d["id"])] = d
	return self


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP  # folha por cima de tudo: nada atrás recebe o toque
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
	_header()
	_podium()
	_table()
	_footer()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.2)


func _rows() -> Array:
	return sheet.get("rows", [])


func _row_of(id: String) -> Dictionary:
	for r: Dictionary in _rows():
		if r["id"] == id:
			return r
	return {}


func _surname(r: Dictionary) -> String:
	var n := String(r.get("name", ""))
	return n.get_slice(" ", n.get_slice_count(" ") - 1)


func _header() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -2)
	v.position = Vector2(30, 20)
	var sprint := bool(sheet.get("sprint", false))
	v.add_child(UiStyle.g_caption("%s · %s · %d voltas" % [String(sheet.get("gp", "")), "sprint" if sprint else "corrida", int(sheet.get("laps", 0))]))
	v.add_child(UiStyle.g_label("Resultado da sprint" if sprint else "Resultado final", 30, UiStyle.G_TEXT, "black"))
	_stage.add_child(v)
	var chips := HBoxContainer.new()
	chips.add_theme_constant_override("separation", 8)
	chips.alignment = BoxContainer.ALIGNMENT_END
	chips.position = Vector2(W - 30 - 700, 30)
	chips.size = Vector2(700, 36)
	var pole: Dictionary = sheet.get("pole", {})
	if not pole.is_empty():
		var t := float(pole.get("time", 0.0))
		chips.add_child(_chip("Pole · %s%s" % [_surname(_row_of(String(pole["id"]))), (" " + UiStyle.format_time(t)) if t > 0.0 else ""], "trophy", UiStyle.G_GOLD, UiStyle.G_INK))
	var fl: Dictionary = sheet.get("fastest", {})
	if not fl.is_empty():
		chips.add_child(_chip("Melhor volta · %s %s" % [_surname(_row_of(String(fl["id"]))), UiStyle.format_time(float(fl["time"]))], "timer", UiStyle.G_SURFACE_HOVER, UiStyle.G_TEXT))
	_stage.add_child(chips)


func _chip(text: String, icon_name: String, fill: Color, fg: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UiStyle.g_box(fill, 17, 14, 5))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	if icon_name != "":
		var ic := ScreenKit.icon(icon_name, 16, fg)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(ic)
	h.add_child(UiStyle.g_label(text, 14, fg, "black"))
	p.add_child(h)
	return p


func _card(r: Rect2) -> Panel:
	var c := Panel.new()
	c.position = r.position
	c.size = r.size
	c.clip_contents = true
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := UiStyle.g_box(UiStyle.G_GLASS, 22, 0, 0)
	st.set_border_width_all(1)
	st.border_color = Color(1, 1, 1, 0.08)
	c.add_theme_stylebox_override("panel", st)
	_stage.add_child(c)
	return c


# --- pódio ------------------------------------------------------------------------------------------------

func _podium() -> void:
	var card := _card(Rect2(30, 96, 600, 530))
	var cap := UiStyle.g_caption("Pódio")
	cap.position = Vector2(22, 16)
	card.add_child(cap)
	var rows := _rows()
	# [posição, x, altura, cor da medalha, tamanho da foto]: vencedor no centro, mais alto
	for c: Array in [[1, 22.0, 300.0, UiStyle.G_SILVER, 70], [0, 211.0, 360.0, UiStyle.G_GOLD, 84], [2, 400.0, 260.0, UiStyle.G_BRONZE, 70]]:
		var idx: int = c[0]
		if idx >= rows.size() or bool(rows[idx].get("out", false)):
			continue
		card.add_child(_podium_block(rows[idx], idx + 1, c[1], c[2], c[3], c[4]))


func _podium_block(r: Dictionary, place: int, x: float, h: float, medal: Color, photo: int) -> Control:
	var tc := Color(String(r.get("color", "#888888")))
	var block := Panel.new()
	block.name = "Podium%d" % place
	block.position = Vector2(x, 530 - h)
	block.size = Vector2(178, h)
	block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := UiStyle.g_box(Color(tc, 0.26).lerp(UiStyle.G_CARD_2, 0.35), 18, 0, 0)
	st.corner_radius_bottom_left = 0
	st.corner_radius_bottom_right = 0
	st.border_width_top = 4
	st.border_color = medal
	block.add_theme_stylebox_override("panel", st)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.position = Vector2(6, 14)
	v.size = Vector2(166, h - 14)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(v)
	var pl := UiStyle.g_label(str(place), 34, medal, "black")
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(pl)
	var avc := CenterContainer.new()
	avc.add_child(DriverPhotos.make_avatar(drivers.get(String(r["id"]), {"id": r["id"], "name": r.get("name", "")}), tc, photo))
	v.add_child(avc)
	var nm := UiStyle.g_label(String(r.get("name", "")), 16, UiStyle.G_TEXT, "black")
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(nm)
	var team := UiStyle.g_caption(String(r.get("team_name", "")))
	team.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	team.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	team.clip_text = true
	v.add_child(team)
	var pc := CenterContainer.new()
	pc.add_child(_chip("+%d pts" % int(r.get("pts", 0)), "", UiStyle.G_SURFACE_HOVER, UiStyle.G_TEXT))
	v.add_child(pc)
	return block


# --- classificação ----------------------------------------------------------------------------------------

const COLS := [["Pos", 26], ["", 5], ["Piloto", 0], ["Grid", 40], ["Pneus", 84], ["Tempo", 150], ["Pts", 36]]


func _table() -> void:
	var card := _card(Rect2(650, 96, 600, 530))
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	head.position = Vector2(22, 14)
	head.size = Vector2(556, 20)
	for c: Array in COLS:
		var l := UiStyle.g_caption(String(c[0]))
		if int(c[1]) > 0:
			l.custom_minimum_size = Vector2(int(c[1]), 0)
		else:
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if String(c[0]) in ["Tempo", "Pts"]:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		head.add_child(l)
	card.add_child(head)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 2)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rows := _rows()
	for i in rows.size():
		list.add_child(_row(rows[i], i))
	var sc := ScreenKit.scroll_column(list, card, Vector2(12, 42), Vector2(576, 476))
	sc.name = "ResultList"


func _row(r: Dictionary, i: int) -> Control:
	var mine := bool(r.get("player", false))
	var out := bool(r.get("out", false))
	var tc := Color(String(r.get("color", "#888888")))
	var p := PanelContainer.new()
	p.name = "Row_%s" % r["id"]
	p.custom_minimum_size = Vector2(0, ROW_H)
	var st := UiStyle.g_box(Color(tc, 0.2) if mine else Color(0, 0, 0, 0), 9, 10, 0)
	if mine:
		st.border_width_left = 4
		st.border_color = tc
	p.add_theme_stylebox_override("panel", st)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	p.add_child(h)
	var ink := UiStyle.G_TEXT_3 if out else UiStyle.G_TEXT
	var pos := UiStyle.g_label("DSQ" if bool(r.get("dsq", false)) else ("–" if out else str(i + 1)), 15, UiStyle.G_TEXT_2, "black")
	pos.custom_minimum_size = Vector2(26, 0)
	pos.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_child(pos)
	var stripe := ColorRect.new()
	stripe.color = Color(tc, 0.5) if out else tc
	stripe.custom_minimum_size = Vector2(5, 18)
	stripe.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(stripe)
	var nm := UiStyle.g_label(_surname(r), 15, ink, "black")
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nm.clip_text = true
	h.add_child(nm)
	var g := int(r.get("grid", 0))
	var d := g - (i + 1)
	var dl := UiStyle.g_label("" if out or g <= 0 else ("▲%d" % d if d > 0 else ("▼%d" % -d if d < 0 else "—")), 14,
		UiStyle.G_UP if d > 0 else (UiStyle.G_DOWN if d < 0 else UiStyle.G_TEXT_3), "black")
	dl.custom_minimum_size = Vector2(40, 0)
	dl.tooltip_text = "largou em %dº" % g if g > 0 else ""
	h.add_child(dl)
	var ty := HBoxContainer.new()
	ty.add_theme_constant_override("separation", 3)
	ty.custom_minimum_size = Vector2(84, 0)
	if out:
		ty.modulate.a = 0.5
	for k: String in (r.get("tyres", []) as Array).slice(0, 5):
		if tyres == null or not tyres.compounds.has(k):
			continue
		var tb := TyreBadge.new()
		tb.style = "broadcast"
		tb.custom_minimum_size = Vector2(16, 16)
		tb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tb.set_compound(String(tyres.compounds[k]["letter"]), Color(tyres.compounds[k]["color"]))
		ty.add_child(tb)
	h.add_child(ty)
	var tm := UiStyle.g_label(gap_text(r, i), 14, UiStyle.G_TEXT_3 if out else UiStyle.G_TEXT_2, "bold")
	tm.custom_minimum_size = Vector2(150, 0)
	tm.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	tm.clip_text = true
	h.add_child(tm)
	var pts := int(r.get("pts", 0))
	var pl := UiStyle.g_label(str(pts) if pts > 0 else "", 15, UiStyle.G_GOLD, "black")
	pl.custom_minimum_size = Vector2(36, 0)
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(pl)
	return p


## Texto da coluna de tempo: vencedor com o tempo total, os outros com a diferença (ou voltas atrás / abandono).
static func gap_text(r: Dictionary, i: int) -> String:
	if bool(r.get("dsq", false)):
		return "Desclassificado"
	if bool(r.get("out", false)):
		var why := String(r.get("reason", ""))
		return "Abandono" + (" · " + why if why != "" else "")
	var t := ""
	if i == 0:
		t = UiStyle.format_time(float(r.get("time", 0.0)))
	elif int(r.get("laps_down", 0)) > 0:
		var n := int(r["laps_down"])
		t = "+%d volta%s" % [n, "" if n == 1 else "s"]
	else:
		t = "+%.3f" % float(r.get("gap", 0.0))
	if float(r.get("penalty", 0.0)) > 0.0:
		t += " (+%ds)" % int(r["penalty"])
	return t


# --- rodapé ------------------------------------------------------------------------------------------------

func _footer() -> void:
	var mine := HBoxContainer.new()
	mine.add_theme_constant_override("separation", 10)
	mine.position = Vector2(30, 650)
	var rows := _rows()
	for i in rows.size():
		var r: Dictionary = rows[i]
		if not bool(r.get("player", false)):
			continue
		var g := int(r.get("grid", 0))
		var out := bool(r.get("out", false))
		var txt := "%s %s" % [_surname(r), "abandono" if out else "%dº" % (i + 1)]
		if not out and g > 0 and g != i + 1:
			txt += " %s%d" % ["▲" if g > i + 1 else "▼", absi(g - (i + 1))]
		if not out:
			txt += " · +%d pts" % int(r.get("pts", 0))
		var c := _chip(txt, "", Color(Color(String(r.get("color", "#888888"))), 0.22), UiStyle.G_TEXT)
		c.custom_minimum_size = Vector2(0, 44)
		mine.add_child(c)
	_stage.add_child(mine)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.position = Vector2(W - 30 - 600, H - 18 - UiStyle.TOUCH_MAIN)
	buttons.size = Vector2(600, UiStyle.TOUCH_MAIN)
	if show_menu:
		var menu := ScreenKit.light_button("Menu")
		menu.name = "MenuButton"
		menu.custom_minimum_size = Vector2(130, UiStyle.TOUCH_MAIN)
		menu.pressed.connect(func() -> void: menu_pressed.emit())
		buttons.add_child(menu)
	var go := CutButton.new()
	go.name = "ContinueButton"
	go.text = continue_text
	go.custom_minimum_size = Vector2(240, UiStyle.TOUCH_MAIN)
	go.pressed.connect(func() -> void: continue_pressed.emit())
	buttons.add_child(go)
	_stage.add_child(buttons)
