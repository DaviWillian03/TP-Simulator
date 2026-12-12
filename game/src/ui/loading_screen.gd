class_name LoadingScreen
extends CanvasLayer
## Carregamento com o carro (mockup v48-2, 2026-12-11): enquanto a tela do GP (fim de semana, classificação, corrida)
## carrega, o carro 3D da equipe do jogador gira devagar num estúdio, com reflexo no chão, o nome do GP, uma barra
## e uma dica da Ajuda.
##
## Como carrega: a cena vem por `ResourceLoader.load_threaded_request` (em outra thread), então a barra anda de verdade
## e o carro continua girando. Depois a cena é trocada por baixo da cortina — o `_ready` da pista 3D é pesado e trava
## alguns quadros, por isso a cortina só sai quando a cena nova já desenhou. Fica no Session (autoload), que
## sobrevive à troca de cena.
##
## `busy` diz a quem abre (ex.: a abertura da sessão) para esperar a cortina sair antes de começar.

const MIN_S := 1.1  ## tempo mínimo na tela (um carregamento instantâneo piscaria)
const FADE_IN := 0.22
const FADE_OUT := 0.35
const SPIN_DPS := 36.0  ## uma volta a cada 10 s

static var busy := false

var path := ""
var team: Dictionary = {}
var gp_title := ""

var _root: Control
var _show: CarShowcase
var _refl: TextureRect
var _bar_fill: Panel
var _bar_w := 0.0
var _t := 0.0
var _progress := 0.0
var _state := 0  ## 0 carregando, 1 trocou a cena (esperando desenhar), 2 saindo
var _wait_frames := 0
var _requested := false


## Abre o carregamento e troca para `scene_path`. Devolve o nó (testes).
static func open(host: Node, scene_path: String, team_dict: Dictionary, title: String) -> LoadingScreen:
	var l := LoadingScreen.new()
	l.layer = 110  # abaixo da transição de faixas (120) e acima das telas
	l.path = scene_path
	l.team = team_dict
	l.gp_title = title
	host.add_child(l)
	return l


## Deve aparecer? (opção do jogador; nunca nos atalhos de desenvolvimento, que trocam de tela direto)
static func wanted() -> bool:
	return Settings.scenes_on and not Session.dev_flags and DisplayServer.get_name() != "headless"


func _ready() -> void:
	busy = true
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP  # nada de toque na tela de baixo enquanto troca
	_root.modulate.a = 0.0
	add_child(_root)
	var vp := _root.get_viewport_rect().size
	var accent := UiStyle.team_accent(team) if not team.is_empty() else UiStyle.RED
	var bg := GarageBackdrop.new()
	bg.floor_ratio = 0.6
	bg.glow_center = Vector2(0.5, 0.56)
	bg.glow_radius = Vector2(0.5, 0.42)
	bg.cone_x = 0.5
	bg.show_lamps = false
	bg.glow_color = accent
	_root.add_child(bg)
	# carro (o reflexo entra antes, por baixo)
	if not team.is_empty():
		_show = CarShowcase.make(team, true)
		_show.spin_dps = SPIN_DPS
		_show.yaw_deg = -30.0
		_show.shadow = true
		_show.size = Vector2(minf(vp.x - 160.0, 1040.0), 380)
		_show.position = Vector2((vp.x - _show.size.x) * 0.5, vp.y * 0.5 - 230.0)
		_show.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(_show)
		_refl = _show.make_reflection(0.2)
		_refl.visible = false  # aparece depois de posicionado (no 1º quadro a câmera da vitrine ainda não enquadrou)
		_root.add_child(_refl)
		_root.move_child(_refl, _show.get_index())
	# emblema + título (canto de cima)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	head.position = Vector2(30, 26)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not team.is_empty():
		head.add_child(TeamEmblems.make_rect(String(team.get("id", "")), 46))
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 0)
	tv.add_child(UiStyle.g_caption("Carregando"))
	tv.add_child(UiStyle.g_label(gp_title, 26, UiStyle.G_TEXT, "black"))
	head.add_child(tv)
	_root.add_child(head)
	# barra + dica (embaixo)
	_bar_w = minf(680.0, vp.x - 120.0)
	var track := Panel.new()
	track.add_theme_stylebox_override("panel", UiStyle.g_box(Color(1, 1, 1, 0.12), 4, 0, 0))
	track.size = Vector2(_bar_w, 8)
	track.position = Vector2((vp.x - _bar_w) * 0.5, vp.y - 78)
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(track)
	_bar_fill = Panel.new()
	_bar_fill.add_theme_stylebox_override("panel", UiStyle.g_box(accent, 4, 0, 0))
	_bar_fill.size = Vector2(0, 8)
	_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(_bar_fill)
	var tip := UiStyle.g_label(random_tip(), 14, UiStyle.G_TEXT_2, "semi")
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.size = Vector2(_bar_w + 80.0, 44)
	tip.position = Vector2((vp.x - tip.size.x) * 0.5, vp.y - 60)
	tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(tip)
	create_tween().tween_property(_root, "modulate:a", 1.0, FADE_IN)


## Uma linha da Ajuda (data/help.json) — o texto já revisado do jogo, sem inventar regra nova.
static func random_tip() -> String:
	var lines: Array = []
	for t: Dictionary in GameData.load_json(GameData.DATA_DIR + "help.json").get("topics", []):
		lines.append_array(t.get("lines", []))
	return ("Dica · " + String(lines.pick_random())) if not lines.is_empty() else ""


func _process(delta: float) -> void:
	_t += delta
	if _refl != null and _show != null and _show.size.y > 0.0:
		_show.place_reflection(_refl)
		_refl.visible = _t > 0.05
	match _state:
		0:
			if Session.debug_loading:  # (captura) parado no meio
				_root.modulate.a = 1.0
				_progress = 0.45
				_bar_fill.size.x = _bar_w * _progress
				return
			if _t < FADE_IN:  # a cortina cobre a tela antes de começar
				return
			if not _requested:
				_requested = true
				if ResourceLoader.load_threaded_request(path) != OK:
					_swap(load(path))  # (sem thread: carrega direto)
					return
			var prog := []
			var st := ResourceLoader.load_threaded_get_status(path, prog)
			if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				_progress = maxf(_progress, float(prog[0]) * 0.8)
			elif st == ResourceLoader.THREAD_LOAD_LOADED:
				_progress = 0.8
				if _t >= MIN_S * 0.6:
					_swap(ResourceLoader.load_threaded_get(path))
			else:  # falhou: tenta do jeito normal (o erro, se houver, aparece no log do Godot)
				_swap(load(path))
		1:
			_wait_frames += 1
			_progress = minf(1.0, _progress + delta * 2.0)
			if _wait_frames >= 3 and _t >= MIN_S:
				_state = 2
				_progress = 1.0
				var tw := create_tween()
				tw.tween_property(_root, "modulate:a", 0.0, FADE_OUT)
				tw.tween_callback(_close)
	_bar_fill.size.x = _bar_w * _progress


func _swap(scene: PackedScene) -> void:
	_state = 1
	_progress = maxf(_progress, 0.85)
	_bar_fill.size.x = _bar_w * _progress
	if scene != null:
		get_tree().change_scene_to_packed(scene)


func _close() -> void:
	busy = false
	queue_free()


func _exit_tree() -> void:
	busy = false
