extends GutTest
## Regras da F1 1986 (escolhas do usuário em 2026-12-18; categoria "F1_1986" em data/categories.json): combustível com
## tanque limitado e pane seca, pneu de classificação + pneu de corrida, classificação única, pontos 9-6-4-3-2-1 com os
## 11 melhores resultados, sem safety car (amarela local e vermelha com relargada) e muito mais quebras.

const CAT := "F1_1986"


func _sim(opts: Dictionary = {}) -> RaceSim:
	var tyres := TyreModel.new(GameData.tyres())
	tyres.restrict_to(CAT)
	var o := {"category": CAT, "seed": 3, "weather": "dry", "incident_rate": 0.0, "radio": false}
	o.merge(opts, true)
	return RaceSim.new(TrackModel.new(GameData.circuit("monza")), tyres, Season.teams("1986"), Season.drivers("1986"), o)


func _car(sim: RaceSim, team: String) -> CarState:
	for c: CarState in sim.cars:
		if String(c.team["id"]) == team:
			return c
	return null


# --- categoria e pneus -------------------------------------------------------------------------

func test_categoria_1986_sem_hibrido_kers_drs() -> void:
	var cr := CategoryRules.of(CAT)
	assert_eq(String(cr["quali"]), "single")
	assert_eq((cr["points_race"] as Array).map(func(x: Variant) -> int: return int(x)), [9, 6, 4, 3, 2, 1])
	assert_eq(int(cr["best_results"]), 11)
	var sim := _sim()
	assert_eq(sim.energy_k, 0.0, "turbo sem sistema híbrido")
	assert_false(sim.kers)
	assert_false(sim.drs)
	assert_true(sim.fuel_on)
	assert_true(sim.control.no_sc)


func test_pneu_de_classificacao_so_na_classificacao() -> void:
	var tyres := TyreModel.new(GameData.tyres())
	tyres.restrict_to(CAT)
	assert_eq(tyres.dry_compounds(), ["medium"] as Array[String], "na corrida: um composto seco só")
	assert_eq(String(tyres.compounds["medium"]["name"]), "Corrida")
	assert_eq(String(tyres.compounds["medium"]["letter"]), "C")
	assert_true(tyres.has_compound("wet"))
	assert_false(tyres.has_compound("inter"), "1986 não tinha intermediário")
	var q := tyres.for_quali()
	assert_ne(q, tyres, "a classificação usa uma cópia (o estado não vaza para a corrida)")
	assert_eq(q.dry_compounds()[0], "qualy", "o mais macio da classificação é o pneu de classificação")
	assert_false(tyres.has_compound("qualy"))
	assert_lt(q.pace_penalty("qualy", 0.0), q.pace_penalty("medium", 0.0) - 1.0, "muito mais rápido novo")
	assert_gt(q.pace_penalty("qualy", 0.15), q.pace_penalty("qualy", 0.0) + 1.0, "cai depois da volta lançada")
	var std := TyreModel.new(GameData.tyres())
	assert_eq(std.for_quali(), std, "outras categorias seguem com o mesmo modelo")
	assert_false(std.has_compound("qualy"))


func test_jogos_de_pneus_qualy_fora_do_estoque_da_corrida() -> void:
	var alloc := TyreAllocation.make(["prost"], false, CAT)
	assert_eq(int(alloc.summary("prost")["qualy"][1]), 2, "2 jogos de classificação")
	var stock := alloc.race_stock("prost")
	assert_false(stock.has("qualy"))
	assert_eq(int(stock["medium"]["new"]), 5)


func test_fim_de_semana_1986_classificacao_unica_e_pontos() -> void:
	var w := WeekendSim.new("monza", {"category": CAT, "teams": Season.teams("1986"), "drivers": Season.drivers("1986"),
		"weather": "dry", "incident_rate": 0.0, "seed": 4, "format": "full"})
	assert_eq(w.points_race.map(func(x: Variant) -> int: return int(x)), [9, 6, 4, 3, 2, 1])
	while not w.is_quali(w.session_id()):
		w.simulate_current()
	var q := w.make_quali()
	assert_true(q.single, "sessão única")
	assert_eq(q.ai_compound(null), "qualy")


# --- combustível -------------------------------------------------------------------------------

func test_tanque_e_consumo_pelo_ritmo_e_pelo_motor() -> void:
	var sim := _sim()
	var mc := _car(sim, "mclaren")
	var be := _car(sim, "benetton")
	assert_almost_eq(mc.fuel, sim.total_laps * 0.985, 0.001)
	var att := FuelModel.burn_per_lap(sim, mc, CarState.PaceMode.ATTACK)
	var con := FuelModel.burn_per_lap(sim, mc, CarState.PaceMode.CONSERVE)
	assert_gt(att, con * 1.15, "mais turbo, mais consumo")
	assert_lt(FuelModel.burn_per_lap(sim, mc, 1), FuelModel.burn_per_lap(sim, be, 1), "TAG-Porsche gasta menos que o BMW")
	assert_true(FuelModel.margin(sim, mc, CarState.PaceMode.CONSERVE) > 0.0, "poupando, todo mundo chega")


