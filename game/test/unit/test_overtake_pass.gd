extends GutTest
## Ultrapassagem gradual (o atacante passa pelo lado; ninguém é teletransportado) e pneu estourado (não segura a fila).


func _sim(options: Dictionary) -> RaceSim:
	var opts := {"weather": "dry", "incident_rate": 0.0}
	opts.merge(options, true)
	return RaceSim.new(TrackModel.new(GameData.circuit("interlagos")), TyreModel.new(GameData.tyres()),
		GameData.teams(), GameData.drivers(), opts)


func _lane0_order(sim: RaceSim) -> Array:
	var out := []
	for c in sim._running_order():
		if c.lane() == 0:
			out.append(c)
	return out


func test_passado_fica_logo_atras_de_quem_passou() -> void:
	for seed in [1, 2, 3]:
		var sim := _sim({"duration_pct": 0.3, "seed": seed})
		var bad := [0]
		var total := [0]
		sim.overtake.connect(func(a: CarState, d: CarState, _z: String) -> void:
			total[0] += 1
			var o := _lane0_order(sim)
			if o.find(d) != o.find(a) + 1:
				bad[0] += 1)
		sim.run_to_end()
		assert_gt(total[0], 0, "houve ultrapassagens (semente %d)" % seed)
		assert_eq(bad[0], 0, "o passado cai só uma posição (semente %d)" % seed)


func test_ninguem_pula_na_pista() -> void:
	var sim := _sim({"duration_pct": 0.3, "seed": 4})
	var last := {}
	var max_step := 0.0
	while not sim.is_over():
		sim.step()
		for c in sim.cars:
			if last.has(c) and c.lane() == 0 and not c.finished:
				max_step = maxf(max_step, c.distance - float(last[c]))
			last[c] = c.distance
	assert_lt(max_step, 12.0, "nenhum carro avança mais que ~120 m/s num passo (sem teletransporte)")


func test_pneu_estourado_nao_segura_a_fila() -> void:
	var sim := _sim({"duration_pct": 0.3, "seed": 5})
	while sim.cars[0].laps_done < 3:
		sim.step()
	var order := sim._running_order()
	var victim: CarState = order[0]
	# leva o líder ao meio da volta (longe do box) e fura o pneu
	while fposmod(victim.distance, sim.track.length_m) / sim.track.length_m < 0.3 \
			or fposmod(victim.distance, sim.track.length_m) / sim.track.length_m > 0.35:
		sim.step()
	order = sim._running_order()
	var close_behind := []
	for c in order:
		if c != victim and c.lane() == 0 and victim.distance - c.distance > 0.0 and victim.distance - c.distance < 150.0:
			close_behind.append(c)
	victim.punctured = true
	for i in 150:  # 15 s
		sim.step()
	assert_false(close_behind.is_empty(), "havia carros logo atrás")
	for c: CarState in close_behind:
		assert_gt(c.distance, victim.distance, "%s passou o carro com pneu estourado" % c.code())
