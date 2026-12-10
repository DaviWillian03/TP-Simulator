extends Control
## Patrocínios (mockup v42-4, 2026-11-19): à esquerda o patrocinador PRINCIPAL (com a vaga livre: as 3 ofertas para
## escolher); à direita as 3 vagas SECUNDÁRIAS (livre: "ver 3 ofertas") e o resumo do ano com o progresso das metas.
## Oferta = valor fixo por corrida + bônus por metas; não cumprir só perde o bônus. Marcas fictícias.

var campaign: Campaign
var sp: Sponsorship
var _layer: Control
var _stats: Dictionary = {}


func _ready() -> void:
	campaign = Session.campaign
	if campaign == null:
		Session.open_campaign.call_deferred()
		return
	sp = campaign.sponsors
	_stats = Sponsorship.season_stats(campaign)
	var page := ScreenKit.garage_page(self, campaign.player_team)
	(page["backdrop"] as GarageBackdrop).set_glow(UiStyle.SECTION["spons"], 0.16)
	_layer = page["layer"]
	# v44 Patrocínios B (2026-12-10): a temporada é uma pista; o carro anda uma casa por GP e cada meta dos
	# patrocinadores é uma placa no ponto da temporada em que ela cai no ritmo atual (verde = cumprida; depois da
	# bandeirada = fora do ritmo). Embaixo, as 4 vagas: assinada mostra a marca e o fixo; livre abre as 3 ofertas.
	var R := CampaignFrame.CONTENT
	var gap := 16.0
	var track_h := 400.0
	var tp := PanelContainer.new()
	tp.clip_contents = true
	tp.add_theme_stylebox_override("panel", ScreenKit.glass_box(18, 0, 0))
	tp.position = R.position
	tp.size = Vector2(R.size.x, track_h)
	_layer.add_child(tp)
	tp.add_child(_track(Vector2(R.size.x, track_h)))
	var slots := Sponsorship.slots()
	var sw := (R.size.x - gap * (slots.size() - 1)) / slots.size()
	for i in slots.size():
		var card := _slot_card(String(slots[i]["id"]))
		card.position = Vector2(R.position.x + i * (sw + gap), R.position.y + track_h + gap)
		card.size = Vector2(sw, R.size.y - track_h - gap)
		_layer.add_child(card)
	CampaignFrame.apply(_layer, "spons", true)


## Onde cada meta cai na temporada (0 = 1ª corrida, 1 = bandeirada; >1 = fora do ritmo).
func _goal_t(g: Dictionary, done_frac: float) -> Dictionary:
	var pr := Sponsorship.progress(campaign, g, _stats)
	var paid := bool(g.get("paid", false))
	var t := 1.0
	var state := "open"
	match String(g["type"]):
		"pos":
			state = "ahead" if bool(pr.get("ahead", false)) else "open"
		"best":
			if paid or float(pr["frac"]) >= 1.0:
				state = "done"
				t = done_frac
		_:
			var v := float(pr["value"])
			var tg := maxf(float(pr["target"]), 1.0)
			if paid or v >= tg:
				state = "done"
				t = done_frac
			elif v > 0.0 and done_frac > 0.0:
				t = done_frac * tg / v  # no ritmo atual
				state = "ahead" if t <= 1.0 else "late"
				t = minf(t, 1.12)
			elif done_frac > 0.0:
				state = "late"
				t = 1.12
	return {"t": t, "state": state, "text": "✔" if state == "done" else String(pr["text"])}


