extends GutTest
## Cenário fora do asfalto (2026-12-18). Pedido do usuário: "a parte da arquibancada e a parte externa da pista invade
## a pista em si". A auditoria completa (28 pistas, alguns minutos) é tools/scenery_audit.gd; aqui fica a pista mais
## apertada (Mônaco: trechos colados, grampo e subida) e as regras de base.


func test_traçados_sem_dobra() -> void:
	# um ponto que vai e volta no traçado (Yeongam tinha um) vira 180° numa amostra e faz o muro cruzar a pista
	for f: String in DirAccess.get_files_at(GameData.DATA_DIR + "circuits"):
		if not f.ends_with(".json"):
			continue
		var t3 := Track3D.new(TrackModel.new(GameData.circuit(f.get_basename())))
		var folds: Array = []
		for i in t3.n:
			if t3.curvature[i] > 2.6:
				folds.append(i)
		assert_eq(folds, [], "%s: o traçado dobra sobre si mesmo nas amostras %s" % [f, folds])


func test_lugar_livre_respeita_a_pista_e_a_altura() -> void:
	var t3 := Track3D.new(TrackModel.new(GameData.circuit("monza")))
	var c := t3.center[100]
	var r := t3.right[100]
	assert_false(t3.clear_at(c + r * 3.0), "em cima do asfalto não está livre")
	assert_true(t3.clear_at(c + r * 20.0), "20 m do eixo, numa reta: livre")
	assert_true(t3.clear_at(c + Vector3.UP * 9.0, 2.0, 1.0), "passarela 9 m acima: o carro passa por baixo")


func test_monaco_sem_nada_sobre_o_asfalto() -> void:
	var hits := SceneryCheck.new().audit("monaco")
	assert_eq(hits.keys(), [], "peças sobre a pista em Mônaco: %s" % [hits.keys()])
