extends Control
## Configuração do Grande Prêmio (mockup v26-2, refeita em 2026-12-17): ano, categoria e equipe vêm da escolha de equipe
## (a tela anterior). Aqui: cartões das pistas com a arte 3D, bandeira e pneus (sem data nem clima), em duas abas —
## o calendário real do ano/categoria na ordem e "Circuitos extra" (as outras pistas) —; embaixo, o emblema da equipe,
## o formato (sprint na F1 2026), duração, sessões, clima (Dinâmico, Seco, Chuva) e a ação principal. As escolhas
## ficam no Session e são preservadas ao voltar.

const WEATHER := [["dynamic", "Dinâmico", "mixed"], ["dry", "Seco", "sun"], ["rain", "Chuva", "rain"]]
const FORMATS := [["full", "Fim de semana"], ["race_only", "Só a corrida"]]
const SPRINT_OPTS := [[false, "Normal"], [true, "Sprint"]]
const CARD := Vector2(232, 340)
const EMBLEM_PX := 84

var _calendar: Array = []  ## cartões da aba aberta
var _season_list: Array = []  ## pistas do calendário real da temporada/categoria, na ordem
var _extras: Array = []  ## as outras pistas do jogo ("Circuitos extra")
var _cat := "F1"
var _season := Season.DEFAULT  ## escolhido na tela anterior (2026 | 2012); F2/F3 são sempre 2026
var _page: Dictionary
var _rows: Dictionary = {}  # id do circuito -> cartão (Button) do carrossel
var _card_group := ButtonGroup.new()
var _scroll: ScrollContainer
var _cards: HBoxContainer
var _laps: Label
var _sprint_box: Control  ## Normal | Sprint (F1 2026, fim de semana completo)
var _sprint_seg: Control
var _go: CutButton
var _live: MenuBackdrop  ## fundo vivo: a pista escolhida, desfocada (v40)


func _ready() -> void:
	_cat = Session.category if Session.category != "" else GameData.category_of(Session.player_team)
	_season = Session.gp_season if _cat == "F1" and Season.is_ready(Session.gp_season) else Season.DEFAULT
	Session.gp_season = _season
	Campaign.legacy_calendar = false  # GP avulso: calendário atual (Malásia antes de Singapura)
	TeamEmblems.use_season(_season)
	if not (Session.gp_weather in WEATHER.map(func(w: Array) -> String: return w[0])):
		Session.gp_weather = "dynamic"  # Realista e Variável viraram o Dinâmico
	_build_lists()
	var in_season := _season_list.any(func(r: Dictionary) -> bool: return r["id"] == Session.circuit_id)
	var in_extra := _extras.any(func(r: Dictionary) -> bool: return r["id"] == Session.circuit_id)
	if not in_season and not in_extra:
		Session.circuit_id = ""
	if Session.gp_tab == "extra" and _extras.is_empty() or Session.circuit_id != "" and in_season:
		Session.gp_tab = "season"
	elif in_extra:
		Session.gp_tab = "extra"

	_page = ScreenKit.garage_page(self, Session.player_team)
	var bd: GarageBackdrop = _page["backdrop"]
	bd.floor_ratio = 1.0
	bd.show_lamps = false
	bd.cone_x = -1.0
	bd.set_glow(UiStyle.team_color(Session.player_team), 0.22)
	var layer: Control = _page["layer"]
	_live = ScreenKit.live_backdrop(_page, Session.circuit_id if Session.circuit_id != "" else "interlagos")

	# cabeçalho: voltar + (ano | Circuitos extra)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", UiStyle.SP_L)
	var back := ScreenKit.round_button("back", 48, "Voltar")
	back.pressed.connect(_back)
	head.add_child(back)
	var titles := VBoxContainer.new()
	titles.add_theme_constant_override("separation", 4)
	titles.add_child(UiStyle.g_caption("Grande Prêmio · %s" % String(CategoryRules.of(_cat)["name"])))
	var tabs := ScreenKit.segmented([["season", str(Season.year(_season))], ["extra", "Circuitos extra"]], Session.gp_tab, _show_tab)
	tabs.custom_minimum_size = Vector2(320, 0)
	tabs.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	titles.add_child(tabs)
	head.add_child(titles)
	ScreenKit.place(head, layer, Control.PRESET_TOP_LEFT, Vector2(40, 18))

	# calendário em cartões grandes
	_scroll = DragScroll.new()
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_cards = HBoxContainer.new()
	_cards.add_theme_constant_override("separation", 16)
	_cards.alignment = BoxContainer.ALIGNMENT_CENTER
	_scroll.add_child(_cards)
	ScreenKit.place(_scroll, layer, Control.PRESET_TOP_LEFT, Vector2(0, 96), Vector2(1280, CARD.y + 16))

	# painel: equipe (+ formato sprint) · duração e sessões · clima e COMEÇAR
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", ScreenKit.glass_box(22, 22, 16))
	ScreenKit.place(panel, layer, Control.PRESET_BOTTOM_LEFT, Vector2(40, -18), Vector2(1200, 0))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 30)
	panel.add_child(row)
	var tcol := VBoxContainer.new()
	tcol.add_theme_constant_override("separation", 10)
	tcol.custom_minimum_size = Vector2(300, 0)
	var th := HBoxContainer.new()
	th.add_theme_constant_override("separation", 6)
	th.add_child(ScreenKit.icon("car", 18, UiStyle.G_TEXT_3))
	th.add_child(UiStyle.g_caption("Equipe"))
	tcol.add_child(th)
	tcol.add_child(_team_badge())
	_sprint_box = VBoxContainer.new()
	_sprint_box.add_theme_constant_override("separation", 8)
	_sprint_box.add_child(UiStyle.g_caption("Formato do fim de semana"))
	tcol.add_child(_sprint_box)
	row.add_child(tcol)
	var mid := VBoxContainer.new()
	mid.add_theme_constant_override("separation", 8)
	mid.add_child(UiStyle.g_caption("Duração"))
	mid.add_child(ScreenKit.segmented([[0.25, "25%"], [0.5, "50%"], [1.0, "100%"]], Session.duration_pct, func(v: float) -> void:
		Session.duration_pct = v
		_refresh_laps()))
	_laps = UiStyle.g_label("", UiStyle.FS_SMALL, UiStyle.G_TEXT_2, "bold")
	mid.add_child(_laps)
	mid.add_child(UiStyle.g_caption("Sessões"))
	mid.add_child(ScreenKit.segmented(FORMATS, Session.gp_format, func(v: String) -> void:
		Session.gp_format = v
		_refresh_cta()))
	row.add_child(mid)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 10)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_child(UiStyle.g_caption("Clima"))
	right.add_child(ScreenKit.choice_tiles(WEATHER, Session.gp_weather, func(v: String) -> void: Session.gp_weather = v))
	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(fill)
	_go = CutButton.new()
	_go.custom_minimum_size = Vector2(0, 60)
	_go.add_theme_font_size_override("font_size", UiStyle.fs(20))
	_go.pressed.connect(Session.start_gp)
	right.add_child(_go)
	row.add_child(right)

	_show_tab(Session.gp_tab, true)
	ScreenKit.stagger_in([head, _scroll, panel])  # entrada em sequência (v40)


