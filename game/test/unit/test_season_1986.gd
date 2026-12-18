extends GutTest
## Temporada 1986 (2026-12-18): dados (tools/make_season_1986.py), regras F1_1986 (test_rules_1986.gd) e pistas
## (tools/make_tracks_1986.py). Liberada: ready = true e em Season.ids().


func test_temporada_1986_liberada() -> void:
	assert_eq(Season.year("1986"), 1986)
	assert_true(Season.is_ready("1986"))
	assert_true(Season.ids().has("1986"))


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
		assert_false(rd.has("missing"), "%s sem pista" % rd["id"])
		assert_true(FileAccess.file_exists(GameData.DATA_DIR + "circuits/%s.json" % rd["id"]), "pista %s existe" % rd["id"])


## Pistas que existem em mais de um ano usam o traçado de cada época (decisão de 2026-12-18): a versão de 1986 é outro
## arquivo (monaco_1986…) com layout_of apontando a pista-base; a arte 3D cai na base quando a versão não tem a própria.
func test_pistas_1986_tracado_da_epoca() -> void:
	var by_id := {}
	for rd: Dictionary in Season.calendar("1986"):
		by_id[String(rd["id"])] = rd
	for base: String in ["monaco", "spa", "montreal", "hockenheim", "hungaroring", "spielberg", "monza", "mexico"]:
		assert_false(by_id.has(base), "%s de 2026 fora de 1986" % base)
		var v := "%s_1986" % base
		assert_true(by_id.has(v), "%s no calendário" % v)
		var c := GameData.circuit(v)
		assert_eq(String(c.get("layout_of", "")), base)
		assert_eq(int(c.get("year", 0)), 1986)
	# Hockenheim antigo (floresta) é bem mais longo que o de 2002; o Österreichring passa de 5,9 km
	assert_gt(float(GameData.circuit("hockenheim_1986")["length_m"]), 6700.0)
	assert_gt(float(GameData.circuit("spielberg_1986")["length_m"]), 5900.0)
	assert_eq(float(GameData.circuit("monaco_1986")["length_m"]), 3328.0)
	for cid: String in ["jacarepagua", "jerez", "imola", "detroit", "paulricard", "brandshatch", "estoril", "adelaide"]:
		assert_true(by_id.has(cid), "%s no calendário" % cid)
		var tm := TrackModel.new(GameData.circuit(cid))
		assert_gt(tm.length_m, 3000.0, "%s com volta de verdade" % cid)
		assert_true(tm.layout_of == "", "%s é pista própria" % cid)


func test_arte_cai_na_pista_base() -> void:
	assert_eq(GameData.art_id("monaco_1986", "monaco"), "monaco", "sem cenário próprio: usa o de Mônaco")
	assert_eq(GameData.art_id("monaco", ""), "monaco")
	assert_eq(TrackModel.new(GameData.circuit("monza_1986")).art_id, "monza")


func test_engenheiros_de_1986() -> void:
	var eng := Season.engineers("1986")
	assert_eq(String(eng["mansell"]["name"]), "Patrick Head")
	assert_eq(String(eng["piquet"]["name"]), "Frank Dernie")
