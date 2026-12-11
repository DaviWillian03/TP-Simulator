class_name DataDrawer
extends PanelContainer
## Menu DADOS (v45, decisão de 2026-12-11): folha sobre a pista toda (abaixo da barra do topo), sem pausar a corrida.
## Abas: CLASSIFICAÇÃO (tabela completa + números da prova), PIT WALL (torre + ficha do piloto tocado: ritmo volta a
## volta, pneus da corrida com o plano, rivais com tendência e números) e GRÁFICOS (estratégias de todos e
## posições/distância/ritmo volta a volta). Peças desenhadas em RaceDataViews. O clima tem folha própria (WeatherSheet).
## Tocar num piloto da tabela abre a ficha dele no Pit wall. Esc/voltar fecha (race_screen).

signal closed

const TABS := [[0, "Classificação"], [1, "Pit wall"], [2, "Gráficos"]]
const FILTERS := [["all", "Todos"], ["near", "Perto de mim"], ["mine", "Meus"]]
const CHART_MODES := [["pos", "Posições"], ["gap", "Distância"], ["pace", "Ritmo"]]

var sim: RaceSim
var _tab := 0
var _tabs: PanelContainer
var _body: VBoxContainer
var _selected: CarState
var _filter := "all"
var _chart_mode := "pos"
var _refs: Dictionary = {}  ## peças da aba atual que o refresh atualiza


func setup(p_sim: RaceSim) -> void:
	sim = p_sim
	for car in sim.cars:
		if car.is_player and _selected == null:
			_selected = car
	if _selected == null:
		_selected = sim.leader()
	add_theme_stylebox_override("panel", UiStyle.g_box(UiStyle.G_BG, 22, 18, 14))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	add_child(v)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 18)
	var title := UiStyle.g_label("Dados da corrida", 24, UiStyle.G_TEXT, "black")
	title.add_theme_font_override("font", UiStyle.italic_black())
	head.add_child(title)
	_tabs = ScreenKit.segmented(TABS, 0, _select)
	_tabs.custom_minimum_size.x = 520
	head.add_child(_tabs)
	head.add_child(UiStyle.hspacer())
	var close := ScreenKit.round_button("close", UiStyle.TOUCH_MIN, "Fechar")
	close.pressed.connect(func() -> void: closed.emit())
	head.add_child(close)
	v.add_child(head)
	_body = VBoxContainer.new()
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 10)
	v.add_child(_body)
	_build()


func _select(i: int) -> void:
	_tab = i
	_build()
	refresh()


## Abre o painel já numa aba (dev: --data=<n>).
func open_tab(i: int) -> void:
	visible = true
	_select(clampi(i, 0, TABS.size() - 1))
	_sync_tabs()


func _sync_tabs() -> void:
	for b: Button in (_tabs.get_child(0) as Control).get_children():
		b.set_pressed_no_signal(int(b.get_meta("value")) == _tab)


## Ficha de um piloto (toque na tabela ou na torre).
func show_driver(car: CarState) -> void:
	_selected = car
	if _tab != 1:
		_tab = 1
		_sync_tabs()
		_build()
	refresh()


func _build() -> void:
	for c in _body.get_children():
		c.queue_free()
	_refs.clear()
	match _tab:
		0:
			_build_table()
		1:
			_build_pit_wall()
		_:
			_build_charts()


func refresh() -> void:
	if not visible or _refs.is_empty():
		return
	match _tab:
		0:
			_refresh_table()
		1:
			_refresh_pit_wall()
		_:
			(_refs["strategy"] as Control).queue_redraw()
			(_refs["lines"] as Control).queue_redraw()


# --- peças comuns ---------------------------------------------------------------------------------

## Ladrilho com ícone, número grande e legenda. Devolve [painel, rótulo do número].
func _tile(icon_name: String, caption: String, color: Color = UiStyle.G_TEXT, value_size: int = 20) -> Array:
	var p := ScreenKit.g_card(UiStyle.G_SURFACE, 14, 12, 8)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	p.add_child(h)
	var ic := ScreenKit.icon(icon_name, 24, color)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -2)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	var val := UiStyle.g_label("—", value_size, color, "black")
	_fit(val)
	v.add_child(val)
	v.add_child(_fit(UiStyle.g_caption(caption)))
	return [p, val]


## Rótulo que encolhe com reticências em vez de empurrar a folha para fora da tela (letra grande no celular).
func _fit(l: Label) -> Label:
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.clip_text = true
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func _card(min_h: float = 0.0) -> PanelContainer:
	var p := ScreenKit.g_card(UiStyle.G_SURFACE, 16, 14, 10)
	p.custom_minimum_size.y = min_h
	return p


# --- A · classificação ----------------------------------------------------------------------------

