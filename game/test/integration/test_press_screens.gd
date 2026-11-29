extends GutTest
## Integração (v43): manchetes depois do GP e retrospectiva/premiação, no Mundial e na Campanha.


func _season(rounds: int) -> WorldChampionship:
	var w := WorldChampionship.start("williams")
	for i in rounds:
		var wk := WeekendSim.new(w.next_round()["id"], w.weekend_options({"duration_pct": 0.05, "weather": "dry", "incident_rate": 0.3}))
		var guard := 0
		while not wk.is_over() and guard < 20:
			wk.simulate_current()
			guard += 1
		w.record_weekend(wk)
	return w


func after_each() -> void:
	Session.world = null
	Session.press_mode = "campaign"


func _open(scene: String) -> Control:
	var screen: Control = load(scene).instantiate()
	add_child_autofree(screen)
	await wait_process_frames(2)
	return screen


func _find(node: Node, needle: String) -> bool:
	if (node is Label and (node as Label).text.to_upper().contains(needle.to_upper())) or (node is Button and (node as Button).text.to_upper().contains(needle.to_upper())):
		return true
	for c in node.get_children():
		if _find(c, needle):
			return true
	return false


func test_manchetes_do_mundial_com_duelo_que_troca_de_equipe() -> void:
	Session.world = _season(3)
	Session.press_mode = "world"
	var s: Control = await _open("res://src/ui/press_screen.tscn")
	assert_true(_find(s, "Manchetes do paddock"))
	assert_true(_find(s, "Duelo de companheiros"))
	var first: String = s._teams[s._team_i]
	assert_eq(first, "williams", "começa pela sua equipe")
	s._cycle(1)
	assert_ne(String(s._teams[s._team_i]), first)


func test_retrospectiva_e_premiacao() -> void:
	Session.world = _season(4)
	Session.press_mode = "world"
	Session.season_review_page = 0
	var s: Control = await _open("res://src/ui/season_review_screen.tscn")
	assert_true(_find(s, "Retrospectiva"))
	assert_true(_find(s, "Destaque de cada equipe"))
	s._go_page(1)
	await wait_process_frames(1)
	assert_true(_find(s, "Campeão do mundo"))
	s._on_view(true)
	await wait_process_frames(1)
	assert_true(_find(s, "Campeã de construtores"))
