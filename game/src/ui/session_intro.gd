class_name SessionIntro
extends Control
## Abertura da sessão (mockup v48-1, 2026-12-11): antes da classificação, da sprint e da corrida jogadas, a câmera da pista
## entra pelas nuvens bem alto — com o céu azul-noite e as laterais de terra o mapa vira uma "ilha" girando —, o nome do
## GP entra da esquerda e, no fim, o nome da sessão com o essencial (voltas, chuva, temperatura). ~3 s; tocar, clicar, Esc,
## espaço ou Enter pulam. Desligável em Configurações (`Settings.scenes_on`).
##
## A sessão não anda durante a abertura: quem cria espera o sinal `finished` (corrida: só então acende o semáforo).

signal finished

const DURATION := 3.1
const FADE := 0.35

static var test_force := false  ## (testes) abre mesmo sem tela

var view: TrackView3D
var gp_title := ""
var subtitle := ""
var country_code := ""
var session_name := ""
var chips: Array = []  ## [[ícone, texto], ...]

var _t := 0.0
var _done := false
var _clouds: Array[TextureRect] = []
var _cloud_home: Array[Vector2] = []
var _gp_box: Control
var _center: Control
var _hint: Label


## Deve abrir? (opção do jogador e nada de abertura nas capturas/atalhos de desenvolvimento)
static func wanted() -> bool:
	if Session.debug_intro_t >= 0.0:
		return true
	if DisplayServer.get_name() == "headless" and not test_force:  # testes e relatórios: sessão direto
		return false
	return Settings.scenes_on and Session.debug_advance_s <= 0.0 and not Session.debug_view_only and Session.debug_camera.is_empty() \
		and Session.debug_ui == "" and not Session.debug_pause


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if view != null:
		view.start_intro()
	# nuvens: bolhas brancas suaves que cobrem a tela e se abrem para fora
	var tex := _cloud_texture()
	var spots := [Vector2(0.18, 0.2), Vector2(0.75, 0.15), Vector2(0.5, 0.5), Vector2(0.15, 0.78), Vector2(0.82, 0.72), Vector2(0.45, 0.05), Vector2(0.55, 0.95)]
	for sp: Vector2 in spots:
		var c := TextureRect.new()
		c.texture = tex
		c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.size = Vector2(900, 620)
		var home := Vector2(1280, 720) * sp - c.size * 0.5
		c.position = home
		add_child(c)
		_clouds.append(c)
		_cloud_home.append(home)
	# nome do GP (entra da esquerda)
	var gp := VBoxContainer.new()
	gp.add_theme_constant_override("separation", 0)
	gp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fp := "res://assets/flags/%s.svg" % country_code
	if country_code != "" and ResourceLoader.exists(fp):
		var fl := TextureRect.new()
		fl.texture = load(fp)
		fl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fl.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		fl.custom_minimum_size = Vector2(52, 36)
		fl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		fl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(fl)
	row.add_child(_shadowed(UiStyle.g_label(gp_title, 56, UiStyle.G_TEXT, "black"), true))
	gp.add_child(row)
	var sub := UiStyle.g_caption(subtitle)
	sub.add_theme_color_override("font_color", Color("#cfd4dc"))
	gp.add_child(sub)
	gp.position = Vector2(70, 520)
	gp.modulate.a = 0.0
	add_child(gp)
	_gp_box = gp
	# nome da sessão + fichas (no meio)
	var cv := VBoxContainer.new()
	cv.alignment = BoxContainer.ALIGNMENT_CENTER
	cv.add_theme_constant_override("separation", 10)
	cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var big := _shadowed(UiStyle.g_label(session_name, 112, UiStyle.G_TEXT, "black"), true)
	big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cv.add_child(big)
	var ch := HBoxContainer.new()
	ch.alignment = BoxContainer.ALIGNMENT_CENTER
	ch.add_theme_constant_override("separation", 10)
	ch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c: Array in chips:
		ch.add_child(_chip(String(c[0]), String(c[1])))
	cv.add_child(ch)
	cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cv.offset_bottom = -60
	cv.modulate.a = 0.0
	cv.pivot_offset = Vector2(640, 330)
	add_child(cv)
	_center = cv
	_hint = UiStyle.g_label("Toque (ou Esc) para pular", 13, Color("#cfd4dc"), "black")
	_hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.offset_left = -300
	_hint.offset_right = 300
	_hint.offset_top = -46
	_hint.offset_bottom = -24
	add_child(_hint)
	_apply(0.0)


func _process(delta: float) -> void:
	if _done:
		return
	if Session.debug_intro_t >= 0.0:  # (captura) parada no instante pedido
		_t = Session.debug_intro_t
		_apply(_t)
		return
	if LoadingScreen.busy:  # o carregamento ainda cobre a tela: a abertura começa quando ele sair
		return
	_t += delta
	_apply(_t)
	if _t >= DURATION + FADE:
		_finish()