## Calendário real da temporada/categoria (em ordem) e o resto das pistas do jogo como "Circuitos extra".
func _build_lists() -> void:
	_season_list = []
	if _season != Season.DEFAULT:  # 2012: o calendário daquele ano (sem sprint: não existia)
		for r: Dictionary in Season.calendar(_season):
			_season_list.append(r)
	elif CategoryRules.is_feeder(_cat):  # F2/F3: só as etapas reais da categoria em 2026
		var cal := Campaign.calendar()
		for i: int in CategoryRules.rounds(_cat):
			_season_list.append(cal[i])
	else:
		_season_list = Campaign.calendar().duplicate()
	var have := {}
	for r: Dictionary in _season_list:
		have[String(r["id"])] = true
	# extras: as pistas de 2026 que faltam, depois as das outras temporadas, depois qualquer outra com traçado
	var pool: Array = Campaign.calendar().duplicate()
	for sid: String in Season.ids():
		pool.append_array(Season.calendar(sid))
	for f: String in DirAccess.get_files_at(GameData.DATA_DIR + "circuits"):
		if f.ends_with(".json"):
			pool.append({"id": f.get_basename()})
	_extras = []
	for r: Dictionary in pool:
		var cid := String(r["id"])
		if have.has(cid) or bool(r.get("missing", false)) or not FileAccess.file_exists(GameData.DATA_DIR + "circuits/%s.json" % cid):
			continue
		have[cid] = true
		var e := r.duplicate()
		if not e.has("grand_prix"):
			e["grand_prix"] = String(GameData.circuit(cid).get("grand_prix", cid))
		_extras.append(e)


