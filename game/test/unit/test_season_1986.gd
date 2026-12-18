extends GutTest
## Temporada 1986 (2026-12-18): por enquanto só os dados (tools/make_season_1986.py). Ainda fora do jogo (ready = false):
## faltam as regras F1_1986 e as pistas.


func test_pacote_1986_fica_fora_do_jogo_ate_as_regras() -> void:
	assert_eq(Season.year("1986"), 1986)
	assert_false(Season.is_ready("1986"), "sem regras e pistas, a temporada não aparece")
	assert_false(Season.ids().has("1986"))


func test_grid_1986_equipes_pilotos_e_forma_real() -> void:
	var teams := Season.teams("1986")
	var drivers := Season.drivers("1986")
	assert_eq(teams.size(), 13, "13 equipes (sem a AGS)")
	assert_eq(drivers.size(), 26, "um piloto fixo por carro: 26")
	var count := {}
	for t: Dictionary in teams:
		count[String(t["id"])] = 0
		assert_eq(String(t.get("era", "")), "1986")
	var numbers := {}
	for d: Dictionary in drivers:
		assert_true(count.has(String(d["team"])), "%s numa equipe de 1986" % d["id"])
		count[String(d["team"])] = int(count[String(d["team"])]) + 1
		assert_false(numbers.has(int(d["number"])), "número %d repetido" % int(d["number"]))
		numbers[int(d["number"])] = true
		assert_not_null(NameFlag.flag_for(String(d["nationality"])), "bandeira de %s" % d["id"])
	for id: String in count:
		assert_eq(int(count[id]), 2, "%s com dois pilotos" % id)
	# escolha do usuário: quem mais correu em cada carro
	var by_id := {}
	for d: Dictionary in drivers:
		by_id[String(d["id"])] = d
	assert_eq(String(by_id["warwick"]["team"]), "brabham")
	assert_eq(String(by_id["danner"]["team"]), "arrows")
	assert_eq(String(by_id["berg"]["team"]), "osella")
	assert_eq(String(by_id["laffite"]["team"]), "ligier")
	assert_eq(int(by_id["prost"]["career"]["wins"]), 21, "Prost: 21 vitórias até o fim de 1985")
	var rf := Season.real_form("1986")
	assert_eq((rf["base"] as Dictionary).size(), 13)
	assert_gt(float(rf["base"]["williams"]), float(rf["base"]["osella"]), "campeã de construtores à frente da última")
	var cal := Season.calendar("1986")
	assert_eq(cal.size(), 16)
	for rd: Dictionary in cal:
		assert_true((rf["rounds"] as Dictionary).has(String(rd["id"])), "forma real em %s" % rd["id"])
		if not bool(rd.get("missing", false)):
			assert_true(FileAccess.file_exists(GameData.DATA_DIR + "circuits/%s.json" % rd["id"]), "pista %s existe" % rd["id"])


func test_engenheiros_de_1986() -> void:
	var eng := Season.engineers("1986")
	assert_eq(String(eng["mansell"]["name"]), "Patrick Head")
	assert_eq(String(eng["piquet"]["name"]), "Frank Dernie")