func _track(sz: Vector2) -> Control:
	var root := Control.new()
	root.custom_minimum_size = sz
	var total := maxi(Campaign.calendar().size(), 1)
	var done_frac := clampf(float(campaign.round) / total, 0.0, 1.0)
	var tr := _Track.new()
	tr.size = sz
	tr.done = done_frac
	tr.accent = UiStyle.team_accent(campaign.team())
	root.add_child(tr)
	var cap := UiStyle.g_caption("Metas na temporada")
	cap.position = Vector2(22, 18)
	root.add_child(cap)
	# metas agrupadas pelo ponto da pista (as de fim de ano caem todas na bandeirada)
	var groups: Array = []
	for z: Dictionary in Sponsorship.slots():
		var c: Dictionary = sp.contracts.get(z["id"], {})
		for g: Dictionary in c.get("goals", []):
			var info := _goal_t(g, done_frac)
			info["brand"] = String(c["brand"])
			info["goal"] = Sponsorship.goal_text(g)
			info["bonus"] = float(g["bonus"])
			var placed := false
			for grp: Array in groups:
				if absf(float(grp[0]["t"]) - float(info["t"])) < 0.09:
					grp.append(info)
					placed = true
					break
			if not placed:
				groups.append([info])
	var placed_rects: Array[Rect2] = [Rect2(tr.point_at(done_frac) - Vector2(34, 30), Vector2(68, 60))]  # o carro (GP atual)
	var col_of := {"done": UiStyle.G_UP, "ahead": UiStyle.SECTION["spons"], "open": UiStyle.G_DIRECTOR, "late": UiStyle.G_DOWN}
	groups.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]["t"]) > float(y[0]["t"]))  # o quadro da bandeirada primeiro
	for grp: Array in groups:
		var t := float(grp[0]["t"])
		var p := tr.point_at(t)
		tr.flags.append({"p": p, "color": col_of[String(grp[0]["state"])]})
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 4)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for info: Dictionary in grp:
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			row.alignment = BoxContainer.ALIGNMENT_END
			var nv := VBoxContainer.new()
			nv.add_theme_constant_override("separation", -3)
			var nm := UiStyle.g_label(String(info["brand"]), 13, UiStyle.G_TEXT, "black")
			nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			nv.add_child(nm)
			var gl := UiStyle.g_label(String(info["goal"]).to_upper(), 11, UiStyle.G_TEXT_2, "bold")
			gl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			nv.add_child(gl)
			row.add_child(nv)
			var badge := PanelContainer.new()
			badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			badge.add_theme_stylebox_override("panel", UiStyle.g_box(col_of[String(info["state"])], 10, 8, 2))
			badge.add_child(UiStyle.g_label("%s · +%s" % [String(info["text"]), ProjectNotes.num(float(info["bonus"]), 1)], 12, UiStyle.G_INK, "black"))
			row.add_child(badge)
			box.add_child(row)
		var bw := maxf(300.0, box.get_combined_minimum_size().x)
		var h := 47.0 * grp.size()
		box.size = Vector2(bw, h)
		var tries: Array[Vector2] = []
		if t >= 0.97:  # metas de fim de ano: quadro ao lado da bandeirada
			tries.append(Vector2(p.x - bw - 36, clampf(p.y - h * 0.5, 50, sz.y - 16 - h)))
		else:
			var up := Vector2(clampf(p.x - bw * 0.5, 8, sz.x - bw - 8), p.y - 26 - h)
			var down := Vector2(up.x, p.y + 26)
			tries.append_array([up, down] if p.y > sz.y * 0.42 else [down, up])
			for dx in range(60, 900, 60):  # mais para a esquerda, no alto do painel
				tries.append(Vector2(maxf(p.x - bw * 0.5 - dx, 8), 50))
		box.position = tries[0]
		for cand: Vector2 in tries:  # primeira posição que não cobre outro quadro nem sai do painel
			var rr := Rect2(cand, Vector2(bw, h))
			if rr.position.y < 44 or rr.end.y > sz.y - 8 or placed_rects.any(func(o: Rect2) -> bool: return o.intersects(rr)):
				continue
			box.position = cand
			break
		placed_rects.append(Rect2(box.position, Vector2(bw, h)))
		var br := Rect2(box.position, Vector2(bw, h))
		if t < 0.97 and not br.grow(30).has_point(p):  # quadro longe da placa: uma linha liga os dois
			tr.leaders.append([Vector2(clampf(p.x, br.position.x, br.end.x), br.end.y + 4), p])
		root.add_child(box)
	tr.queue_redraw()
	var me := tr.point_at(done_frac)
	var car := PanelContainer.new()
	car.add_theme_stylebox_override("panel", UiStyle.g_box(UiStyle.team_accent(campaign.team()), 22, 0, 0))
	car.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lab := UiStyle.g_label("GP %d" % mini(campaign.round + 1, total), 12, UiStyle.ink_on(UiStyle.team_accent(campaign.team())), "black")
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lab.custom_minimum_size = Vector2(52, 44)
	car.add_child(lab)
	car.position = me - Vector2(26, 22)
	root.add_child(car)
	var sm := sp.year_summary(campaign)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	foot.add_child(UiStyle.g_label("+%s MI" % ProjectNotes.num(float(sm["goal"]), 1), 26, UiStyle.G_UP, "black"))
	var fl := UiStyle.g_label("em bônus ainda em jogo", 12, UiStyle.G_TEXT_2, "black")
	fl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot.add_child(fl)
	var all := ScreenKit.glass_pill_button("Todas as metas")
	all.custom_minimum_size = Vector2(0, 44)
	all.pressed.connect(_open_summary)
	foot.add_child(all)
	foot.position = Vector2(22, sz.y - 62)
	foot.size = Vector2(450, 44)
	root.add_child(foot)
	if groups.is_empty():
		var e := UiStyle.g_label("Nenhuma meta assinada: escolha patrocinadores nas vagas abaixo.", 14, UiStyle.G_TEXT_2, "bold")
		e.position = Vector2(22, 48)
		root.add_child(e)
	return root


