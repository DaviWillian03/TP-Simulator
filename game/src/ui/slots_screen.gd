class_name SlotsScreen
extends Control
## Escolha de slot de save (mockup v32-4 aprovado): 3 cartões. Slot ocupado continua o que ele guarda (Campanha ou
## Mundial); slot vazio começa o modo que foi tocado no menu (Session.slots_mode); a lixeira apaga o slot.

const W := 1280.0
const H := 720.0

var _stage: Control


func _ready() -> void:
	var page := ScreenKit.garage_page(self, Session.player_team)
	(page["backdrop"] as GarageBackdrop).set_glow(Color("#2a3346"), 0.35)
	var layer: Control = page["layer"]
	_stage = Control.new()
	_stage.set_anchors_preset(Control.PRESET_CENTER)
	_stage.offset_left = -W / 2.0
	_stage.offset_right = W / 2.0
	_stage.offset_top = -H / 2.0
	_stage.offset_bottom = H / 2.0
	layer.add_child(_stage)
	_build()
	layer.modulate = Color(1, 1, 1, 0)
	create_tween().tween_property(layer, "modulate:a", 1.0, 0.15)


func _build() -> void:
	for ch in _stage.get_children():
		ch.queue_free()
	var back := ScreenKit.round_button("back", 48, "Voltar")
	back.pressed.connect(Session.go_to_title)
	back.position = Vector2(28, 24)
	_stage.add_child(back)
	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", -4)
	head.add_child(UiStyle.g_caption("%d espaços" % SaveSlots.SLOTS))
	head.add_child(UiStyle.g_label("Carreiras", 30, UiStyle.G_TEXT, "black"))
	head.position = Vector2(90, 24)
	_stage.add_child(head)
	for s in range(1, SaveSlots.SLOTS + 1):
		_stage.add_child(_slot_card(s, Rect2(40 + (s - 1) * 420, 96, 372, 590)))


