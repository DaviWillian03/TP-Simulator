extends GutTest
## Campeonato Mundial F1: temporada real de 2026, sem desenvolvimento, com limite de motor/câmbio.

const DRY := {"weather": "dry", "incident_rate": 0.0, "duration_pct": 0.1}


func _w() -> WorldChampionship:
	var w := WorldChampionship.start("williams")
	w.seed_base = 11
	w.parts.setup(GameData.teams(), 11)
	return w


func test_notas_vem_da_temporada_real_e_o_grid_e_equilibrado() -> void:
	var w := _w()
	var teams := w.teams_for_gp("austin")
	var by := {}
	for t: Dictionary in teams:
		by[t["id"]] = float(t["car_rating"])
	assert_gt(by["mercedes"], by["cadillac"], "a Mercedes (dominante em 2026) é melhor que a Cadillac")
	assert_gt(by["mercedes"], by["williams"])
	var spread := float(by.values().max()) - float(by.values().min())
	assert_lt(spread, 9.0, "grid mais equilibrado que o real (a diferença antes passava de 11 pontos)")
	assert_gt(spread, 3.0, "mas ainda há favoritos")


func test_forca_na_pista_nao_vem_mais_do_resultado_real() -> void:
	var w := _w()
	var a := {}
	for t: Dictionary in w.teams_for_gp("hungaroring"):  # McLaren venceu na Hungria: não pesa mais (sorteio interno)
		a[t["id"]] = float(t["car_rating"])
	for t: Dictionary in w.teams_for_gp("lasvegas"):
		assert_almost_eq(float(t["car_rating"]), float(a[t["id"]]), 0.0001, "%s: mesma nota base em toda pista" % t["id"])


func test_sorteio_da_temporada_reparte_paradas_e_forma() -> void:
	var w := _w()
	var d := w.meta_draw()
	var count := {1: 0, 2: 0, 3: 0}
	for cid: String in d["stops"]:
		count[int(d["stops"][cid])] += 1
	var n := w.cal().size()
	assert_eq(count[3], roundi(n * 0.20), "20% três paradas")
	assert_eq(count[2], roundi(n * 0.35), "35% duas paradas")
	assert_eq(count[1], n - count[3] - count[2], "45% uma parada")
	var o := w.weekend_options()
	assert_true((o["meta"] as Dictionary).has("stops"), "o fim de semana recebe o sorteio da etapa")


func test_temporada_tem_22_gps_e_pilotos_reais() -> void:
	var w := _w()
	assert_eq(WorldChampionship.calendar().size(), 23, "22 GPs reais + GP da Malásia")
	assert_eq(w.drivers().size(), 22)
	assert_eq(w.next_round()["id"], "albertpark")


func test_fim_de_semana_soma_pontos_e_avanca_a_rodada() -> void:
	var w := _w()
	var opts := w.weekend_options(DRY)
	assert_true(opts["world"])
	var wk := WeekendSim.new(w.next_round()["id"], opts)
	var guard := 0
	while not wk.is_over() and guard < 20:
		wk.simulate_current()
		guard += 1
	assert_true(wk.is_over())
	w.record_weekend(wk)
	assert_eq(w.round, 1)
	var total := 0
	for row: Array in w.driver_standings():
		total += int(row[1])
	assert_gt(total, 0)
	var winner: String = wk.results["race"][0]
	assert_eq(int(w.wins[winner]), 1)
	assert_eq(w.history.size(), 1)


func test_motor_ganha_punicao_so_perto_do_fim_da_temporada() -> void:
	var w := _w()
	var teams := GameData.teams()
	var first_round := {}
	for r in 22:
		for t: Dictionary in teams:
			if int(w.parts.penalty_for(String(t["id"]), 0)["places"]) > 0 and not first_round.has(t["id"]):
				first_round[t["id"]] = r + 1
		w.parts.after_race(teams)
	assert_gt(first_round.size(), 6, "a maioria das equipes passa do limite de 4 motores")
	for id: String in first_round:
		assert_gt(int(first_round[id]), 12, "%s: o 5º motor só aparece no fim do ano" % id)