## Cartão de vaga: assinada = marca e valor por corrida (tocar abre o contrato); livre = tracejada, abre as 3 ofertas.
func _slot_card(slot_id: String) -> Button:
	var c: Dictionary = sp.contracts.get(slot_id, {})
	var free := c.is_empty()
	var col: Color = UiStyle.SECTION["spons"]
	var b := Button.new()
	b.focus_mode = Control.FOCUS_ALL
	b.clip_contents = true
	for st_name: String in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		var st := UiStyle.g_box(Color(0, 0, 0, 0) if free else Color("#12151c"), 18, 0, 0)
		if st_name.begins_with("hover"):
			st.bg_color = Color(1, 1, 1, 0.06)
		st.set_border_width_all(0 if free and st_name != "focus" else 2)
		st.border_color = Color(1, 1, 1, 0.5) if st_name == "focus" else Color(1, 1, 1, 0.06)
		b.add_theme_stylebox_override(st_name, st)
	if free:
		var dash := _Dashed.new()
		dash.color = col
		dash.set_anchors_preset(Control.PRESET_FULL_RECT)
		b.add_child(dash)
	ScreenKit.press_feedback(b)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 18
	v.offset_top = 16
	v.offset_right = -16
	v.offset_bottom = -14
	var slot_name := String(Sponsorship.slot(slot_id)["name"])
	if free:
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", 6)
		var ic := ScreenKit.icon("plus", 30, col)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(ic)
		var n := UiStyle.g_label(slot_name, 17, UiStyle.G_TEXT, "black")
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(n)
		var o := UiStyle.g_label("vaga livre · 3 ofertas", 12, col, "black")
		o.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(o)
		b.pressed.connect(_open_offers.bind(slot_id))
	else:
		v.add_theme_constant_override("separation", 2)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		h.add_child(ScreenKit.icon("flag", 18, col))
		h.add_child(UiStyle.g_caption(slot_name))
		v.add_child(h)
		var bl := UiStyle.g_label(String(c["brand"]), 18, UiStyle.G_TEXT, "black")
		bl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		v.add_child(bl)
		var sp_ := Control.new()
		sp_.size_flags_vertical = Control.SIZE_EXPAND_FILL
		v.add_child(sp_)
		var val := UiStyle.g_label("%s MI" % ProjectNotes.num(float(c["per_race"]), 2), 30, UiStyle.G_TEXT, "black")
		val.add_theme_font_override("font", UiStyle.italic_black())
		v.add_child(val)
		var goals: Array = c.get("goals", [])
		var paid := goals.filter(func(g: Dictionary) -> bool: return bool(g.get("paid", false))).size()
		v.add_child(UiStyle.g_label("por corrida" + (" · %d/%d metas" % [paid, goals.size()] if not goals.is_empty() else " · garantido"), 12, UiStyle.G_TEXT_2, "black"))
		b.pressed.connect(_open_contract.bind(slot_id))
	b.add_child(v)
	return b


