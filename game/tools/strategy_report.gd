extends SceneTree
## Variedade das estratégias da IA (calibração da "IA de estratégia variada", 2026-11-29).
## Para cada corrida simulada: quantas estratégias diferentes (nº de paradas + sequência de compostos), a parcela de
## cada nº de paradas e as paradas "absurdas" (nas 3 últimas voltas sem emergência, ou com o pneu ainda novo).
## Uso: godot --headless -s tools/strategy_report.gd -- [--circuits=interlagos,monza,silverstone] [--seeds=1,2,3] [--weather=dry]


func _init() -> void:
	var args := {}
	for a: String in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	var circuits: Array = String(args.get("circuits", "interlagos,monza,silverstone,monaco,bahrain")).split(",")
	var seeds: Array = String(args.get("seeds", "1,2,3")).split(",")
	var weather := String(args.get("weather", "dry"))
	var tot_distinct := 0.0
	var tot_runs := 0
	var tot_absurd := 0
	var stops_hist := {}
	var teammates_split := 0
	var teammates_pairs := 0
	for c: String in circuits:
		for s: String in seeds:
			var opts := {"duration_pct": 1.0, "seed": int(s), "incident_rate": 0.0}
			if weather != "":
				opts["weather"] = weather
			var sim := RaceSim.new(TrackModel.new(GameData.circuit(c)), TyreModel.new(GameData.tyres()), GameData.teams(), GameData.drivers(), opts)
			var absurd := [0]
			sim.pit_stop.connect(func(car: CarState, compound: String, _st: float) -> void:
				var left := sim.total_laps - car.laps_done
				if left <= 3 and sim.tyres.is_dry(compound) and car.damage_wing < 0.3:
					absurd[0] += 1)
			sim.run_to_end()
			var seqs := {}
			var by_team := {}
			for car: CarState in sim.cars:
				if car.retired:
					continue
				var seq: Array[String] = []
				for st: Dictionary in car.stints:
					seq.append(String(st["compound"]).substr(0, 1).to_upper())
				seq.append(String(car.tyre).substr(0, 1).to_upper())
				var key := "%d:%s" % [car.pit_stops, "-".join(seq)]
				seqs[key] = int(seqs.get(key, 0)) + 1
				stops_hist[car.pit_stops] = int(stops_hist.get(car.pit_stops, 0)) + 1
				var tid := String(car.team["id"])
				if not by_team.has(tid):
					by_team[tid] = []
				by_team[tid].append(key)
			for tid: String in by_team:
				if (by_team[tid] as Array).size() == 2:
					teammates_pairs += 1
					if by_team[tid][0] != by_team[tid][1]:
						teammates_split += 1
			var keys := seqs.keys()
			keys.sort_custom(func(a: String, b: String) -> bool: return int(seqs[a]) > int(seqs[b]))
			var top := ", ".join(keys.slice(0, 5).map(func(k: String) -> String: return "%s×%d" % [k, int(seqs[k])]))
			print("%-12s seed %s  %d voltas  estratégias diferentes: %2d  absurdas: %d  | %s" % [c, s, sim.total_laps, seqs.size(), absurd[0], top])
			tot_distinct += seqs.size()
			tot_runs += 1
			tot_absurd += absurd[0]
	print("média de estratégias diferentes por corrida: %.1f · paradas absurdas: %d em %d corridas" % [tot_distinct / maxf(tot_runs, 1), tot_absurd, tot_runs])
	print("nº de paradas: %s · companheiros com estratégia diferente: %d de %d" % [str(stops_hist), teammates_split, teammates_pairs])
	quit()
