extends GutTest
## IA de estratégia variada (pedido do usuário, 2026-11-29): estilo fixo por equipe, planos padrão / esticar / atacar,
## companheiros que dividem a aposta, sequência de pneus planejada, nada de parada planejada nas voltas finais.


func _sim(circuit: String, seed_value: int, pct := 1.0) -> RaceSim:
	return RaceSim.new(TrackModel.new(GameData.circuit(circuit)), TyreModel.new(GameData.tyres()), GameData.teams(), GameData.drivers(),
		{"duration_pct": pct, "weather": "dry", "incident_rate": 0.0, "seed": seed_value})


func test_estilo_da_equipe_e_fixo_e_vai_de_0_a_1() -> void:
	var seen := {}
	for t: Dictionary in GameData.teams():
		var r := StrategyAI.team_risk(t)
		assert_between(r, 0.0, 1.0)
		assert_eq(StrategyAI.team_risk(t), r, "o mesmo estilo em toda corrida")
		seen[snappedf(r, 0.1)] = true
	assert_gt(seen.size(), 3, "equipes com estilos diferentes")
	assert_eq(StrategyAI.team_risk({"id": "x", "strategy_risk": 0.9}), 0.9, "o dado da equipe manda, se existir")


func test_varios_estilos_de_plano_no_grid() -> void:
	var styles := {}
	for s in [1, 2, 3, 4]:
		for car: CarState in _sim("silverstone", s).cars:
			styles[car.ai_style] = int(styles.get(car.ai_style, 0)) + 1
	assert_true(styles.has("padrao") and styles.has("mais") and styles.has("menos"), str(styles))
	assert_gt(int(styles["padrao"]), int(styles["mais"]), "o plano padrão continua o mais comum")


func test_pneus_planejados_cumprem_a_regra_e_aguentam() -> void:
	var short := 0
	var stints := 0
	for s in [1, 2, 3]:
		var sim := _sim("bahrain", s)
		var mult := sim.wear_multiplier()
		for car: CarState in sim.cars:
			if car.ai_plan.is_empty():
				continue
			assert_eq(car.ai_compounds.size(), car.ai_plan.size(), "um composto por parada")
			var all := {car.tyre: true}
			for c: String in car.ai_compounds:
				all[c] = true
			assert_gte(all.size(), 2, "dois compostos secos (%s)" % car.code())
			var bounds: Array = car.ai_plan.duplicate()
			bounds.append(sim.total_laps)
			for k in car.ai_compounds.size():
				var stint := int(bounds[k + 1]) - int(bounds[k])
				stints += 1
				if sim.tyres.expected_life_laps(car.ai_compounds[k], mult) * 1.3 < float(stint):
					short += 1  # raro: só o composto da regra cabia, e ele não aguenta o stint (a corrida faz uma parada a mais)
	assert_lte(short, stints / 20, "quase todo pneu planejado aguenta o stint (%d de %d não)" % [short, stints])


func test_nenhuma_parada_planejada_nas_voltas_finais() -> void:
	for c in ["monza", "interlagos", "monaco"]:
		var sim := _sim(c, 7)
		var margin := StrategyAI.end_margin(sim.total_laps)
		for car: CarState in sim.cars:
			for lap: int in car.ai_plan:
				assert_lte(lap, sim.total_laps - margin, "%s %s volta %d" % [c, car.code(), lap])


func test_corrida_sem_paradas_absurdas_no_fim_e_com_variedade() -> void:
	var late := 0
	var keys := {}
	for s in [1, 2]:
		var sim := _sim("silverstone", s)
		sim.pit_stop.connect(func(car: CarState, compound: String, _st: float) -> void:
			if sim.total_laps - car.laps_done <= 3 and sim.tyres.is_dry(compound) and car.damage_wing < 0.3:
				late += 1)
		sim.run_to_end()
		for car: CarState in sim.cars:
			if not car.retired:
				var seq := ""
				for st: Dictionary in car.stints:
					seq += String(st["compound"]).substr(0, 1)
				keys["%d|%d|%s%s" % [s, car.pit_stops, seq, car.tyre.substr(0, 1)]] = true
		for car: CarState in sim.cars:
			assert_false(car.disqualified, "todos cumprem a regra dos compostos")
	assert_lte(late, 1, "paradas nas 3 últimas voltas só em emergência")
	assert_gte(keys.size(), 14, "pelo menos ~7 estratégias diferentes por corrida")


func test_companheiros_as_vezes_dividem_a_aposta() -> void:
	var split := 0
	var pairs := 0
	for s in [1, 2, 3, 4, 5]:
		var by_team := {}
		for car: CarState in _sim("interlagos", s).cars:
			var tid := String(car.team["id"])
			by_team[tid] = by_team.get(tid, []) + ["%s|%d" % [car.ai_style, car.ai_plan.size()]]
		for tid: String in by_team:
			if (by_team[tid] as Array).size() == 2:
				pairs += 1
				if by_team[tid][0] != by_team[tid][1]:
					split += 1
	assert_gt(split, pairs / 4, "uma boa parte das duplas faz planos diferentes (%d de %d)" % [split, pairs])