func _open_contract(slot_id: String) -> void:
	var sh := ScreenKit.sheet(String(Sponsorship.slot(slot_id)["name"]), 700)
	(sh["body"] as VBoxContainer).add_child(_contract_card(slot_id, sp.contracts[slot_id], true))
	var note := UiStyle.g_label("Os contratos valem até o fim do ano. Na temporada seguinte chegam 3 ofertas novas para cada vaga.", 12, UiStyle.G_TEXT_3, "bold")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	(sh["body"] as VBoxContainer).add_child(note)
	add_child(sh["root"])


func _open_summary() -> void:
	var sh := ScreenKit.sheet("Metas do ano", 760)
	var s := _summary()
	s.custom_minimum_size = Vector2(0, 360)
	(sh["body"] as VBoxContainer).add_child(s)
	add_child(sh["root"])


func _panel(r: Rect2, content: Control) -> void:
	var p := PanelContainer.new()
	p.clip_contents = true
	p.add_theme_stylebox_override("panel", ScreenKit.glass_box(18, 16, 14))
	p.position = r.position
	p.size = r.size
	p.custom_minimum_size = r.size
	p.add_child(content)
	_layer.add_child(p)


func _money(v: float, digits := 1) -> String:
	return "US$ %s mi" % ProjectNotes.num(v, digits)


func _scroll(inner: Control) -> DragScroll:
	var s := DragScroll.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(inner)
	return s


## Cartão de oferta: marca, tipo, fixo por corrida e as metas com o bônus; botão ASSINAR.
func _offer_card(slot_id: String, o: Dictionary) -> Control:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UiStyle.g_box(UiStyle.G_GLASS_TILE, 14, 14, 10))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	p.add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", -3)
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.add_child(UiStyle.g_caption("%s · %s" % [String(o["kind_name"]), String(o["category"])]))
	var bl := UiStyle.g_label(String(o["brand"]), 19, UiStyle.G_TEXT, "black")
	bl.clip_text = true
	names.add_child(bl)
	names.add_child(UiStyle.g_label("%s por corrida · %s no ano" % [_money(float(o["per_race"]), 2), _money(float(o["per_race"]) * Campaign.calendar().size(), 0)], 13, UiStyle.G_TEXT, "black"))
	h.add_child(names)
	var go := CutButton.new()
	go.text = "ASSINAR"
	go.custom_minimum_size = Vector2(120, 44)
	go.add_theme_font_size_override("font_size", UiStyle.fs(14))
	go.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	go.pressed.connect(_on_accept.bind(slot_id, String(o["key"])))
	h.add_child(go)
	v.add_child(h)
	var goals: Array = o["goals"]
	if goals.is_empty():
		v.add_child(_goal_line("Sem metas", "—", UiStyle.G_TEXT_3))
	for g: Dictionary in goals:
		v.add_child(_goal_line(Sponsorship.goal_text(g), "+ %s" % _money(float(g["bonus"])), UiStyle.G_UP))
	return p


func _goal_line(text: String, value: String, col: Color) -> HBoxContainer:
	var h := HBoxContainer.new()
	var l := UiStyle.g_label(text, 13, UiStyle.G_TEXT_2, "bold")
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	h.add_child(UiStyle.g_label(value, 13, col, "black"))
	return h


