class_name Track3D
extends RefCounted
## Geometria 3D da pista a partir do traçado (TrackModel) e do perfil de relevo:
## amostras ao longo da volta, faixa de asfalto, linhas brancas, zebras nas curvas e pit lane.
## Coordenadas em metros: x = leste, z = sul (como o traçado), y = altura.

const WIDTH := 14.0
const STEP_M := 4.0
const KERB_W := 1.6
const LINE_W := 0.35
## Curvatura (rad em ~24 m) a partir da qual há área de escape com brita: raio < ~200 m.
const SHARP_CORNER := 0.12

var track: TrackModel
var n := 0
var center := PackedVector3Array()
var right := PackedVector3Array()  ## vetor para a direita do sentido de corrida
var curvature := PackedFloat32Array()
var inside_limit := PackedFloat32Array()  ## por amostra: distância máxima do eixo do lado de DENTRO da curva (evita dobras)
var turn := PackedFloat32Array()  ## +1 = virando à esquerda (dentro = esquerda), −1 = direita, 0 = reta


func _init(p_track: TrackModel) -> void:
	track = p_track
	n = maxi(64, int(track.length_m / STEP_M))
	for i in n:
		var f := float(i) / n
		center.append(point_at(f))
	for i in n:
		var fwd := (center[(i + 1) % n] - center[(i - 1 + n) % n]).normalized()
		right.append(fwd.cross(Vector3.UP).normalized())
	for i in n:
		var a := (center[i] - center[(i - 3 + n) % n]).normalized()
		var b := (center[(i + 3) % n] - center[i]).normalized()
		curvature.append(a.angle_to(b))
	# raio local (pelas 6 amostras em volta) e o lado de dentro: faixas largas não podem passar do centro da curva
	var raw := PackedFloat32Array()
	for i in n:
		var a := center[i] - center[(i - 3 + n) % n]
		var b := center[(i + 3) % n] - center[i]
		turn.append(signf(a.cross(b).y) if curvature[i] > 0.01 else 0.0)
		var r := (STEP_M * 6.0) / maxf(curvature[i], 0.0001)
		raw.append(clampf(r * 0.8, WIDTH / 2.0 + 2.0, 400.0))
	for i in n:  # o menor raio por perto (a faixa vizinha também dobraria)
		var m := 400.0
		for k in range(-8, 9):
			m = minf(m, raw[(i + k + n) % n])
		inside_limit.append(m)


## Ponto do eixo da pista (com altura) na fração da volta.
func point_at(frac: float) -> Vector3:
	var p := track.position_at(frac)
	return Vector3(p.x, track.height_at(frac), p.y)


## Orientação de um carro na fração: -Z do Basis aponta para a frente.
func basis_at(frac: float) -> Basis:
	var a := point_at(frac - 0.0015)
	var b := point_at(frac + 0.0015)
	var fwd := (b - a).normalized()
	return Basis.looking_at(fwd, Vector3.UP)


func right_at(frac: float) -> Vector3:
	var b := basis_at(frac)
	return b.x


## Faixa ao longo da pista entre os deslocamentos laterais a e b (metros; + = direita).
func strip(a: float, b: float, lift: float, uv_scale: float = 8.0, mask: Callable = Callable()) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dist := 0.0
	for i in n:
		var j := (i + 1) % n
		if mask.is_valid() and not mask.call(i):
			dist += center[i].distance_to(center[j])
			continue
		var p0a := center[i] + right[i] * a + Vector3.UP * lift
		var p0b := center[i] + right[i] * b + Vector3.UP * lift
		var p1a := center[j] + right[j] * a + Vector3.UP * lift
		var p1b := center[j] + right[j] * b + Vector3.UP * lift
		var seg := center[i].distance_to(center[j])
		var v0 := dist / uv_scale
		var v1 := (dist + seg) / uv_scale
		for v: Array in [[p0a, Vector2(0, v0)], [p1a, Vector2(0, v1)], [p1b, Vector2(1, v1)],
				[p0a, Vector2(0, v0)], [p1b, Vector2(1, v1)], [p0b, Vector2(1, v0)]]:
			st.set_normal(Vector3.UP)
			st.set_uv(v[1])
			st.add_vertex(v[0])
		dist += seg
	st.generate_tangents()
	return st.commit()


