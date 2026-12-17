extends GutTest
## Escolha de equipe (pedido de 2026-12-17): ano 2026 | 2012 também no Grande Prêmio; em 2012 somem F2/F3; o painel do
## carro não fica atrás da fileira de emblemas.

const TEAM_SELECT := preload("res://src/ui/team_select_screen.tscn")


func before_each() -> void:
	Session.player_team = "mclaren"
	Session.category = "F1"
	Session.gp_season = Season.DEFAULT
	Session.world_season = Season.DEFAULT


func after_each() -> void:
	Session.gp_season = Season.DEFAULT
	Session.world_season = Season.DEFAULT
	Session.category = "F1"
	TeamEmblems.use_season(Season.DEFAULT)


func _open(mode: String) -> Control:
	Session.team_select_mode = mode
	var s: Control = TEAM_SELECT.instantiate()
	add_child_autofree(s)
	await wait_process_frames(3)
	return s


func test_gp_troca_para_2012_e_esconde_f2_f3() -> void:
	if not Season.is_ready("2012"):
		pending("temporada 2012 não está pronta")
		return
	var s := await _open("gp")
	var cat_seg: Control = s.get("_cat_seg")
	assert_not_null(cat_seg, "GP tem F1/F2/F3")
	assert_true(cat_seg.visible)
	s.call("_set_season", "2012")
	assert_false(cat_seg.visible, "2012: só F1")
	assert_eq(Session.gp_season, "2012", "o GP vai usar o grid de 2012")
	assert_eq(Session.world_season, Season.DEFAULT, "não mexe no Mundial")
	var ids: Array = (s.get("_teams") as Array).map(func(t: Dictionary) -> String: return String(t["id"]))
	assert_eq(ids, Season.teams("2012").map(func(t: Dictionary) -> String: return String(t["id"])))
	s.call("_set_season", Season.DEFAULT)
	assert_true(cat_seg.visible, "2026 de volta: F2/F3 aparecem")


func test_2012_volta_para_f1_se_estava_na_f2() -> void:
	if not Season.is_ready("2012"):
		pending("temporada 2012 não está pronta")
		return
	var s := await _open("gp")
	s.call("_set_category", "F2")
	s.call("_set_season", "2012")
	assert_eq(Session.category, "F1")
	var pressed: Array = (s.get("_cat_seg") as Control).find_children("*", "Button", true, false) \
		.filter(func(b: Button) -> bool: return b.button_pressed)
	assert_eq(pressed.size(), 1)
	assert_eq(String(pressed[0].text).to_upper(), "F1", "F1 fica marcado ao voltar para 2026")


func test_campanha_nao_tem_ano() -> void:
	var s := await _open("campaign")
	var labels := s.find_children("*", "Button", true, false).map(func(b: Button) -> String: return b.text)
	assert_false("2012" in labels, "a campanha é sempre 2026")


func test_painel_do_carro_termina_antes_dos_emblemas() -> void:
	var s := await _open("gp")
	var info: Control = (s.get("_info") as Control).get_parent()
	var strip: Control = s.get("_strip")
	await wait_process_frames(2)
	assert_lt(info.get_global_rect().end.y, strip.get_global_rect().position.y, "nada do painel atrás dos emblemas")
