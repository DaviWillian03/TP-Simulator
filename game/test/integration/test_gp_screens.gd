extends GutTest
## Integração do modo Grande Prêmio: configuração, painel do fim de semana, treino e
## classificação ao vivo e a corrida usando o grid da classificação.

const OPTS := {"player_team": "williams", "duration_pct": 0.25, "weather": "dry", "incident_rate": 0.0, "seed": 4}


func after_each() -> void:
	Session.weekend = null
	Session.debug_advance_s = 0.0


func _open(scene: String) -> Control:
	var screen: Control = load(scene).instantiate()
	add_child_autofree(screen)
	await wait_process_frames(2)
	return screen


func _weekend_at(session: String) -> WeekendSim:
	var w := WeekendSim.new("interlagos", OPTS)
	while w.session_id() != session:
		w.simulate_current()
	Session.weekend = w
	return w


func test_configuracao_mostra_o_calendario_e_troca_o_circuito() -> void:
	Session.category = "F1"
	Session.player_team = "williams"
	Session.circuit_id = "interlagos"
	var screen: Control = await _open("res://src/ui/gp_setup_screen.tscn")
	assert_eq(Session.gp_tab, "season")
	assert_eq(screen._season_list.size(), 23, "as 23 etapas de 2026, na ordem real")
	assert_eq(screen._rows.size(), 23, "a aba do ano só tem o calendário")
	(screen._rows["monaco"] as Button).button_pressed = true
	assert_eq(Session.circuit_id, "monaco")
	assert_true((screen._rows["monaco"] as Button).button_pressed, "o cartão escolhido fica marcado")
	Session.circuit_id = "interlagos"


func test_circuitos_extra_tem_so_as_pistas_fora_do_calendario() -> void:
	Session.category = "F1"
	Session.player_team = "williams"
	var screen: Control = await _open("res://src/ui/gp_setup_screen.tscn")
	var season_ids: Array = screen._season_list.map(func(r: Dictionary) -> String: return r["id"])
	var extra_ids: Array = screen._extras.map(func(r: Dictionary) -> String: return r["id"])
	assert_true(extra_ids.has("bahrain") and extra_ids.has("hockenheim") and extra_ids.has("yeongam"))
	assert_false(extra_ids.has("sepang"), "Sepang é etapa de 2026")
	for cid: String in extra_ids:
		assert_false(season_ids.has(cid), "%s não se repete nas duas abas" % cid)
	screen._show_tab("extra")
	assert_eq(screen._rows.size(), extra_ids.size())
	assert_true(Session.gp_tab == "extra" and extra_ids.has(Session.circuit_id), "a aba nova escolhe uma pista dela")
	screen._show_tab("season")
	Session.circuit_id = "interlagos"


func test_configuracao_nao_escolhe_ano_categoria_nem_equipe() -> void:
	Session.category = "F1"
	Session.player_team = "williams"
	var screen: Control = await _open("res://src/ui/gp_setup_screen.tscn")
	for prop: String in ["_teams", "_cat_seg"]:
		assert_false(prop in screen, "sem %s: isso é da tela anterior" % prop)
	var emblems := screen.find_children("*", "TextureRect", true, false).filter(
		func(t: TextureRect) -> bool: return t.custom_minimum_size.x >= screen.EMBLEM_PX)
	assert_eq(emblems.size(), 1, "só o emblema da equipe escolhida, maior")
	for l: Label in screen._cards.find_children("*", "Label", true, false):
		assert_false(l.text.contains("2026") or l.text.to_upper().contains("ETAPA"), "cartão sem data: " + l.text)


func test_painel_monta_o_programa_do_treino_com_blocos() -> void:
	var w := _weekend_at("fp1")
	var screen: Control = await _open("res://src/ui/weekend_screen.tscn")
	var albon := "albon"
	assert_eq(w.program_of(albon).size(), 4, "começa com o programa padrão")
	screen._remove_block(albon, 3)
	screen._remove_block(albon, 2)
	screen._add_block(albon, "aero")
	assert_eq(w.program_of(albon), ["aero", "mech", "aero"] as Array[String])
	assert_true((screen._program_boxes[albon]["minutes"].text as String).begins_with("45 / 60 min"))


