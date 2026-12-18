extends SceneTree
## Auditoria do cenário 3D (2026-12-18): monta o cenário de cada pista (CircuitDressing + Scenery3D) sem tela e procura
## geometria que invade o asfalto — arquibancadas, prédios, gramado, terreno ou objetos acima da pista, dentro da largura
## dela. Pedido: "a parte da arquibancada e a parte externa da pista invade a pista em si".
##
## Uso (dentro de game/): godot --headless -s tools/scenery_audit.gd -- [--circuit=<id>] [--verbose]
## Sai com 1 se alguma pista tiver invasão (serve de teste); imprime, por pista, o que invade e em que ponto da volta.

func _initialize() -> void:
	var args := {}
	for a: String in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var ids: Array = []
	if args.has("circuit"):
		ids = String(args["circuit"]).split(",")
	else:
		for f: String in DirAccess.get_files_at(GameData.DATA_DIR + "circuits"):
			if f.ends_with(".json"):
				ids.append(f.get_basename())
		ids.sort()
	var bad := 0
	for id: String in ids:
		var hits := SceneryCheck.new().audit(id)
		var n := 0
		for k: String in hits:
			n += (hits[k] as Array).size()
		if n == 0:
			print("OK   %s" % id)
			continue
		bad += 1
		print("FAIL %s" % id)
		for k: String in hits:
			var list: Array = hits[k]
			var spots := {}
			var top := 0.0
			for h: Array in list:
				spots[int(h[0] * 100)] = true
				top = maxf(top, h[1])
			var pct := spots.keys()
			pct.sort()
			print("     %-22s %5d pontos, até %.1f m acima · %% da volta: %s" % [k, list.size(), top, _ranges(pct)])
			if args.has("verbose"):
				for h: Array in list.slice(0, 3):
					print("         em %s (%.1f m acima; %s)" % [h[2], h[1], h[3] if h.size() > 3 else ""])
	print("pistas com invasão: %d de %d" % [bad, ids.size()])
	quit(1 if bad > 0 else 0)


static func _ranges(pct: Array) -> String:
	var out: Array[String] = []
	var a := -10
	var b := -10
	for p: int in pct:
		if p <= b + 1:
			b = p
			continue
		if a >= 0:
			out.append(str(a) if a == b else "%d–%d" % [a, b])
		a = p
		b = p
	if a >= 0:
		out.append(str(a) if a == b else "%d–%d" % [a, b])
	return ", ".join(out.slice(0, 12)) + (" …" if out.size() > 12 else "")