## Mostra a aba ("season" = calendário do ano, "extra" = Circuitos extra) e escolhe a pista.
func _show_tab(tab: String, first_time := false) -> void:
	if tab == Session.gp_tab and not first_time:
		return
	Session.gp_tab = tab
	_calendar = _extras if tab == "extra" else _season_list
	for c in _cards.get_children():
		_cards.remove_child(c)
		c.queue_free()
	_rows.clear()
	_card_group = ButtonGroup.new()
	var start_pad := Control.new()
	start_pad.custom_minimum_size = Vector2(24, 0)
	_cards.add_child(start_pad)
	for r: Dictionary in _calendar:
		_cards.add_child(_card(r))
	var end_pad := Control.new()
	end_pad.custom_minimum_size = Vector2(24, 0)
	_cards.add_child(end_pad)
	var first := ""
	for r: Dictionary in _calendar:
		if not bool(r.get("missing", false)):
			first = String(r["id"])
			break
	var keep := _rows.has(Session.circuit_id) and not (_rows[Session.circuit_id] as Button).disabled
	if first != "":
		_select(Session.circuit_id if keep else first)
	_scroll.scroll_horizontal = 0
	_center_selected.call_deferred()


## Emblema da equipe escolhida na tela anterior (maior) com o nome e o ano.
func _team_badge() -> Control:
	var team := Session.player_team_dict()
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	var box := PanelContainer.new()
	var st := UiStyle.g_box(Color(UiStyle.team_color(Session.player_team), 0.28), 22, 10, 10)
	st.set_border_width_all(2)
	st.border_color = Color(1, 1, 1, 0.5)
	box.add_theme_stylebox_override("panel", st)
	box.add_child(TeamEmblems.make_rect(Session.player_team, EMBLEM_PX))
	h.add_child(box)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var nm := UiStyle.g_label(String(team.get("name", Session.player_team)), 22, UiStyle.G_TEXT, "black")
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nm.clip_text = true
	v.add_child(nm)
	v.add_child(UiStyle.g_label("%s · %d" % [_cat, Season.year(_season)], 13, UiStyle.G_TEXT_2, "bold"))
	h.add_child(v)
	return h


## A F1 de 2026 pode transformar qualquer fim de semana completo em sprint (pedido de 2026-12-17).
func sprint_allowed() -> bool:
	return _cat == "F1" and _season == Season.DEFAULT and Session.gp_format == "full"


func _refresh_sprint() -> void:
	if _sprint_box == null:
		return
	_sprint_box.visible = sprint_allowed()
	if _sprint_seg != null:
		_sprint_box.remove_child(_sprint_seg)
		_sprint_seg.queue_free()
	_sprint_seg = ScreenKit.segmented(SPRINT_OPTS, Session.gp_sprint, func(v: bool) -> void: Session.gp_sprint = v)
	_sprint_box.add_child(_sprint_seg)


func _back() -> void:
	Session.open_team_select("gp")


# --- calendário -------------------------------------------------------------------------