## Cartão de carreira (mockup v46-1): topo na cor da equipe com o carro 3D em vitrine, pilotos, os 3 números que
## importam, quando foi salvo e CONTINUAR + lixeira. Vazio: silhueta do carro e NOVA CARREIRA.
func _slot_card(slot: int, r: Rect2) -> Control:
	var sm := SaveSlots.summary(slot)
	var kind := String(sm.get("kind", ""))
	var p := Panel.new()
	p.position = r.position
	p.size = r.size
	if kind == "":
		return _empty_card(p, slot)
	var team: Dictionary = sm.get("team_data", {})
	var col := Color(team.get("color", UiStyle.team_color(String(sm["team"]))))
	var st := UiStyle.g_box(UiStyle.G_CARD, 22, 0, 0)
	p.add_theme_stylebox_override("panel", st)
	p.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW  # o topo colorido respeita os cantos arredondados
	var hero := _Hero.new()
	hero.color = col
	hero.position = Vector2.ZERO
	hero.size = Vector2(r.size.x, 250)
	hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(hero)
	var em := TeamEmblems.make_rect(String(sm["team"]), 44)
	em.position = Vector2(18, 16)
	p.add_child(em)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", -4)
	tv.position = Vector2(72, 14)
	var mode := UiStyle.g_caption(String(sm.get("mode", "")))
	mode.add_theme_color_override("font_color", Color(1, 1, 1, 0.8))
	tv.add_child(mode)
	tv.add_child(UiStyle.g_label(String(sm["title"]), 24, UiStyle.G_TEXT, "black"))
	p.add_child(tv)
	if not team.is_empty():
		var car := CarShowcase.make(team)
		car.position = Vector2(4, 82)
		car.size = Vector2(r.size.x - 8, 180)
		p.add_child(car)
	# pilotos
	var drivers: Array = sm.get("drivers", [])
	var dh := HBoxContainer.new()
	dh.add_theme_constant_override("separation", 12)
	dh.position = Vector2(18, 280)
	var avs := HBoxContainer.new()
	avs.add_theme_constant_override("separation", -14)
	var surnames: Array[String] = []
	for d: Dictionary in drivers.slice(0, 2):
		var ring := PanelContainer.new()
		ring.add_theme_stylebox_override("panel", UiStyle.g_box(UiStyle.G_CARD, 30, 3, 3))
		ring.add_child(DriverPhotos.make_avatar(d, col, 54))
		avs.add_child(ring)
		var nm := String(d.get("name", ""))
		surnames.append(nm.get_slice(" ", nm.get_slice_count(" ") - 1))
	dh.add_child(avs)
	var nv := VBoxContainer.new()
	nv.alignment = BoxContainer.ALIGNMENT_CENTER
	nv.add_theme_constant_override("separation", 0)
	nv.add_child(UiStyle.g_caption("Pilotos"))
	nv.add_child(UiStyle.g_label(" · ".join(surnames), 16, UiStyle.G_TEXT, "black"))
	dh.add_child(nv)
	p.add_child(dh)
	# 3 números
	var kv := HBoxContainer.new()
	kv.add_theme_constant_override("separation", 8)
	kv.position = Vector2(18, 356)
	kv.size = Vector2(r.size.x - 36, 62)
	for pair: Array in sm.get("stats", []):
		var cell := PanelContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_theme_stylebox_override("panel", UiStyle.g_box(Color(1, 1, 1, 0.06), 12, 10, 8))
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 0)
		cv.add_child(UiStyle.g_label(String(pair[1]), 22, UiStyle.G_TEXT, "black"))
		cv.add_child(UiStyle.g_caption(String(pair[0])))
		cell.add_child(cv)
		kv.add_child(cell)
	p.add_child(kv)
	var sv := HBoxContainer.new()
	sv.add_theme_constant_override("separation", 6)
	sv.position = Vector2(18, 440)
	sv.add_child(ScreenKit.icon("clock", 14, UiStyle.G_TEXT_3))
	sv.add_child(UiStyle.g_label(String(sm["saved"]), 12, UiStyle.G_TEXT_3, "black"))
	p.add_child(sv)
	var go := CutButton.new()
	go.text = "CONTINUAR"
	go.custom_minimum_size = Vector2(r.size.x - 36 - 66, UiStyle.TOUCH_MAIN)
	go.size = go.custom_minimum_size
	go.position = Vector2(18, r.size.y - 18 - UiStyle.TOUCH_MAIN)
	go.pressed.connect(_continue.bind(slot))
	p.add_child(go)
	var del := ScreenKit.round_button("trash", UiStyle.TOUCH_MAIN, "Apagar slot")
	for stn: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var b := (del.get_theme_stylebox(stn) as StyleBoxFlat).duplicate() as StyleBoxFlat
		b.set_corner_radius_all(12)
		del.add_theme_stylebox_override(stn, b)
	del.position = Vector2(r.size.x - 18 - UiStyle.TOUCH_MAIN, r.size.y - 18 - UiStyle.TOUCH_MAIN)
	del.size = Vector2(UiStyle.TOUCH_MAIN, UiStyle.TOUCH_MAIN)
	del.pressed.connect(_ask_delete.bind(slot))
	p.add_child(del)
	var edge := Panel.new()  # borda fina por cima de tudo (o recorte não desenha borda)
	var es := StyleBoxFlat.new()
	es.draw_center = false
	es.set_corner_radius_all(22)
	es.set_border_width_all(1)
	es.border_color = Color(1, 1, 1, 0.1)
	edge.add_theme_stylebox_override("panel", es)
	edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(edge)
	return p


## Espaço vazio: borda tracejada, silhueta apagada do carro e NOVA CARREIRA (tocar começa o modo do menu).
func _empty_card(p: Panel, slot: int) -> Control:
	var dash := _Dashed.new()
	dash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UiStyle.g_box(Color(UiStyle.G_CARD, 0.7), 22, 0, 0))
	p.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	p.add_child(dash)
	var ghost := CarShowcase.make(GameData.team_by_id(GameData.teams(), "mclaren"))
	ghost.shadow = false
	ghost.position = Vector2(-40, 130)
	ghost.size = Vector2(p.size.x + 80, 180)
	ghost.zoom = 1.2
	ghost.modulate = Color(0.55, 0.55, 0.6, 0.22)
	ghost.material = _gray_material()
	p.add_child(ghost)
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for stn: String in ["normal", "hover", "pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(stn, StyleBoxEmpty.new() if stn == "normal" else UiStyle.g_box(Color(1, 1, 1, 0.03), 22, 0, 0))
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 6)
	v.position = Vector2(0, 330)
	v.size = Vector2(p.size.x, 140)
	var plus := PanelContainer.new()
	plus.add_theme_stylebox_override("panel", UiStyle.g_box(UiStyle.G_SURFACE_HOVER, 30, 15, 15))
	plus.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	plus.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plus.add_child(ScreenKit.icon("plus", 30, UiStyle.G_TEXT))
	v.add_child(plus)
	var l1 := UiStyle.g_label("Nova carreira", 24, UiStyle.G_TEXT, "black")
	l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l1)
	var l2 := UiStyle.g_label("Começar %s" % ("o Mundial F1" if Session.slots_mode == "world" else "uma Campanha"), 13, UiStyle.G_TEXT_2, "black")
	l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l2)
	b.add_child(v)
	b.pressed.connect(_start_new.bind(slot))
	ScreenKit.press_feedback(b)
	p.add_child(b)
	return p


