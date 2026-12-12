class_name CarShowcase
extends SubViewportContainer
## Vitrine do carro 3D (mockup v46): o CarModel3D da equipe num palco iluminado, desenhado num SubViewport com mundo
## próprio e fundo transparente — a tela por trás (cartão, bloco, palco) aparece em volta do carro.
##
## Dois usos:
## - **estático** (cartões das Carreiras, bloco CARRO do Início): `live = false` desenha UMA vez e para (o celular não
##   gasta bateria redesenhando um carro parado);
## - **vitrine** (tela Carro): `interactive = true` gira o carro arrastando (dedo ou mouse) e com ← →; `screen_point()`
##   diz onde um ponto do carro aparece na tela, para os pinos das áreas acompanharem o giro.
##
## Por que SubViewport e não uma imagem pronta: a cor vem da pintura atual da equipe (inclusive a equipe criada e a
## pintura do estúdio), e na vitrine o carro precisa girar de verdade.

signal turned  ## o carro girou (os pinos se reposicionam)

const TARGET := Vector3(0, 0.42, 0)  ## centro do carro (m); o modelo tem ~5,6 m e a frente em +X
const FOV := 24.0
const BOX_MIN := Vector3(-2.95, 0.0, -1.0)  ## caixa do CarModel3D (m): asas, rodas e halo
const BOX_MAX := Vector3(2.9, 1.12, 1.0)
const MARGIN := 0.04  ## folga na borda da tela (fração)
const DRAG_DEG_PER_PX := 0.35

var team: Dictionary
var yaw_deg := -34.0  ## giro do carro: 0 = de lado com a frente para a direita
var pitch_deg := 11.0  ## câmera acima do chão
var zoom := 1.0  ## >1 aproxima
var interactive := false
var live := false
var spin_dps := 0.0  ## giro automático (graus/s); 0 = parado
var shadow := true  ## sombra no chão (pegador de sombra transparente)
var tyre_color := Color("#F5C400")

var _vp: SubViewport
var _cam: Camera3D
var _car: Node3D
var _drag := false
var _dirty := true


## Atalho: cria a vitrine já com a equipe.
## O carro entra animado nos menus? (v48: opção "Cenas animadas"; nas capturas de desenvolvimento já aparece parado)
static func entrance_wanted() -> bool:
	return Settings.scenes_on and not Session.dev_flags


static func make(team_dict: Dictionary, is_live := false) -> CarShowcase:
	var s := CarShowcase.new()
	s.team = team_dict
	s.live = is_live
	return s


func _ready() -> void:
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_STOP if interactive else Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_ALL if interactive else Control.FOCUS_NONE
	_vp = SubViewport.new()
	_vp.own_world_3d = true
	_vp.transparent_bg = true
	# celular (Compatibility): sem MSAA no alvo de renderização (mesma cautela da pista 3D, ver TrackView3D) e FXAA no lugar
	if OS.has_feature("mobile"):
		_vp.msaa_3d = Viewport.MSAA_DISABLED
		_vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	else:
		_vp.msaa_3d = Viewport.MSAA_4X
	_vp.positional_shadow_atlas_size = 0
	_vp.size = Vector2i(maxi(int(size.x), 2), maxi(int(size.y), 2))
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if (live or interactive) else SubViewport.UPDATE_ONCE
	add_child(_vp)
	_build_stage()
	resized.connect(_on_resized)
	_frame()


## Onde o ponto `local` do carro (metros, no espaço do modelo) aparece, em pixels desta vitrine. Devolve também se
## está virado para a câmera (z do ponto em direção à câmera), para os pinos de trás ficarem mais apagados.
func screen_point(local: Vector3) -> Vector2:
	if _cam == null or _car == null:
		return Vector2.ZERO
	var world := _car.global_transform * local
	var p := _cam.unproject_position(world)
	return p * (size / Vector2(_vp.size)) if _vp.size.x > 0 else p


