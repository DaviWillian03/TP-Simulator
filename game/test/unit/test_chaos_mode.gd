extends GutTest
## Corrida Caótica (P8, mockup v43 aprovado em 2026-11-29): roleta de eventos, cartas do jogador e da IA, variantes.


func _sim(laps_pct := 0.25, seed_value := 3) -> RaceSim:
	return RaceSim.new(TrackModel.new(GameData.circuit("interlagos")), TyreModel.new(GameData.tyres()), GameData.teams(), GameData.drivers(),
		{"duration_pct": laps_pct, "weather": "dry", "incident_rate": 0.0, "seed": seed_value, "player_team": "williams"})


func _chaos(sim: RaceSim, cfg := {}) -> ChaosMode:
	var c := ChaosMode.new()
	var base := {"variant": "total", "seed": 1, "player_team": "williams"}
	base.merge(cfg, true)
	c.setup(sim, base)
	return c


func _run_laps(sim: RaceSim, c: ChaosMode, laps: int) -> void:
	var target := sim.leader_lap() + laps
	var n := 0
	while sim.leader_lap() < target and not sim.is_over() and n < 200000:
		sim.step()
		c.update()
		n += 1


func test_cada_equipe_comeca_com_3_cartas_e_o_primeiro_evento_anunciado() -> void:
	var sim := _sim()
	var c := _chaos(sim)
	assert_eq(c.hand("williams").size(), ChaosMode.START_CARDS)
	assert_eq(c.hand("ferrari").size(), ChaosMode.START_CARDS, "a IA também tem cartas")
	assert_ne(c.next_event, "")
	assert_true(c.events.has(c.next_event))
	assert_false(c.events.has("bonus_lap"), "volta bônus vem desligada no Caos total (como no mockup)")


func test_roleta_dispara_eventos_ao_longo_da_corrida() -> void:
	var sim := _sim(0.25)
	var c := _chaos(sim)
	var fired: Array = []
	c.event_fired.connect(func(id: String, _t: String) -> void: fired.append(id))
	var announced: Array = []
	c.event_announced.connect(func(id: String, _l: int) -> void: announced.append(id))
	sim.run_to_end()  # sem update não acontece nada
	assert_eq(fired.size(), 0)
	var sim2 := _sim(0.25)
	var c2 := _chaos(sim2)
	c2.event_fired.connect(func(id: String, _t: String) -> void: fired.append(id))
	c2.event_announced.connect(func(id: String, _l: int) -> void: announced.append(id))
	while not sim2.is_over():
		sim2.step()
		c2.update()
	assert_gte(fired.size(), 3, "um evento a cada 4 voltas em ~18 voltas (%s)" % str(fired))
	assert_gte(announced.size(), fired.size() - 1, "cada evento é anunciado 1 volta antes")
	assert_true(sim2.is_over(), "a corrida termina normalmente")


func test_pit_lane_fechado_segura_quem_quer_parar_e_reabre() -> void:
	var sim := _sim()
	var c := _chaos(sim, {"variant": "custom", "events": ["pit_closed"], "interval": 50})
	_run_laps(sim, c, 2)
	assert_true(sim.pit_closed, "evento ativo")
	var car: CarState = sim.standings()[3]
	car.pit_requested = true
	var stops := car.pit_stops
	_run_laps(sim, c, 1)
	assert_eq(car.pit_stops, stops, "ninguém entra com o pit fechado")
	_run_laps(sim, c, 3)
	assert_false(sim.pit_closed, "reabre depois de 3 voltas")


func test_roleta_de_pneus_troca_todos_e_escudo_protege() -> void:
	var sim := _sim()
	var c := _chaos(sim, {"variant": "custom", "events": ["tyre_roulette"], "interval": 50})
	_run_laps(sim, c, 3)
	var me: CarState = null
	for car: CarState in sim.cars:  # um carro na pista (no box a roleta não pega)
		if not car.in_pit and not car.retired:
			me = car
			break
	c.shields[me.index] = true
	var before := me.tyre
	c._fire(sim, "tyre_roulette", sim.leader_lap())
	var compounds := {}
	for car: CarState in sim.cars:
		if car != me and not car.in_pit and not car.retired:
			compounds[car.tyre] = true
	assert_eq(compounds.size(), 1, "todos no mesmo composto: %s" % str(compounds))
	assert_eq(me.tyre, before, "o escudo protegeu o carro")
	assert_false(c.shields.has(me.index), "o escudo foi gasto")


func test_evento_repetido_so_estende() -> void:
	var sim := _sim(0.6)
	var base := sim.track.overtaking_difficulty
	var c := _chaos(sim, {"variant": "custom", "events": ["slipstream"], "interval": 2})
	_run_laps(sim, c, 7)
	_run_laps(sim, c, 6)
	assert_true(c.is_active("slipstream") or is_equal_approx(sim.track.overtaking_difficulty, base), "nunca perde o valor original")
	c.events = ["storm"]
	_run_laps(sim, c, 6)
	assert_almost_eq(sim.track.overtaking_difficulty, base, 0.0001, "volta ao valor da pista")


