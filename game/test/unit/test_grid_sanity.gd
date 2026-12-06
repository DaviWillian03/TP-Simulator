extends GutTest
## Rede de proteção do grid (bug de 2026-12-06 achado simulando temporadas: piloto preso a equipe rebaixada quebrava
## a corrida e deixava a equipe promovida sem pontos; equipe com 3 pilotos).


func test_orfao_e_excedente_viram_agentes_e_vagas_sao_preenchidas() -> void:
	var c := Campaign.new_real("williams")
	var ds: Array = c.drivers()
	ds[0]["team"] = "equipe_que_caiu"  # órfão
	ds[2]["team"] = String(ds[4]["team"])  # a equipe do ds[4] fica com 3, a do ds[2] com 1
	var n := c.sanitize_grid()
	assert_gt(n, 0)
	var count := {}
	for d: Dictionary in c.drivers():
		count[d["team"]] = int(count.get(d["team"], 0)) + 1
	for t: Dictionary in c.teams():
		assert_eq(int(count.get(t["id"], 0)), 2, String(t["id"]))
	assert_eq(c.drivers().size(), c.teams().size() * 2, "só titulares no grid (a corrida monta um carro por piloto)")


func test_grid_ok_nao_muda() -> void:
	var c := Campaign.new_real("ferrari")
	assert_eq(c.sanitize_grid(), 0)
