class_name TestClickable
extends GutTest
## Tudo que parece botão precisa receber o toque: nenhum painel invisível por cima (pedido de 2026-12-17:
## abas do Mundial não respondiam porque o corpo da tela, um Control vazio, ficava por cima delas).

var _prev_world: WorldChampionship


func before_each() -> void:
	_prev_world = Session.world
	Session.world = WorldChampionship.start("williams")
	Session.player_team = "williams"


func after_each() -> void:
	Session.world = _prev_world
	Session.world_result_tab = "result"


func _play_one_round() -> void:
	var w := Session.world
	var wk := WeekendSim.new(w.next_round()["id"], w.weekend_options({"weather": "dry", "incident_rate": 0.0, "duration_pct": 0.1}))
	var guard := 0
	while not wk.is_over() and guard < 20:
		wk.simulate_current()
		guard += 1
	w.record_weekend(wk)


func _open(path: String) -> Control:
	var s: Control = load(path).instantiate()
	add_child_autofree(s)
	await wait_process_frames(4)
	return s


## Botões visíveis, dentro da tela, cujo centro não chega a eles (outro Control pega o toque).
## O teste sem tela não processa toque de verdade, então refaz a regra de escolha do Godot: camadas de cima
## primeiro, filhos do último para o primeiro, `clip_contents` corta, MOUSE_FILTER_IGNORE deixa passar.
static func covered_buttons(root: Control) -> Array[String]:
	var out: Array[String] = []
	var vp := root.get_viewport()
	var screen := Rect2(Vector2.ZERO, vp.get_visible_rect().size)
	for b: BaseButton in root.find_children("*", "BaseButton", true, false):
		if not b.is_visible_in_tree() or b.disabled or b.mouse_filter == Control.MOUSE_FILTER_IGNORE or _dying(b):
			continue
		var r := b.get_global_rect()
		var c := r.get_center()
		if r.size.x < 2 or not screen.has_point(c) or _clipped_away(b, c):
			continue
		var hov := pick(root, c)
		if hov == null or not (hov == b or b.is_ancestor_of(hov)):
			var txt: String = b.text if "text" in b else ""
			out.append("%s '%s' (%s) coberto por %s" % [b.name, txt, b.get_path(), hov.get_path() if hov != null else "nada"])
	return out


## O botão está fora da área visível de um pai que corta (lista rolada): não conta.
static func _clipped_away(b: Control, p: Vector2) -> bool:
	var n := b.get_parent()
	while n is Control:
		if (n as Control).clip_contents and not (n as Control).get_global_rect().has_point(p):
			return true
		n = n.get_parent()
	return false


static func pick(root: Control, p: Vector2) -> Control:
	var layers: Array = []  # CanvasLayers dentro da tela, de cima para baixo
	for l: CanvasLayer in root.find_children("*", "CanvasLayer", true, false):
		if l.visible:
			layers.append(l)
	layers.sort_custom(func(a: CanvasLayer, b2: CanvasLayer) -> bool: return a.layer > b2.layer)
	for l: CanvasLayer in layers:
		var kids := l.get_children()
		kids.reverse()
		for ch in kids:
			if ch is CanvasItem:
				var hit := _pick_in(ch as CanvasItem, p)
				if hit != null:
					return hit
	return _pick_in(root, p)


static func _dying(n: Node) -> bool:
	while n != null:
		if n.is_queued_for_deletion():
			return true
		n = n.get_parent()
	return false


static func _pick_in(ci: CanvasItem, p: Vector2) -> Control:
	if not ci.visible or ci.is_queued_for_deletion():
		return null
	var c := ci as Control
	var local := ci.get_global_transform_with_canvas().affine_inverse() * p
	if c != null and c.clip_contents and not Rect2(Vector2.ZERO, c.size).has_point(local):
		return null
	if not (ci is SubViewportContainer):
		var kids := ci.get_children()
		kids.reverse()
		for ch in kids:
			if ch is CanvasItem and not (ch is CanvasLayer):
				var hit := _pick_in(ch as CanvasItem, p)
				if hit != null:
					return hit
	if c != null and c.mouse_filter != Control.MOUSE_FILTER_IGNORE and Rect2(Vector2.ZERO, c.size).has_point(local):
		return c
	return null


func _check(path: String) -> Control:
	var s := await _open(path)
	var bad := covered_buttons(s)
	assert_eq(bad.size(), 0, "%s: %s" % [path.get_file(), "\n".join(bad)])
	return s


func test_painel_do_mundial() -> void:
	_play_one_round()
	var hub: Control = await _check("res://src/ui/world_hub_screen.tscn")
	if hub.has_method("_set_tab"):
		hub._set_tab("teams")
		await wait_process_frames(2)
		assert_eq(covered_buttons(hub).size(), 0, "\n".join(covered_buttons(hub)))


func test_resultado_do_gp_nas_tres_abas() -> void:
	_play_one_round()
	for tab: String in ["result", "champ", "stats"]:
		Session.world_result_tab = tab
		var s: Control = await _check("res://src/ui/world_result_screen.tscn")
		s.queue_free()
		await wait_process_frames(1)


func test_tabela_em_tela_cheia() -> void:
	_play_one_round()
	for mode: String in ["drivers", "teams", "stats"]:
		Session.world_table_mode = mode
		var s: Control = await _check("res://src/ui/world_table_screen.tscn")
		s.queue_free()
		await wait_process_frames(1)


func test_manchetes() -> void:
	_play_one_round()
	Session.press_mode = "world"
	await _check("res://src/ui/press_screen.tscn")


func test_fim_de_temporada_e_retrospectiva() -> void:
	_play_one_round()
	Session.world.round = Campaign.calendar().size()
	await _check("res://src/ui/world_final_screen.tscn")
	Session.press_mode = "world"
	for page in 3:
		Session.season_review_page = page
		var s: Control = await _check("res://src/ui/season_review_screen.tscn")
		s.queue_free()
		await wait_process_frames(1)


func test_painel_sem_corridas_e_escolha_de_equipe() -> void:
	await _check("res://src/ui/world_hub_screen.tscn")
	Session.team_select_mode = "world"
	await _check("res://src/ui/team_select_screen.tscn")