## Reflexo no chão (carregamento v48): a MESMA imagem do SubViewport, espelhada e sumindo para baixo — não renderiza
## o carro de novo. Ponha no mesmo pai, ANTES da vitrine, e chame `place_reflection` depois que ela tiver tamanho.
func make_reflection(alpha := 0.22) -> TextureRect:
	var r := TextureRect.new()
	r.texture = _vp.get_texture()
	r.flip_v = true
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = "shader_type canvas_item;\nuniform float alpha = 0.22;\nvoid fragment() {\n\tvec4 c = texture(TEXTURE, UV);\n" \
		+ "\t// UV.y aqui já é a imagem espelhada: a linha do chão fica no alto do retângulo\n" \
		+ "\tCOLOR = vec4(c.rgb, c.a * alpha * clamp(1.0 - (UV.y - 0.45) * 2.4, 0.0, 1.0));\n}\n"
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("alpha", alpha)
	r.material = m
	return r


## Encaixa o reflexo espelhando a imagem perto do ponto mais baixo do carro na tela (o canto da caixa mais perto da
## câmera), para o reflexo não se misturar com a asa da frente. Chamar a cada quadro numa vitrine que gira.
func place_reflection(r: TextureRect) -> void:
	var g := 0.0
	for x: float in [BOX_MIN.x, BOX_MAX.x]:
		for z: float in [BOX_MIN.z, BOX_MAX.z]:
			g = maxf(g, screen_point(Vector3(x, 0.0, z)).y)
	g = lerpf(screen_point(Vector3.ZERO).y, g, 0.45)  # meio-termo: perto das rodas sem invadir a asa da frente
	r.position = Vector2(position.x, position.y + 2.0 * g - size.y)
	r.size = size


## O ponto está do lado do carro que a câmera vê? (lado de trás = pino mais apagado)
func faces_camera(local: Vector3) -> bool:
	if _cam == null or _car == null or absf(local.z) < 0.1:
		return true  # pontos no eixo do carro (motor, cockpit) aparecem dos dois lados
	var side := _car.global_transform.basis * Vector3(0, 0, signf(local.z))
	var to_cam := _cam.global_position - _car.global_transform * TARGET
	side.y = 0.0
	to_cam.y = 0.0
	return side.dot(to_cam) >= 0.0


func set_yaw(deg: float) -> void:
	yaw_deg = wrapf(deg, -180.0, 180.0)
	_frame()
	turned.emit()


func set_zoom(z: float) -> void:
	zoom = clampf(z, 0.8, 1.9)
	_frame()
	turned.emit()


func _process(delta: float) -> void:
	if spin_dps != 0.0 and not _drag:
		set_yaw(yaw_deg + spin_dps * delta)


func _gui_input(event: InputEvent) -> void:
	if not interactive:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_drag = (event as InputEventMouseButton).pressed
		if _drag:
			grab_focus()
		accept_event()
	elif event is InputEventScreenTouch:
		_drag = (event as InputEventScreenTouch).pressed
		accept_event()
	elif (event is InputEventMouseMotion and _drag) or event is InputEventScreenDrag:
		var dx: float = event.relative.x
		spin_dps = 0.0
		set_yaw(yaw_deg + dx * DRAG_DEG_PER_PX)
		accept_event()
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		var bi := (event as InputEventMouseButton).button_index
		if bi == MOUSE_BUTTON_WHEEL_UP or bi == MOUSE_BUTTON_WHEEL_DOWN:
			set_zoom(zoom * (1.08 if bi == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.08))
			accept_event()


## ← → giram de 15 em 15 graus (teclado do PC); só quando a vitrine é interativa.
func _unhandled_key_input(event: InputEvent) -> void:
	if not interactive or not is_visible_in_tree() or not event.is_pressed():
		return
	var k := (event as InputEventKey).keycode
	if k == KEY_LEFT or k == KEY_RIGHT:
		spin_dps = 0.0
		set_yaw(yaw_deg + (15.0 if k == KEY_RIGHT else -15.0))
		get_viewport().set_input_as_handled()


func _on_resized() -> void:
	if _vp == null:
		return
	_vp.size = Vector2i(maxi(int(size.x), 2), maxi(int(size.y), 2))
	_frame()
	turned.emit()


# --- palco ------------------------------------------------------------------------------------------

