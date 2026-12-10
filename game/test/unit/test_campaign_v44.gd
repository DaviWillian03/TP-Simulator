extends GutTest
## Números das telas v44 (campanha com menos texto): nota geral do carro, posição no grid e fôlego do caixa.


func test_nota_geral_e_a_media_das_areas() -> void:
	var c := Campaign.new_real("williams")
	var a := c.area_ratings("williams")
	var s := 0.0
	for k: String in a:
		s += float(a[k])
	assert_almost_eq(c.car_score("williams"), s / a.size(), 0.001)


func test_posicao_do_carro_no_grid_tem_rival_e_ordem() -> void:
	var c := Campaign.new_real("williams")
	var g := c.car_grid()
	assert_between(int(g["rank"]), 1, 11)
	assert_ne(String(g["rival"]), "williams", "o rival é outra equipe")
	if int(g["rank"]) > 1:
		assert_gte(float(g["rival_score"]), float(g["score"]), "o rival logo à frente tem nota maior ou igual")


func test_folego_do_caixa_cai_com_menos_dinheiro() -> void:
	var c := Campaign.new_real("williams")
	c.budget_musd = 100.0
	var cheio := c.cash_runway()
	c.budget_musd = 10.0
	var pouco := c.cash_runway()
	if cheio >= 0:
		assert_lte(pouco, cheio)
	c.budget_musd = 0.0
	assert_true(c.cash_runway() <= 0, "sem dinheiro: 0 corridas (ou -1 se o patrocínio cobre tudo)")