func test_treino_simulado_usa_o_programa_e_mostra_o_resultado() -> void:
	var w := _weekend_at("fp1")
	w.set_program("albon", ["race", "race", "race"])
	var screen: Control = await _open("res://src/ui/weekend_screen.tscn")
	assert_eq(screen.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "JOGAR").size(), 0,
		"treino não tem JOGAR (sempre simulado)")
	w.show_practice_report = true  # o que o botão SIMULAR faz antes de recarregar o painel
	w.simulate_current()
	assert_gt(float(w.setups["albon"].race_prep), 0.3, "três simulações de corrida preparam o ritmo de corrida")
	assert_true((w.last_practice["drivers"] as Dictionary).has("albon"))
	assert_true(String(w.last_practice["drivers"]["albon"]["grade"]) in ["A", "B", "C", "D"])
	var again: Control = await _open("res://src/ui/weekend_screen.tscn")
	assert_not_null(again._report_root, "abre a folha de resultado do treino")
	assert_false(w.show_practice_report, "a folha abre uma vez só")


func test_classificacao_ao_vivo_manda_o_carro_para_a_pista() -> void:
	_weekend_at("quali")
	var screen: Control = await _open("res://src/ui/quali_screen.tscn")
	screen.time_scale = 0.0
	var panel: Dictionary = screen._panels[0]
	var car: CarState = panel["car"]
	(panel["go"] as Button).pressed.emit()
	assert_not_null(screen._out_sheet, "o botão abre a folha de saída (v22-1)")
	var t0: float = screen.q.seg_time
	screen._process(1.0)
	assert_eq(screen.q.seg_time, t0, "a sessão espera enquanto a folha está aberta")
	screen._pick_out("set", screen.q.best_set(car, "medium"))
	screen._pick_out("mode", "limit")
	screen._pick_out("laps", 2)
	screen._confirm_out()
	assert_eq(screen.q.status_of(car), "Volta de saída")
	assert_eq(car.tyre, "medium")
	assert_eq(screen.q.laps_left[car], 2)
	assert_eq(screen.q.player_mode[car], "limit")
	screen._refresh_ui()
	assert_true((panel["go"] as Button).disabled, "não dá para sair de novo com o carro na pista")


func test_simular_resto_da_classificacao_gera_o_grid() -> void:
	var w := _weekend_at("quali")
	var screen: Control = await _open("res://src/ui/quali_screen.tscn")
	screen._simulate_rest()
	assert_true(screen.q.is_over())
	assert_true(screen._end_card.visible)
	w.finish_quali(screen.q)
	assert_eq(w.grids["race"].size(), 22)
	assert_eq(w.session_id(), "race")


func test_classificacao_para_no_fim_do_q1_e_mostra_o_resultado_ate_confirmar() -> void:
	_weekend_at("quali")
	var screen: Control = await _open("res://src/ui/quali_screen.tscn")
	screen.q.auto_player = true
	var guard := 0
	while not screen.q.waiting and guard < 100000:
		screen.q.step()
		guard += 1
	screen._show_result(0)
	await wait_process_frames(2)
	assert_not_null(screen._result, "a folha de resultado do Q1 abre")
	var t: float = screen.q.total_time
	screen._process(5.0)
	assert_eq(screen.q.total_time, t, "o Q2 não começa sozinho")
	assert_eq(screen.q.segment, 0)
	var res: QualiResultSheet = screen._result
	res.confirmed.emit()  # o que o botão CONTINUAR faz
	assert_eq(screen.q.segment, 1, "confirmou: começa o Q2")
	assert_false(screen.q.waiting)