func test_desgaste_alto_aumenta_chance_de_quebra() -> void:
	var w := _w()
	assert_eq(w.parts.worn_fail_mult("ferrari", 0), 1.0)
	w.parts.unit("ferrari", 0, "pu")["wear"] = 100.0
	assert_gt(w.parts.worn_fail_mult("ferrari", 0), 1.5)


func test_save_e_carga_preservam_tudo() -> void:
	var w := _w()
	w.driver_points["norris"] = 25
	w.round = 4
	w.wins["norris"] = 1
	w.save("user://_wc_test.json")
	var r := WorldChampionship.load_saved("user://_wc_test.json")
	assert_not_null(r)
	assert_eq(r.round, 4)
	assert_eq(int(r.driver_points["norris"]), 25)
	assert_eq(r.player_team, "williams")
	assert_eq(r.parts.state.size(), w.parts.state.size())
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://_wc_test.json"))


func test_gp_da_malasia_vem_entre_baku_e_singapura() -> void:
	Campaign.legacy_calendar = false
	var ids: Array = Campaign.calendar().map(func(r: Dictionary) -> String: return String(r["id"]))
	var i := ids.find("sepang")
	assert_eq(ids[i - 1], "baku")
	assert_eq(ids[i + 1], "singapore", "como no ano real (GP do Bahrein levado a Sepang em outubro)")
	assert_eq(String(Campaign.calendar()[i]["grand_prix"]), "GP da Malásia", "sem o nome do Bahrein")
	assert_eq(String(Campaign.calendar()[3]["id"]), "miami")
	assert_eq(ids.size(), 23)


func test_save_no_meio_da_temporada_termina_o_ano_na_ordem_antiga() -> void:
	# save de antes da mudança, Malásia já corrida em abril: termina o ano com ela na 4ª etapa
	var d := {"round": 8, "calendar_n": 23}
	assert_eq(Campaign.calendar_rev_of(d, 8, 23), 1)
	assert_eq(Campaign.calendar_rev_of({"round": 2, "calendar_n": 23}, 2, 23), Campaign.CAL_REV, "ainda não correu: ordem nova")
	assert_eq(Campaign.calendar_rev_of({"round": 8, "cal_rev": 2}, 8, 23), 2, "save novo não muda")
	Campaign.legacy_calendar = true
	assert_eq(String(Campaign.calendar()[3]["id"]), "sepang")
	assert_eq(String(Campaign.calendar()[3]["date"]), "2026-04-12")
	assert_eq(Campaign.calendar().size(), 23)
	var legacy := Campaign.calendar()
	var f2 := CategoryRules.rounds("F2")  # as etapas da F2 seguem a ordem em uso (pelas pistas, não por posição)
	Campaign.legacy_calendar = false
	assert_eq(f2.map(func(i: int) -> String: return String(legacy[i]["id"])), Series.data()["series"]["F2"]["round_circuits"])


func test_temporada_nova_volta_para_a_ordem_atual() -> void:
	var c := Campaign.new_real("williams")
	c.cal_rev = 1
	c.use_calendar()
	assert_true(Campaign.legacy_calendar)
	c.start_next_season()
	assert_eq(c.cal_rev, Campaign.CAL_REV)
	assert_false(Campaign.legacy_calendar)


func test_etapas_da_f2_sao_as_pistas_reais() -> void:
	Campaign.legacy_calendar = false
	var cal := Campaign.calendar()
	var got: Array = CategoryRules.rounds("F2").map(func(i: int) -> String: return String(cal[i]["id"]))
	assert_eq(got, Series.data()["series"]["F2"]["round_circuits"])
	assert_false(got.has("sepang"))


func test_save_antigo_continua_na_mesma_corrida_depois_da_malasia() -> void:
	assert_eq(Campaign.migrate_round({"round": 2}), 2, "antes da Malásia: ela entra no caminho")
	assert_eq(Campaign.migrate_round({"round": 3}), 4, "a próxima era Miami: continua Miami")
	assert_eq(Campaign.migrate_round({"round": 10, "calendar_n": 23}), 10, "save novo não muda")
