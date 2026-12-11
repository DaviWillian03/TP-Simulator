class_name CarModel3D
extends RefCounted
## Carro de F1 3D gerado em código (sem arquivo de modelo): carroceria por "seções" (loft), asas, assoalho, rodas,
## halo e capacete, nas cores da equipe (sem logos). Escala real: ~5,6 m de comprimento; a frente aponta para +X.
## Por que em código: cada equipe muda só as cores, o tamanho do jogo quase não cresce e não há asset de terceiros.
## Uso: CarModel3D.build(team) devolve um Node3D pronto (malhas + materiais); mesh_for(team) a malha única (vértices
## coloridos), leve, para a pista.

static var _cache: Dictionary = {}

const SEG := 14  ## vértices por seção da carroceria (mais = mais redondo)

## Carroceria central: [x, meia largura, y de baixo, y de cima]
const BODY := [
	[2.78, 0.04, 0.16, 0.20], [2.6, 0.09, 0.13, 0.25], [2.2, 0.14, 0.11, 0.32], [1.7, 0.19, 0.10, 0.42],
	[1.15, 0.27, 0.08, 0.55], [0.6, 0.33, 0.07, 0.62], [0.0, 0.36, 0.07, 0.60], [-0.45, 0.34, 0.07, 0.74],
	[-0.9, 0.29, 0.08, 0.80], [-1.4, 0.22, 0.09, 0.66], [-1.9, 0.15, 0.11, 0.50], [-2.3, 0.10, 0.13, 0.38],
	[-2.55, 0.06, 0.15, 0.30],
]
## Pontões laterais (um de cada lado, centro em z = ±SIDE_Z)
const SIDEPOD := [
	[0.75, 0.05, 0.12, 0.30], [0.55, 0.20, 0.08, 0.46], [0.1, 0.25, 0.07, 0.50], [-0.5, 0.22, 0.07, 0.44],
	[-1.1, 0.15, 0.08, 0.32], [-1.6, 0.07, 0.10, 0.20],
]
const SIDE_Z := 0.52
const WHEEL_R := 0.36
const WHEEL_FRONT_X := 1.78
const WHEEL_REAR_X := -1.82
const TRACK_Z := 0.8


## Nó 3D completo do carro, com materiais (menus e vitrines).
static func build(team: Dictionary, tyre_color := Color("#F5C400")) -> Node3D:
	var root := Node3D.new()
	root.name = "Car_%s" % team.get("id", "")
	var c1 := Color(team.get("color", "#cccccc"))
	var c2 := Color(team.get("color2", "#222222"))
	var paint := _paint(c1)
	var accent := _paint(c2)
	var carbon := _mat(Color("#121316"), 0.7, 0.0)
	carbon.metallic_specular = 0.05
	var rubber := _mat(Color("#111113"), 0.82, 0.0)
	rubber.metallic_specular = 0.2
	var rim := _mat(Color("#2b2e34"), 0.35, 0.75)
	_add(root, _loft(BODY, 0.0), paint)
	for side in [-1.0, 1.0]:
		_add(root, _loft(SIDEPOD, SIDE_Z * side), paint)
	# faixa de destaque na tampa do motor (segunda cor) e assoalho escuro
	_add(root, _box(Vector3(-0.8, 0.79, 0), Vector3(1.0, 0.03, 0.16)), accent)
	_add(root, _box(Vector3(-0.4, 0.05, 0), Vector3(3.9, 0.04, 1.5)), carbon)
	# entrada de ar acima do piloto
	_add(root, _loft([[-0.2, 0.05, 0.62, 0.86], [-0.45, 0.13, 0.62, 0.92], [-0.9, 0.1, 0.62, 0.84], [-1.3, 0.03, 0.62, 0.7]], 0.0), paint)
	# asa dianteira: 2 elementos + placas laterais
	_add(root, _box(Vector3(2.62, 0.08, 0), Vector3(0.42, 0.035, 1.92)), carbon)
	_add(root, _box(Vector3(2.48, 0.16, 0), Vector3(0.28, 0.03, 1.86)), accent)
	for side in [-1.0, 1.0]:
		_add(root, _box(Vector3(2.58, 0.15, 0.95 * side), Vector3(0.6, 0.2, 0.025)), paint)
	# asa traseira: plano principal, flap, placas e pilar
	_add(root, _box(Vector3(-2.58, 0.88, 0), Vector3(0.36, 0.04, 1.02)), carbon)
	_add(root, _box(Vector3(-2.45, 0.98, 0), Vector3(0.22, 0.04, 1.02)), accent)
	for side in [-1.0, 1.0]:
		_add(root, _box(Vector3(-2.55, 0.72, 0.51 * side), Vector3(0.62, 0.62, 0.03)), paint)
	_add(root, _box(Vector3(-2.45, 0.5, 0), Vector3(0.12, 0.5, 0.06)), carbon)
	# rodas (pneu + aro na cor do composto + cubo) e braços da suspensão
	for x in [WHEEL_FRONT_X, WHEEL_REAR_X]:
		for side in [-1.0, 1.0]:
			var w := 0.36 if x > 0 else 0.42
			var center := Vector3(x, WHEEL_R, TRACK_Z * side)
			_add(root, _tyre(center, WHEEL_R, w), rubber)
			_add(root, _cyl(center, WHEEL_R * 0.64, w * 0.82), rim)  # aro escuro metálico dentro do pneu
			_add(root, _cyl(center + Vector3(0, 0, (w * 0.5 + 0.002) * side), WHEEL_R * 0.78, 0.01), _mat(tyre_color, 0.6, 0.0))
			_add(root, _cyl(center + Vector3(0, 0, (w * 0.5 + 0.004) * side), WHEEL_R * 0.66, 0.012), carbon)
			for dy in [0.12, -0.06]:
				_add(root, _arm(Vector3(x, WHEEL_R + dy, 0.2 * side), center + Vector3(0, dy, -0.12 * side)), carbon)
	# halo, capacete e retrovisores
	var halo := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.26
	torus.outer_radius = 0.30
	halo.mesh = torus
	halo.material_override = carbon
	halo.scale = Vector3(1.25, 1.0, 1.0)
	halo.position = Vector3(0.28, 0.76, 0)
	root.add_child(halo)
	_add(root, _box(Vector3(0.62, 0.68, 0), Vector3(0.05, 0.16, 0.05)), carbon)
	var helmet := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.13
	sph.height = 0.26
	helmet.mesh = sph
	helmet.material_override = _paint(c2.lerp(Color.WHITE, 0.15))
	helmet.position = Vector3(0.2, 0.7, 0)
	root.add_child(helmet)
	for side in [-1.0, 1.0]:
		_add(root, _box(Vector3(0.85, 0.62, 0.36 * side), Vector3(0.06, 0.05, 0.12)), accent)
	return root