func test_corrida_do_gp_larga_com_o_grid_da_classificacao() -> void:
	var w := _weekend_at("race")
	var screen: Control = await _open("res://src/ui/race_screen.tscn")
	screen.paused = true
	assert_not_null(screen.weekend)
	var pole: String = w.grids["race"][0]
	for car: CarState in screen.sim.cars:
		if car.driver["id"] == pole:
			assert_eq(car.grid_position, 0)
	var setup: CarSetup = w.setups["albon"]
	for car: CarState in screen.sim.cars:
		if car.driver["id"] == "albon":
			assert_almost_eq(car.setup_penalty_s, setup.lap_penalty_s(), 0.0001, "acerto dos treinos vale na corrida")


# --- direção Garagem: tela inicial e configuração ---------------------------------------

## Menu principal só com logo e modos (v16-1); a escolha de equipe é uma tela dentro do modo (v16-2).
func test_menu_sem_equipe_e_escolha_de_equipe_troca_e_confirma() -> void:
	var before := Session.player_team
	var title: Control = await _open("res://src/ui/title_screen.tscn")
	assert_false("_team_pill" in title, "o menu principal não tem escolha de equipe")
	Session.team_select_mode = "gp"
	var screen: Control = await _open("res://src/ui/team_select_screen.tscn")
	assert_eq(screen._strip.get_child_count(), 11, "um emblema por equipe")
	var tile: Button = screen._strip.get_child(2).get_child(0)  # Ferrari (terceira equipe nos dados)
	tile.pressed.emit()
	await wait_process_frames(1)
	assert_eq(screen._team, "ferrari")
	assert_eq(screen._name.text, "FERRARI")
	assert_eq(screen._drivers.get_child_count(), 3, "título + 2 pilotos")
	Session.player_team = before


func test_menu_nao_tem_corrida_rapida() -> void:
	var screen: Control = await _open("res://src/ui/title_screen.tscn")
	for l: Label in screen.find_children("*", "Label", true, false):
		assert_false(l.text.to_lower().contains("corrida rápida"), "o modo saiu do jogo (2026-11-08)")


func test_configuracao_preserva_as_escolhas_do_session() -> void:
	Session.category = "F1"
	Session.player_team = "williams"
	Session.gp_weather = "rain"
	Session.gp_format = "race_only"
	var screen: Control = await _open("res://src/ui/gp_setup_screen.tscn")
	var pressed: Array = []
	for b: Button in screen.find_children("*", "Button", true, false):
		if b.has_meta("value") and b.button_pressed:
			pressed.append(b.get_meta("value"))
	assert_has(pressed, "rain")
	assert_has(pressed, "race_only")
	assert_eq(screen._go.text, "COMEÇAR CORRIDA", "o botão diz o que vai acontecer")
	assert_false(screen.sprint_allowed(), "só a corrida: sem opção de sprint")
	Session.gp_weather = "dynamic"
	Session.gp_format = "full"


func test_clima_antigo_vira_dinamico() -> void:
	Session.category = "F1"
	Session.player_team = "williams"
	Session.gp_weather = "realistic"
	var screen: Control = await _open("res://src/ui/gp_setup_screen.tscn")
	assert_eq(Session.gp_weather, "dynamic", "Dinâmico é o padrão e substitui o Variável")
	assert_eq(screen.WEATHER.map(func(w: Array) -> String: return w[0]), ["dynamic", "dry", "rain"])


func test_qualquer_gp_da_f1_2026_pode_virar_sprint() -> void:
	Session.category = "F1"
	Session.player_team = "williams"
	Session.gp_format = "full"
	Session.circuit_id = "monaco"
	var screen: Control = await _open("res://src/ui/gp_setup_screen.tscn")
	assert_true(screen.sprint_allowed())
	assert_false(Session.gp_sprint, "Mônaco não é sprint de verdade: começa Normal")
	Session.gp_sprint = true
	var opts := Session.gp_options()
	opts["weather"] = "dry"
	assert_true(WeekendSim.new("monaco", opts).sprint_weekend, "o fim de semana ganha a sprint")
	Session.gp_sprint = false
	Session.gp_sprint_for = ""
	Session.circuit_id = "interlagos"


