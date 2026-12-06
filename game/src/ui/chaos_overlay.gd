class_name ChaosOverlay
extends Control
## Corrida Caótica na tela de corrida (mockup v43-2): a roleta no alto (gira quando o próximo evento é anunciado e para
## nele), o aviso amarelo logo abaixo e as cartas do jogador embaixo, no centro (entre os cartões dos pilotos e a
## tabela). Toque/clique numa carta para usar; no PC, teclas 1 a 5. Não pausa a corrida.

const STRIP_W := 440.0
const CELL_W := 140.0
const CELL_GAP := 10.0

var chaos: ChaosMode
var _clip: Control
var _strip: HBoxContainer
var _banner: PanelContainer
var _banner_label: Label
var _active_label: Label
var _hand_box: HBoxContainer
var _banner_t := 0.0
var _hand_sig := ""
var _sfx: AudioStreamPlayer
var _tick_cell := -1


func setup(c: ChaosMode) -> void:
	chaos = c
	chaos.event_announced.connect(_on_announced)
	chaos.event_fired.connect(_on_fired)
	chaos.card_used.connect(func(_car: CarState, _k: String, _t: String) -> void: _refresh_hand())
	chaos.card_gained.connect(func(_k: String) -> void: _refresh_hand())


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)  # ocupa a tela toda (nasce com tamanho zero)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# roleta
	var frame := PanelContainer.new()
	var st := UiStyle.g_box(UiStyle.G_GLASS, 16, 0, 0)
	st.set_border_width_all(2)
	st.border_color = UiStyle.G_DIRECTOR
	frame.add_theme_stylebox_override("panel", st)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.set_anchors_preset(Control.PRESET_CENTER_TOP)
	frame.offset_left = -STRIP_W / 2.0 - 40.0
	frame.offset_right = STRIP_W / 2.0 - 40.0
	frame.offset_top = 70
	frame.offset_bottom = 136
	add_child(frame)
	_clip = Control.new()
	_clip.clip_contents = true
	_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(_clip)
	_strip = HBoxContainer.new()
	_strip.add_theme_constant_override("separation", int(CELL_GAP))
	_strip.position = Vector2(0, 8)
	_clip.add_child(_strip)
	_fill_strip(chaos.next_event if chaos != null else "")
	var ptr := ColorRect.new()  # ponteiro no centro
	ptr.color = UiStyle.G_DIRECTOR
	ptr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ptr.set_anchors_preset(Control.PRESET_CENTER_TOP)
	ptr.offset_left = -40.0 - 2.0
	ptr.offset_right = -40.0 + 2.0
	ptr.offset_top = 66
	ptr.offset_bottom = 140
	add_child(ptr)
	# aviso
	_banner = PanelContainer.new()
	_banner.add_theme_stylebox_override("panel", UiStyle.g_box(UiStyle.G_DIRECTOR, 12, 16, 6))
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_banner.offset_left = -STRIP_W / 2.0 - 40.0
	_banner.offset_right = STRIP_W / 2.0 - 40.0
	_banner.offset_top = 144
	_banner.offset_bottom = 180
	add_child(_banner)
	_banner_label = UiStyle.g_label("", 15, UiStyle.G_INK, "black")
	_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner.add_child(_banner_label)
	_active_label = UiStyle.g_label("", 12, UiStyle.G_TEXT, "black")
	_active_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_active_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_active_label.offset_left = -STRIP_W / 2.0 - 40.0
	_active_label.offset_right = STRIP_W / 2.0 - 40.0
	_active_label.offset_top = 186
	_active_label.offset_bottom = 206
	add_child(_active_label)
	# cartas
	_hand_box = HBoxContainer.new()
	_hand_box.add_theme_constant_override("separation", 10)
	_hand_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_hand_box.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_hand_box.offset_left = -360.0 - 40.0
	_hand_box.offset_right = 360.0 - 40.0
	_hand_box.offset_top = -186
	_hand_box.offset_bottom = -14
	add_child(_hand_box)
	_set_banner(_next_text(), false)
	_refresh_hand()
	_sfx = AudioStreamPlayer.new()
	_sfx.bus = "SFX"  # volume dos efeitos nas Configurações
	_sfx.max_polyphony = 3
	add_child(_sfx)


func _next_text() -> String:
	if chaos == null or chaos.next_event == "":
		return "Roleta do caos"
	return "Próximo: %s na volta %d" % [String(ChaosMode.EVENTS[chaos.next_event]["name"]), chaos.next_lap]


func _fill_strip(target: String) -> void:
	for c in _strip.get_children():
		c.queue_free()
	var ids: Array = chaos.events if chaos != null else ChaosMode.EVENT_ORDER
	var seq: Array = []
	for i in 3:
		seq.append_array(ids)
	if target != "":
		seq.append(target)
	for id: String in seq:
		var cell := PanelContainer.new()
		cell.custom_minimum_size = Vector2(CELL_W, 50)
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_theme_stylebox_override("panel", UiStyle.g_box(UiStyle.G_SURFACE_HOVER, 10, 8, 4))
		var h := HBoxContainer.new()
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_theme_constant_override("separation", 6)
		h.add_child(ScreenKit.icon(String(ChaosMode.EVENTS[id]["icon"]), 18, UiStyle.G_DIRECTOR))
		var l := UiStyle.g_label(String(ChaosMode.EVENTS[id]["name"]), 12, UiStyle.G_TEXT, "black")
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(CELL_W - 44, 0)
		h.add_child(l)
		cell.add_child(h)
		_strip.add_child(cell)
	var last := _strip.get_child_count() - 1 if target != "" else 0  # parada: o próximo evento (já sorteado) sob o ponteiro
	_strip.position.x = STRIP_W / 2.0 - CELL_W / 2.0 - last * (CELL_W + CELL_GAP)


