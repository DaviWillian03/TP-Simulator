class_name PressRoom
extends RefCounted
## Imprensa e retrospectiva (mockup v43 aprovado em 2026-11-29), para a Campanha e o Campeonato Mundial F1.
## Tudo sai do histórico da temporada, sem tela: `s` é uma Campanha ou um WorldChampionship (os dois têm `history`,
## `driver_points`, `team_points`, `wins`, `drivers()`, `team_of()`, `driver_standings()` e `team_standings()`).
## Cada GP do histórico: {round, circuit, results, retired, grid, quali, gains, before_drivers, points}; campos que um
## save antigo não tem são simplesmente ignorados.
##  - headlines(): 3 manchetes do último GP (título, liderança, vitória de quem largou atrás, surpresa no pódio,
##    abandono, virada, dobradinha, sua equipe), da mais importante para a menos.
##  - duel(): placar dos dois pilotos de uma equipe (classificação, corrida, tempo médio, pontos).
##  - season_review(): o ano em números (campeões, maior virada, maior surpresa, mais vitórias/poles, estreante,
##    destaque de cada equipe, sua temporada).

const MAX_PER_ROUND := 33  ## pontos máximos num fim de semana (corrida 25 + sprint 8): decide se o título acabou


# --- nomes ------------------------------------------------------------------------------------------

static func driver(s: Object, id: String) -> Dictionary:
	for d: Dictionary in s.drivers():
		if String(d.get("id", "")) == id:
			return d
	return {}


## Sobrenome em caixa alta (manchetes): "Charles Leclerc" → "LECLERC".
static func surname(s: Object, id: String) -> String:
	var n := String(driver(s, id).get("name", id))
	var parts := n.split(" ", false)
	return (parts[parts.size() - 1] if not parts.is_empty() else n).to_upper()


static func team_name(s: Object, team_id: String) -> String:
	for t: Dictionary in s.teams():
		if String(t.get("id", "")) == team_id:
			return String(t.get("name", team_id))
	return team_id


static func gp_name(circuit_id: String) -> String:
	return String(GameData.circuit(circuit_id).get("grand_prix", circuit_id))


## "GP do Japão" → "do Japão" (para "vence o GP do Japão").
static func _of_gp(circuit_id: String) -> String:
	var g := gp_name(circuit_id)
	return g.substr(3) if g.begins_with("GP ") else g


# --- manchetes ----------------------------------------------------------------------------------------

