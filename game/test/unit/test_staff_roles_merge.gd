extends GutTest
## 2026-12-10: a campanha passa de 6 cargos técnicos para 3 (diretor, projeto e aerodinâmica, estratégia e pista).


func test_cargos_antigos_viram_os_novos() -> void:
	assert_eq(Personnel.campaign_role("aero"), "design")
	assert_eq(Personnel.campaign_role("designer"), "design")
	for r: String in ["trackside", "race1", "race2"]:
		assert_eq(Personnel.campaign_role(r), "strategy", r)
	for p: Dictionary in Personnel.staff_pool():
		assert_true(Personnel.ROLES.has(String(p["role"])), String(p["id"]))


func test_cada_equipe_tem_um_tecnico_por_cargo_e_o_resto_vai_ao_mercado() -> void:
	var camp := Campaign.new_real("williams")
	for t: Dictionary in camp.teams():
		var count := {}
		for p: Dictionary in Personnel.staff_pool():
			if String(camp.personnel.contracts.get(p["id"], {}).get("team", "")) == t["id"]:
				count[p["role"]] = int(count.get(p["role"], 0)) + 1
		for role: String in Personnel.ROLES:
			assert_eq(int(count.get(role, 0)), 1, "%s · %s" % [t["id"], role])
	var lambiase: String = Personnel.team_staff("redbull")["race1"]["id"]
	if camp.personnel.staff_of(camp, "redbull", "strategy")["id"] != lambiase:
		assert_eq(String(camp.personnel.contracts[lambiase]["team"]), "", "quem sobrou na fusão fica livre no mercado")


func test_projeto_usa_um_so_tecnico_para_os_quatro_departamentos() -> void:
	var camp := Campaign.new_real("williams")
	var fx := camp.personnel.staff_effects(camp)
	assert_almost_eq(float(fx["aero.days"]) , float(fx["chassis.days"]), 0.0001)
	assert_almost_eq(float(fx["aero.success"]), float(fx["engine.success"]), 0.0001)


func test_save_antigo_com_seis_cargos_e_convertido() -> void:
	var camp := Campaign.new_real("williams")
	var real := Personnel.team_staff("williams")
	var pe := camp.personnel
	pe.staff = {}
	for role: String in ["director", "aero", "designer", "trackside", "race1", "race2"]:
		pe.staff[role] = String(real[role]["id"])
		pe.contracts[real[role]["id"]] = {"team": "williams", "salary": 0.5, "until": camp.season + 2}
	pe.repair_staff(camp)
	assert_eq(pe.staff.keys().size(), 3)
	for role: String in Personnel.ROLES:
		assert_true(pe.staff.has(role), role)
	var best_design: Dictionary = real["aero"] if int(real["aero"]["skill"]) >= int(real["designer"]["skill"]) else real["designer"]
	assert_eq(pe.staff["design"], String(best_design["id"]))
	assert_eq(pe.staff["director"], String(real["director"]["id"]))
	var kept := 0
	for role: String in ["aero", "designer", "trackside", "race1", "race2"]:
		if String(pe.contracts[real[role]["id"]]["team"]) == "williams":
			kept += 1
	assert_eq(kept, 2, "fica 1 de projeto e 1 de estratégia; os outros 3 saem livres")
	var copy := Campaign.from_dict(JSON.parse_string(JSON.stringify(camp.to_dict())))
	assert_eq(copy.personnel.staff.keys().size(), 3)


func test_virada_com_3_cargos_preenche_vagas_da_ia() -> void:
	var camp := Campaign.new_real("williams")
	camp.start_next_season()
	for t: Dictionary in camp.teams():
		for role: String in Personnel.ROLES:
			if t["id"] != camp.player_team:
				assert_false(camp.personnel.staff_of(camp, t["id"], role).is_empty(), "%s · %s" % [t["id"], role])