func _build_table() -> void:
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 8)
	_body.add_child(stats)
	var defs := [["fastest", "timer", "Volta mais rápida", UiStyle.G_LAP_BEST], ["passes", "swap", "Ultrapassagens", UiStyle.G_TEXT],
		["stops", "pit", "Paradas no box", UiStyle.G_TEXT], ["sc", "flag", "Safety car", UiStyle.G_SUN], ["out", "wrench", "Abandonos", UiStyle.G_DOWN]]
	for d: Array in defs:
		var t := _tile(String(d[1]), String(d[2]), d[3])
		stats.add_child(t[0])
		_refs[d[0]] = t[1]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	_body.add_child(row)
	var legend := UiStyle.g_caption("Roxo = volta mais rápida da prova · verde = melhor do piloto · ▲▼ = desde o grid · toque num piloto para a ficha")
	legend.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	legend.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	legend.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	legend.clip_text = true
	row.add_child(legend)
	var filt := ScreenKit.segmented(FILTERS, _filter, func(f: String) -> void:
		_filter = f
		(_refs["table"] as RaceDataViews.Table).filter = f
		_refresh_table())
	filt.custom_minimum_size.x = 400
	row.add_child(filt)
	var scroll := DragScroll.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body.add_child(scroll)
	var table := RaceDataViews.Table.new()
	table.setup(sim)
	table.filter = _filter
	table.picked.connect(show_driver)
	scroll.add_child(table)
	_refs["table"] = table


func _refresh_table() -> void:
	var f := sim.fastest_lap_car
	(_refs["fastest"] as Label).text = "—" if f == null else "%s · %s" % [UiStyle.format_time(sim.fastest_lap_time), f.code()]
	(_refs["passes"] as Label).text = str(sim.overtakes_count)
	var stops := 0
	var out := 0
	for car in sim.cars:
		stops += car.pit_stops
		out += int(car.retired)
	(_refs["stops"] as Label).text = str(stops)
	(_refs["sc"] as Label).text = str(sim.control.sc_count) + (" + %d VSC" % sim.control.vsc_count if sim.control.vsc_count > 0 else "")
	(_refs["out"] as Label).text = str(out)
	(_refs["table"] as RaceDataViews.Table).refresh()


# --- B · pit wall ---------------------------------------------------------------------------------

func _build_pit_wall() -> void:
	var h := HBoxContainer.new()
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h.add_theme_constant_override("separation", 12)
	_body.add_child(h)
	var tower_card := ScreenKit.g_card(UiStyle.G_SURFACE, 16, 8, 8)
	tower_card.custom_minimum_size.x = 236
	h.add_child(tower_card)
	var scroll := DragScroll.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tower_card.add_child(scroll)
	var tower := RaceDataViews.Tower.new()
	tower.sim = sim
	tower.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tower.picked.connect(show_driver)
	scroll.add_child(tower)
	_refs["tower"] = tower

	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 10)
	h.add_child(right)
	# piloto + rivais
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	right.add_child(top)
	var me := _card(96)
	me.custom_minimum_size.x = 300
	top.add_child(me)
	var mh := HBoxContainer.new()
	mh.add_theme_constant_override("separation", 14)
	me.add_child(mh)
	var av := Control.new()
	av.custom_minimum_size = Vector2(64, 64)
	av.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mh.add_child(av)
	_refs["avatar"] = av
	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 0)
	mv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mh.add_child(mv)
	var who := _fit(UiStyle.g_caption(""))
	mv.add_child(who)
	_refs["who"] = who
	var ph := HBoxContainer.new()
	ph.add_theme_constant_override("separation", 10)
	mv.add_child(ph)
	var pos := UiStyle.g_label("P1", 46, UiStyle.G_TEXT, "black")
	pos.add_theme_font_override("font", UiStyle.italic_black())
	ph.add_child(pos)
	_refs["pos"] = pos
	var delta := UiStyle.g_label("", 15, UiStyle.G_UP, "black")
	delta.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ph.add_child(delta)
	_refs["delta"] = delta
	for side: String in ["ahead", "behind"]:
		var c := _card(96)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(c)
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 2)
		c.add_child(cv)
		var line1 := HBoxContainer.new()
		cv.add_child(line1)
		line1.add_child(_fit(UiStyle.g_caption("À frente" if side == "ahead" else "Atrás")))
		var trend := _fit(UiStyle.g_label("", 12, UiStyle.G_UP, "black"))
		trend.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		line1.add_child(trend)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		cv.add_child(row)
		var emb := TextureRect.new()
		emb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		emb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		emb.custom_minimum_size = Vector2(30, 30)
		emb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(emb)
		var code := UiStyle.g_label("", 24, UiStyle.G_TEXT, "black")
		code.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(code)
		var gap := _fit(UiStyle.g_label("", 24, UiStyle.G_TEXT, "black"))
		gap.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(gap)
		_refs[side] = [emb, code, gap, trend]
	# ritmo volta a volta
	var lap_card := _card()
	lap_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(lap_card)
	var lv := VBoxContainer.new()
	lap_card.add_child(lv)
	var lh := HBoxContainer.new()
	lv.add_child(lh)
	lh.add_child(UiStyle.g_caption("Ritmo volta a volta"))
	var hint := _fit(UiStyle.g_caption("Mais alta = mais rápida · verde = melhor"))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lh.add_child(hint)
	var bars := RaceDataViews.LapBars.new()
	bars.sim = sim
	bars.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bars.custom_minimum_size.y = 120
	lv.add_child(bars)
	_refs["bars"] = bars
	# pneus da corrida inteira
	var st_card := _card(86)
	right.add_child(st_card)
	var sh := HBoxContainer.new()
	sh.add_theme_constant_override("separation", 18)
	st_card.add_child(sh)
	var sv := VBoxContainer.new()
	sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sv.add_theme_constant_override("separation", 10)
	sh.add_child(sv)
	sv.add_child(_fit(UiStyle.g_caption("Pneus da corrida · tracejado = plano")))
	var strip := RaceDataViews.StintStrip.new()
	strip.sim = sim
	strip.custom_minimum_size.y = 30
	sv.add_child(strip)
	_refs["strip"] = strip
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 0)
	sh.add_child(tv)
	var tcap := UiStyle.g_caption("Pneu atual")
	tcap.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tv.add_child(tcap)
	var tyre := UiStyle.g_label("", 22, UiStyle.G_TEXT, "black")
	tyre.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tv.add_child(tyre)
	_refs["tyre"] = tyre
	# números do piloto
	var chips := HBoxContainer.new()
	chips.add_theme_constant_override("separation", 8)
	right.add_child(chips)
	for d: Array in [["c_best", "timer", "Melhor"], ["c_pass", "swap", "Disputas"], ["c_stops", "pit", "Paradas"],
			["c_pen", "gavel", "Punições"], ["c_dmg", "wrench", "Dano"]]:
		var t := _tile(String(d[1]), String(d[2]), UiStyle.G_TEXT, 16)
		chips.add_child(t[0])
		_refs[d[0]] = t[1]
	_refs["avatar_for"] = null