static func _gray_material() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = "shader_type canvas_item;\nvoid fragment(){ vec4 c = texture(TEXTURE, UV) * COLOR; float g = dot(c.rgb, vec3(0.3, 0.59, 0.11)); COLOR = vec4(vec3(g), c.a); }"
	var m := ShaderMaterial.new()
	m.shader = sh
	return m


func _caption_at(text: String, pos: Vector2, caps := true) -> Label:
	var l := UiStyle.g_caption(text) if caps else UiStyle.g_label(text, 12, UiStyle.G_TEXT_3, "bold")
	l.position = pos
	return l


func _chip(text: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UiStyle.g_box(Color(1, 1, 1, 0.1), 15, 12, 4))
	p.add_child(UiStyle.g_label(text, 14, UiStyle.G_TEXT, "black"))
	return p


func _continue(slot: int) -> void:
	SaveSlots.current = slot
	var sm := SaveSlots.summary(slot)
	if String(sm.get("kind", "")) == "world":
		Session.open_world()
	else:
		var c := Campaign.load_saved()
		if c != null:
			Session.start_campaign(c)


func _start_new(slot: int) -> void:
	SaveSlots.current = slot
	if Session.slots_mode == "world":
		Session.open_team_select("world")
	else:
		Session.open_campaign()


func _ask_delete(slot: int) -> void:
	var sh := ScreenKit.sheet("Apagar o slot %d?" % slot, 560)
	var body: VBoxContainer = sh["body"]
	var l := UiStyle.g_label("O save deste slot será apagado e não dá para desfazer.", 16, UiStyle.G_TEXT_2, "bold")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(l)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var no := ScreenKit.light_button("Cancelar")
	no.custom_minimum_size = Vector2(0, UiStyle.TOUCH_MAIN)
	no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	no.pressed.connect((sh["root"] as Control).queue_free)
	row.add_child(no)
	var yes := CutButton.new()
	yes.text = "APAGAR"
	yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yes.pressed.connect(func() -> void:
		SaveSlots.delete(slot)
		(sh["root"] as Control).queue_free()
		_build())
	row.add_child(yes)
	body.add_child(row)
	add_child(sh["root"])


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Session.go_to_title()


## Topo do cartão: degradê da cor da equipe para o fundo escuro + listras diagonais finas.
class _Hero:
	extends Control
	var color := Color.WHITE

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var bg := UiStyle.G_CARD
		var mid := color.lerp(bg, 0.55)
		draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, h), Vector2(0, h)]),
			PackedColorArray([color, color.lerp(mid, 0.6), bg, mid]))
		var x := -h
		while x < w:
			draw_line(Vector2(x, h), Vector2(x + h * 0.47, 0), Color(1, 1, 1, 0.05), 2.0)
			x += 24.0


## Borda tracejada do espaço vazio.
class _Dashed:
	extends Control

	func _draw() -> void:
		var r := 22.0
		var c := Color(1, 1, 1, 0.16)
		var pts := PackedVector2Array()
		for corner in 4:
			var center := [Vector2(size.x - r, r), Vector2(size.x - r, size.y - r), Vector2(r, size.y - r), Vector2(r, r)][corner] as Vector2
			for i in 7:
				var a := -PI / 2.0 + (corner + float(i) / 6.0) * PI / 2.0
				pts.append(center + Vector2(cos(a), sin(a)) * r)
		pts.append(pts[0])
		for i in pts.size() - 1:
			var a := pts[i]
			var b := pts[i + 1]
			var n := maxi(1, int(a.distance_to(b) / 10.0))
			for k in n:
				if k % 2 == 0:
					draw_line(a.lerp(b, float(k) / n), a.lerp(b, float(k + 1) / n), c, 1.5)
