extends GutTest
## v46 (2026-12-11): carro 3D nos menus (vitrine, Carreiras, Início) e etiquetas dos pilotos na pista.

var camp: Campaign


func before_each() -> void:
	camp = Campaign.new_real("williams")
	camp.budget_musd = 150.0
	Session.campaign = camp
	Session.player_team = "williams"


func after_all() -> void:
	Session.campaign = null
	for s in range(1, 4):
		SaveSlots.delete(s)
	SaveSlots.current = 1


func _find(node: Node, cls: Variant) -> Array:
	var out: Array = []
	if is_instance_of(node, cls):
		out.append(node)
	for c in node.get_children():
		out.append_array(_find(c, cls))
	return out


func _has_text(node: Node, needle: String) -> bool:
	if (node is Label or node is Button) and String(node.get("text")).to_upper().contains(needle.to_upper()):
		return true
	for c in node.get_children():
		if _has_text(c, needle):
			return true
	return false


func _showcase(interactive := false) -> CarShowcase:
	var s := CarShowcase.make(camp.team())
	s.interactive = interactive
	s.size = Vector2(800, 400)
	add_child_autofree(s)
	await wait_process_frames(2)
	return s


func test_vitrine_enquadra_o_carro_inteiro() -> void:
	var s := await _showcase()
	assert_eq(s._vp.render_target_update_mode, SubViewport.UPDATE_ONCE, "parada: desenha uma vez só")
	assert_true(s._vp.own_world_3d and s._vp.transparent_bg)
	for c in 8:  # os cantos da caixa do carro caem dentro da vitrine
		var lp := Vector3(CarShowcase.BOX_MAX.x if c & 1 else CarShowcase.BOX_MIN.x, CarShowcase.BOX_MAX.y if c & 2 else CarShowcase.BOX_MIN.y,
			CarShowcase.BOX_MAX.z if c & 4 else CarShowcase.BOX_MIN.z)
		var p := s.screen_point(lp)
		assert_true(Rect2(Vector2(-2, -2), s.size + Vector2(4, 4)).has_point(p), "canto %d em %s" % [c, p])


func test_vitrine_gira_com_teclado_e_arrasto() -> void:
	var s := await _showcase(true)
	assert_eq(s._vp.render_target_update_mode, SubViewport.UPDATE_ALWAYS)
	var y0 := s.yaw_deg
	var ev := InputEventKey.new()
	ev.keycode = KEY_RIGHT
	ev.pressed = true
	s._unhandled_key_input(ev)
	assert_almost_eq(s.yaw_deg, y0 + 15.0, 0.01, "→ gira 15 graus")
	var drag := InputEventScreenDrag.new()
	drag.relative = Vector2(100, 0)
	s._gui_input(drag)
	assert_almost_eq(s.yaw_deg, wrapf(y0 + 15.0 + 100.0 * CarShowcase.DRAG_DEG_PER_PX, -180.0, 180.0), 0.01)
	var front := Vector3(2.6, 0.2, 0.8)
	var before := s.screen_point(front)
	s.set_yaw(s.yaw_deg + 90.0)
	assert_gt(before.distance_to(s.screen_point(front)), 20.0, "o pino acompanha o giro")


func test_lado_de_tras_do_carro_fica_apagado() -> void:
	var s := await _showcase(true)
	s.set_yaw(-34.0)  # frente para a direita, lado +Z virado para a câmera
	assert_true(s.faces_camera(Vector3(0, 0.3, 0.8)))
	assert_false(s.faces_camera(Vector3(0, 0.3, -0.8)))
	assert_true(s.faces_camera(Vector3(-1, 1, 0)), "ponto no eixo aparece dos dois lados")


func test_tela_da_vitrine_tem_pinos_e_atalhos() -> void:
	var screen: Control = load("res://src/ui/campaign_showcase_screen.tscn").instantiate()
	add_child_autofree(screen)
	await wait_process_frames(3)
	assert_eq(_find(screen, CarShowcase).size(), 1)
	assert_eq(screen._pins.size(), 4)
	for t in ["Reta", "Curvas lentas", "Curvas rápidas", "Confiabilidade", "Girar", "Zoom", "Pintura", "Peças"]:
		assert_true(_has_text(screen, t), t)
	var R := CampaignFrame.CONTENT
	for pin: Control in screen._pins:
		assert_true(R.grow(2).encloses(Rect2(pin.position, pin.size)), "pino dentro da área: %s" % pin.position)
	screen._spin_btn.button_pressed = true
	assert_gt(screen._show.spin_dps, 0.0, "GIRAR liga o giro automático")


