class_name TrackTags
extends Control
## Etiquetas dos pilotos na pista 3D (v46, no estilo do Motorsport Manager): uma pílula escura flutuando acima do disco
## do carro com a posição (na cor da equipe), o sobrenome e, na corrida, a distância para o carro da frente (ou BOX /
## LÍDER). Mostra os carros do jogador e o carro escolhido na torre.
##
## Por que 2D por cima do 3D (e não Label3D): o texto sai com a fonte e o tamanho da interface (UiStyle.fs, escala da
## letra do jogador), nítido em qualquer distância da câmera, e tudo é desenhado num único `_draw` (barato no celular).

const LIFT := 26.0  ## px acima do centro do disco
const H := 30.0
const PAD := 8.0
const GAP := 4.0

var _items: Array = []  ## [{pos, color, ink, pos_txt, name, line, player}]


## Atualiza as etiquetas (chamado pela pista a cada quadro). `entries`: Array de dicionários com `pos` (Vector2 na tela),
## `car` (CarState), `rank` (int) e `line` (String).
func set_entries(entries: Array) -> void:
	_items.clear()
	var placed: Array[Rect2] = []
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["rank"]) < int(b["rank"]))
	for e: Dictionary in entries:
		var car: CarState = e["car"]
		var col := car.team_color()
		var it := {"color": col, "ink": Color("#0b0c0f") if col.get_luminance() > 0.42 else Color.WHITE,
			"pos_txt": "P%d" % int(e["rank"]), "name": _surname(String(car.driver.get("name", ""))), "line": String(e["line"])}
		var w := _width(it)
		var p: Vector2 = e["pos"]
		var r := Rect2(p.x - w * 0.5, p.y - LIFT - H, w, H)
		for other in placed:  # duas etiquetas se cobrindo: a de trás sobe
			if r.intersects(other.grow(GAP * 0.5)):
				r.position.y = other.position.y - H - GAP
		placed.append(r)
		it["rect"] = r
		it["anchor"] = p
		_items.append(it)
	queue_redraw()


func _draw() -> void:
	var font: Font = UiStyle.G_BLACK
	var fs_name := UiStyle.fs(14)
	var fs_small := UiStyle.fs(12)
	for it: Dictionary in _items:
		var r: Rect2 = it["rect"]
		var a: Vector2 = it["anchor"]
		# haste até o disco (só quando a etiqueta subiu para não cobrir outra) + ponta
		if r.end.y < a.y - LIFT - 1.0:
			draw_line(Vector2(a.x, r.end.y), Vector2(a.x, a.y - 12.0), Color(1, 1, 1, 0.5), 1.5, true)
		var tip := PackedVector2Array([Vector2(a.x - 6, r.end.y - 1), Vector2(a.x + 6, r.end.y - 1), Vector2(a.x, r.end.y + 6)])
		draw_colored_polygon(tip, Color(0.04, 0.05, 0.07, 0.92))
		var box := StyleBoxFlat.new()
		box.bg_color = Color(0.04, 0.05, 0.07, 0.92)
		box.set_corner_radius_all(9)
		box.set_border_width_all(1)
		box.border_color = Color(1, 1, 1, 0.16)
		box.shadow_color = Color(0, 0, 0, 0.35)
		box.shadow_size = 6
		box.shadow_offset = Vector2(0, 2)
		draw_style_box(box, r)
		# posição na cor da equipe
		var pw := font.get_string_size(it["pos_txt"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs_small).x + 12.0
		var chip := Rect2(r.position + Vector2(3, 3), Vector2(pw, H - 6))
		var cs := StyleBoxFlat.new()
		cs.bg_color = it["color"]
		cs.set_corner_radius_all(7)
		draw_style_box(cs, chip)
		var base := r.position.y + H * 0.5 + fs_small * 0.36
		draw_string(font, Vector2(chip.position.x + 6, base), it["pos_txt"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs_small, it["ink"])
		var x := chip.end.x + PAD
		draw_string(font, Vector2(x, r.position.y + H * 0.5 + fs_name * 0.36), it["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs_name, UiStyle.G_TEXT)
		if String(it["line"]) != "":
			x += font.get_string_size(it["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs_name).x + PAD
			var lc := UiStyle.G_TEXT_2
			if it["line"] == "BOX":
				lc = UiStyle.G_WARN
			draw_string(font, Vector2(x, base), it["line"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs_small, lc)


func _width(it: Dictionary) -> float:
	var font: Font = UiStyle.G_BLACK
	var w := 3.0 + font.get_string_size(it["pos_txt"], HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.fs(12)).x + 12.0 + PAD
	w += font.get_string_size(it["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.fs(14)).x + PAD
	if String(it["line"]) != "":
		w += font.get_string_size(it["line"], HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.fs(12)).x + PAD
	return w


static func _surname(full: String) -> String:
	return full.get_slice(" ", full.get_slice_count(" ") - 1).to_upper()
