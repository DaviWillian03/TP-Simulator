extends Control
## Carro em vitrine 3D (mockup v46-3, 2026-12-11): o carro da equipe num palco iluminado, girando ao arrastar (dedo ou
## mouse) ou com ← →, e as quatro notas do carro presas nas peças que as melhoram. Tocar num pino abre a área na tela
## de peças (v42); GIRAR liga/desliga o giro automático, ZOOM aproxima, PINTURA abre o estúdio e PEÇAS a tela v42.

## Pino = nota do carro (Campaign.area_ratings) presa na peça que mais mexe nela; `area` é a área de projeto aberta ao
## tocar (mesmos ids do carro de cima da tela v42). Pontos em metros no espaço do CarModel3D (frente em +X).
const PINS := [
	{"key": "straight", "name": "Reta", "area": "power", "at": Vector3(-0.95, 1.02, 0.0), "color": "#FF8A1F"},
	{"key": "fast", "name": "Curvas rápidas", "area": "floor", "at": Vector3(0.1, 0.32, 0.86), "color": "#2FD38A"},
	{"key": "slow", "name": "Curvas lentas", "area": "fwing", "at": Vector3(2.62, 0.16, 0.82), "color": "#4C8DFF"},
	{"key": "rel", "name": "Confiabilidade", "area": "rel", "at": Vector3(-2.3, 0.42, 0.32), "color": "#F5C542"},
]
const SPIN_DPS := 22.0

var campaign: Campaign
var _show: CarShowcase
var _pins: Array[Control] = []
var _spin_btn: Button


func _ready() -> void:
	campaign = Session.campaign
	if campaign == null:
		Session.open_campaign.call_deferred()
		return
	var team := campaign.team()
	var color := Color(team["color"])
	var page := ScreenKit.garage_page(self, campaign.player_team)
	(page["backdrop"] as GarageBackdrop).set_glow(Color("#24324a"), 0.5)
	var layer: Control = page["layer"]
	var R := CampaignFrame.CONTENT
	# palco: brilho da cor da equipe no chão + anel fino (o carro "pousa" nele)
	var stage := _Stage.new()
	stage.color = color
	stage.position = Vector2(R.position.x + 70, R.position.y + 330)
	stage.size = Vector2(R.size.x - 130, 150)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(stage)
	_show = CarShowcase.make(team, true)
	_show.interactive = true
	_show.position = Vector2(R.position.x + 40, R.position.y + 50)
	_show.size = Vector2(R.size.x - 80, 440)
	_show.turned.connect(_place_pins)
	layer.add_child(_show)
	# pinos das notas
	var ratings := campaign.area_ratings(campaign.player_team)
	for pd: Dictionary in PINS:
		var pin := _pin(pd, float(ratings.get(pd["key"], 0.0)))
		layer.add_child(pin)
		_pins.append(pin)
	# nota geral (canto de cima)
	var g := campaign.car_grid()
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", ScreenKit.glass_box(18, 18, 12))
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 0)
	cv.add_child(UiStyle.g_caption("%s · carro %d" % [String(team.get("name", "")), campaign.season]))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var big := UiStyle.g_label(str(roundi(float(g["score"]))), 46, UiStyle.G_TEXT, "black")
	big.add_theme_font_override("font", UiStyle.italic_black())
	row.add_child(big)
	var sub := UiStyle.g_label("%dº DO GRID" % int(g["rank"]), 14, UiStyle.G_TEXT_2, "black")
	sub.size_flags_vertical = Control.SIZE_SHRINK_END
	sub.custom_minimum_size = Vector2(0, 40)
	row.add_child(sub)
	cv.add_child(row)
	card.add_child(cv)
	ScreenKit.place(card, layer, Control.PRESET_TOP_LEFT, R.position + Vector2(2, 2), Vector2(300, 0))
	# ferramentas (embaixo à esquerda) e PEÇAS (embaixo à direita)
	var tools := HBoxContainer.new()
	tools.add_theme_constant_override("separation", 10)
	_spin_btn = _tool("undo", "Girar")
	_spin_btn.toggle_mode = true
	_spin_btn.toggled.connect(func(on: bool) -> void: _show.spin_dps = SPIN_DPS if on else 0.0)
	tools.add_child(_spin_btn)
	var zb := _tool("expand", "Zoom")
	zb.toggle_mode = true
	zb.toggled.connect(func(on: bool) -> void: _show.set_zoom(1.45 if on else 1.0))
	tools.add_child(zb)
	var paint := _tool("pen", "Pintura")
	paint.pressed.connect(Session.open_campaign_studio)
	tools.add_child(paint)
	ScreenKit.place(tools, layer, Control.PRESET_BOTTOM_LEFT, Vector2(R.position.x + 2, -16))
	var parts := CutButton.new()
	parts.text = "PEÇAS"
	parts.custom_minimum_size = Vector2(170, UiStyle.TOUCH_MAIN)
	parts.add_theme_font_size_override("font_size", UiStyle.fs(18))
	parts.pressed.connect(func() -> void: Session.open_campaign_car())
	ScreenKit.place(parts, layer, Control.PRESET_BOTTOM_RIGHT, Vector2(-16, -16))
	CampaignFrame.apply(layer, "car", true)
	_show.grab_focus.call_deferred()
	_place_pins.call_deferred()
	if CarShowcase.entrance_wanted():  # (v48) o carro chega pela direita e freia; os pinos aparecem depois
		_enter.call_deferred()