# --- campanha ---------------------------------------------------------------------------

func test_criacao_de_equipe_valida_nome_sigla_e_pilotos() -> void:
	var screen: Control = await _open("res://src/ui/team_creator_screen.tscn")
	screen._go(1)
	await wait_process_frames(1)
	assert_true(screen._next.disabled, "sem nome e sigla não avança")
	screen.spec["name"] = "Aurora Racing"
	screen.spec["short"] = "AUR"
	screen._validate()
	assert_false(screen._next.disabled)
	screen._go(3)
	await wait_process_frames(1)
	assert_true(screen._next.disabled, "precisa de dois pilotos")
	screen._toggle_driver("rafael_camara")
	screen._toggle_driver("gabriele_mini")
	assert_false(screen._next.disabled)
	assert_eq(screen.spec["drivers"], ["rafael_camara", "gabriele_mini"])
	screen._toggle_driver("rafael_camara")
	assert_true(screen._next.disabled, "tocar de novo tira o piloto")


func test_origem_montadora_trava_o_motor_proprio() -> void:
	var screen: Control = await _open("res://src/ui/team_creator_screen.tscn")
	screen.spec["origin"] = "manufacturer"
	screen._go(2)
	await wait_process_frames(1)
	assert_eq(screen.spec["engine"], "own")
	var enabled: Array = screen._content.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.toggle_mode and not b.disabled and String(b.text).contains("cliente"))
	assert_eq(enabled.size(), 0, "fornecedores desabilitados para a montadora")


func test_sede_avanca_o_tempo_e_leva_ao_fim_de_semana() -> void:
	var c := Campaign.new_real("williams")
	Session.campaign = c
	var screen: Control = await _open("res://src/ui/campaign_hub_screen.tscn")
	var days := c.days_to_event()
	assert_gt(days, 0)
	screen._on_one_day()  # recarrega a sede com 1 dia a menos
	assert_eq(c.days_to_event(), days - 1)
	c.advance_to_event()
	assert_true(c.event_ready())
	Session.campaign = null


func test_relatorio_fecha_a_temporada_uma_unica_vez() -> void:
	var c := Campaign.new_real("mclaren")
	c.round = Campaign.calendar().size()
	Session.campaign = c
	var screen: Control = await _open("res://src/ui/campaign_report_screen.tscn")
	assert_eq(c.seasons.size(), 1)
	assert_eq(screen.report["season"], 2026)
	var again: Control = await _open("res://src/ui/campaign_report_screen.tscn")
	assert_eq(c.seasons.size(), 1, "reabrir o relatório não fecha a temporada de novo")
	Session.campaign = null


func test_estrategia_antes_da_largada_edita_e_confirma() -> void:
	var w := _weekend_at("race")
	var screen: Control = await _open("res://src/ui/strategy_screen.tscn")
	assert_true(screen.chosen.has("albon") and screen.chosen.has("sainz"))
	var laps0: int = screen.chosen["albon"]["stints"][0]["laps"]
	if (screen.chosen["albon"]["stints"] as Array).size() > 1:
		assert_true(RaceStrategy.adjust_laps(screen.chosen["albon"], 0, 2))
		assert_eq(int(screen.chosen["albon"]["stints"][0]["laps"]), laps0 + 2)
	w.strategy = screen.chosen.duplicate(true)  # o que o IR PARA O GRID grava
	var sim := w.make_race()
	for car in sim.cars:
		if car.driver["id"] == "albon":
			assert_eq(car.tyre, String(screen.chosen["albon"]["stints"][0]["compound"]))