func _refresh_pit_wall() -> void:
	var car := _selected
	var order := sim.standings()
	var i := order.find(car)
	(_refs["tower"] as RaceDataViews.Tower).selected = car
	(_refs["tower"] as RaceDataViews.Tower).refresh()
	if _refs["avatar_for"] != car:  # foto só muda quando troca o piloto
		_refs["avatar_for"] = car
		var holder: Control = _refs["avatar"]
		for c in holder.get_children():
			c.queue_free()
		holder.add_child(DriverPhotos.make_avatar(car.driver, car.team_color(), 64))
	(_refs["who"] as Label).text = "%s · %s" % [RaceDataViews.surname(car), String(car.team["name"])]
	(_refs["pos"] as Label).text = "—" if car.retired else "P%d" % (i + 1)
	var gained := car.grid_position - i
	var dl: Label = _refs["delta"]
	dl.text = "ABANDONOU" if car.retired else ("▲%d desde o grid" % gained if gained > 0 else ("▼%d desde o grid" % -gained if gained < 0 else "= posição do grid"))
	dl.add_theme_color_override("font_color", UiStyle.G_UP if gained > 0 else (UiStyle.G_DOWN if gained < 0 or car.retired else UiStyle.G_TEXT_2))
	_rival(_refs["ahead"], car, order[i - 1] if i > 0 and not car.retired else null, true)
	_rival(_refs["behind"], car, order[i + 1] if i + 1 < order.size() and not order[i + 1].retired and not car.retired else null, false)
	var bars: RaceDataViews.LapBars = _refs["bars"]
	bars.car = car
	bars.queue_redraw()
	var strip: RaceDataViews.StintStrip = _refs["strip"]
	strip.car = car
	strip.queue_redraw()
	var c: Dictionary = sim.tyres.compounds[car.tyre]
	(_refs["tyre"] as Label).text = "%s · %d V · %d%%" % [String(c["letter"]), car.tyre_laps, roundi(clampf(car.tyre_wear, 0.0, 1.0) * 100.0)]
	(_refs["tyre"] as Label).add_theme_color_override("font_color", RaceDataViews.wear_color(car.tyre_wear))
	var best: Label = _refs["c_best"]
	best.text = "—" if car.best_lap_time == INF else UiStyle.format_time(car.best_lap_time)
	best.add_theme_color_override("font_color", UiStyle.G_LAP_BEST if car == sim.fastest_lap_car else UiStyle.G_TEXT)
	(_refs["c_pass"] as Label).text = "▲%d ▼%d" % [car.passes_made, car.passes_lost]
	(_refs["c_stops"] as Label).text = str(car.pit_stops)
	var pen := car.penalties_total_s + car.penalty_pending_s
	(_refs["c_pen"] as Label).text = "Nenhuma" if pen <= 0.0 else "%d s" % int(pen)
	var dmg := car.damage_loss_s()
	(_refs["c_dmg"] as Label).text = "Nenhum" if dmg <= 0.0 else "−%s s/v" % String.num(dmg, 1).replace(".", ",")


