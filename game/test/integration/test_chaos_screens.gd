extends GutTest
## Integração (v43): escolha da Corrida Caótica e o painel do caos na tela de corrida.


func after_each() -> void:
	Session.chaos_cfg = {}


func _open(scene: String) -> Control:
	var screen: Control = load(scene).instantiate()
	add_child_autofree(screen)
	await wait_process_frames(2)
	return screen


func test_escolha_variantes_e_eventos() -> void:
	var s: Control = await _open("res://src/ui/chaos_setup_screen.tscn")
	assert_eq(s._variant, "total")
	s._on_variant("rain")
	assert_eq(s._events, ChaosMode.VARIANTS["rain"]["events"])
	s._on_event(true, "bonus_lap")
	assert_eq(s._variant, "custom", "mexer num evento vira Personalizada")
	assert_true(s._events.has("bonus_lap"))
	s._on_event(false, "storm")
	assert_false(s._events.has("storm"))


func test_corrida_com_o_caos_tem_roleta_e_cartas() -> void:
	Session.chaos_cfg = {"variant": "total"}
	Session.player_team = "williams"
	Session.circuit_id = "interlagos"
	Session.duration_pct = 0.1
	var s: Control = await _open("res://src/ui/race_screen.tscn")
	assert_not_null(s.chaos, "o modo caos foi montado")
	var overlay: ChaosOverlay = null
	for c in s.get_children():
		if c is ChaosOverlay:
			overlay = c
	assert_not_null(overlay)
	assert_eq(overlay._hand_box.get_child_count(), ChaosMode.START_CARDS, "3 cartas na mão")
	overlay._use(0)
	await wait_process_frames(1)
	assert_eq(s.chaos.hand("williams").size(), ChaosMode.START_CARDS - 1, "usar uma carta gasta ela")


func test_corrida_normal_nao_tem_caos() -> void:
	Session.chaos_cfg = {}
	var s: Control = await _open("res://src/ui/race_screen.tscn")
	assert_null(s.chaos)