func test_estrategia_troca_o_pneu_de_cada_trecho_com_um_toque() -> void:
	_weekend_at("race")
	var screen: Control = await _open("res://src/ui/strategy_screen.tscn")
	var did: String = screen.current
	var stints: Array = screen.chosen[did]["stints"]
	var last := stints.size() - 1
	var other := "hard" if String(stints[last]["compound"]) != "hard" else "medium"
	var btn: Button = screen.find_child("Tyre_%d_%s" % [last, other], true, false)
	assert_not_null(btn, "o editor mostra os três pneus de cada trecho")
	btn.pressed.emit()
	await wait_process_frames(1)
	assert_eq(String(screen.chosen[did]["stints"][last]["compound"]), other)
	assert_true(screen.edited[did], "marca como ajustada")
	if stints.size() > 1:
		var lap0 := int(RaceStrategy.stop_laps(screen.chosen[did])[0])
		(screen.find_child("StopPlus_0", true, false) as Button).pressed.emit()
		assert_eq(int(RaceStrategy.stop_laps(screen.chosen[did])[0]), lap0 + 1, "+ adia a parada")
	await wait_process_frames(2)
	assert_eq(TestClickable.covered_buttons(screen).size(), 0, "\n".join(TestClickable.covered_buttons(screen)))


func test_grid_mostra_da_ultima_fila_para_a_primeira_e_larga() -> void:
	var w := _weekend_at("race")
	var screen: Control = await _open("res://src/ui/grid_screen.tscn")
	assert_eq(screen.row, screen.rows - 1, "começa pela última fila")
	assert_eq(screen._cards.size(), 2, "dois pilotos por vez")
	screen._process(screen.ROW_S + 0.01)
	assert_eq(screen.row, screen.rows - 2)
	assert_true(w.quali_times["race"].size() > 0, "tempos da classificação para os cartões")
	assert_eq(screen.order[0].driver["id"], w.grids["race"][0], "a ordem é a do grid")


func test_escolha_de_equipe_troca_para_a_f2() -> void:
	var before_team := Session.player_team
	var before_cat := Session.category
	Session.team_select_mode = "gp"
	Session.category = "F1"
	var screen: Control = await _open("res://src/ui/team_select_screen.tscn")
	screen._set_category("F2")
	await wait_process_frames(1)
	assert_eq(screen._teams.size(), 11)
	assert_true(String(screen._team).begins_with("f2_"))
	assert_eq(screen._strip.get_child_count(), 11)
	Session.player_team = before_team
	Session.category = before_cat


func test_gp_da_f2_mostra_so_as_etapas_da_categoria() -> void:
	var before_team := Session.player_team
	Session.player_team = "f2_camposracing"
	Session.category = "F2"
	var screen: Control = await _open("res://src/ui/gp_setup_screen.tscn")
	var ids: Array = screen._season_list.map(func(r: Dictionary) -> String: return r["id"])
	assert_eq(ids, Series.data()["series"]["F2"]["round_circuits"], "só as etapas reais da F2 em 2026, na ordem")
	assert_true(screen._extras.any(func(r: Dictionary) -> bool: return r["id"] == "suzuka"), "o resto vai para Circuitos extra")
	assert_false(screen.sprint_allowed(), "opção de sprint é só da F1")
	Session.player_team = before_team
	Session.category = "F1"


func test_gp_de_2012_lista_o_calendario_daquele_ano() -> void:
	Session.gp_season = "2012"
	Session.player_team = "lotus"
	Session.category = "F1"
	Session.circuit_id = "suzuka"
	var screen: Control = await _open("res://src/ui/gp_setup_screen.tscn")
	assert_eq(String(screen._season_list[0]["id"]), "albertpark_2012", "ordem real de 2012 (Albert Park com o traçado daquele ano)")
	assert_eq(screen._season_list.size(), Season.calendar("2012").size())
	assert_false((screen._rows["yeongam"] as Button).disabled, "Coreia com traçado do OpenStreetMap")
	assert_false((screen._rows["suzuka"] as Button).disabled)
	assert_false(screen._rows.has("miami"), "Miami não existia em 2012")
	assert_true(screen._extras.any(func(r: Dictionary) -> bool: return r["id"] == "miami"), "fica em Circuitos extra")
	assert_false(screen.sprint_allowed(), "2012 não tinha sprint")
	assert_eq(Season.active, "2012", "cores e logos da época")
	Session.gp_season = Season.DEFAULT
	Session.player_team = "williams"
	TeamEmblems.use_season(Season.DEFAULT)


