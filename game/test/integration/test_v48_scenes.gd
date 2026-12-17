extends GutTest
## v48 (2026-12-11): cenas animadas — abertura da sessão, carregamento com o carro e carro entrando nos menus.

const OPTS := {"weather": "dry", "incident_rate": 0.0}
## (preload: os scripts das telas compilam ao carregar o arquivo, não no meio de um teste)
const RACE := preload("res://src/ui/race_screen.tscn")
const TEAM_SELECT := preload("res://src/ui/team_select_screen.tscn")

var _scenes_before := true
var _dev_before := false


func before_each() -> void:
	_scenes_before = Settings.scenes_on
	_dev_before = Session.dev_flags
	Settings.scenes_on = true
	Session.dev_flags = false
	Session.weekend = null
	Session.campaign = null
	Session.player_team = "williams"
	Session.circuit_id = "montreal"
	Session.sim_overrides = OPTS.duplicate()


func after_each() -> void:
	Settings.scenes_on = _scenes_before
	Session.dev_flags = _dev_before
	Session.debug_loading = false
	SessionIntro.test_force = false
	Session.sim_overrides = {}


func _find(node: Node, cls: Variant) -> Array:
	var out: Array = []
	if is_instance_of(node, cls):
		out.append(node)
	for c in node.get_children():
		out.append_array(_find(c, cls))
	return out


func _race() -> Control:
	var screen: Control = RACE.instantiate()
	add_child_autofree(screen)
	await wait_process_frames(2)
	return screen


# --- abertura da sessão ------------------------------------------------------------------------------

func test_abertura_desligada_nas_configuracoes_e_sem_tela() -> void:
	SessionIntro.test_force = true
	Settings.scenes_on = false
	assert_false(SessionIntro.wanted(), "opção desligada: sessão direto")
	Settings.scenes_on = true
	assert_true(SessionIntro.wanted())
	SessionIntro.test_force = false
	assert_false(SessionIntro.wanted(), "sem tela (testes, relatórios): nunca abre")


func test_corrida_espera_a_abertura_para_acender_o_semaforo() -> void:
	SessionIntro.test_force = true
	var screen := await _race()
	var intro: SessionIntro = screen.get("_intro")
	assert_not_null(intro, "abertura antes da largada")
	var view: TrackView3D = screen.get("_track_view")
	assert_true(view.in_intro(), "câmera da ilha")
	assert_null(screen.get("_start_lights"), "semáforo só depois da abertura")
	var yaw_before: float = view._pre_intro["yaw"]
	intro.skip()  # tocar / Esc pula
	await wait_seconds(SessionIntro.FADE + 0.2)
	assert_false(is_instance_valid(intro), "abertura saiu")
	assert_false(view.in_intro())
	assert_almost_eq(view.yaw, yaw_before, 0.001, "câmera volta para onde estava")
	assert_eq(view._env.background_mode, Environment.BG_SKY, "céu de volta")
	assert_not_null(screen.get("_start_lights"), "semáforo acendeu")


func test_sem_abertura_o_semaforo_acende_direto() -> void:
	var screen := await _race()  # headless sem test_force = como a opção desligada
	assert_null(screen.get("_intro"))
	assert_not_null(screen.get("_start_lights"))


func test_ilha_tem_laterais_de_terra() -> void:
	var screen := await _race()
	var view: TrackView3D = screen.get("_track_view")
	var found := view.find_child("MapSkirt", true, false)
	if found == null:
		pending("pista sem chão do mapa real")
		return
	var mesh := (found as MeshInstance3D).mesh
	assert_gt(mesh.get_surface_count(), 0)
	var aabb := mesh.get_aabb()
	assert_lt(aabb.position.y, 0.0, "a lateral desce abaixo do chão")


func test_abertura_espera_o_carregamento_sair() -> void:
	var it := SessionIntro.new()
	it.session_name = "Corrida"
	add_child_autofree(it)
	LoadingScreen.busy = true
	await wait_process_frames(5)
	assert_eq(it._t, 0.0, "parada enquanto a cortina cobre a tela")
	LoadingScreen.busy = false
	await wait_process_frames(5)
	assert_gt(it._t, 0.0, "começa quando a cortina sai")