## Manchetes do último GP: [{kind, tag, title, text}], no máximo n, sem repetir o mesmo piloto como assunto principal.
static func headlines(s: Object, rounds_total: int, player_team: String, n := 3) -> Array:
	if s.history.is_empty():
		return []
	var h: Dictionary = s.history[s.history.size() - 1]
	var res: Array = h.get("results", [])
	if res.is_empty():
		return []
	var out_ids: Array = h.get("retired", [])
	var grid: Array = h.get("grid", [])
	var gp := _of_gp(String(h.get("circuit", "")))
	var rnd := int(h.get("round", s.history.size()))
	var left := maxi(rounds_total - rnd, 0)
	var cands: Array = []  # [prioridade, assunto, manchete]
	var finishers: Array = res.filter(func(id: Variant) -> bool: return not out_ids.has(id))
	var winner := String(finishers[0]) if not finishers.is_empty() else String(res[0])
	var standings: Array = s.driver_standings()
	# título e liderança
	if standings.size() >= 2:
		var lead := String(standings[0][0])
		var gap := int(standings[0][1]) - int(standings[1][1])
		var before: Dictionary = h.get("before_drivers", {})
		if _title_just_decided(s, h, rounds_total):
			cands.append([100, lead, {"kind": "title", "tag": "Campeão", "title": "%s é campeão do mundo" % surname(s, lead),
				"text": "Com %d pontos de vantagem e %d etapa%s pela frente, ninguém mais alcança." % [gap, left, "" if left == 1 else "s"] if left > 0 else "O título foi decidido na última etapa, por %d pontos." % gap}])
		elif not before.is_empty() and int(before.get(lead, 1)) > 1 and rnd > 1:
			cands.append([88, lead, {"kind": "title", "tag": "Liderança", "title": "%s assume a liderança do campeonato" % surname(s, lead),
				"text": "Agora são %d pontos à frente de %s, com %d etapas para o fim." % [gap, surname(s, String(standings[1][0])).capitalize(), left]}])
		elif gap <= 25 and left <= 8 and rnd >= 3:
			var chaser := String(standings[1][0])
			cands.append([80, lead if winner != chaser else chaser, {"kind": "title", "tag": "Briga pelo título",
				"title": ("%s vence e corta a diferença para %d pontos" % [surname(s, chaser), gap]) if winner == chaser else ("%s segue na frente por %d pontos" % [surname(s, lead), gap]),
				"text": "A disputa chega aberta às %d últimas etapas." % left if left > 1 else "Tudo se decide na última etapa."}])
	# vitória
	var wgrid := grid.find(winner)
	var wins_now := int(s.wins.get(winner, 0))
	if wgrid >= 5:
		cands.append([76, winner, {"kind": "win", "tag": "Vitória", "title": "%s vence o GP %s largando em %dº" % [surname(s, winner), gp, wgrid + 1],
			"text": "Uma corrida de recuperação com a %s." % team_name(s, s.team_of(winner))}])
	elif wins_now == 1:
		cands.append([62, winner, {"kind": "win", "tag": "Primeira vitória", "title": "Primeira vitória de %s no ano" % surname(s, winner),
			"text": "%s vence o GP %s com a %s." % [surname(s, winner).capitalize(), gp, team_name(s, s.team_of(winner))]}])
	else:
		cands.append([35, winner, {"kind": "win", "tag": "Vitória", "title": "%s vence o GP %s" % [surname(s, winner), gp],
			"text": "É a %dª vitória dele na temporada." % wins_now}])
	# dobradinha
	if finishers.size() >= 2 and s.team_of(String(finishers[0])) == s.team_of(String(finishers[1])):
		var tid: String = s.team_of(String(finishers[0]))
		cands.append([66, "team:" + tid, {"kind": "team", "tag": "Dobradinha", "title": "Dobradinha da %s" % team_name(s, tid).to_upper(),
			"text": "%s e %s fecham os dois primeiros lugares." % [surname(s, String(finishers[0])).capitalize(), surname(s, String(finishers[1])).capitalize()]}])
	# surpresa: pódio de uma equipe da metade de baixo do campeonato de construtores (tabela de ANTES deste GP)
	var gp_pts: Dictionary = h.get("points", {})
	var trows: Array = []
	for row: Array in s.team_standings():
		var before_pts := int(row[1])
		for id: String in gp_pts:
			if s.team_of(id) == String(row[0]):
				before_pts -= int(gp_pts[id])
		trows.append([row[0], before_pts])
	trows.sort_custom(func(a: Array, b: Array) -> bool: return int(a[1]) > int(b[1]))
	var team_rank := {}
	for i in trows.size():
		team_rank[trows[i][0]] = i + 1
	for i in mini(3, finishers.size()):
		var id := String(finishers[i])
		var tid2: String = s.team_of(id)
		if int(team_rank.get(tid2, 1)) > maxi(trows.size() / 2, 4):
			cands.append([72 if tid2 != player_team else 78, id, {"kind": "surprise", "tag": "Surpresa", "title": "%s leva a %s ao pódio" % [surname(s, id), team_name(s, tid2).to_upper()],
				"text": "Terminou em %dº%s." % [i + 1, (", largando do %dº lugar" % (grid.find(id) + 1)) if grid.has(id) else ""]}])
			break
	# abandonos que mudam a corrida: líder do campeonato ou alguém que largou entre os 3 primeiros
	var leader := String(standings[0][0]) if not standings.is_empty() else ""
	for id: Variant in out_ids:
		var sid := String(id)
		var g := grid.find(sid)
		if sid == leader or (g >= 0 and g < 3):
			cands.append([90 if sid == leader else 64, sid, {"kind": "out", "tag": "Abandono",
				"title": "%s abandona o GP %s" % [surname(s, sid), gp] if sid != leader else "Líder %s abandona e o campeonato se abre" % surname(s, sid),
				"text": ("Largava em %dº e estava na briga pela vitória." % (g + 1)) if g >= 0 and g < 3 else "Zero pontos para o líder do campeonato."}])
			break
	# virada: quem mais ganhou posições (fora o vencedor)
	var gains: Dictionary = h.get("gains", {})
	var best_id := ""
	var best_gain := 0
	for id: String in gains:
		if id != winner and not out_ids.has(id) and int(gains[id]) > best_gain:
			best_gain = int(gains[id])
			best_id = id
	if best_gain >= 7:
		var fin := res.find(best_id) + 1
		cands.append([58, best_id, {"kind": "comeback", "tag": "Virada", "title": "%s ganha %d posições no GP %s" % [surname(s, best_id), best_gain, gp],
			"text": "Do %dº lugar no grid para o %dº na bandeirada." % [fin + best_gain, fin]}])
	# sua equipe: primeiros pontos do ano ou melhor resultado
	if player_team != "":
		var best_pos := 99
		var best_d := ""
		for i in finishers.size():
			if s.team_of(String(finishers[i])) == player_team:
				best_pos = i + 1
				best_d = String(finishers[i])
				break
		if best_pos <= 10 and best_pos > 3 and _first_points(s, player_team):
			cands.append([70, best_d, {"kind": "team", "tag": "Sua equipe", "title": "Primeiros pontos da %s no ano" % team_name(s, player_team).to_upper(),
				"text": "%s termina em %dº." % [surname(s, best_d).capitalize(), best_pos]}])
	# reservas (prioridade baixa), para sempre sair com 3: líder do campeonato, pódio, sua equipe
	if standings.size() >= 2:
		var lead2 := String(standings[0][0])
		cands.append([30, "lead:" + lead2, {"kind": "title", "tag": "Campeonato", "title": "%s lidera com %d pontos de vantagem" % [surname(s, lead2), int(standings[0][1]) - int(standings[1][1])],
			"text": "%s é o segundo; faltam %d etapas." % [surname(s, String(standings[1][0])).capitalize(), left] if left > 0 else "Era a última etapa."}])
	if finishers.size() >= 3:
		cands.append([25, String(finishers[1]), {"kind": "win", "tag": "Pódio", "title": "%s e %s completam o pódio" % [surname(s, String(finishers[1])), surname(s, String(finishers[2]))],
			"text": "Atrás de %s no GP %s." % [surname(s, winner).capitalize(), gp]}])
	if player_team != "":
		for i in finishers.size():
			if s.team_of(String(finishers[i])) == player_team:
				cands.append([20, "you:" + String(finishers[i]), {"kind": "team", "tag": "Sua equipe", "title": "%s termina em %dº pela %s" % [surname(s, String(finishers[i])), i + 1, team_name(s, player_team).to_upper()],
					"text": "%s." % ("Nos pontos" if i < 10 else "Fora dos pontos desta vez")}])
				break
	cands.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) > int(b[0]))
	var used := {}
	var picked: Array = []
	for c: Array in cands:
		if used.has(c[1]):
			continue
		used[c[1]] = true
		picked.append(c[2])
		if picked.size() >= n:
			break
	return picked