## Rival à frente/atrás: distância agora e tendência (média das 3 últimas voltas).
func _rival(refs: Array, car: CarState, other: CarState, ahead: bool) -> void:
	var emb: TextureRect = refs[0]
	var code: Label = refs[1]
	var gap: Label = refs[2]
	var trend: Label = refs[3]
	if other == null:
		emb.texture = null
		code.text = "—"
		gap.text = ""
		trend.text = ""
		trend.add_theme_color_override("font_color", UiStyle.G_TEXT_3)
		return
	emb.texture = TeamEmblems.get_texture(String(other.team["id"]))
	code.text = other.code()
	var d := absf(sim.gap_to_leader_s(car) - sim.gap_to_leader_s(other))
	gap.text = ("−" if ahead else "+") + ("%.1f s" % d).replace(".", ",")
	var diff := _avg_recent(other) - _avg_recent(car)  # > 0: o seu está mais rápido
	if is_nan(diff) or absf(diff) < 0.05:
		trend.text = "Ritmo igual"
		trend.add_theme_color_override("font_color", UiStyle.G_TEXT_2)
		return
	var v := ("%.1f s/v" % absf(diff)).replace(".", ",")
	if ahead:
		trend.text = ("Chegando " if diff > 0.0 else "Ele abre ") + v
	else:
		trend.text = ("Abrindo " if diff > 0.0 else "Ele chega ") + v
	trend.add_theme_color_override("font_color", UiStyle.G_UP if diff > 0.0 else UiStyle.G_DOWN)


## Média das 3 últimas voltas "limpas" (sem box/safety car); NAN se ainda não há.
func _avg_recent(car: CarState) -> float:
	var sum := 0.0
	var n := 0
	var k := car.lap_times.size() - 1
	while k >= 1 and n < 3:
		var t := car.lap_times[k]
		if t < car.best_lap_time * 1.05:
			sum += t
			n += 1
		k -= 1
	return sum / n if n > 0 else NAN


# --- C · gráficos ---------------------------------------------------------------------------------

func _build_charts() -> void:
	var h := HBoxContainer.new()
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h.add_theme_constant_override("separation", 12)
	_body.add_child(h)
	var left := _card()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(left)
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 10)
	left.add_child(lv)
	var lh := HBoxContainer.new()
	lh.add_theme_constant_override("separation", 10)
	lv.add_child(lh)
	lh.add_child(UiStyle.g_caption("Estratégias · volta 1 a %d" % sim.total_laps))
	lh.add_child(UiStyle.hspacer())
	for comp: String in sim.tyres.dry_compounds():
		var c: Dictionary = sim.tyres.compounds[comp]
		var dot := ColorRect.new()
		dot.color = Color(c["color"])
		dot.custom_minimum_size = Vector2(12, 12)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lh.add_child(dot)
		lh.add_child(UiStyle.g_caption(String(c["letter"])))
	var scroll := DragScroll.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lv.add_child(scroll)
	var strat := RaceDataViews.StrategyChart.new()
	strat.sim = sim
	strat.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strat.custom_minimum_size.y = RaceDataViews.StrategyChart.ROW_H * sim.cars.size() + 4.0
	scroll.add_child(strat)
	_refs["strategy"] = strat

	var right := _card()
	right.custom_minimum_size.x = 620
	h.add_child(right)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 6)
	right.add_child(rv)
	var rh := HBoxContainer.new()
	rh.add_theme_constant_override("separation", 10)
	rv.add_child(rh)
	var cap := UiStyle.g_caption("Volta a volta · top 8 + os seus")
	cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rh.add_child(cap)
	rh.add_child(UiStyle.hspacer())
	var modes := ScreenKit.segmented(CHART_MODES, _chart_mode, func(m: String) -> void:
		_chart_mode = m
		var lc: RaceDataViews.LineChart = _refs["lines"]
		lc.mode = m
		lc.queue_redraw())
	modes.custom_minimum_size.x = 360
	rh.add_child(modes)
	var lines := RaceDataViews.LineChart.new()
	lines.sim = sim
	lines.mode = _chart_mode
	lines.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.add_child(lines)
	_refs["lines"] = lines