func test_pane_seca_tira_o_carro() -> void:
	var sim := _sim()
	var car := sim.cars[0]
	car.manual_modes = true
	sim.advance(30.0)
	car.fuel = 0.002
	sim.advance(20.0)
	assert_true(car.retired)
	assert_eq(car.retire_reason, "pane seca")


func test_ia_alivia_o_turbo_quando_nao_chega() -> void:
	var sim := _sim()
	var car := sim.cars[3]
	sim.advance(60.0)
	car.pace_mode = CarState.PaceMode.ATTACK
	car.fuel = FuelModel.laps_to_go(sim, car) * 0.97
	FuelModel.manage(sim, car)
	assert_eq(car.pace_mode, CarState.PaceMode.CONSERVE, "IA poupa para chegar")
	car.fuel_policy = "push"
	car.pace_mode = CarState.PaceMode.ATTACK
	FuelModel.manage(sim, car)
	assert_eq(car.pace_mode, CarState.PaceMode.ATTACK, "seguir atacando ignora o computador")


func test_radio_pergunta_sobre_o_consumo() -> void:
	var sim := _sim({"radio": true, "player_team": "williams"})
	var car := _car(sim, "williams")
	sim.advance(120.0)
	car.fuel = FuelModel.laps_to_go(sim, car) * 0.9
	sim.radio.messages.clear()  # sem outra pergunta pendente
	sim.radio.on_lap(car)
	var m := sim.radio.pending_for(car)
	assert_false(m.is_empty(), "o computador diz que não chega: pergunta")
	assert_true(String(m["text"]).contains("turbo"))
	sim.radio.answer(int(m["id"]), 0)
	assert_eq(car.fuel_policy, "save")
	assert_eq(car.pace_mode, CarState.PaceMode.CONSERVE)


# --- bandeiras e quebras -----------------------------------------------------------------------

func test_sem_safety_car_amarela_local() -> void:
	var sim := _sim()
	sim.advance(90.0)
	var car := sim.cars[5]
	sim.control.deploy_sc("teste", car)
	assert_eq(sim.control.flag, RaceControl.Flag.GREEN, "a corrida segue")
	assert_eq(sim.control.yellows.size(), 1)
	assert_true(sim.control.in_yellow(car.distance))
	assert_false(sim.control.in_yellow(car.distance + sim.track.length_m * 0.5))
	assert_eq(sim.control.status_text(), "BANDEIRA AMARELA")
	assert_lt(sim.control.flag_speed(car, 80.0), 80.0, "tira o pé no trecho")
	sim.control.deploy_vsc("teste 2", car)
	assert_eq(sim.control.flag, RaceControl.Flag.GREEN)
	assert_eq(sim.control.sc_count + sim.control.vsc_count, 0)
	sim.advance(100.0)
	assert_true(sim.control.yellows.is_empty(), "a amarela acaba sozinha")


func test_vermelha_relarga_com_volta_de_apresentacao() -> void:
	var sim := _sim()
	sim.advance(200.0)
	sim.control.red_flag("teste")
	assert_true(sim.control.restart_lap)
	assert_eq(sim.control.flag, RaceControl.Flag.SC)
	assert_eq(sim.control.status_text(), "VOLTA DE APRESENTAÇÃO")
	sim.advance(sim.track.base_lap_time_s * 2.5)
	assert_eq(sim.control.flag, RaceControl.Flag.GREEN, "relargada na linha")
	assert_false(sim.control.restart_lap)


func test_quebras_de_1986_turbo_forte_quebra_mais() -> void:
	var sim := _sim()
	assert_gt(sim.control.failure_k, 2.0)
	var car := sim.cars[0]
	car.pace_mode = CarState.PaceMode.ATTACK
	var hi := sim.control._failure_mult(car)
	car.pace_mode = CarState.PaceMode.CONSERVE
	assert_gt(hi, sim.control._failure_mult(car) * 2.0)


# --- pontos com descarte -----------------------------------------------------------------------

func test_mundial_conta_os_11_melhores() -> void:
	var w := WorldChampionship.new()
	w.season_id = "1986"
	assert_eq(w.best_results(), 11)
	var pts := [9, 6, 0, 9, 4, 1, 6, 9, 3, 9, 2, 6, 9, 4]  # 14 etapas, 13 pontuando
	for p: int in pts:
		w.history.append({"points": {"prost": p}})
	assert_eq(w.gross_points("prost"), 77)
	var dropped := w.dropped_rounds("prost")
	assert_eq(dropped.size(), 2)
	assert_true(dropped.has(5), "o 1 ponto sai")
	assert_true(dropped.has(10), "o 2 sai")
	w._apply_best_results()
	assert_eq(int(w.driver_points["prost"]), 74)
	var w26 := WorldChampionship.new()
	assert_eq(w26.best_results(), 0, "2026 soma tudo")