func test_pino_abre_a_area_na_tela_de_pecas() -> void:
	Session.car_area = "floor"
	var screen: Control = load("res://src/ui/campaign_car_screen.tscn").instantiate()
	add_child_autofree(screen)
	await wait_process_frames(3)
	assert_eq(Session.car_area, "", "a área é consumida")
	assert_true(_has_text(screen, "melhora"), "folha da área aberta")


func test_carreiras_mostra_carro_pilotos_e_numeros() -> void:
	for s in range(1, 4):
		SaveSlots.delete(s)
	SaveSlots.current = 1
	SaveSlots.ensure(1)
	assert_true(camp.save(SaveSlots.campaign_path(1)))
	var screen: Control = load("res://src/ui/slots_screen.tscn").instantiate()
	add_child_autofree(screen)
	await wait_process_frames(2)
	assert_eq(_find(screen, CarShowcase).size(), 3, "um carro no slot cheio + silhueta nos 2 vazios")
	for t in ["Carreiras", "Pilotos", "Posição", "Rodada", "Caixa", "Continuar", "Nova carreira"]:
		assert_true(_has_text(screen, t), t)


func test_inicio_usa_o_carro_3d_e_fotos_dos_pilotos() -> void:
	var screen: Control = load("res://src/ui/campaign_hub_screen.tscn").instantiate()
	add_child_autofree(screen)
	await wait_process_frames(3)
	assert_eq(_find(screen, CarShowcase).size(), 1)
	assert_true(_has_text(screen, "Albon") or _has_text(screen, "Sainz"))


func test_etiquetas_da_pista_mostram_posicao_nome_e_distancia() -> void:
	var sim := RaceSim.new(TrackModel.new(GameData.circuit("interlagos")), TyreModel.new(GameData.tyres()),
		GameData.teams(), GameData.drivers(), {"duration_pct": 0.25, "seed": 1, "weather": "dry", "incident_rate": 0.0, "player_team": "williams"})
	for i in 600:
		sim.step()
	var feed := TrackFeed.of_race(sim)
	var order := feed.standings()
	assert_eq(feed.tag_line(order[0]), "LÍDER")
	assert_true(feed.tag_line(order[3]).begins_with("+"), feed.tag_line(order[3]))
	assert_eq(feed.position_of(order[2]), 3)
	var holder := Control.new()
	holder.size = Vector2(640, 360)
	add_child_autofree(holder)
	var view := TrackView3D.new()
	holder.add_child(view)
	view.setup(sim)
	view.size = Vector2(640, 360)
	await wait_process_frames(3)
	view._rank_timer = 0.0
	await wait_process_frames(2)
	var players := 0
	for car: CarState in view._tag_info:
		assert_true(car.is_player or car == view.followed)
		players += 1
	assert_eq(players, 2, "os dois carros do jogador têm etiqueta")


func test_etiquetas_que_se_cobrem_sobem() -> void:
	var tags := TrackTags.new()
	add_child_autofree(tags)
	var cars := GameData.drivers().slice(0, 2)
	var a := CarState.new()
	a.driver = cars[0]
	a.team = GameData.teams()[0]
	var b := CarState.new()
	b.driver = cars[1]
	b.team = GameData.teams()[0]
	tags.set_entries([{"car": a, "rank": 3, "line": "+0,4", "pos": Vector2(300, 200)},
		{"car": b, "rank": 4, "line": "+0,2", "pos": Vector2(310, 204)}])
	var r1: Rect2 = tags._items[0]["rect"]
	var r2: Rect2 = tags._items[1]["rect"]
	assert_false(r1.intersects(r2), "não se cobrem")
	assert_lt(r2.position.y, r1.position.y, "a de trás (pior posição) sobe")
	assert_eq(String(tags._items[0]["pos_txt"]), "P3")
