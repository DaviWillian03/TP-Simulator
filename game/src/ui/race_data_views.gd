class_name RaceDataViews
extends RefCounted
## Peças desenhadas do menu DADOS (v45, decisão de 2026-12-11): tabela da classificação, torre do pit wall,
## ritmo volta a volta, faixa de pneus, gráfico de estratégias e gráfico de posições/distância/ritmo.
## Tudo desenhado com _draw() (um nó por peça): 22 linhas com 11 colunas em Labels seriam ~250 nós atualizados
## a cada refresh; desenhando, cada peça é um nó só e cabe qualquer número de colunas.
## Cores e fontes vêm do UiStyle; os textos saem em caixa alta como no resto do jogo.


## Texto em caixa alta numa posição (y = topo da linha de altura `h`, centralizado na vertical).
static func text(ci: CanvasItem, s: String, x: float, y: float, w: float, h: float, size: int, color: Color,
		align := HORIZONTAL_ALIGNMENT_LEFT, font: Font = UiStyle.G_BOLD) -> void:
	var fsz := UiStyle.fs(size)
	var asc := font.get_ascent(fsz)
	var desc := font.get_descent(fsz)
	var base := y + (h - (asc + desc)) * 0.5 + asc
	ci.draw_string(font, Vector2(x, base), s.to_upper(), align, w, fsz, color, TextServer.JUSTIFICATION_NONE,
		TextServer.DIRECTION_AUTO, TextServer.ORIENTATION_HORIZONTAL)


## Pneu: círculo escuro com aro na cor do composto e a letra.
static func tyre(ci: CanvasItem, sim: RaceSim, compound: String, center: Vector2, r: float) -> void:
	if not sim.tyres.compounds.has(compound):
		return
	var c: Dictionary = sim.tyres.compounds[compound]
	ci.draw_circle(center, r, UiStyle.G_INK)
	ci.draw_arc(center, r - 1.5, 0.0, TAU, 28, Color(c["color"]), 3.0, true)
	text(ci, String(c["letter"]), center.x - r, center.y - r, r * 2.0, r * 2.0, 10, UiStyle.G_TEXT, HORIZONTAL_ALIGNMENT_CENTER, UiStyle.G_BLACK)


static func tyre_color(sim: RaceSim, compound: String) -> Color:
	return Color(sim.tyres.compounds[compound]["color"]) if sim.tyres.compounds.has(compound) else UiStyle.G_TEXT_OFF


## Stints da corrida: [[composto, voltas, planejado?], ...] — os que já acabaram, o atual e (só dos seus) o plano.
static func stints_of(sim: RaceSim, car: CarState, with_plan: bool) -> Array:
	var out := []
	for st: Dictionary in car.stints:
		out.append([String(st["compound"]), int(st["laps"]), false])
	if not car.retired:
		out.append([car.tyre, car.tyre_laps, false])
	if with_plan and car.is_player and not car.player_plan.is_empty() and not car.finished and not car.retired:
		# o plano do engenheiro: o resto do pneu atual até a parada planejada e os stints seguintes
		var plan: Array = car.player_plan.get("stints", [])
		var stops := RaceStrategy.stop_laps(car.player_plan)
		var done := car.laps_done
		var i := car.pit_stops
		var cur_end := int(stops[i]) if i < stops.size() else sim.total_laps
		if cur_end > done:
			out.append([car.tyre, cur_end - done, true])
		for j in range(i + 1, plan.size()):
			var from := maxi(int(stops[j - 1]), done)
			var to := int(stops[j]) if j < stops.size() else sim.total_laps
			if to > from:
				out.append([String(plan[j]["compound"]), to - from, true])
	return out