## O título foi decidido exatamente neste GP (antes ainda dava para alcançar).
static func _title_just_decided(s: Object, h: Dictionary, rounds_total: int) -> bool:
	var standings: Array = s.driver_standings()
	if standings.size() < 2:
		return false
	var rnd := int(h.get("round", s.history.size()))
	var left_now := maxi(rounds_total - rnd, 0)
	var gap_now := int(standings[0][1]) - int(standings[1][1])
	if gap_now <= left_now * MAX_PER_ROUND:
		return false
	var pts: Dictionary = h.get("points", {})
	var a := String(standings[0][0])
	var b := String(standings[1][0])
	var gap_before := gap_now - int(pts.get(a, 0)) + int(pts.get(b, 0))
	return gap_before <= (left_now + 1) * MAX_PER_ROUND


static func _first_points(s: Object, team_id: String) -> bool:
	var scored_rounds := 0
	for h: Dictionary in s.history:
		var pts: Dictionary = h.get("points", {})
		var got := false
		if pts.is_empty():  # save sem os pontos por GP: vale o top 10
			var res: Array = h.get("results", [])
			for i in mini(10, res.size()):
				if s.team_of(String(res[i])) == team_id:
					got = true
		else:
			for id: String in pts:
				if int(pts[id]) > 0 and s.team_of(id) == team_id:
					got = true
		if got:
			scored_rounds += 1
	return scored_rounds == 1


# --- duelo de companheiros ----------------------------------------------------------------------------

## Placar entre os dois pilotos da equipe: {a, b, quali [a, b], race [a, b], gap (s, > 0 = "a" mais rápido), gap_n, points [a, b]}.
static func duel(s: Object, team_id: String, ids: Array = []) -> Dictionary:
	if ids.is_empty():
		for d: Dictionary in s.drivers():
			if s.team_of(String(d.get("id", ""))) == team_id:
				ids.append(String(d["id"]))
	if ids.size() < 2:
		return {}
	var a := String(ids[0])
	var b := String(ids[1])
	var q := [0, 0]
	var r := [0, 0]
	var gap_sum := 0.0
	var gap_n := 0
	for h: Dictionary in s.history:
		var times: Dictionary = h.get("quali", {})
		var grid: Array = h.get("grid", [])
		if times.has(a) and times.has(b):
			q[0 if float(times[a]) <= float(times[b]) else 1] += 1
			gap_sum += float(times[b]) - float(times[a])
			gap_n += 1
		elif grid.has(a) and grid.has(b):  # sem os tempos: vale a posição no grid
			q[0 if grid.find(a) < grid.find(b) else 1] += 1
		var res: Array = h.get("results", [])
		var out: Array = h.get("retired", [])
		var a_out := out.has(a) or not res.has(a)
		var b_out := out.has(b) or not res.has(b)
		if a_out and b_out:
			continue
		if a_out != b_out:
			r[1 if a_out else 0] += 1
		else:
			r[0 if res.find(a) < res.find(b) else 1] += 1
	return {"a": a, "b": b, "quali": q, "race": r, "gap": gap_sum / gap_n if gap_n > 0 else 0.0, "gap_n": gap_n,
		"points": [int(s.driver_points.get(a, 0)), int(s.driver_points.get(b, 0))]}