## Estado da cena no tempo t (s): tudo é calculado do tempo, então pular é só avançar o relógio.
func _apply(t: float) -> void:
	if view != null and view.in_intro():
		view.intro_progress(clampf(t / DURATION, 0.0, 1.0))
	var open := smoothstep(0.1, 1.3, t)  # nuvens cobrem no começo e se abrem
	for i in _clouds.size():
		var c := _clouds[i]
		var dir := (_cloud_home[i] + c.size * 0.5 - Vector2(640, 360)).normalized()
		c.position = _cloud_home[i] + dir * 900.0 * open
		c.modulate.a = (1.0 - open) * 0.95 + (0.3 if i < 2 else 0.0) * open * (1.0 - clampf((t - 1.6) / 1.0, 0.0, 1.0))
	var g := _ease(clampf((t - 0.55) / 0.6, 0.0, 1.0))
	_gp_box.position.x = lerpf(-520.0, 70.0, g)
	_gp_box.modulate.a = g * (1.0 - clampf((t - 1.7) / 0.35, 0.0, 1.0))
	var s := _ease(clampf((t - 1.75) / 0.45, 0.0, 1.0))
	_center.modulate.a = s
	_center.scale = Vector2.ONE * lerpf(1.25, 1.0, s)
	modulate.a = 1.0 - clampf((t - DURATION) / FADE, 0.0, 1.0)


func skip() -> void:
	if _t < DURATION:
		_t = DURATION


func _finish() -> void:
	if _done:
		return
	_done = true
	if view != null:
		view.end_intro()
	finished.emit()
	queue_free()


func _gui_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton or event is InputEventScreenTouch) and event.is_pressed():
		skip()
		accept_event()


func _input(event: InputEvent) -> void:
	if LoadingScreen.busy:
		return
	if event is InputEventKey and event.is_pressed() and (event as InputEventKey).keycode in [KEY_ESCAPE, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		skip()
		get_viewport().set_input_as_handled()


static func _ease(x: float) -> float:
	return 1.0 - pow(1.0 - x, 3.0)


func _shadowed(l: Label, italic := false) -> Label:
	if italic:
		l.add_theme_font_override("font", UiStyle.italic_black())
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	l.add_theme_constant_override("shadow_offset_y", 4)
	l.add_theme_constant_override("shadow_outline_size", 10)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _chip(icon_name: String, text: String) -> Control:
	var p := PanelContainer.new()
	var box := UiStyle.g_box(Color(UiStyle.G_GLASS, 0.88), 14, 14, 8)
	box.set_border_width_all(1)
	box.border_color = Color(1, 1, 1, 0.14)
	p.add_theme_stylebox_override("panel", box)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(ScreenKit.icon(icon_name, 18, UiStyle.G_TEXT))
	h.add_child(UiStyle.g_label(text, 16, UiStyle.G_TEXT, "black"))
	p.add_child(h)
	return p


static var _cloud_tex: Texture2D


static func _cloud_texture() -> Texture2D:
	if _cloud_tex != null:
		return _cloud_tex
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0.97), Color(0.92, 0.95, 0.98, 0.75), Color(0.86, 0.91, 0.96, 0.0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 256
	t.height = 256
	_cloud_tex = t
	return t


## Esconde a interface da tela (painéis, barras) durante a abertura, deixando só o ramo que leva a `keep` (a pista).
## Devolve o que escondeu, para `show_hud` devolver.
static func hide_hud(screen: Node, keep: Node) -> Array:
	var hid: Array = []
	for c in screen.get_children():
		if c == keep or not (c is CanvasItem):
			continue
		if c.is_ancestor_of(keep):
			hid.append_array(hide_hud(c, keep))
		elif (c as CanvasItem).visible:
			(c as CanvasItem).visible = false
			hid.append(c)
	return hid


static func show_hud(hid: Array) -> void:
	for c: Variant in hid:
		if is_instance_valid(c):
			(c as CanvasItem).visible = true


## Monta e mostra a abertura por cima de `screen`; `done` roda quando ela termina (ou na hora, se estiver desligada).
static func play(screen: Control, v: TrackView3D, title: String, sub: String, code: String, sess_name: String, chip_list: Array, done: Callable) -> SessionIntro:
	if not wanted() or v == null:
		done.call()
		return null
	var hid := hide_hud(screen, v)
	var it := SessionIntro.new()
	it.view = v
	it.gp_title = title
	it.subtitle = sub
	it.country_code = code
	it.session_name = sess_name
	it.chips = chip_list
	it.finished.connect(func() -> void:
		show_hud(hid)
		done.call())
	screen.add_child(it)
	return it


## Fichas padrão de uma sessão: voltas, chance de chuva e temperatura (quando houver).
static func session_chips(track: TrackModel, weather: WeatherModel, laps: int) -> Array:
	var out: Array = []
	if laps > 0:
		out.append(["flag", "%d voltas" % laps])
	out.append(["rain" if track.rain_probability >= 0.3 else "sun", "%d%% chuva" % roundi(track.rain_probability * 100.0)])
	var temp: Variant = weather.get("air_temp_c") if weather != null else null
	if temp != null:
		out.append(["sun", "%d°C" % roundi(float(temp))])
	return out