## Barranco lateral do asfalto até o chão (esconde a borda flutuante quando o terreno é mais baixo).
func skirt(offset: float, depth: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in n:
		var j := (i + 1) % n
		var a := center[i] + right[i] * offset
		var b := center[j] + right[j] * offset
		var a2 := a + Vector3.DOWN * depth
		var b2 := b + Vector3.DOWN * depth
		var nrm := right[i] * signf(offset)
		for v in [a, b, b2, a, b2, a2]:
			st.set_normal(nrm)
			st.add_vertex(v)
	return st.commit()


func is_corner(i: int) -> bool:
	return curvature[i] > 0.035


## Zebras nas curvas com as cores reais do circuito (scenery.kerbs; padrão vermelho/branco), alternando a cada ~4 m.
func kerbs() -> ArrayMesh:
	var palette: Array[Color] = []
	for h: String in track.scenery.get("kerbs", ["#d42020", "#f2f2f2"]):  # cores reais das zebras de cada circuito
		palette.append(Color(h))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-1.0, 1.0]:
		var a := side * WIDTH / 2.0
		var b := side * (WIDTH / 2.0 + KERB_W)
		for i in n:
			if not (is_corner(i) or is_corner((i + 2) % n) or is_corner((i - 2 + n) % n)):
				continue
			var j := (i + 1) % n
			var col := palette[i % palette.size()]
			var lift := 0.06
			var quad := [center[i] + right[i] * a, center[j] + right[j] * a, center[j] + right[j] * b, center[i] + right[i] * b]
			for k in [0, 1, 2, 0, 2, 3]:
				st.set_color(col)
				st.set_normal(Vector3.UP)
				st.add_vertex(quad[k] + Vector3.UP * lift)
	return st.commit()


# --- pit lane (2026-11-09): sai da pista em diagonal, corre separado por um muro e volta em diagonal ----

const PIT_LANE_W := 11.0
const PIT_GAP := 6.0  ## grama/muro entre a borda da pista e o pit lane
const PIT_RAMP_M := 110.0  ## comprimento da diagonal de entrada e de saída


## Metros percorridos dentro do pit lane na fração (−1 fora dele) e o comprimento total do pit lane.
func pit_progress(frac: float) -> Vector2:
	var total := fposmod(track.pit_exit_frac - track.pit_entry_frac, 1.0) * track.length_m
	var s := fposmod(frac - track.pit_entry_frac, 1.0) * track.length_m
	return Vector2(s if s <= total else -1.0, total)


## 0 na pista, 1 no pit lane já separado; sobe na diagonal de entrada e desce na de saída.
func pit_ramp(frac: float) -> float:
	var pp := pit_progress(frac)
	if pp.x < 0.0:
		return 0.0
	var a := smoothstep(0.0, PIT_RAMP_M, pp.x)
	var b := smoothstep(0.0, PIT_RAMP_M, pp.y - pp.x)
	return minf(a, b)


## Deslocamento lateral do centro do pit lane (m, + = direita) na fração.
func pit_offset(frac: float) -> float:
	var r := pit_ramp(frac)
	var near := WIDTH / 2.0 - PIT_LANE_W / 2.0 + 1.0
	var far := WIDTH / 2.0 + PIT_GAP + PIT_LANE_W / 2.0
	return track.pit_side * lerpf(near, far, r)


## Faixa ao longo do pit lane: do deslocamento a ao b medidos a partir do centro do pit lane (para fora = +).
func pit_strip(a: float, b: float, lift: float, min_ramp: float = 0.0, colors: Array = []) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dist := 0.0
	for i in n:
		var j := (i + 1) % n
		var fi := float(i) / n
		var fj := float(j) / n
		if pit_progress(fi).x < 0.0 or pit_progress(fj).x < 0.0 or minf(pit_ramp(fi), pit_ramp(fj)) < min_ramp:
			continue
		var side := track.pit_side
		var oi := pit_offset(fi)
		var oj := pit_offset(fj)
		var p0a := center[i] + right[i] * (oi + side * a) + Vector3.UP * lift
		var p0b := center[i] + right[i] * (oi + side * b) + Vector3.UP * lift
		var p1a := center[j] + right[j] * (oj + side * a) + Vector3.UP * lift
		var p1b := center[j] + right[j] * (oj + side * b) + Vector3.UP * lift
		var col: Color = colors[i % colors.size()] if not colors.is_empty() else Color.WHITE
		var seg := center[i].distance_to(center[j])
		for v: Array in [[p0a, Vector2(0, dist / 8.0)], [p1a, Vector2(0, (dist + seg) / 8.0)], [p1b, Vector2(1, (dist + seg) / 8.0)],
				[p0a, Vector2(0, dist / 8.0)], [p1b, Vector2(1, (dist + seg) / 8.0)], [p0b, Vector2(1, dist / 8.0)]]:
			st.set_color(col)
			st.set_normal(Vector3.UP)
			st.set_uv(v[1])
			st.add_vertex(v[0])
		dist += seg
	return st.commit()