## Entrada do carro (mockup v48-3): desliza da direita com um balanço no fim; os pinos aparecem quando ele para.
func _enter() -> void:
	var home := _show.position.x
	for pin in _pins:
		pin.visible = false
	_show.position.x = home + 900.0
	var tw := create_tween()
	tw.tween_property(_show, "position:x", home, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void:
		_place_pins()
		for pin in _pins:
			pin.visible = true)


## Botão escuro com ícone + texto (GIRAR / ZOOM / PINTURA); aceso quando ligado.
func _tool(icon_name: String, text: String) -> Button:
	var b := Button.new()
	b.text = text.to_upper()
	b.focus_mode = Control.FOCUS_NONE
	b.icon = load("res://assets/icons/%s.svg" % icon_name)
	b.add_theme_constant_override("icon_max_width", 18)
	b.add_theme_constant_override("h_separation", 10)
	b.custom_minimum_size = Vector2(0, 48)
	for st: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var on := st.begins_with("pressed") or st == "hover_pressed"
		var box := UiStyle.g_box(UiStyle.G_SURFACE_HOVER if not on else Color(1, 1, 1, 0.9), 14, 18, 0)
		if st == "hover":
			box.bg_color = UiStyle.G_SURFACE_PRESS
		b.add_theme_stylebox_override(st, box)
	for k: String in ["font_color", "font_hover_color", "icon_normal_color", "icon_hover_color"]:
		b.add_theme_color_override(k, UiStyle.G_TEXT)
	for k: String in ["font_pressed_color", "font_hover_pressed_color", "icon_pressed_color", "icon_hover_pressed_color"]:
		b.add_theme_color_override(k, UiStyle.G_INK)
	b.add_theme_font_override("font", UiStyle.G_BLACK)
	b.add_theme_font_size_override("font_size", UiStyle.fs(15))
	ScreenKit.press_feedback(b)
	return b


## Pino: ponto colorido com halo + cartão (nome da nota e o número). O botão inteiro abre a área.
func _pin(pd: Dictionary, value: float) -> Control:
	var col := Color(pd["color"])
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.tooltip_text = String(pd["name"])
	b.set_meta("pin", pd)
	for st: String in ["normal", "hover", "pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dot := _Dot.new()
	dot.color = col
	dot.custom_minimum_size = Vector2(30, 30)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.name = "Dot"
	h.add_child(dot)
	var card := PanelContainer.new()
	card.name = "Card"
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := UiStyle.g_box(Color(UiStyle.G_GLASS, 0.9), 12, 12, 6)
	box.set_border_width_all(1)
	box.border_color = Color(1, 1, 1, 0.14)
	card.add_theme_stylebox_override("panel", box)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(UiStyle.g_caption(String(pd["name"])))
	v.add_child(UiStyle.g_label(str(roundi(value)), 22, UiStyle.G_TEXT, "black"))
	card.add_child(v)
	h.add_child(card)
	b.add_child(h)
	b.custom_minimum_size = Vector2(0, 52)
	h.resized.connect(func() -> void: b.size = h.get_combined_minimum_size())
	b.pressed.connect(func() -> void: Session.open_campaign_car(String(pd["area"])))
	ScreenKit.press_feedback(b)
	return b


## Reposiciona os pinos sobre as peças (a cada giro/zoom). O ponto fica sobre a peça; o cartão vai para o lado de fora
## (direita ou esquerda) para não cobrir o carro, e o pino do lado de trás do carro fica apagado.
func _place_pins() -> void:
	if _show == null:
		return
	var mid := _show.position.x + _show.size.x * 0.5
	for pin in _pins:
		var pd: Dictionary = pin.get_meta("pin")
		var at: Vector3 = pd["at"]
		var p := _show.position + _show.screen_point(at)
		var h := pin.get_child(0) as HBoxContainer
		var dot := h.get_node("Dot")
		var left := p.x < mid
		h.move_child(dot, 1 if left else 0)  # cartão do lado de fora do carro
		var sz := h.get_combined_minimum_size()
		pin.size = sz
		var R := CampaignFrame.CONTENT
		var x := clampf(p.x - (sz.x - 15.0 if left else 15.0), R.position.x, R.end.x - sz.x)
		pin.position = Vector2(x, clampf(p.y - sz.y * 0.5, R.position.y + 120.0, R.end.y - 80.0 - sz.y))
		pin.modulate.a = 1.0 if _show.faces_camera(at) else 0.45


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Session.open_campaign_hub()


## Ponto do pino: miolo colorido, borda branca e halo translúcido.
class _Dot:
	extends Control
	var color := Color.WHITE

	func _draw() -> void:
		var c := size / 2.0
		draw_circle(c, 14.0, Color(1, 1, 1, 0.16))
		draw_circle(c, 9.0, Color.WHITE)
		draw_circle(c, 6.0, color)


## Brilho elíptico da cor da equipe no chão do palco + anel fino.
class _Stage:
	extends Control
	var color := Color.WHITE

	func _draw() -> void:
		var c := size / 2.0
		for i in 14:  # camadas da mais larga (fraca) para a mais estreita
			var k := 1.0 - float(i) / 14.0
			_ellipse(c, Vector2(size.x * 0.5 * k, size.y * 0.5 * k), Color(color, 0.05))
		var ring := PackedVector2Array()
		for i in 97:
			var a := TAU * float(i) / 96.0
			ring.append(c + Vector2(cos(a) * size.x * 0.38, sin(a) * size.y * 0.2))
		draw_polyline(ring, Color(1, 1, 1, 0.13), 2.0, true)

	func _ellipse(c: Vector2, r: Vector2, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in 48:
			var a := TAU * float(i) / 48.0
			pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
		draw_colored_polygon(pts, col)