func test_opcao_cenas_animadas_e_salva() -> void:
	Settings.scenes_on = false
	Settings.save_all()
	Settings.scenes_on = true
	Settings.load_all()
	assert_false(Settings.scenes_on)
	Settings.scenes_on = true
	Settings.save_all()


# --- carregamento ---------------------------------------------------------------------------------------

func test_carregamento_mostra_carro_titulo_e_dica() -> void:
	Session.debug_loading = true  # parado em 45% (não troca de cena no meio do teste)
	var l := LoadingScreen.open(self, Session.TITLE_SCENE, GameData.any_team("williams"), "GP do Canadá")
	await wait_process_frames(3)
	assert_true(LoadingScreen.busy, "abertura da sessão sabe que deve esperar")
	assert_eq(_find(l, CarShowcase).size(), 1, "carro 3D da equipe")
	var sc: CarShowcase = _find(l, CarShowcase)[0]
	assert_almost_eq(sc.spin_dps, LoadingScreen.SPIN_DPS, 0.01, "gira devagar")
	assert_true(sc.live)
	assert_true(l._refl != null and l._refl.flip_v, "reflexo espelhado")
	assert_ne(LoadingScreen.random_tip(), "", "dica vem da Ajuda")
	l.queue_free()
	await wait_process_frames(1)
	assert_false(LoadingScreen.busy, "fechou: libera a abertura")


func test_carregamento_so_nas_telas_pesadas_e_fora_do_dev() -> void:
	assert_true(Session.RACE_SCENE in Session.LOADING_SCENES)
	assert_true(Session.QUALI_SCENE in Session.LOADING_SCENES)
	assert_true(Session.WEEKEND_SCENE in Session.LOADING_SCENES)
	assert_false(Session.TITLE_SCENE in Session.LOADING_SCENES)
	assert_false(LoadingScreen.wanted(), "sem tela (testes): troca direto")
	assert_eq(Session.loading_title(), "GP do Canadá")


# --- carro entrando nos menus -----------------------------------------------------------------------------

func _team_select() -> Control:
	Session.team_select_mode = "gp"
	Session.category = "F1"
	var s: Control = TEAM_SELECT.instantiate()
	add_child_autofree(s)
	await wait_process_frames(2)
	return s


func test_carro_entra_pela_direita_e_assenta_girando() -> void:
	var s := await _team_select()
	var car: CarShowcase = s.get("_car")
	assert_not_null(car)
	assert_true(car.interactive, "arrastar gira à mão")
	assert_gt(car.position.x, s.car_home().x + 1.0, "chega pela direita")
	await wait_seconds(s.ENTER_S + 0.25)
	assert_almost_eq(car.position.x, s.car_home().x, 0.5, "assentou no lugar")
	assert_almost_eq(car.spin_dps, s.CAR_SPIN, 0.01, "começa a girar devagar")


func test_trocar_de_equipe_troca_o_carro() -> void:
	var s := await _team_select()
	await wait_seconds(s.ENTER_S + 0.2)
	var old: CarShowcase = s.get("_car")
	s.set("_team", "ferrari" if String(s.get("_team")) != "ferrari" else "mclaren")
	s.call("_apply")
	var new_car: CarShowcase = s.get("_car")
	assert_ne(new_car, old, "carro novo")
	assert_eq(s.get("_leaving").size(), 2, "o anterior (e o reflexo) saindo")
	await wait_seconds(s.LEAVE_S + 0.2)
	assert_false(is_instance_valid(old), "o anterior sumiu")


func test_cenas_desligadas_o_carro_ja_aparece_parado() -> void:
	Settings.scenes_on = false
	var s := await _team_select()
	var car: CarShowcase = s.get("_car")
	assert_almost_eq(car.position.x, s.car_home().x, 0.5)
	assert_false(CarShowcase.entrance_wanted())