## Contrato assinado: marca, fixo e metas com a barra de progresso.
func _contract_card(slot_id: String, c: Dictionary, big: bool) -> Control:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UiStyle.g_box(UiStyle.G_GLASS_TILE, 14, 14, 10))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	var h := HBoxContainer.new()
	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", -3)
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if slot_id != "main":
		names.add_child(UiStyle.g_caption(String(Sponsorship.slot(slot_id)["name"])))
	names.add_child(UiStyle.g_label(String(c["brand"]), 22 if big else 16, UiStyle.G_TEXT, "black"))
	h.add_child(names)
	h.add_child(UiStyle.g_label("%s / corrida" % _money(float(c["per_race"]), 2), 16 if big else 14, UiStyle.G_TEXT, "black"))
	v.add_child(h)
	for g: Dictionary in c.get("goals", []):
		v.add_child(_progress_row(g, true))
	if (c.get("goals", []) as Array).is_empty():
		v.add_child(UiStyle.g_label("Contrato garantido: sem metas.", 12, UiStyle.G_TEXT_3, "bold"))
	return p


## Meta com progresso: texto, barra e "6/10" (✔ quando paga).
func _progress_row(g: Dictionary, with_bonus: bool, brand := "") -> Control:
	var pr := Sponsorship.progress(campaign, g, _stats)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var txt := Sponsorship.goal_text(g) + ("  + %s" % _money(float(g["bonus"])) if with_bonus else "")
	if brand != "":
		txt = "%s · %s" % [brand, txt]
	var l := UiStyle.g_label(txt, 12, UiStyle.G_TEXT_2, "bold")
	l.custom_minimum_size = Vector2(330 if brand != "" else 250, 0)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.add_child(l)
	var bar := _Bar.new()
	bar.value = 1.0 if bool(g.get("paid", false)) else float(pr["frac"])
	bar.color = UiStyle.G_UP if bool(g.get("paid", false)) or float(pr["frac"]) >= 1.0 else UiStyle.G_DIRECTOR
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(bar)
	var right := "✔" if bool(g.get("paid", false)) else String(pr["text"])
	var rl := UiStyle.g_label(right, 12, UiStyle.G_UP if bool(g.get("paid", false)) else UiStyle.G_TEXT, "black")
	rl.custom_minimum_size = Vector2(64, 0)
	rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(rl)
	return h


# --- secundários --------------------------------------------------------------------------------------

func _open_offers(slot_id: String) -> void:
	var sh := ScreenKit.sheet("Vaga %s · 3 ofertas" % String(Sponsorship.slot(slot_id)["name"]).to_lower(), 760)
	if slot_id == "main":
		(sh["body"] as VBoxContainer).add_child(UiStyle.g_label("Metas mais ousadas pagam mais. Não cumprir = só perde o bônus.", 12, UiStyle.G_TEXT_3, "bold"))
	var body: VBoxContainer = sh["body"]
	for o: Dictionary in sp.offers_for(campaign, slot_id):
		body.add_child(_offer_card(slot_id, o))
	add_child(sh["root"])


# --- resumo do ano ----------------------------------------------------------------------------------------

func _summary() -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.add_child(UiStyle.g_caption("No ano · progresso das metas"))
	var sm := sp.year_summary(campaign)
	v.add_child(_goal_line("Fixo que ainda entra (%d corridas)" % campaign.races_left_in_season(), _money(float(sm["guaranteed"])), UiStyle.G_TEXT))
	v.add_child(_goal_line("Bônus já ganho", _money(float(sm["secured"])), UiStyle.G_UP))
	v.add_child(_goal_line("Bônus em jogo", _money(float(sm["goal"])), UiStyle.G_TEXT))
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	for z: Dictionary in Sponsorship.slots():
		var c: Dictionary = sp.contracts.get(z["id"], {})
		for g: Dictionary in c.get("goals", []):
			if not bool(g.get("paid", false)):
				list.add_child(_progress_row(g, false, String(c["brand"])))
	if list.get_child_count() == 0:
		list.add_child(UiStyle.g_label("Nenhuma meta em aberto.", 12, UiStyle.G_TEXT_3, "bold"))
	v.add_child(_scroll(list))
	return v