## Área pintada (zebrada) entre a borda da pista e o pit lane nas diagonais de entrada e saída.
func pit_gore(lift: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var side := track.pit_side
	for i in n:
		var j := (i + 1) % n
		var fi := float(i) / n
		var fj := float(j) / n
		var ri := pit_ramp(fi)
		var rj := pit_ramp(fj)
		if pit_progress(fi).x < 0.0 or pit_progress(fj).x < 0.0 or (ri > 0.98 and rj > 0.98):
			continue
		var edge := WIDTH / 2.0 + KERB_W * 0.0
		var inner_i := absf(pit_offset(fi)) - PIT_LANE_W / 2.0
		var inner_j := absf(pit_offset(fj)) - PIT_LANE_W / 2.0
		if inner_i <= edge and inner_j <= edge:
			continue
		var col := Color("#f2f2f2") if (i / 2) % 2 == 0 else Color("#3b3e44")
		var q := [center[i] + right[i] * side * edge, center[j] + right[j] * side * edge,
			center[j] + right[j] * side * maxf(inner_j, edge), center[i] + right[i] * side * maxf(inner_i, edge)]
		for k in [0, 1, 2, 0, 2, 3]:
			st.set_color(col)
			st.set_normal(Vector3.UP)
			st.add_vertex(q[k] + Vector3.UP * lift)
	return st.commit()


## Deslocamento lateral limitado do lado de dentro da curva (direita = +; virando à esquerda o lado de dentro é −).
func _clamp_off(i: int, off: float) -> float:
	var inside := (turn[i] > 0.0 and off < 0.0) or (turn[i] < 0.0 and off > 0.0)
	if not inside:
		return off
	return signf(off) * minf(absf(off), inside_limit[i])


## Faixa com altura variável entre as bordas (gramado aparado que desce até o terreno).
func band(a: float, b: float, lift_a: float, lift_b: float, uv_scale: float, mask: Callable = Callable()) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dist := 0.0
	for i in n:
		var j := (i + 1) % n
		var seg := center[i].distance_to(center[j])
		if mask.is_valid() and not mask.call(i):
			dist += seg
			continue
		var p0a := center[i] + right[i] * _clamp_off(i, a) + Vector3.UP * lift_a
		var p0b := center[i] + right[i] * _clamp_off(i, b) + Vector3.UP * lift_b
		var p1a := center[j] + right[j] * _clamp_off(j, a) + Vector3.UP * lift_a
		var p1b := center[j] + right[j] * _clamp_off(j, b) + Vector3.UP * lift_b
		if (_crowded_at(i) or _crowded_at(j)) and (_covers_other(p0a, p0b) or _covers_other(p1a, p1b) or _covers_other(p0a, p1b) or _covers_other(p0b, p1b)):
			dist += seg
			continue  # gramado/calçada/escape deste trecho por cima do asfalto de outro (Mônaco: subida em zigue-zague)
		var nrm := Vector3.UP
		for v: Array in [[p0a, Vector2(0, dist / uv_scale)], [p1a, Vector2(0, (dist + seg) / uv_scale)], [p1b, Vector2(1, (dist + seg) / uv_scale)],
				[p0a, Vector2(0, dist / uv_scale)], [p1b, Vector2(1, (dist + seg) / uv_scale)], [p0b, Vector2(1, dist / uv_scale)]]:
			st.set_normal(nrm)
			st.set_uv(v[1])
			st.add_vertex(v[0])
		dist += seg
	return st.commit()


## Parede com várias cores em sequência (placas de publicidade).
func wall_palette(offset: float, height: float, mask: Callable, palette: Array, run: int = 6) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var free := _wall_free(offset, height, mask)
	for i in n:
		var j := (i + 1) % n
		if free[i] == 0:
			continue
		var a := center[i] + right[i] * _clamp_off(i, offset)
		var b := center[j] + right[j] * _clamp_off(j, offset)
		var col: Color = palette[(i / run) % palette.size()]
		var nrm := -right[i] * signf(offset)
		for v in [a, b, b + Vector3.UP * height, a, b + Vector3.UP * height, a + Vector3.UP * height]:
			st.set_color(col)
			st.set_normal(nrm)
			st.add_vertex(v)
	return st.commit()


## A amostra i está no trecho do pit lane (da entrada à saída, passando pela linha)?
func in_pit_zone(i: int) -> bool:
	return pit_progress(float(i) / n).x >= 0.0


## Curva ou perto de uma (para brita e barreiras de pneus).
func near_corner(i: int, span: int = 4) -> bool:
	for k in range(-span, span + 1):
		if is_corner((i + k + n) % n):
			return true
	return false


## Lado de fora da curva perto da amostra i: +1 = direita, -1 = esquerda, 0 = reta.
## (O carro que perde a curva escapa para fora, por isso a brita fica desse lado.)
func outside_side(i: int, span: int = 4) -> float:
	var best := SHARP_CORNER
	var side := 0.0
	for k in range(-span, span + 1):
		var m := (i + k + n) % n
		if curvature[m] > best:
			best = curvature[m]
			var a := center[m] - center[(m - 3 + n) % n]
			var b := center[(m + 3) % n] - center[m]
			# y do produto vetorial > 0 = virando à esquerda (x leste, z sul) -> fora = direita
			side = 1.0 if a.cross(b).y > 0.0 else -1.0
	return side


## Parede vertical ao longo da pista no deslocamento lateral dado (guard-rail / barreira).
func wall(offset: float, height: float, mask: Callable, col_a: Color, col_b: Color) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var free := _wall_free(offset, height, mask)
	for i in n:
		var j := (i + 1) % n
		if free[i] == 0:
			continue
		var a := center[i] + right[i] * _clamp_off(i, offset)
		var b := center[j] + right[j] * _clamp_off(j, offset)
		var col := col_a if (i % 4) < 2 else col_b
		var nrm := -right[i] * signf(offset)
		for v in [a, b, b + Vector3.UP * height, a, b + Vector3.UP * height, a + Vector3.UP * height]:
			st.set_color(col)
			st.set_normal(nrm)
			st.add_vertex(v)
	return st.commit()


func bounds_3d() -> AABB:
	var box := AABB(center[0], Vector3.ZERO)
	for p in center:
		box = box.expand(p)
	return box


# --- campo de distância/altura pré-calculado (consulta rápida para o cenário) ----------
var _field_box := Rect2()
var _field_cell := 20.0
var _field_w := 0
var _field_h := 0
var _field := PackedVector2Array()  # (distância, altura) por célula


## Pré-calcula, numa grade, a distância até a pista e a altura do trecho mais próximo.
## Montar o cenário consulta milhares de pontos; sem a grade, cada consulta percorreria a pista.
func build_field(box: AABB, cell: float = 20.0) -> void:
	_field_cell = cell
	_field_box = Rect2(box.position.x, box.position.z, box.size.x, box.size.z)
	_field_w = int(ceil(box.size.x / cell)) + 1
	_field_h = int(ceil(box.size.z / cell)) + 1
	_field.resize(_field_w * _field_h)
	for gz in _field_h:
		for gx in _field_w:
			var p := Vector3(_field_box.position.x + gx * cell, 0, _field_box.position.y + gz * cell)
			_field[gz * _field_w + gx] = nearest(p, 4)


## Distância e altura aproximadas (interpolação bilinear da grade).
func field_at(p: Vector3, exact_near: bool = false) -> Vector2:
	if _field.is_empty():
		return nearest(p, 6)
	var fx := clampf((p.x - _field_box.position.x) / _field_cell, 0.0, _field_w - 1.001)
	var fz := clampf((p.z - _field_box.position.y) / _field_cell, 0.0, _field_h - 1.001)
	var ix := int(fx)
	var iz := int(fz)
	var tx := fx - ix
	var tz := fz - iz
	var a := _field[iz * _field_w + ix].lerp(_field[iz * _field_w + ix + 1], tx)
	var b := _field[(iz + 1) * _field_w + ix].lerp(_field[(iz + 1) * _field_w + ix + 1], tx)
	var v := a.lerp(b, tz)
	if exact_near and v.x < 90.0:
		return nearest(p, 2)  # perto da pista a interpolação erra; refina com a conta exata
	return v


## Distância horizontal (aproximada) de um ponto ao eixo da pista e a altura do trecho mais próximo.
## Usa amostragem reduzida para ser rápido o bastante na montagem do cenário.
func nearest(p: Vector3, stride: int = 6) -> Vector2:
	var best := INF
	var h := 0.0
	var i := 0
	while i < n:
		var c := center[i]
		var d := Vector2(p.x - c.x, p.z - c.z).length()
		if d < best:
			best = d
			h = c.y
		i += stride
	# onde dois trechos se cruzam em alturas diferentes (ponte de Suzuka), o chão acompanha o de BAIXO; o de cima vira ponte
	if best < 60.0:
		i = 0
		while i < n:
			var c2 := center[i]
			if c2.y < h - 3.0 and Vector2(p.x - c2.x, p.z - c2.z).length() < best + 26.0:
				h = c2.y
			i += stride
	return Vector2(best, h)


## O ponto (x, z) está dentro do contorno da pista?
func inside(p: Vector3) -> bool:
	var c := false
	var j := n - 1
	for i in n:
		var a := center[i]
		var b := center[j]
		if (a.z > p.z) != (b.z > p.z) and p.x < (b.x - a.x) * (p.z - a.z) / (b.z - a.z + 0.0001) + a.x:
			c = not c
		j = i
	return c


# --- trechos vizinhos (2026-12-18) ------------------------------------------------------------------
# Pedido do usuário: "a arquibancada e a parte externa da pista invadem a pista". Onde dois trechos correm lado a lado
# (Baku, Miami, Zandvoort, Mônaco...), o muro, a tela, a placa ou a arquibancada de um caía em cima do asfalto do
# outro. Cada objeto à beira da pista pergunta antes se o lugar está livre. Grade espacial do eixo: a consulta olha só
# as células em volta do ponto (algumas dezenas de segmentos), não a volta inteira.
const LANE_CELL := 24.0
const CAR_ROOM := 4.5  ## altura livre acima do asfalto: o que fica acima disso (passarela, ponte, túnel) não atrapalha
var _lane: Dictionary = {}  # Vector2i -> Array[int] (amostras do eixo na célula)


func _lane_build() -> void:
	for i in n:
		var k := Vector2i(floori(center[i].x / LANE_CELL), floori(center[i].z / LANE_CELL))
		if not _lane.has(k):
			_lane[k] = []
		(_lane[k] as Array).append(i)


## Distância horizontal de p ao eixo da pista, olhando só os trechos cujo asfalto fica entre y_lo e y_hi e só até
## `reach` metros (INF se nada estiver tão perto).
func gap_to_track(p: Vector3, reach: float, y_lo: float, y_hi: float) -> float:
	if _lane.is_empty():
		_lane_build()
	var best := INF
	var r := int(ceil((reach + STEP_M) / LANE_CELL))
	var cx := floori(p.x / LANE_CELL)
	var cz := floori(p.z / LANE_CELL)
	var q := Vector2(p.x, p.z)
	for dz in range(-r, r + 1):
		for dx in range(-r, r + 1):
			var cell: Variant = _lane.get(Vector2i(cx + dx, cz + dz))
			if cell == null:
				continue
			for i: int in cell:
				var a := center[i]
				var b := center[(i + 1) % n]
				if maxf(a.y, b.y) < y_lo or minf(a.y, b.y) > y_hi:
					continue
				var c := Geometry2D.get_closest_point_to_segment(q, Vector2(a.x, a.z), Vector2(b.x, b.z))
				best = minf(best, c.distance_to(q))
	return best


## Algo de `height` metros em pé no ponto p fica fora do asfalto e da folga `margin` (além da borda) de todo trecho
## na mesma altura? Um trecho bem mais baixo (ponte por cima dele) ou bem mais alto (o objeto passa por baixo) não conta.
func clear_at(p: Vector3, margin: float = KERB_W + 0.5, height: float = 4.0) -> bool:
	var need := WIDTH / 2.0 + margin
	return gap_to_track(p, need, p.y - CAR_ROOM, p.y + height + 0.3) >= need


## Retângulo no chão (centro c, eixos unitários ax/az, meias medidas hx/hz) livre do asfalto: amostra a cada ~3 m.
func area_clear(c: Vector3, ax: Vector3, hx: float, az: Vector3, hz: float, height: float, margin: float = KERB_W + 0.5) -> bool:
	var nx := maxi(1, ceili(hx * 2.0 / 3.0))
	var nz := maxi(1, ceili(hz * 2.0 / 3.0))
	for ix in nx + 1:
		for iz in nz + 1:
			var p := c + ax * lerpf(-hx, hx, float(ix) / nx) + az * lerpf(-hz, hz, float(iz) / nz)
			if not clear_at(p, margin, height):
				return false
	return true


## Por segmento i→i+1: a parede (deslocamento `offset`) pode ficar ali? Fora da máscara = não; uma das pontas em cima
## de outro trecho = não.
func _wall_free(offset: float, height: float, mask: Callable) -> PackedByteArray:
	var on := PackedByteArray()
	on.resize(n)
	for i in n:
		on[i] = 1 if mask.call(i) else 0
	var clear := PackedByteArray()
	clear.resize(n)
	for i in n:
		if on[i] == 0 and on[(i - 1 + n) % n] == 0:
			continue
		var off := _clamp_off(i, offset)
		var room := absf(off) - WIDTH / 2.0 - 0.5  # folga até a própria pista: a consulta não pode pegar o próprio trecho
		# nenhum outro trecho a menos de 60 m e curva aberta (do lado de dentro de uma curva fechada a parede pode dobrar
		# sobre o próprio asfalto): nem precisa olhar
		var alone := not _crowded_at(i) and absf(offset) < 45.0 and inside_limit[i] > absf(offset) + WIDTH
		clear[i] = 1 if alone or room <= 0.3 or clear_at(center[i] + right[i] * off, minf(room, KERB_W + 0.8), height) else 0
	var free := PackedByteArray()
	free.resize(n)
	for i in n:
		free[i] = 1 if on[i] == 1 and clear[i] == 1 and clear[(i + 1) % n] == 1 else 0
	return free


# Faixas de chão (gramado, calçada, escape) também não cobrem outro trecho. Testar cada quadrado custaria caro; só as
# amostras com outro trecho a menos de 60 m ("apertadas") fazem o teste.
var _crowded := PackedByteArray()


func _crowded_at(i: int) -> bool:
	if _crowded.is_empty():
		_crowded_build()
	return _crowded[i] == 1


func _crowded_build() -> void:
	if _lane.is_empty():
		_lane_build()
	_crowded.resize(n)
	var reach := 60.0
	var r := int(ceil(reach / LANE_CELL))
	for i in range(0, n, 3):  # uma a cada 3 amostras basta: o alargamento abaixo (±4) cobre as do meio
		var c := center[i]
		var cx := floori(c.x / LANE_CELL)
		var cz := floori(c.z / LANE_CELL)
		var hit := false
		for dz in range(-r, r + 1):
			for dx in range(-r, r + 1):
				for j: int in _lane.get(Vector2i(cx + dx, cz + dz), []):
					# "outro trecho" = pelo caminho da pista fica bem mais longe que em linha reta (a outra perna de um
					# grampo conta; a amostra vizinha da mesma curva, não)
					var loop := absi(i - j)
					var path := mini(loop, n - loop) * STEP_M
					var d := Vector2(c.x - center[j].x, c.z - center[j].z).length()
					if d < reach and path > d * 1.5 + 16.0:
						hit = true
						break
				if hit:
					break
			if hit:
				break
		_crowded[i] = 1 if hit else 0
	# alarga 4 amostras para cada lado: o ápice de um grampo fica perto das duas pernas, que já contam (e cobre as
	# amostras puladas)
	var raw := _crowded.duplicate()
	for i in n:
		if raw[i] == 1:
			for k in range(-4, 5):
				_crowded[(i + k + n) % n] = 1


## A linha de chão entre a e b (pontos a cada ~5 m) passa por cima do asfalto de algum trecho que esteja até 4,5 m
## abaixo? A borda do próprio asfalto fica a exatamente WIDTH/2 do eixo; por isso a tolerância de 0,3 m para dentro.
func _covers_other(a: Vector3, b: Vector3) -> bool:
	var need := WIDTH / 2.0 - 0.3
	var steps := maxi(1, ceili(a.distance_to(b) / 5.0))
	for k in steps + 1:
		var p := a.lerp(b, float(k) / steps)
		if gap_to_track(p, need, p.y - CAR_ROOM, p.y + 0.02) < need:
			return true
	return false