## Estado do carro em uma palavra + cor (tabela e torre).
static func state_of(car: CarState) -> Array:
	if car.retired:
		return ["ABANDONOU", UiStyle.G_TEXT_OFF]
	if car.finished:
		return ["CHEGOU", UiStyle.G_TEXT_2]
	if car.in_pit:
		return ["BOX", UiStyle.G_ENGINEER]
	if car.stall_s > 0.0:
		return ["RODOU", UiStyle.G_WARN]
	if car.punctured:
		return ["PNEU FURADO", UiStyle.G_BAD]
	if car.drive_through:
		return ["DRIVE-THROUGH", UiStyle.G_BAD]
	if car.penalty_pending_s > 0.0:
		return ["+%d S" % int(car.penalty_pending_s), UiStyle.G_WARN]
	if car.pass_idx >= 0:
		return ["ULTRAPASSANDO", UiStyle.G_UP]
	if car.damage_loss_s() > 0.0:
		return ["DANO", UiStyle.G_DOWN]
	return ["", UiStyle.G_TEXT]


static func surname(car: CarState) -> String:
	var parts := String(car.driver["name"]).split(" ")
	return parts[parts.size() - 1]


static func wear_color(w: float) -> Color:
	return UiStyle.G_UP if w < 0.45 else (UiStyle.G_WARN if w < 0.7 else UiStyle.G_BAD)


static func fmt_gap(s: float) -> String:
	return ("+%.1f" % s).replace(".", ",")


# --- A · tabela da classificação ------------------------------------------------------------------

