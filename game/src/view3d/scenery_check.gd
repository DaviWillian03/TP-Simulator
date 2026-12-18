class_name SceneryCheck
extends RefCounted
## Auditoria do cenário 3D (2026-12-18): monta o cenário de uma pista (CircuitDressing + Scenery3D) sem adicionar à
## árvore e procura geometria que invade o asfalto — arquibancadas, prédios, muros, terreno ou objetos acima da pista,
## dentro da largura dela. Pedido do usuário: "a parte da arquibancada e a parte externa da pista invade a pista em si".
## Usada por tools/scenery_audit.gd (todas as pistas) e pelo teste test_scenery_clear.gd.

const LIFT_OK := 0.3  ## até 30 cm acima do eixo é pintura, zebra e grid (a pista tem 5–8 cm de relevo)
const CEILING := 4.5  ## acima disso é passarela, ponte ou túnel (de propósito): o que invade fica na altura do carro
const CELL := 12.0

var _grid: Dictionary = {}
var _t3: Track3D


## Devolve {tipo: [[fração da volta, altura acima], ...]}.
func audit(id: String) -> Dictionary:
	var track := TrackModel.new(GameData.circuit(id))
	_t3 = Track3D.new(track)
	_grid = {}
	for i in _t3.n:
		var key := Vector2i(floori(_t3.center[i].x / CELL), floori(_t3.center[i].z / CELL))
		if not _grid.has(key):
			_grid[key] = []
		(_grid[key] as Array).append(i)
	var root := Node3D.new()
	var asphalt := Materials3D.asphalt()
	var dressing := Node3D.new()
	dressing.name = "Dressing"
	root.add_child(dressing)
	CircuitDressing.new().build(_t3, dressing, asphalt, [], track.night)
	var scen := Scenery3D.new().build(_t3, track.night)
	scen.name = "Scenery"
	root.add_child(scen)
	var hits := {}
	for node: Node in root.find_children("*", "GeometryInstance3D", true, false):
		var label := _label(node)
		if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
			var xf := _xf(node as Node3D)
			var m := (node as MeshInstance3D).mesh
			for s in m.get_surface_count():
				if m is ArrayMesh and (m as ArrayMesh).surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
					continue
				var arr := m.surface_get_arrays(s)
				var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
				var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] != null else PackedColorArray()
				var tri := idx.size() if not idx.is_empty() else v.size()
				var k := 0
				while k + 2 < tri:
					var ia := idx[k] if not idx.is_empty() else k
					var ib := idx[k + 1] if not idx.is_empty() else k + 1
					var ic := idx[k + 2] if not idx.is_empty() else k + 2
					var hit := _tri_hit(xf * v[ia], xf * v[ib], xf * v[ic])
					if not hit.is_empty():
						var lab := label
						if label == "DetailKit" and not cols.is_empty():
							lab = "DetailKit " + _color_kind(cols[ia])
						if not hits.has(lab):
							hits[lab] = []
						(hits[lab] as Array).append(hit)
					k += 3
		elif node is MultiMeshInstance3D:
			var mm := (node as MultiMeshInstance3D).multimesh
			if mm == null or mm.mesh == null:
				continue
			var box := mm.mesh.get_aabb()
			var base := _xf(node as Node3D)
			for j in mm.instance_count:
				var it := mm.get_instance_transform(j)
				if it == Transform3D():
					continue  # sem tela (servidor de desenho "dummy") a MultiMesh não guarda as posições: não dá para ler
				var xf := base * it
				var lo := xf * box.position
				var hi := xf * box.end
				var mid := (lo + hi) / 2.0
				for p: Vector3 in [Vector3(mid.x, minf(lo.y, hi.y) + 0.5, mid.z), Vector3(lo.x, mid.y, lo.z), Vector3(hi.x, mid.y, hi.z)]:
					var h := _point_hit(p)
					if not h.is_empty():
						h.append("instância %d na origem %s" % [j, xf.origin])
						if not hits.has(label):
							hits[label] = []
						(hits[label] as Array).append(h)
						break
	root.free()
	return hits