func _card(r: Dictionary) -> Button:
	var circuit := GameData.circuit(r["id"]) if FileAccess.file_exists(GameData.DATA_DIR + "circuits/%s.json" % r["id"]) else {}
	var b := Button.new()
	b.toggle_mode = true
	b.button_group = _card_group
	b.focus_mode = Control.FOCUS_NONE
	b.clip_contents = true
	b.custom_minimum_size = CARD
	var off := UiStyle.g_box(UiStyle.G_CARD_2, 22, 0, 0)
	var on := UiStyle.g_box(UiStyle.G_CARD_2, 22, 0, 0)
	on.border_color = Color.WHITE
	on.set_border_width_all(4)
	b.add_theme_stylebox_override("normal", off)
	b.add_theme_stylebox_override("hover", off)
	b.add_theme_stylebox_override("pressed", on)
	b.add_theme_stylebox_override("hover_pressed", on)
	var art := TextureRect.new()
	art.texture = CampaignHub.track_art(r["id"])
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(art)
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(UiStyle.G_GLASS, 0.0), Color(UiStyle.G_GLASS, 0.94)])
	grad.offsets = PackedFloat32Array([0.35, 1.0])
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_to = Vector2(0, 1)
	var shade := TextureRect.new()
	shade.texture = gt
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(shade)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if r.get("sprint", false) and _cat == "F1" and _season == Season.DEFAULT:  # (sem data: não importa no GP avulso)
		top.add_child(_chip("Sprint", UiStyle.SECTION["staff"], Color.WHITE))
	if r.get("night", false):
		top.add_child(_chip("Noite", Color("#26324a"), Color("#ffd36b")))
	if String(circuit.get("layout_of", "")) != "":  # versão de um ano (traçado da época): mostra o ano
		top.add_child(_chip(str(int(circuit.get("year", 0))), UiStyle.G_GLASS, Color.WHITE))
	top.position = Vector2(12, 12)
	b.add_child(top)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(CampaignHub.flag_rect(String(circuit.get("country_code", "")), 24))
	var nm := CampaignHub.gp_short(String(r["grand_prix"])).to_upper()
	var l := UiStyle.g_label(nm, 24 if nm.length() <= 11 else 19, UiStyle.G_TEXT, "black")
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_y", 2)
	v.add_child(l)
	var ic := HBoxContainer.new()
	ic.add_theme_constant_override("separation", 6)
	var tyres: Dictionary = GameData.tyres()["compounds"]
	var era_colors: Dictionary = CategoryRules.of(Season.category(_season)).get("tyre_colors", {}) if _season != Season.DEFAULT else {}
	var pair: Array = ["soft", "medium", "hard"]
	if _season != Season.DEFAULT:  # 2012: só os dois compostos daquele GP (ou o par da época nas pistas de outros anos)
		var p2 := Season.compounds_for(_season, String(r["id"]))
		if p2.size() == 2:
			pair = p2
	for k: String in pair:
		var tb := TyreBadge.new()
		tb.custom_minimum_size = Vector2(22, 22)
		tb.set_compound(String(tyres[k]["letter"]), Color(era_colors.get(k, tyres[k]["color"])))
		ic.add_child(tb)
	v.add_child(ic)
	v.position = Vector2(16, CARD.y - 110)
	b.add_child(v)
	var ring := Panel.new()  # contorno do cartão escolhido (por cima da arte)
	var rb := StyleBoxFlat.new()
	rb.bg_color = Color(0, 0, 0, 0)
	rb.border_color = Color.WHITE
	rb.set_border_width_all(4)
	rb.set_corner_radius_all(22)
	ring.add_theme_stylebox_override("panel", rb)
	ring.set_anchors_preset(Control.PRESET_FULL_RECT)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.visible = false
	b.add_child(ring)
	b.toggled.connect(func(pressed: bool) -> void:
		ring.visible = pressed
		if pressed:
			_select(r["id"]))
	ScreenKit.press_feedback(b)
	if bool(r.get("missing", false)) or not FileAccess.file_exists(GameData.DATA_DIR + "circuits/%s.json" % r["id"]):
		b.disabled = true  # pista daquele ano ainda sem traçado (2012: Valência, Coreia, Índia)
		b.modulate = Color(1, 1, 1, 0.35)
	_rows[r["id"]] = b
	return b


func _chip(text: String, bg: Color, fg: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UiStyle.g_box(bg, 9, 7, 1))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := UiStyle.g_caption(text, fg)
	l.add_theme_font_size_override("font_size", UiStyle.fs(11))
	p.add_child(l)
	return p


func _center_selected() -> void:
	var b: Button = _rows.get(Session.circuit_id)
	if b:
		_scroll.scroll_horizontal = int(maxf(0.0, b.position.x - _scroll.size.x / 2.0 + b.size.x / 2.0))


# --- circuito escolhido -----------------------------------------------------------------

func _select(circuit_id: String) -> void:
	Session.circuit_id = circuit_id
	if _live != null:
		_live.set_circuit(circuit_id)
	var b: Button = _rows[circuit_id]
	if not b.button_pressed:
		b.button_pressed = true  # o sinal "toggled" chama _select de novo (já sem mudança)
	if Session.gp_sprint_for != circuit_id or not sprint_allowed():  # outra pista: o formato volta ao real dela
		Session.gp_sprint = sprint_allowed() and bool(_entry(circuit_id).get("sprint", false))
		Session.gp_sprint_for = circuit_id
	_refresh_sprint()
	_refresh_laps()
	_refresh_cta()


func _entry(circuit_id: String) -> Dictionary:
	for r: Dictionary in _calendar:
		if r["id"] == circuit_id:
			return r
	return {}


func _refresh_laps() -> void:
	var c := GameData.circuit(Session.circuit_id)
	if _cat != "F1":
		var tm := TrackModel.new(c)
		_laps.text = "%d voltas na sprint · %d na principal" % [maxi(3, roundi(CategoryRules.race_laps(_cat, tm, true) * Session.duration_pct)),
			maxi(3, roundi(CategoryRules.race_laps(_cat, tm, false) * Session.duration_pct))]
		return
	var laps := int(c.get("laps", 0))
	_laps.text = "%d voltas na corrida" % maxi(3, roundi(laps * Session.duration_pct))


func _refresh_cta() -> void:
	if _go != null:
		_go.text = "COMEÇAR CORRIDA" if Session.gp_format == "race_only" else "COMEÇAR FIM DE SEMANA"
	if _sprint_box != null:
		_sprint_box.visible = sprint_allowed()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:  # botão "voltar" do Android / Esc: volta para a escolha de equipe
		_back()