# --- retrospectiva do ano -----------------------------------------------------------------------------

## O ano em números. Chaves vazias quando não há dado (temporada sem corridas, save antigo).
static func season_review(s: Object, player_team: String) -> Dictionary:
	var drows: Array = s.driver_standings()
	var trows: Array = s.team_standings()
	var out := {"drivers_top": drows.slice(0, 3), "teams_top": trows.slice(0, 3), "comeback": {}, "surprise": {},
		"most_wins": [], "most_poles": [], "rookie": {}, "teams": {}, "you": {}}
	var poles := {}
	var podiums := {}
	var best := {}  # piloto -> melhor resultado
	for h: Dictionary in s.history:
		var res: Array = h.get("results", [])
		var outs: Array = h.get("retired", [])
		var grid: Array = h.get("grid", [])
		var circuit := String(h.get("circuit", ""))
		var pole := String(h.get("pole", grid[0] if not grid.is_empty() else ""))
		if pole != "":
			poles[pole] = int(poles.get(pole, 0)) + 1
		var fin: Array = res.filter(func(id: Variant) -> bool: return not outs.has(id))
		for i in fin.size():
			var id := String(fin[i])
			best[id] = mini(int(best.get(id, 99)), i + 1)
			if i < 3:
				podiums[id] = int(podiums.get(id, 0)) + 1
			var g := grid.find(id)
			if g >= 0:
				var gained := g - i
				if gained > int(out["comeback"].get("gained", 0)):
					out["comeback"] = {"id": id, "gained": gained, "from": g + 1, "to": i + 1, "circuit": circuit}
			if i == 0 and g >= 1 and (out["surprise"].is_empty() or g + 1 > int(out["surprise"]["grid"])):  # vitória largando mais atrás
				out["surprise"] = {"id": id, "grid": g + 1, "circuit": circuit}
	out["most_wins"] = _top_count(s.wins)
	out["most_poles"] = _top_count(poles)
	# estreante do ano: quem não tinha largada na F1 até 2025 e fez mais pontos
	var rookie_pts := -1
	for row: Array in drows:
		var d := driver(s, String(row[0]))
		var c: Dictionary = d.get("career_2025", {})
		if not d.is_empty() and d.has("career_2025") and int(c.get("starts", 0)) == 0 and int(row[1]) > rookie_pts:
			rookie_pts = int(row[1])
			out["rookie"] = {"id": String(row[0]), "points": int(row[1])}
	# destaque de cada equipe (uma frase com número)
	for i in trows.size():
		var tid := String(trows[i][0])
		var ids: Array = []
		for d: Dictionary in s.drivers():
			if s.team_of(String(d.get("id", ""))) == tid:
				ids.append(String(d["id"]))
		out["teams"][tid] = _team_line(s, tid, i + 1, ids, podiums, best)
	if player_team != "":
		var pb := 99
		var who := ""
		for id: String in best:
			if s.team_of(id) == player_team and int(best[id]) < pb:
				pb = int(best[id])
				who = id
		var pos := 0
		for i in trows.size():
			if String(trows[i][0]) == player_team:
				pos = i + 1
		out["you"] = {"position": pos, "points": int(s.team_points.get(player_team, 0)), "best": pb if pb < 99 else 0, "best_driver": who}
	return out


static func _top_count(d: Dictionary) -> Array:
	var best_id := ""
	var best_n := 0
	for id: String in d:
		if int(d[id]) > best_n or (int(d[id]) == best_n and id < best_id):
			best_n = int(d[id])
			best_id = id
	return [best_id, best_n] if best_n > 0 else []


static func _team_line(s: Object, tid: String, pos: int, ids: Array, podiums: Dictionary, best: Dictionary) -> String:
	if pos == 1:
		return "Campeã de construtores"
	var w := 0
	var p := 0
	var top := ""
	var top_pts := -1
	var bb := 99
	for id: String in ids:
		w += int(s.wins.get(id, 0))
		p += int(podiums.get(id, 0))
		bb = mini(bb, int(best.get(id, 99)))
		if int(s.driver_points.get(id, 0)) > top_pts:
			top_pts = int(s.driver_points.get(id, 0))
			top = id
	if w > 0:
		return "%d vitória%s" % [w, "s" if w > 1 else ""]
	if p > 0:
		return "%d pódio%s" % [p, "s" if p > 1 else ""]
	if bb < 99:
		return "Melhor resultado: %dº (%s)" % [bb, surname(s, top).capitalize() if top != "" else ""]
	return "%dº entre os construtores" % pos