## Malha única com cor por vértice (pista: um desenho por carro, sem materiais separados).
static func mesh_for(team: Dictionary) -> ArrayMesh:
	var key: String = team["id"]
	if _cache.has(key):
		return _cache[key]
	var node := build(team)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for child in node.get_children():
		var mi := child as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var col := Color.WHITE
		var mat := mi.material_override as StandardMaterial3D
		if mat != null:
			col = mat.albedo_color
		var src := mi.mesh
		for s in src.get_surface_count():
			var arr := src.surface_get_arrays(s)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var norms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var order := idx if not idx.is_empty() else PackedInt32Array(range(verts.size()))
			for i in order:
				st.set_color(col)
				st.set_normal((mi.transform.basis * norms[i]).normalized())
				st.add_vertex(mi.transform * verts[i])
	node.free()
	var mesh := st.commit()
	_cache[key] = mesh
	return mesh


# --- peças --------------------------------------------------------------------------------------

static func _paint(c: Color) -> StandardMaterial3D:
	var m := _mat(c, 0.28, 0.25)
	m.clearcoat_enabled = true  # verniz: o reflexo que dá cara de carro (no celular é ignorado sem custo)
	m.clearcoat = 0.6
	m.clearcoat_roughness = 0.15
	return m


static func _mat(c: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	m.metallic_specular = 0.25  # pouco brilho de borda: peças planas ficavam brancas vistas de lado
	return m


static func _add(root: Node3D, mesh: Mesh, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	root.add_child(mi)
	return mi


## Carroceria por seções: cada estação é uma "superelipse" (retângulo de cantos bem redondos).
static func _loft(stations: Array, z0: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array = []
	for s: Array in stations:
		var ring := PackedVector3Array()
		var hw := float(s[1])
		var y0 := float(s[2])
		var y1 := float(s[3])
		var mid := (y0 + y1) * 0.5
		var hh := (y1 - y0) * 0.5
		for k in SEG:
			var a := TAU * k / SEG
			var cz := cos(a)
			var sy := sin(a)
			ring.append(Vector3(float(s[0]), mid + hh * signf(sy) * pow(absf(sy), 0.45), z0 + hw * signf(cz) * pow(absf(cz), 0.45)))
		rings.append(ring)
	for r in rings.size() - 1:
		var a: PackedVector3Array = rings[r]
		var b: PackedVector3Array = rings[r + 1]
		for k in SEG:
			var k2 := (k + 1) % SEG
			_tri(st, a[k], b[k], b[k2])
			_tri(st, a[k], b[k2], a[k2])
	for end in [0, rings.size() - 1]:  # tampas das pontas
		var ring: PackedVector3Array = rings[end]
		var c := Vector3.ZERO
		for p in ring:
			c += p
		c /= ring.size()
		for k in SEG:
			if end == 0:
				_tri(st, c, ring[(k + 1) % SEG], ring[k])
			else:
				_tri(st, c, ring[k], ring[(k + 1) % SEG])
	st.generate_normals()
	return st.commit()


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)


static func _box(center: Vector3, size: Vector3) -> ArrayMesh:
	var b := BoxMesh.new()
	b.size = size
	var st := SurfaceTool.new()
	st.create_from(b, 0)
	var arr := st.commit_to_arrays()
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	for i in verts.size():
		verts[i] += center
	arr[Mesh.ARRAY_VERTEX] = verts
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


## Cilindro deitado (eixo Z), para rodas.
static func _cyl(center: Vector3, r: float, w: float) -> ArrayMesh:
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = w
	c.radial_segments = 28
	c.rings = 1
	var st := SurfaceTool.new()
	st.create_from(c, 0)
	var arr := st.commit_to_arrays()
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var rot := Basis(Vector3.RIGHT, PI * 0.5)
	for i in verts.size():
		verts[i] = rot * verts[i] + center
		norms[i] = rot * norms[i]
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


## Pneu de verdade (torneado em volta do eixo Z): banda de rodagem reta, ombros arredondados e flanco levemente
## abaulado, com normais suaves calculadas do perfil (o cilindro reto deixava a roda com cara de lata).
static func _tyre(center: Vector3, r: float, w: float) -> ArrayMesh:
	var h := w * 0.5
	var s := minf(w, r) * 0.32  # raio do ombro
	var ri := r * 0.66  # onde o pneu encontra o aro
	var prof: Array[Vector2] = [Vector2(ri, -h + 0.01), Vector2(r * 0.8, -h - 0.012), Vector2(r - s, -h)]  # (raio, z)
	for k in range(1, 6):  # ombro de um lado
		var a := -PI * 0.5 + PI * 0.5 * k / 5.0
		prof.append(Vector2(r - s + cos(a) * s, -h + s + sin(a) * s))
	for k in range(1, 6):  # ombro do outro lado
		var a := PI * 0.5 * k / 5.0
		prof.append(Vector2(r - s + cos(a) * s, h - s + sin(a) * s))
	prof.append_array([Vector2(r * 0.8, h + 0.012), Vector2(ri, h - 0.01)])
	var n2: Array[Vector2] = []  # normal de cada ponto do perfil: média das normais dos dois segmentos vizinhos
	for i in prof.size():
		var t := prof[mini(i + 1, prof.size() - 1)] - prof[maxi(i - 1, 0)]
		n2.append(Vector2(t.y, -t.x).normalized())
	var seg := 32
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in seg + 1:
		var a := TAU * j / seg
		var cs := Vector2(cos(a), sin(a))
		for i in prof.size():
			st.set_normal(Vector3(n2[i].x * cs.x, n2[i].x * cs.y, n2[i].y))
			st.add_vertex(center + Vector3(prof[i].x * cs.x, prof[i].x * cs.y, prof[i].y))
	var np := prof.size()
	for j in seg:
		for i in np - 1:
			var a0 := j * np + i
			var b0 := (j + 1) * np + i
			st.add_index(a0)
			st.add_index(a0 + 1)
			st.add_index(b0)
			st.add_index(b0)
			st.add_index(a0 + 1)
			st.add_index(b0 + 1)
	return st.commit()


## Braço fino entre dois pontos (suspensão).
static func _arm(a: Vector3, b: Vector3) -> ArrayMesh:
	var mid := (a + b) * 0.5
	var len := a.distance_to(b)
	var m := _box(Vector3.ZERO, Vector3(0.035, 0.02, len))
	var arr := m.surface_get_arrays(0)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var basis := Basis.looking_at((b - a).normalized(), Vector3.UP if absf((b - a).normalized().y) < 0.95 else Vector3.RIGHT)
	for i in verts.size():
		verts[i] = basis * verts[i] + mid
		norms[i] = basis * norms[i]
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return out