func _on_accept(slot_id: String, key: String) -> void:
	var r := sp.accept(campaign, slot_id, key)
	if r["ok"]:
		campaign.save()
	Session.open_campaign_sponsors()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Session.open_campaign_hub()


class _Bar:
	extends Control
	var value := 0.5
	var color := Color.WHITE

	func _init() -> void:
		custom_minimum_size = Vector2(0, 8)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_style_box(UiStyle.g_box(Color(1, 1, 1, 0.1), 4, 0, 0), Rect2(Vector2.ZERO, size))
		if value > 0.0:
			draw_style_box(UiStyle.g_box(color, 4, 0, 0), Rect2(Vector2.ZERO, Vector2(size.x * clampf(value, 0.04, 1.0), size.y)))


## Pista da temporada: curva larga, faixa tracejada, trecho já corrido na cor da equipe e as placas das metas.
class _Track:
	extends Control
	var done := 0.0
	var accent := Color.WHITE
	var flags: Array = []
	var leaders: Array = []
	const PTS := [Vector2(0.07, 0.72), Vector2(0.2, 0.42), Vector2(0.37, 0.38), Vector2(0.49, 0.62), Vector2(0.61, 0.78),
		Vector2(0.75, 0.52), Vector2(0.87, 0.36), Vector2(0.95, 0.66)]

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _curve() -> PackedVector2Array:
		var c := Curve2D.new()
		for i in PTS.size():
			var p: Vector2 = PTS[i] * size
			var prev: Vector2 = PTS[maxi(i - 1, 0)] * size
			var nxt: Vector2 = PTS[mini(i + 1, PTS.size() - 1)] * size
			var tan := (nxt - prev) * 0.22
			c.add_point(p, -tan, tan)
		return c.tessellate_even_length(5, 6.0)

	## Ponto da pista na fração t (t > 1 sai depois da bandeirada, à direita).
	func point_at(t: float) -> Vector2:
		var pts := _curve()
		if t > 1.0:
			return pts[pts.size() - 1] + Vector2(size.x * 0.035, 0) * (t - 1.0) / 0.12
		var i := clampi(roundi(t * (pts.size() - 1)), 0, pts.size() - 1)
		return pts[i]

	func _draw() -> void:
		var pts := _curve()
		draw_polyline(pts, Color("#2a2f3a"), 28.0, true)
		var n := clampi(roundi(done * (pts.size() - 1)), 0, pts.size() - 1)
		if n > 0:
			draw_polyline(pts.slice(0, n + 1), Color(accent, 0.55), 28.0, true)
		for i in range(0, pts.size() - 1, 4):  # faixa central tracejada
			if i % 8 == 0:
				draw_line(pts[i], pts[mini(i + 3, pts.size() - 1)], Color(1, 1, 1, 0.3), 2.0)
		var end := pts[pts.size() - 1]  # bandeirada quadriculada
		for k in 6:
			for j in 2:
				var sq := Rect2(end + Vector2(-12 + j * 12, -36 + k * 12), Vector2(12, 12))
				draw_rect(sq, Color.WHITE if (k + j) % 2 == 0 else Color("#111"))
		for l: Array in leaders:
			draw_dashed_line(l[0], l[1], Color(1, 1, 1, 0.35), 2.0, 6.0)
		for f: Dictionary in flags:
			draw_circle(f["p"], 15.0, f["color"])
			draw_arc(f["p"], 15.0, 0.0, TAU, 32, Color("#0b0d11"), 3.0, true)


## Contorno tracejado da vaga livre.
class _Dashed:
	extends Control
	var color := Color.WHITE

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := Rect2(Vector2(5, 5), size - Vector2(10, 10))
		var c := Color(color, 0.8)
		for edge: Array in [[r.position, Vector2(r.end.x, r.position.y)], [Vector2(r.end.x, r.position.y), r.end],
				[r.end, Vector2(r.position.x, r.end.y)], [Vector2(r.position.x, r.end.y), r.position]]:
			draw_dashed_line(edge[0], edge[1], c, 2.0, 10.0)
