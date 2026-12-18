extends GutTest
## Corrida ao vivo salva (2026-12-18). Pedido: "existe a possibilidade de salvar a corrida ao vivo e, caso o aplicativo
## feche sozinho ou sem querer volte no meio da corrida, quando eu reabrir o modo que estava jogando?"
## O save guarda o fim de semana da largada, o passo da corrida e os comandos do jogador; a corrida é refeita até o
## passo salvo. Aqui: a corrida refeita é idêntica à jogada (com chuva, incidentes, rádio e ordens), e o arquivo volta.

const OPTS := {"duration_pct": 0.3, "seed": 11, "player_team": "mclaren"}  ## clima e incidentes ligados: mais sorteio


func before_each() -> void:
	SaveSlots.current = 1
	SaveSlots.delete_weekend("gp")


func after_all() -> void:
	SaveSlots.delete_weekend("gp")


func _race_weekend() -> WeekendSim:
	var w := WeekendSim.new("silverstone", OPTS)
	while w.session_id() != "race":
		w.simulate_current()
	return w


func _mine(sim: RaceSim) -> Array[CarState]:
	var out: Array[CarState] = []
	for c in sim.cars:
		if c.is_player:
			out.append(c)
	return out


## Joga como a tela: avança em pedaços de tamanhos variados (quadros) e dá ordens de vez em quando.
func _play(sim: RaceSim, until_s: float) -> void:
	var frame := [0.016, 0.033, 0.13, 0.4, 0.8]
	var k := 0
	var ordered := {}
	while sim.time_s < until_s and not sim.is_over():
		sim.advance(frame[k % frame.size()])
		k += 1
		var me := _mine(sim)
		var lap := sim.leader_lap()
		if lap == 2 and not ordered.has("m"):
			ordered["m"] = true
			sim.command("set_mission_base", me[0], ["push", 0])
			sim.command("set_approach", me[1], [1])
			sim.command("set_team_order", me[1], [int(CarState.TeamOrder.NO_DEFEND)])
		if lap == 4 and not ordered.has("p"):
			ordered["p"] = true
			sim.command("set_pit_plan", me[0], [PitStop.make_plan("hard")])
		if me[0].in_pit and me[0].box_hold_s > 0.0 and not me[0].box_tapped:
			sim.command("pit_tap", me[0], [0.8])
		for car in me:
			var q := sim.radio.pending_for(car)
			if not q.is_empty():
				sim.command("radio_answer", null, [int(q["id"]), 0])


func _state(sim: RaceSim) -> Array:
	var out: Array = [snappedf(sim.time_s, 0.001), sim.steps, sim.weather.wetness, sim.control.flag]
	for c in sim.cars:
		out.append([c.driver["id"], c.distance, c.tyre, c.tyre_wear, c.pit_stops, c.retired, c.laps_done, c.approach, int(c.team_order)])
	return out


func test_corrida_refeita_com_os_comandos_e_igual_a_jogada() -> void:
	var w := _race_weekend()
	var snapshot := w.to_save()
	var a := w.make_race()
	_play(a, a.track.base_lap_time_s * 6.5)
	assert_gt(a.commands.size(), 3, "o jogador deu ordens durante a corrida")
	var b := WeekendSim.from_save(snapshot).make_race()
	b.replay(a.commands, a.steps)
	assert_eq(b.steps, a.steps)
	assert_eq(_state(b), _state(a), "no ponto salvo, a corrida refeita está igual à jogada")
	a.run_to_end()
	b.run_to_end()
	assert_eq(_state(b), _state(a), "e segue igual até a bandeirada")


func test_save_da_corrida_volta_igual_e_sai_com_o_fim_de_semana() -> void:
	var w := _race_weekend()
	var a := w.make_race()
	_play(a, a.track.base_lap_time_s * 3.0)
	assert_true(SaveSlots.save_live_race("gp", 0, w.to_save(), a))
	var d := SaveSlots.load_live_race("gp")
	assert_false(d.is_empty())
	assert_eq(int(d["step"]), a.steps)
	assert_eq(d["commands"], a.commands)
	assert_eq(int(d["laps"]), a.total_laps)
	var b := WeekendSim.from_save(d["weekend"]).make_race()
	b.replay(d["commands"], int(d["step"]))
	assert_eq(_state(b), _state(a), "o arquivo traz tudo o que a corrida precisa")
	SaveSlots.delete_weekend("gp")
	assert_false(SaveSlots.has_live_race("gp"), "sem fim de semana, a corrida salva também sai")


func test_corrida_de_outra_rodada_do_campeonato_e_descartada() -> void:
	var w := _race_weekend()
	var a := w.make_race()
	a.advance(30.0)
	SaveSlots.save_live_race("world", 3, w.to_save(), a)
	assert_true(SaveSlots.load_live_race("world", 4).is_empty(), "o Mundial já passou desta rodada")
	assert_false(SaveSlots.has_live_race("world"))
	SaveSlots.save_live_race("world", 3, w.to_save(), a)
	assert_true(SaveSlots.load_live_race("campaign", 3).is_empty(), "save do Mundial não abre na Campanha")
	SaveSlots.delete_live_race("world")