func _build_stage() -> void:
	var root := Node3D.new()
	_vp.add_child(root)
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#8a96a8")
	env.ambient_light_energy = 0.62
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ssao_enabled = true  # só no Forward+ (PC); o Compatibility ignora
	env.ssao_intensity = 1.6
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	# luz principal de cima/atrás do ombro esquerdo (sombra no chão) + contra-luz fria que desenha o contorno
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-58, 50, 0)
	key.light_energy = 1.35
	key.shadow_enabled = shadow
	key.shadow_blur = 2.0
	key.directional_shadow_max_distance = 30.0
	root.add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-18, 205, 0)
	rim.light_energy = 0.75
	rim.light_color = Color("#cfe0ff")
	root.add_child(rim)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-30, -70, 0)
	fill.light_energy = 0.25
	root.add_child(fill)
	if shadow:  # chão invisível que só mostra a sombra (assenta o carro no cartão)
		var floor_mi := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2(16, 16)
		floor_mi.mesh = pm
		var fm := StandardMaterial3D.new()
		fm.shadow_to_opacity = true
		fm.albedo_color = Color(0, 0, 0, 1)
		fm.roughness = 1.0
		floor_mi.material_override = fm
		root.add_child(floor_mi)
	_car = CarModel3D.build(team, tyre_color)
	root.add_child(_car)
	_cam = Camera3D.new()
	_cam.fov = FOV
	_cam.near = 0.1
	_cam.far = 80.0
	root.add_child(_cam)


## Câmera fixa olhando o centro; o carro gira em Y. A distância é a menor em que a caixa do carro inteira cabe na
## tela (medida pela projeção de verdade, com a perspectiva: a asa mais perto da câmera aparece maior), e a câmera
## desliza de lado para o carro ficar centrado. Na vitrine que gira, mede em vários ângulos para o carro não
## "respirar" (aproximar e afastar) enquanto gira.
func _frame() -> void:
	if _cam == null:
		return
	_car.rotation_degrees.y = yaw_deg
	var aspect := maxf(size.x, 2.0) / maxf(size.y, 2.0)
	var yaws: Array[float] = [yaw_deg]
	if interactive or spin_dps != 0.0:
		yaws = []
		for k in 12:
			yaws.append(k * 30.0)
	var lo := 3.0
	var hi := 40.0
	var center := Vector2.ZERO
	for it in 18:  # busca binária da distância
		var d := (lo + hi) * 0.5
		var ext := _extent(d, aspect, yaws)
		var fits := (ext.size.x * 0.5 <= 1.0 - MARGIN) and (ext.size.y * 0.5 <= 1.0 - MARGIN)
		if fits:
			hi = d
			center = ext.get_center()
		else:
			lo = d
	var dist := hi / zoom
	var p := deg_to_rad(pitch_deg)
	var pos := TARGET + Vector3(0, sin(p), cos(p)) * dist
	_cam.look_at_from_position(pos, TARGET)
	var tv := tan(deg_to_rad(FOV * 0.5))
	if yaws.size() == 1:  # carro parado: centra a caixa projetada
		_cam.h_offset = center.x * tv * aspect * hi
		_cam.v_offset = center.y * tv * hi
	else:
		_cam.h_offset = 0.0
		_cam.v_offset = 0.0
	if _vp.render_target_update_mode == SubViewport.UPDATE_ONCE or _vp.render_target_update_mode == SubViewport.UPDATE_DISABLED:
		_vp.render_target_update_mode = SubViewport.UPDATE_ONCE


## Retângulo (coordenadas normalizadas −1..1, y para cima) que a caixa do carro ocupa vista da distância `d`.
func _extent(d: float, aspect: float, yaws: Array[float]) -> Rect2:
	var p := deg_to_rad(pitch_deg)
	var eye := TARGET + Vector3(0, sin(p), cos(p)) * d
	var view := Transform3D.IDENTITY.looking_at(TARGET - eye, Vector3.UP)
	view.origin = eye
	var inv := view.affine_inverse()
	var tv := tan(deg_to_rad(FOV * 0.5))
	var mn := Vector2(INF, INF)
	var mx := Vector2(-INF, -INF)
	for yw: float in yaws:
		var rot := Basis(Vector3.UP, deg_to_rad(yw))
		for c in 8:
			var lp := Vector3(BOX_MAX.x if c & 1 else BOX_MIN.x, BOX_MAX.y if c & 2 else BOX_MIN.y, BOX_MAX.z if c & 4 else BOX_MIN.z)
			var q := inv * (rot * lp)
			var z := maxf(-q.z, 0.05)
			var n := Vector2(q.x / z / (tv * aspect), q.y / z / tv)
			mn = mn.min(n)
			mx = mx.max(n)
	return Rect2(mn, mx - mn)