class Table extends Control:
	signal picked(car: CarState)

	const ROW_H := 34.0
	const HEAD_H := 26.0
	## [título, largura de referência, alinhamento]
	const COLS := [["POS", 44, 0], ["", 40, 0], ["PILOTO", 236, 0], ["INTERV.", 84, 2], ["LÍDER", 84, 2], ["ÚLTIMA", 104, 2],
		["MELHOR", 104, 2], ["PNEU · DESGASTE", 156, 0], ["ESTRATÉGIA", 168, 0], ["PAR.", 46, 2], ["", 150, 0]]

	var sim: RaceSim
	var filter := "all"  ## all | near | mine
	var rows: Array[CarState] = []
	var _box := StyleBoxFlat.new()

	func setup(p_sim: RaceSim) -> void:
		sim = p_sim
		mouse_filter = Control.MOUSE_FILTER_PASS
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_box.set_corner_radius_all(6)

	func refresh() -> void:
		var order := sim.standings()
		rows.clear()
		var mine: Array[int] = []
		for i in order.size():
			if order[i].is_player:
				mine.append(i)
		for i in order.size():
			var keep := true
			if filter == "mine":
				keep = order[i].is_player
			elif filter == "near":
				keep = false
				for m in mine:
					keep = keep or absi(i - m) <= 3
			if keep:
				rows.append(order[i])
		custom_minimum_size.y = HEAD_H + ROW_H * rows.size() + 4.0
		queue_redraw()

	var _press := Vector2.INF

	func _gui_input(event: InputEvent) -> void:
		var mb := event as InputEventMouseButton
		if mb == null or mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			_press = mb.position
			return
		var r := int((mb.position.y - HEAD_H) / ROW_H)
		if mb.position.distance_to(_press) < DragScroll.DEADZONE and mb.position.y > HEAD_H and r >= 0 and r < rows.size():
			picked.emit(rows[r])  # toque (não arrasto da lista)

	func _col_x() -> Array:
		var total := 0.0
		for c: Array in COLS:
			total += float(c[1])
		var k := size.x / total
		var xs := [0.0]
		for c: Array in COLS:
			xs.append(float(xs[xs.size() - 1]) + float(c[1]) * k)
		return xs

	func _draw() -> void:
		if sim == null:
			return
		var xs := _col_x()
		for c in COLS.size():
			var col: Array = COLS[c]
			var w := float(xs[c + 1]) - float(xs[c])
			RaceDataViews.text(self, String(col[0]), float(xs[c]) + 6.0, 0.0, w - 12.0, HEAD_H, 11, UiStyle.G_TEXT_3,
				HORIZONTAL_ALIGNMENT_RIGHT if int(col[2]) == 2 else HORIZONTAL_ALIGNMENT_LEFT)
		var order := sim.standings()
		var prev_gap := {}
		for i in order.size():
			prev_gap[order[i]] = sim.gap_to_leader_s(order[i - 1]) if i > 0 else 0.0
		for r in rows.size():
			_draw_row(rows[r], order.find(rows[r]), HEAD_H + r * ROW_H, xs, float(prev_gap[rows[r]]))

	func _draw_row(car: CarState, i: int, y: float, xs: Array, ahead_gap: float) -> void:
		var accent := UiStyle.team_accent(car.team)
		var cw := func(c: int) -> float: return float(xs[c + 1]) - float(xs[c])
		var cx := func(c: int) -> float: return float(xs[c]) + 6.0
		draw_line(Vector2(0, y), Vector2(size.x, y), UiStyle.G_OFF, 1.0)
		if car.is_player:
			draw_rect(Rect2(0, y, size.x, ROW_H), UiStyle.team_glass(accent, 0.32))
			draw_rect(Rect2(0, y, 4, ROW_H), accent)
		var off := car.retired
		var ink := UiStyle.G_TEXT_OFF if off else UiStyle.G_TEXT
		# posição
		_box.bg_color = UiStyle.G_SURFACE_PRESS if off else accent
		draw_style_box(_box, Rect2(cx.call(0), y + 5, 30, ROW_H - 10))
		RaceDataViews.text(self, "–" if off else str(i + 1), cx.call(0), y, 30, ROW_H, 14,
			UiStyle.G_TEXT if off else UiStyle.ink_on(accent), HORIZONTAL_ALIGNMENT_CENTER, UiStyle.G_BLACK)
		# ganho desde o grid
		var gained := car.grid_position - i
		if not off:
			var g_txt := "▲%d" % gained if gained > 0 else ("▼%d" % -gained if gained < 0 else "–")
			var g_col := UiStyle.G_UP if gained > 0 else (UiStyle.G_DOWN if gained < 0 else UiStyle.G_TEXT_OFF)
			RaceDataViews.text(self, g_txt, cx.call(1), y, cw.call(1) - 6, ROW_H, 12, g_col)
		# piloto: emblema + nome (os seus com nome inteiro)
		var tex := TeamEmblems.get_texture(String(car.team["id"]))
		if tex != null:
			draw_texture_rect(tex, Rect2(cx.call(2), y + 6, ROW_H - 12, ROW_H - 12), false, Color(1, 1, 1, 0.5 if off else 1.0))
		var name := car.display_name() if car.is_player else RaceDataViews.surname(car)
		RaceDataViews.text(self, name, cx.call(2) + ROW_H - 4, y, cw.call(2) - ROW_H, ROW_H, 15, ink, HORIZONTAL_ALIGNMENT_LEFT, UiStyle.G_BLACK)
		# intervalo e diferença para o líder
		var behind := sim.laps_behind_leader(car)
		var gap := sim.gap_to_leader_s(car)
		var interval := "LÍDER" if i == 0 else ("+%d V" % behind if behind > 0 else RaceDataViews.fmt_gap(gap - ahead_gap))
		if off:
			interval = "FORA"
		RaceDataViews.text(self, interval, cx.call(3), y, cw.call(3) - 12, ROW_H, 14, ink, HORIZONTAL_ALIGNMENT_RIGHT)
		var lead := "—" if i == 0 or off else ("+%d V" % behind if behind > 0 else RaceDataViews.fmt_gap(gap))
		RaceDataViews.text(self, lead, cx.call(4), y, cw.call(4) - 12, ROW_H, 14, UiStyle.G_TEXT_2, HORIZONTAL_ALIGNMENT_RIGHT)
		# última volta (roxo = mais rápida da prova; verde = melhor do piloto) e melhor
		var fastest := car == sim.fastest_lap_car
		var last_col := ink
		if car.last_lap_time > 0.0 and car.lap_times.size() > 1:
			if fastest and is_equal_approx(car.last_lap_time, sim.fastest_lap_time):
				last_col = UiStyle.G_LAP_BEST
			elif is_equal_approx(car.last_lap_time, car.best_lap_time):
				last_col = UiStyle.G_LAP_PB
		RaceDataViews.text(self, "—" if car.lap_times.is_empty() else UiStyle.format_time(car.last_lap_time), cx.call(5), y,
			cw.call(5) - 12, ROW_H, 14, last_col, HORIZONTAL_ALIGNMENT_RIGHT)
		RaceDataViews.text(self, "—" if car.best_lap_time == INF else UiStyle.format_time(car.best_lap_time), cx.call(6), y,
			cw.call(6) - 12, ROW_H, 14, UiStyle.G_LAP_BEST if fastest else UiStyle.G_TEXT_2, HORIZONTAL_ALIGNMENT_RIGHT)
		# pneu atual: letra, voltas e desgaste
		if not off:
			var tx: float = cx.call(7)
			RaceDataViews.tyre(self, sim, car.tyre, Vector2(tx + 11, y + ROW_H * 0.5), 11.0)
			RaceDataViews.text(self, "%d V" % car.tyre_laps, tx + 28, y, 46, ROW_H, 13, UiStyle.G_TEXT_2)
			var bw: float = cw.call(7) - 92.0
			var w := clampf(car.tyre_wear, 0.0, 1.0)
			draw_rect(Rect2(tx + 76, y + ROW_H * 0.5 - 3, bw, 6), UiStyle.G_SURFACE_HOVER)
			draw_rect(Rect2(tx + 76, y + ROW_H * 0.5 - 3, bw * w, 6), RaceDataViews.wear_color(w))
		# estratégia: uma barra por stint, comprimento = voltas
		var sx: float = cx.call(8)
		var k: float = (cw.call(8) - 14.0) / maxf(1.0, float(sim.total_laps))
		for st: Array in RaceDataViews.stints_of(sim, car, false):
			var w2 := maxf(2.0, float(st[1]) * k - 2.0)
			draw_rect(Rect2(sx, y + ROW_H * 0.5 - 4, w2, 8), RaceDataViews.tyre_color(sim, String(st[0])))
			sx += w2 + 2.0
		RaceDataViews.text(self, str(car.pit_stops), cx.call(9), y, cw.call(9) - 12, ROW_H, 14, ink, HORIZONTAL_ALIGNMENT_RIGHT)
		var state := RaceDataViews.state_of(car)
		if String(state[0]) != "" and not off:
			var font := UiStyle.G_BLACK
			var tw := font.get_string_size(String(state[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.fs(11)).x + 16.0
			_box.bg_color = Color(state[1], 0.18)
			draw_style_box(_box, Rect2(cx.call(10), y + 7, tw, ROW_H - 14))
			RaceDataViews.text(self, String(state[0]), cx.call(10), y, tw, ROW_H, 11, state[1], HORIZONTAL_ALIGNMENT_CENTER, font)


# --- B · torre do pit wall ------------------------------------------------------------------------

class Tower extends Control:
	signal picked(car: CarState)

	const ROW_H := 24.0

	var sim: RaceSim
	var selected: CarState
	var _order: Array[CarState] = []

	func refresh() -> void:
		_order = sim.standings()
		custom_minimum_size.y = ROW_H * _order.size()
		queue_redraw()

	var _press := Vector2.INF

	func _gui_input(event: InputEvent) -> void:
		var mb := event as InputEventMouseButton
		if mb == null or mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			_press = mb.position
			return
		var r := int(mb.position.y / ROW_H)
		if mb.position.distance_to(_press) < DragScroll.DEADZONE and r >= 0 and r < _order.size():
			picked.emit(_order[r])

	func _draw() -> void:
		for i in _order.size():
			var car := _order[i]
			var y := i * ROW_H
			var accent := UiStyle.team_accent(car.team)
			if car == selected:
				draw_rect(Rect2(0, y + 1, size.x, ROW_H - 2), accent)
			elif car.is_player:
				draw_rect(Rect2(0, y + 1, size.x, ROW_H - 2), UiStyle.team_glass(accent, 0.3))
			var ink := UiStyle.ink_on(accent) if car == selected else (UiStyle.G_TEXT_OFF if car.retired else UiStyle.G_TEXT)
			RaceDataViews.text(self, "–" if car.retired else str(i + 1), 0, y, 24, ROW_H, 12, ink if car == selected else UiStyle.G_TEXT_3, HORIZONTAL_ALIGNMENT_RIGHT)
			draw_rect(Rect2(30, y + 5, 4, ROW_H - 10), accent if car != selected else ink)
			RaceDataViews.text(self, car.code(), 40, y, 60, ROW_H, 13, ink, HORIZONTAL_ALIGNMENT_LEFT, UiStyle.G_BLACK)
			var gap := "LÍDER" if i == 0 else ("FORA" if car.retired else RaceDataViews.fmt_gap(sim.gap_to_leader_s(car)))
			if i > 0 and not car.retired and sim.laps_behind_leader(car) > 0:
				gap = "+%d V" % sim.laps_behind_leader(car)
			RaceDataViews.text(self, gap, 90, y, size.x - 128, ROW_H, 11, ink if car == selected else UiStyle.G_TEXT_2, HORIZONTAL_ALIGNMENT_RIGHT)
			if not car.retired:
				RaceDataViews.tyre(self, sim, car.tyre, Vector2(size.x - 14, y + ROW_H * 0.5), 9.0)


# --- B · ritmo volta a volta ----------------------------------------------------------------------

class LapBars extends Control:
	const MAX_BARS := 30
	var sim: RaceSim
	var car: CarState

	func _draw() -> void:
		if car == null:
			return
		var times := car.lap_times
		var n := mini(times.size(), MAX_BARS)
		if n == 0:
			RaceDataViews.text(self, "As voltas aparecem aqui assim que ele completar a primeira.", 0, 0, size.x, size.y, 14, UiStyle.G_TEXT_3, HORIZONTAL_ALIGNMENT_CENTER)
			return
		var first := times.size() - n
		var best := INF
		for t in times:
			best = minf(best, t)
		var slot := size.x / float(MAX_BARS)
		var bottom := size.y - 18.0
		var top_pad := 20.0
		for k in n:
			var lap := first + k + 1
			var t := times[first + k]
			var x := k * slot
			var slow := t > best * 1.06  # volta de box, safety car ou largada
			var h := 14.0 if slow else clampf(1.0 - (t - best) / 2.5, 0.08, 1.0) * (bottom - top_pad)
			var col := UiStyle.G_SURFACE_PRESS if slow else (UiStyle.G_LAP_PB if is_equal_approx(t, best) else UiStyle.team_accent(car.team))
			draw_rect(Rect2(x + 2, bottom - h, slot - 6, h), col)
			if is_equal_approx(t, best):
				RaceDataViews.text(self, UiStyle.format_time(t), x - 30, bottom - h - 18, slot + 56, 16, 11, UiStyle.G_LAP_PB, HORIZONTAL_ALIGNMENT_CENTER)
			if n <= 20 or lap % 2 == 0:
				RaceDataViews.text(self, str(lap), x, bottom + 2, slot - 4, 16, 10, UiStyle.G_TEXT_OFF, HORIZONTAL_ALIGNMENT_CENTER)


# --- B · pneus da corrida inteira -----------------------------------------------------------------

class StintStrip extends Control:
	var sim: RaceSim
	var car: CarState
	var _box := StyleBoxFlat.new()

	func _draw() -> void:
		if car == null:
			return
		_box.set_corner_radius_all(7)
		var k := size.x / maxf(1.0, float(sim.total_laps))
		var x := 0.0
		for st: Array in RaceDataViews.stints_of(sim, car, true):
			var w := maxf(6.0, float(st[1]) * k - 3.0)
			var col := RaceDataViews.tyre_color(sim, String(st[0]))
			var letter := String(sim.tyres.compounds[String(st[0])]["letter"]) if sim.tyres.compounds.has(String(st[0])) else "?"
			if bool(st[2]):  # plano do engenheiro: tracejado
				_box.bg_color = Color(col, 0.12)
				_box.border_color = col
				_box.set_border_width_all(2)
				draw_style_box(_box, Rect2(x, 0, w, size.y))
				RaceDataViews.text(self, "PLANO %s · %d V" % [letter, int(st[1])], x + 8, 0, w - 10, size.y, 12, col)
			else:
				_box.bg_color = col
				_box.set_border_width_all(0)
				draw_style_box(_box, Rect2(x, 0, w, size.y))
				if w > 40:
					RaceDataViews.text(self, "%s · %d V" % [letter, int(st[1])], x + 8, 0, w - 10, size.y, 12, UiStyle.ink_on(col), HORIZONTAL_ALIGNMENT_LEFT, UiStyle.G_BLACK)
			x += w + 3.0
		var now := clampf(float(car.laps_done) / maxf(1.0, float(sim.total_laps)), 0.0, 1.0) * size.x
		draw_rect(Rect2(now - 1, -6, 2, size.y + 12), UiStyle.G_TEXT)


# --- C · estratégias de todos ---------------------------------------------------------------------

class StrategyChart extends Control:
	const ROW_H := 21.0
	var sim: RaceSim

	func _draw() -> void:
		var order := sim.standings()
		var left := 70.0
		var w := size.x - left - 6.0
		var k := w / maxf(1.0, float(sim.total_laps))
		for i in order.size():
			var car := order[i]
			var y := i * ROW_H
			if car.is_player:
				draw_rect(Rect2(0, y, size.x, ROW_H), UiStyle.team_glass(UiStyle.team_accent(car.team), 0.3))
			RaceDataViews.text(self, str(i + 1), 0, y, 20, ROW_H, 11, UiStyle.G_TEXT_3, HORIZONTAL_ALIGNMENT_RIGHT)
			RaceDataViews.text(self, car.code(), 26, y, 44, ROW_H, 12, UiStyle.G_TEXT_OFF if car.retired else UiStyle.G_TEXT, HORIZONTAL_ALIGNMENT_LEFT, UiStyle.G_BLACK)
			var x := left
			for st: Array in RaceDataViews.stints_of(sim, car, false):
				var sw := maxf(2.0, float(st[1]) * k - 2.0)
				draw_rect(Rect2(x, y + 4, sw, ROW_H - 8), RaceDataViews.tyre_color(sim, String(st[0])))
				x += sw + 2.0
		var now := left + clampf(float(sim.leader().laps_done) / maxf(1.0, float(sim.total_laps)), 0.0, 1.0) * w
		draw_rect(Rect2(now - 1, -4, 2, order.size() * ROW_H + 8), UiStyle.G_TEXT)


# --- C · posições / distância / ritmo volta a volta -----------------------------------------------

class LineChart extends Control:
	var sim: RaceSim
	var mode := "pos"  ## pos | gap | pace

	func _shown() -> Array[CarState]:
		var out: Array[CarState] = []
		var order := sim.standings()
		for i in order.size():
			if i < 8 or order[i].is_player:
				out.append(order[i])
		return out

	func _series(car: CarState) -> PackedFloat32Array:
		var out := PackedFloat32Array()
		match mode:
			"pos":
				for p in car.lap_positions:
					out.append(float(p))
			"gap":
				out = car.lap_gaps
			_:
				out = car.lap_times
		return out

	func _draw() -> void:
		var left := 44.0
		var right := 50.0
		var top := 8.0
		var bottom := 22.0
		var w := size.x - left - right
		var h := size.y - top - bottom
		var laps := maxi(1, sim.leader().laps_done)
		var cars := _shown()
		var lo := 1.0
		var hi := float(sim.cars.size())
		if mode != "pos":
			lo = INF
			hi = -INF
			for car in cars:
				var s := _series(car)
				for j in s.size():
					if mode == "pace" and (j == 0 or s[j] > car.best_lap_time * 1.06):
						continue  # largada e voltas de box/safety car achatariam o gráfico
					lo = minf(lo, s[j])
					hi = maxf(hi, s[j])
			if lo == INF:
				RaceDataViews.text(self, "Os gráficos aparecem depois da primeira volta.", 0, 0, size.x, size.y, 14, UiStyle.G_TEXT_3, HORIZONTAL_ALIGNMENT_CENTER)
				return
			if mode == "gap":
				lo = 0.0
				hi = minf(maxf(hi, 5.0), 90.0)
			else:
				hi = minf(hi, lo + 4.0)
		var to_y := func(v: float) -> float: return top + clampf((v - lo) / maxf(hi - lo, 0.001), 0.0, 1.0) * h
		var to_x := func(lap: int) -> float: return left + float(lap) / float(laps) * w
		# grade
		for g in 5:
			var v := lerpf(lo, hi, g / 4.0)
			var y: float = to_y.call(v)
			draw_line(Vector2(left, y), Vector2(left + w, y), UiStyle.G_OFF, 1.0)
			var lbl := "P%d" % roundi(v) if mode == "pos" else (RaceDataViews.fmt_gap(v) if mode == "gap" else UiStyle.format_time(v))
			RaceDataViews.text(self, lbl, 0, y - 8, left - 6 if mode != "pace" else left + 20, 16, 10, UiStyle.G_TEXT_OFF, HORIZONTAL_ALIGNMENT_RIGHT)
		var step := maxi(1, laps / 8)
		for lap in range(0, laps + 1, step):
			RaceDataViews.text(self, str(lap), to_x.call(lap) - 15, top + h + 4, 30, 16, 10, UiStyle.G_TEXT_OFF, HORIZONTAL_ALIGNMENT_CENTER)
		# linhas (os seus por último e mais grossas)
		cars.sort_custom(func(a: CarState, b: CarState) -> bool: return int(a.is_player) < int(b.is_player))
		for car in cars:
			var s := _series(car)
			var pts := PackedVector2Array()
			if mode == "pos":
				pts.append(Vector2(to_x.call(0), to_y.call(float(car.grid_position + 1))))
			for j in s.size():
				if mode == "pace" and (j == 0 or s[j] > car.best_lap_time * 1.06):
					continue
				pts.append(Vector2(to_x.call(j + 1), to_y.call(s[j])))
			if pts.size() < 2:
				continue
			var col := UiStyle.team_accent(car.team)
			draw_polyline(pts, Color(col, 1.0 if car.is_player else 0.7), 4.0 if car.is_player else 2.0, true)
			var end := pts[pts.size() - 1]
			RaceDataViews.text(self, car.code(), end.x + 6, end.y - 8, right - 6, 16, 11, UiStyle.G_TEXT if car.is_player else col, HORIZONTAL_ALIGNMENT_LEFT, UiStyle.G_BLACK)
			# paradas no box: bolinha na volta em que trocou o pneu
			if mode == "pos":
				var lap_acc := 0
				for st: Dictionary in car.stints:
					lap_acc += int(st["laps"])
					if lap_acc > 0 and lap_acc <= s.size():
						var c := Vector2(to_x.call(lap_acc), to_y.call(s[lap_acc - 1]))
						draw_circle(c, 5.0, UiStyle.G_BG)
						draw_arc(c, 5.0, 0.0, TAU, 16, UiStyle.G_TEXT, 2.0, true)