## Gira a faixa até o evento sorteado ficar sob o ponteiro (tempo real, ~2,4 s).
func _spin_to(target: String) -> void:
	_fill_strip(target)
	_strip.position.x = STRIP_W / 2.0 - CELL_W / 2.0  # gira desde o começo da faixa
	var last := _strip.get_child_count() - 1
	var end_x := STRIP_W / 2.0 - CELL_W / 2.0 - last * (CELL_W + CELL_GAP)
	var start_x := _strip.position.x
	_tick_cell = -1
	var tw := create_tween()
	tw.tween_method(_roll_to.bind(start_x, end_x), 0.0, 1.0, 2.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_callback(_play.bind(UiSound.CONFIRM))  # parou: toque de confirmação


## Move a faixa e estala a cada evento que passa pelo ponteiro (o estalo desacelera junto com a roleta).
func _roll_to(t: float, from_x: float, to_x: float) -> void:
	_strip.position.x = lerpf(from_x, to_x, t)
	var cell := int(floor((STRIP_W / 2.0 - _strip.position.x) / (CELL_W + CELL_GAP)))
	if cell != _tick_cell:
		_tick_cell = cell
		_play(UiSound.TAP)


func _play(stream: AudioStream) -> void:
	if _sfx != null and is_instance_valid(_sfx):
		_sfx.stream = stream
		_sfx.play()


func _on_announced(id: String, lap: int) -> void:
	_spin_to(id)
	_set_banner("%s na volta %d" % [String(ChaosMode.EVENTS[id]["name"]), lap], false)


func _on_fired(_id: String, text: String) -> void:
	_set_banner(text, true)


func _set_banner(text: String, hot: bool) -> void:
	_banner_label.text = text
	_banner_t = 6.0 if hot else 0.0
	var st := UiStyle.g_box(UiStyle.G_DIRECTOR if hot else UiStyle.G_GLASS, 12, 16, 6)
	_banner.add_theme_stylebox_override("panel", st)
	_banner_label.add_theme_color_override("font_color", UiStyle.G_INK if hot else UiStyle.G_TEXT)


func _process(delta: float) -> void:
	if chaos == null:
		return
	if _banner_t > 0.0:
		_banner_t -= delta
		if _banner_t <= 0.0:
			_set_banner(_next_text(), false)
	var act: Array = chaos.active.map(func(a: Dictionary) -> String: return String(ChaosMode.EVENTS[a["id"]]["name"]))
	_active_label.text = ("Ativo: " + " · ".join(act)) if not act.is_empty() else ""
	var sig := ",".join(chaos.hand(chaos.player_team))
	if sig != _hand_sig:
		_refresh_hand()


func _refresh_hand() -> void:
	if _hand_box == null or chaos == null:
		return
	for c in _hand_box.get_children():
		c.queue_free()
	var h: Array = chaos.hand(chaos.player_team)
	_hand_sig = ",".join(h)
	for i in h.size():
		_hand_box.add_child(_card(String(h[i]), i))


func _card(id: String, i: int) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(128, 168)
	b.tooltip_text = "%s (tecla %d): %s" % [String(ChaosMode.CARDS[id]["name"]), i + 1, String(ChaosMode.CARDS[id]["desc"])]
	b.clip_contents = true
	var fill := {"oil": UiStyle.SECTION["staff"], "shield": UiStyle.G_ENGINEER, "turbo": UiStyle.RED, "fresh": UiStyle.G_DRIVER}.get(id, UiStyle.G_ENGINEER) as Color
	for s: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var st := UiStyle.g_box(fill.darkened(0.35 if s == "normal" else 0.2), 16, 10, 10)
		st.set_border_width_all(2)
		st.border_color = Color(1, 1, 1, 0.3)
		b.add_theme_stylebox_override(s, st)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 10
	v.offset_top = 8
	v.offset_right = -8
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(UiStyle.g_label("Carta %d" % (i + 1), 11, Color(UiStyle.G_TEXT, 0.75), "black"))
	v.add_child(ScreenKit.icon(String(ChaosMode.CARDS[id]["icon"]), 30, UiStyle.G_TEXT))
	var n := UiStyle.g_label(String(ChaosMode.CARDS[id]["name"]), 15, UiStyle.G_TEXT, "black")
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	n.custom_minimum_size = Vector2(108, 0)
	v.add_child(n)
	var d := UiStyle.g_label(String(ChaosMode.CARDS[id]["short"]), 11, Color(UiStyle.G_TEXT, 0.8), "bold")
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.custom_minimum_size = Vector2(108, 0)
	v.add_child(d)
	b.add_child(v)
	b.pressed.connect(_use.bind(i))
	ScreenKit.press_feedback(b)
	return b


func _use(i: int) -> void:
	var text := chaos.use_card(chaos.player_team, i)
	if text != "":
		_set_banner(text, true)
	_refresh_hand()


func _unhandled_key_input(event: InputEvent) -> void:
	if chaos == null or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var k := (event as InputEventKey).keycode
	if k >= KEY_1 and k <= KEY_5:
		_use(int(k - KEY_1))
		get_viewport().set_input_as_handled()
