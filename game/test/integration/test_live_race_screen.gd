extends GutTest
## Tela da corrida (2026-12-18): voltar pergunta antes de sair, e a corrida salva é retomada no ponto certo, pausada.

const OPTS := {"weather": "dry", "incident_rate": 0.0, "duration_pct": 0.1, "seed": 7, "player_team": "williams"}


func after_each() -> void:
	Session.weekend = null
	Session.live_resume = {}
	Session.pending_race = null


func _weekend_at_race() -> WeekendSim:
	var w := WeekendSim.new("interlagos", OPTS)
	while w.session_id() != "race":
		w.simulate_current()
	return w


func _open_race() -> Control:
	var screen: Control = load("res://src/ui/race_screen.tscn").instantiate()
	add_child_autofree(screen)
	await wait_process_frames(2)
	return screen


func test_corrida_salva_volta_no_mesmo_ponto_e_pausada() -> void:
	var w := _weekend_at_race()
	var snapshot := w.to_save()
	var ref := w.make_race()
	ref.advance(ref.track.base_lap_time_s * 2.5)
	for c in ref.cars:
		if c.is_player:
			ref.command("set_approach", c, [1])
			break
	ref.advance(20.0)
	Session.weekend = WeekendSim.from_save(snapshot)
	Session.live_resume = {"weekend": snapshot, "step": ref.steps, "commands": ref.commands.duplicate(true)}
	var screen: Control = await _open_race()
	var guard := 0
	while screen._replaying and guard < 600:
		await wait_process_frames(1)
		guard += 1
	assert_false(screen._replaying, "a reconstrução termina")
	assert_null(screen.find_child("ReplayOverlay", true, false), "a barra some no fim")
	var sim: RaceSim = screen.sim
	assert_eq(sim.steps, ref.steps, "volta no passo salvo")
	assert_eq(sim.commands, ref.commands, "as ordens do jogador continuam gravadas")
	for i in sim.cars.size():
		assert_eq(sim.cars[i].distance, ref.cars[i].distance)
	assert_true(screen.paused, "volta pausada")
	assert_true(Session.live_resume.is_empty())


func test_voltar_na_corrida_pergunta_antes_de_sair() -> void:
	Session.weekend = _weekend_at_race()
	var screen: Control = await _open_race()
	screen._intro = null  # (sem esperar a abertura)
	screen.paused = false
	screen._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await wait_process_frames(1)
	var sheet := screen.find_child("LeaveSheet", true, false)
	assert_not_null(sheet, "voltar abre a pergunta, não sai direto")
	assert_true(screen.paused, "a corrida espera a resposta")
	assert_eq(TestClickable.covered_buttons(sheet).size(), 0, "\n".join(TestClickable.covered_buttons(sheet)))
	(sheet.find_child("Stay", true, false) as Button).pressed.emit()
	await wait_process_frames(2)
	assert_null(screen.find_child("LeaveSheet", true, false), "continuar correndo fecha a pergunta")
	assert_false(screen.paused, "e a corrida segue")
	screen._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await wait_process_frames(1)
	assert_not_null(screen.find_child("LeaveSheet", true, false))
	screen._notification(NOTIFICATION_WM_GO_BACK_REQUEST)  # voltar de novo (Esc de novo) = continuar
	await wait_process_frames(2)
	assert_null(screen.find_child("LeaveSheet", true, false))
	assert_true(screen.is_inside_tree(), "e a corrida continua na tela")
