extends GutTest
## Imprensa e retrospectiva (v43, 2026-11-29): manchetes do último GP, duelo de companheiros e o ano em números, iguais
## na Campanha e no Campeonato Mundial (PressRoom lê o histórico da temporada).

var w: WorldChampionship


func before_each() -> void:
	w = WorldChampionship.start("williams")


## Ordem de chegada: os ids dados primeiro, depois o resto do grid.
func _order(first: Array) -> Array:
	var out: Array = first.duplicate()
	for d: Dictionary in w.drivers():
		if not out.has(d["id"]):
			out.append(String(d["id"]))
	return out


## Soma um GP ao histórico como o record_weekend faria (pontos 25-18-15-12-10-8-6-4-2-1).
func _gp(first: Array, grid_first: Array = [], retired: Array = [], circuit := "interlagos") -> void:
	var res := _order(first)
	var grid := _order(grid_first if not grid_first.is_empty() else first)
	var before := {}
	var drs := w.driver_standings()
	for i in drs.size():
		before[drs[i][0]] = i + 1
	var table := [25, 18, 15, 12, 10, 8, 6, 4, 2, 1]
	var pts := {}
	var fin: Array = res.filter(func(id: Variant) -> bool: return not retired.has(id))
	for i in mini(10, fin.size()):
		pts[fin[i]] = table[i]
		w.driver_points[fin[i]] = int(w.driver_points.get(fin[i], 0)) + table[i]
		var tid := w.team_of(String(fin[i]))
		w.team_points[tid] = int(w.team_points.get(tid, 0)) + table[i]
	w.wins[fin[0]] = int(w.wins.get(fin[0], 0)) + 1
	var gains := {}
	for i in res.size():
		gains[res[i]] = grid.find(res[i]) - i
	w.history.append({"round": w.history.size() + 1, "circuit": circuit, "results": res, "retired": retired, "grid": grid,
		"pole": grid[0], "quali": {}, "gains": gains, "points": pts, "before_drivers": before})


func _ids_of(team_id: String) -> Array:
	return w.driver_ids_of(team_id)


func test_manchete_de_vitoria_e_sempre_ate_tres_sem_repetir() -> void:
	var a := String(_ids_of("ferrari")[0])
	_gp([a])
	var h := PressRoom.headlines(w, 23, "williams")
	assert_between(h.size(), 1, 3)
	assert_true(h.any(func(x: Dictionary) -> bool: return String(x["title"]).contains(PressRoom.surname(w, a))), str(h))
	for x: Dictionary in h:
		assert_true(x.has("tag") and x.has("text") and x.has("kind"))


func test_vitoria_largando_atras_vira_manchete() -> void:
	var a := String(_ids_of("haas")[0])
	var grid := _order([]).filter(func(id: Variant) -> bool: return id != a)
	grid.insert(9, a)
	_gp([a], grid)
	var h := PressRoom.headlines(w, 23, "williams")
	assert_eq(String(h[0]["kind"]), "win")
	assert_true(String(h[0]["title"]).contains("10º"), String(h[0]["title"]))


func test_surpresa_no_podio_e_abandono_do_lider() -> void:
	var top := String(_ids_of("mercedes")[0])
	for i in 4:
		_gp([top])
	var small := String(_ids_of("haas")[0])
	var b := String(_ids_of("ferrari")[0])
	_gp([b, small], [top], [top])
	var kinds := PressRoom.headlines(w, 23, "williams").map(func(x: Dictionary) -> String: return String(x["kind"]))
	assert_true(kinds.has("out"), "o líder abandonou: %s" % str(kinds))
	assert_true(kinds.has("surprise"), "Haas no pódio: %s" % str(kinds))


func test_briga_pelo_titulo_no_fim_do_ano() -> void:
	var a := String(_ids_of("mercedes")[0])
	var b := String(_ids_of("ferrari")[0])
	for i in 19:
		_gp([a, b] if i % 2 == 0 else [b, a])
	var h := PressRoom.headlines(w, 23, "williams")
	assert_eq(String(h[0]["kind"]), "title", str(h))


func test_titulo_decidido_tem_prioridade() -> void:
	var a := String(_ids_of("mercedes")[0])
	for i in 18:  # vence todas; com 7 pontos por GP sobre o 2º, o título se decide na 19ª
		_gp([a])
	assert_ne(String(PressRoom.headlines(w, 23, "williams")[0]["tag"]), "Campeão", "ainda dá para alcançar")
	_gp([a])
	var h := PressRoom.headlines(w, 23, "williams")
	assert_eq(String(h[0]["tag"]), "Campeão", str(h))
	assert_true(String(h[0]["title"]).contains(PressRoom.surname(w, a)))
	_gp([a])
	assert_ne(String(PressRoom.headlines(w, 23, "williams")[0]["tag"]), "Campeão", "não repete o título no GP seguinte")


func test_duelo_de_companheiros() -> void:
	var ids := _ids_of("williams")
	_gp([ids[0], ids[1]], [ids[1], ids[0]])
	_gp([ids[0]], [ids[0]], [ids[1]])
	var d := PressRoom.duel(w, "williams", ids)
	assert_eq(d["race"], [2, 0], "terminou à frente nas duas (na 2ª o outro abandonou)")
	assert_eq(d["quali"], [1, 1], "pelo grid")
	assert_gt(int(d["points"][0]), int(d["points"][1]))
	assert_eq(w.teammate_duel("williams")["race"], [2, 0], "o Mundial usa a mesma conta")


func test_retrospectiva_do_ano() -> void:
	var a := String(_ids_of("mercedes")[0])
	var c := String(_ids_of("haas")[1])
	_gp([a])
	var grid := _order([]).filter(func(id: Variant) -> bool: return id != c)
	grid.insert(17, c)
	_gp([a, c], grid)
	var r := PressRoom.season_review(w, "williams")
	assert_eq(String(r["drivers_top"][0][0]), a)
	assert_eq(String(r["comeback"]["id"]), c, "18º → 2º")
	assert_eq(int(r["comeback"]["from"]), 18)
	assert_eq(r["most_wins"], [a, 2])
	assert_eq((r["teams"] as Dictionary).size(), w.teams().size(), "uma frase por equipe")
	assert_eq(String(r["teams"][String(r["teams_top"][0][0])]), "Campeã de construtores")
	assert_true((r["you"] as Dictionary).has("position"))


func test_campanha_grava_o_historico_rico() -> void:
	var camp := Campaign.new_real("williams")
	var wk := WeekendSim.new(String(Campaign.calendar()[0]["id"]), camp.weekend_options({"duration_pct": 0.1, "weather": "dry", "incident_rate": 0.0}))
	var guard := 0
	while not wk.is_over() and guard < 20:
		wk.simulate_current()
		guard += 1
	camp.record_weekend(wk)
	var h: Dictionary = camp.history[0]
	for k in ["grid", "quali", "gains", "retired", "points", "before_drivers", "pole"]:
		assert_true(h.has(k), k)
	assert_gt((h["grid"] as Array).size(), 10)
	assert_gt(PressRoom.headlines(camp, Campaign.calendar().size(), "williams").size(), 0, "manchetes também na campanha")
	assert_false(PressRoom.duel(camp, "williams").is_empty())