func test_seletor_de_ano_no_mundial_comeca_a_temporada_escolhida() -> void:
	Session.team_select_mode = "world"
	Session.world_season = "2012"
	Session.category = "F1"
	Session.player_team = "lotus"
	var screen: Control = await _open("res://src/ui/team_select_screen.tscn")
	assert_eq(screen._teams.size(), 12)
	assert_eq(screen._team, "lotus")
	screen._set_season("2026")
	assert_eq(screen._teams.size(), 11, "de volta a 2026")
	assert_eq(screen._team, "mclaren", "Lotus não existe em 2026: vai para a primeira equipe")
	assert_eq(Session.world_season, "2026")
	Session.world_season = Season.DEFAULT
	Session.player_team = "williams"
	TeamEmblems.use_season(Season.DEFAULT)


# --- folhas de resultado (v51) ----------------------------------------------------------------------------

func test_folha_da_corrida_tem_grid_pneus_e_pontos() -> void:
	var w := _weekend_at("race")
	w.simulate_current()
	var sheet: Dictionary = w.sheets["race"]
	var rows: Array = sheet["rows"]
	assert_eq(rows.size(), w.drivers.size())
	assert_eq(String(rows[0]["id"]), String(w.results["race"][0]), "mesma ordem do resultado")
	assert_eq(int(rows[0]["pts"]), 25)
	assert_gt(int(rows[0]["grid"]), 0, "posição de largada")
	assert_gt((rows[0]["tyres"] as Array).size(), 0, "pneus de cada trecho")
	assert_false(sheet["pole"].is_empty())
	assert_eq(w.show_result_sheet, "race", "o painel abre a folha da corrida simulada")
	var again := WeekendSim.from_save(w.to_save())
	assert_eq((again.sheets["race"]["rows"] as Array).size(), rows.size(), "a folha vai no save")


func test_painel_abre_a_folha_da_corrida_simulada() -> void:
	var w := _weekend_at("race")
	w.simulate_current()
	var screen: Control = await _open("res://src/ui/weekend_screen.tscn")
	var view: RaceResultView = screen.find_child("ResultSheet", true, false)
	assert_not_null(view, "folha do resultado por cima do painel")
	assert_not_null(view.find_child("Podium1", true, false), "pódio")
	assert_null(view.find_child("MenuButton", true, false), "no painel só tem CONTINUAR")
	assert_eq(TestClickable.covered_buttons(view).size(), 0, "\n".join(TestClickable.covered_buttons(view)))
	(view.find_child("ContinueButton", true, false) as Button).pressed.emit()
	await wait_process_frames(2)
	assert_false(is_instance_valid(view), "CONTINUAR fecha a folha")
	assert_eq(w.show_result_sheet, "", "não reabre")


func test_painel_abre_a_folha_da_classificacao_simulada() -> void:
	var w := _weekend_at("quali")
	w.simulate_current()
	var screen: Control = await _open("res://src/ui/weekend_screen.tscn")
	var view: QualiSimView = screen.find_child("ResultSheet", true, false)
	assert_not_null(view)
	assert_not_null(view.find_child("PoleCard", true, false))
	assert_not_null(view.find_child("Grid_%s" % w.grids["race"][0], true, false), "grid com todos")
	assert_eq(view.find_children("Grid_*", "", true, false).size(), w.drivers.size())


func test_fim_da_corrida_jogada_mostra_podio_e_classificacao() -> void:
	var w := _weekend_at("race")
	var sim := w.make_race()
	sim.run_to_end()
	var view := RaceResultView.new().setup(WeekendSim.race_sheet(sim, w), w.drivers, w.tyres)
	add_child_autofree(view)
	await wait_process_frames(2)
	assert_not_null(view.find_child("Podium1", true, false))
	assert_eq(view.find_child("ResultList", true, false).get_child(0).get_child_count(), sim.cars.size())
	assert_eq(TestClickable.covered_buttons(view).size(), 0)