## Nome legível da peça: pelo material ou pela posição na árvore.
func _label(n: Node) -> String:
	var scope := "Dressing"
	var q := n
	while q != null:
		if q.name == "Scenery":
			scope = "Scenery"
		q = q.get_parent()
	var gi := n as GeometryInstance3D
	var mat := gi.material_override
	if n is MultiMeshInstance3D:
		var mm := (n as MultiMeshInstance3D).multimesh
		return "%s multimesh %s %s" % [scope, mm.mesh.get_class(), String(n.name).left(16)]
	if mat is ShaderMaterial:
		var sh := (mat as ShaderMaterial).shader
		var code := sh.code if sh != null else ""
		if code.contains("window") or code.contains("floor_h"):
			return "%s prédios" % scope
		return "%s terreno/chão" % scope
	if mat is StandardMaterial3D and (mat as StandardMaterial3D).vertex_color_use_as_albedo:
		return "DetailKit" if scope == "Dressing" else "%s cor-por-vértice" % scope
	if mat is StandardMaterial3D:
		return "%s %s" % [scope, (mat as StandardMaterial3D).albedo_color.to_html(false)]
	return "%s %s" % [scope, n.name]


static func _xf(n: Node3D) -> Transform3D:
	var t := n.transform
	var p := n.get_parent()
	while p is Node3D:
		t = (p as Node3D).transform * t
		p = p.get_parent()
	return t


static func _color_kind(c: Color) -> String:
	for s: Color in CircuitDressing.STAND_COLORS:
		if c.is_equal_approx(s) or c.is_equal_approx(s.darkened(0.55)):
			return "arquibancada"
	return c.to_html(false)


func _tri_hit(a: Vector3, b: Vector3, c: Vector3) -> Array:
	var span := maxf(a.distance_to(b), maxf(b.distance_to(c), c.distance_to(a)))
	var steps := clampi(ceili(span / 3.0), 1, 24)
	for i in steps + 1:
		for j in steps + 1 - i:
			var u := float(i) / steps
			var w := float(j) / steps
			var p := a * (1.0 - u - w) + b * u + c * w
			var h := _point_hit(p)
			if not h.is_empty():
				return h
	return []


## [fração da volta, altura acima do eixo] se o ponto está sobre o asfalto e acima dele; [] se não.
func _point_hit(p: Vector3) -> Array:
	var kx := floori(p.x / CELL)
	var kz := floori(p.z / CELL)
	var best := INF
	var bi := -1
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for i: int in _grid.get(Vector2i(kx + dx, kz + dz), []):
				var c := _t3.center[i]
				var up := p.y - c.y
				if up < LIFT_OK or up > CEILING:
					continue
				var d := Vector2(p.x - c.x, p.z - c.z).length_squared()
				if d < best:
					best = d
					bi = i
	if bi < 0:
		return []
	# distância lateral ao eixo no ponto mais perto (dentro da largura do asfalto, fora das zebras)
	var c2 := _t3.center[bi]
	var lat := absf((p - c2).dot(_t3.right[bi]))
	var lon := absf((p - c2).dot(_t3.right[bi].cross(Vector3.UP)))
	if lat > Track3D.WIDTH / 2.0 - 0.2 or lon > Track3D.STEP_M:
		return []
	# altura do asfalto no ponto: interpola entre as amostras vizinhas (subida/descida não é invasão)
	var surf := c2.y
	for nb: int in [(bi + 1) % _t3.n, (bi - 1 + _t3.n) % _t3.n]:
		var cn := _t3.center[nb]
		var seg := Vector2(cn.x - c2.x, cn.z - c2.z)
		var t := Vector2(p.x - c2.x, p.z - c2.z).dot(seg) / maxf(seg.length_squared(), 0.001)
		if t > 0.0:
			surf = lerpf(c2.y, cn.y, clampf(t, 0.0, 1.0))
	if p.y - surf < LIFT_OK:
		return []
	# ponte de verdade (Suzuka): o ponto está no tabuleiro de outro trecho da pista, que passa por cima
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for j: int in _grid.get(Vector2i(kx + dx, kz + dz), []):
				var cj := _t3.center[j]
				if cj.y > c2.y + 3.0 and absf(p.y - cj.y) < 3.0 and Vector2(p.x - cj.x, p.z - cj.z).length() < Track3D.WIDTH / 2.0 + 4.0:
					return []
	return [float(bi) / _t3.n, p.y - surf, p]