func test_vacuo_facilita_e_volta_ao_normal() -> void:
	var sim := _sim()
	var base := sim.track.overtaking_difficulty
	var c := _chaos(sim, {"variant": "custom", "events": ["slipstream"], "interval": 50})
	_run_laps(sim, c, 2)
	assert_eq(sim.track.overtaking_difficulty, 0.0)
	_run_laps(sim, c, 3)
	assert_almost_eq(sim.track.overtaking_difficulty, base, 0.0001)


func test_grid_embaralhado_mantem_as_voltas_certas() -> void:
	var sim := _sim()
	var c := _chaos(sim, {"variant": "custom", "events": ["shuffle"]})
	_run_laps(sim, c, 1)
	var laps_before := {}
	for car: CarState in sim.cars:
		laps_before[car.index] = car.laps_done
	var order_before: Array = sim.standings().map(func(x: CarState) -> int: return x.index)
	_run_laps(sim, c, 1)
	var order_after: Array = sim.standings().map(func(x: CarState) -> int: return x.index)
	assert_ne(order_after, order_before, "a ordem mudou")
	for car: CarState in sim.cars:
		# a volta contada bate com a distância (quem estava a metros da linha pode fechar 2 voltas no período)
		if not car.in_pit and not car.retired:
			assert_lte(absi(car.laps_done - floori(car.distance / sim.track.length_m)), 1, "ninguém pulou voltas")
		assert_lte(absi(car.laps_done - int(laps_before[car.index])), 2, "no máximo as voltas do período")


func test_volta_bonus_da_tempo_ao_lider() -> void:
	var sim := _sim()
	var c := _chaos(sim, {"variant": "custom", "events": ["bonus_lap"]})
	_run_laps(sim, c, 4)
	var bonus := 0.0
	for car: CarState in sim.cars:
		bonus += car.chaos_bonus_s
	assert_almost_eq(bonus, ChaosMode.BONUS_S, 0.001, "um carro levou os 5 s")


func test_troca_de_pilotos_entre_equipes_diferentes() -> void:
	var sim := _sim()
	var before := {}
	for car: CarState in sim.cars:
		before[car.index] = String(car.driver["id"])
	var c := _chaos(sim, {"variant": "custom", "events": ["driver_swap"]})
	_run_laps(sim, c, 2)
	var changed: Array = sim.cars.filter(func(car: CarState) -> bool: return String(car.driver["id"]) != String(before[car.index]))
	assert_eq(changed.size(), 2)
	assert_ne(String(changed[0].team["id"]), String(changed[1].team["id"]))
	assert_false(changed[0].is_player or changed[1].is_player, "seus pilotos ficam nos seus carros")


func test_cartas_do_jogador() -> void:
	var sim := _sim()
	var c := _chaos(sim, {"variant": "custom", "events": ["invasion"]})
	_run_laps(sim, c, 1)
	c.hands["williams"] = ["turbo", "fresh", "shield", "oil"]
	var me := c.player_car()
	me.battery = 0.1
	me.tyre_wear = 0.6
	assert_ne(c.use_card("williams", 0), "")
	assert_eq(me.battery, 1.0, "turbo enche a bateria")
	c.use_card("williams", 0)
	assert_eq(me.tyre_wear, 0.0, "pneu novo")
	c.use_card("williams", 0)
	assert_true(c.shields.has(me.index))
	c.use_card("williams", 0)
	assert_eq(c.oil.filter(func(o: Dictionary) -> bool: return int(o["owner"]) == me.index).size(), 1, "sua mancha de óleo")
	assert_eq(c.hand("williams").size(), 0)
	assert_eq(c.use_card("williams", 0), "", "sem cartas")


func test_oleo_atrasa_quem_passa_por_cima() -> void:
	var sim := _sim()
	var c := _chaos(sim, {"variant": "custom", "events": ["invasion"], "interval": 50})
	_run_laps(sim, c, 2)
	var leader: CarState = sim.standings()[0]
	# mancha no meio da volta, longe do pit lane (quem está no box não passa por ela; em Interlagos o pit lane real vai de
	# 0,898 até 0,23 da volta)
	var n := 0
	while absf(fposmod(leader.distance, sim.track.length_m) / sim.track.length_m - 0.5) > 0.05 and n < 200000:
		sim.step()
		c.update()
		n += 1
	c.hands[String(leader.team["id"])] = ["oil"]
	c.use_card(String(leader.team["id"]), 0, leader)
	# o carro logo atrás de quem largou a mancha (a IA também larga as dela: procura a nossa pelo dono)
	var order := sim.standings()
	var behind: CarState = order[order.find(leader) + 1]
	_run_laps(sim, c, 1)
	var mine: Array = c.oil.filter(func(o: Dictionary) -> bool: return int(o["owner"]) == leader.index)
	assert_true(mine.is_empty() or (mine[0].get("hit", {}) as Dictionary).has(behind.index), "o de trás passou pela mancha")


func test_ia_usa_cartas_durante_a_corrida() -> void:
	var sim := _sim(0.5)
	var c := _chaos(sim)
	var used := [0]
	c.card_used.connect(func(car: CarState, _k: String, _t: String) -> void:
		if not car.is_player:
			used[0] += 1)
	while not sim.is_over():
		sim.step()
		c.update()
	assert_gt(used[0], 3, "as equipes da IA usam cartas")
