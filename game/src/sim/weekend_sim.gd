class_name WeekendSim
extends RefCounted
## Fim de semana de Grande Prêmio: a ordem das sessões, a previsão do tempo por dia, o acerto
## dos carros (que passa dos treinos para a classificação e a corrida), os grids e os pontos.
##
## Formatos (2026):
##   normal  — TL1, TL2 (sexta) · TL3, Classificação (sábado) · Corrida (domingo)
##   sprint  — TL1, Classificação sprint (sexta) · Sprint, Classificação (sábado) · Corrida
##   só a corrida — apenas a corrida, com grid sorteado pelo ritmo (como a corrida rápida)
##
## Cada sessão cria a sua simulação (PracticeSession, QualiSim ou RaceSim); a tela roda a
## simulação e devolve aqui com finish_*(). A semente de cada sessão vem da semente do fim
## de semana, então o mesmo fim de semana pode ser repetido igual.

const SESSION_NAMES := {
	"fp1": "Treino livre 1", "fp2": "Treino livre 2", "fp3": "Treino livre 3",
	"sprint_quali": "Classificação sprint", "sprint": "Sprint",
	"quali": "Classificação", "race": "Corrida",
}
const SESSION_SHORT := {
	"fp1": "TL1", "fp2": "TL2", "fp3": "TL3", "sprint_quali": "CL. SPRINT",
	"sprint": "SPRINT", "quali": "CLASS", "race": "CORRIDA",
}
const NORMAL := ["fp1", "fp2", "fp3", "quali", "race"]
const FEEDER_FORMAT := ["fp1", "quali", "sprint", "race"]  ## F2/F3: um treino, classificação única, sprint invertida e principal
const SPRINT_FORMAT := ["fp1", "sprint_quali", "sprint", "quali", "race"]
const DAYS := ["Sexta", "Sábado", "Domingo"]
## Modos de clima da configuração do GP
const WEATHER_MODES := ["realistic", "dry", "rain", "variable", "dynamic"]

var circuit: Dictionary = {}
var track: TrackModel
var tyres: TyreModel
var teams: Array = []
var drivers: Array = []
var player_team := ""
var grid_penalties: Dictionary = {}  ## driver id -> {places, back, parts} (campanha: motor/câmbio além do limite)
var duration_pct := 1.0
var weather_mode := "realistic"
var race_only := false
var sprint_weekend := false
var points_race: Array = RaceSim.RACE_POINTS  ## tabela de pontos da corrida (campanha: do regulamento)
var points_sprint: Array = RaceSim.SPRINT_POINTS
var seed_value := 1
var championship: Dictionary = {}
var tech: Dictionary = {}  ## regulamento técnico da campanha (TechRules)  ## campanha: driver id -> posição no campeonato (classificação usa)
var incident_rate := 1.0
var campaign := false  ## fim de semana de uma campanha (volta para a sede ao terminar)
var world := false  ## fim de semana do Campeonato Mundial F1 (volta para o painel da temporada ao terminar)

signal session_done  ## uma sessão terminou (treino, classificação, sprint ou corrida): o Session salva o fim de semana

var _init_circuit := ""  ## para recriar o fim de semana ao carregar um save
var _init_options: Dictionary = {}

var sessions: Array[String] = []
var current := 0
var setups: Dictionary = {}  ## id do piloto -> CarSetup
var programs: Dictionary = {}  ## id do piloto -> programa do próximo treino (jogador)
var results: Dictionary = {}  ## sessão -> Array de ids na ordem final
var summaries: Dictionary = {}  ## sessão -> texto curto para o painel ("ALB 3º, SAI 7º")
var tyre_alloc: TyreAllocation  ## jogos de pneus de cada piloto no fim de semana (regra real de 2026, v22)
var grids: Dictionary = {}  ## "sprint"/"race" -> Array de ids na ordem de largada
var points: Dictionary = {}  ## id do piloto -> pontos no fim de semana
var forecast: Array[float] = []  ## chance de chuva por dia (sexta, sábado, domingo)
var rng := RandomNumberGenerator.new()
var retired: Dictionary = {}  ## "race"/"sprint" -> [ids] que abandonaram ou foram desclassificados
var fastest_laps: Dictionary = {}  ## "race"/"sprint" -> {id, time} da melhor volta da corrida
var quali_times: Dictionary = {}  ## "race"/"sprint" -> {id do piloto: {time, part}} (melhor volta na classificação; grid)
var start_rule: Dictionary = {}  ## 2012: id do piloto -> pneu obrigatório de largada (melhor volta do Q2, só quem foi ao Q3)
var dry_pair: Array = []  ## 2012: par de compostos secos do GP (Season calendar "compounds")
## Sorteio interno da etapa (RaceMeta, só F1; nunca mostrado): {"stops": meta de paradas da corrida, "car": {equipe: pontos}}
var meta: Dictionary = {}
var category := "F1"  ## "F1", "F2" ou "F3" (CategoryRules; decisões de 2026-11-08)
var strategy: Dictionary = {}  ## id do piloto -> plano da corrida atual (RaceStrategy; passo antes da largada, v22-2)
var show_practice_report := false  ## a tela do fim de semana abre a folha de resultado do treino (uma vez)
var sheets: Dictionary = {}  ## "race"/"sprint" -> folha do resultado (v51, race_sheet): a tela de resultado lê daqui
var show_result_sheet := ""  ## sessão simulada (classificação ou corrida) cuja folha abre no painel (v51)
var last_practice: Dictionary = {}  ## resultado do último treino (tela de resultado, v21): {session, drivers: {id: resumo}, times}


## options: player_team, duration_pct, weather ("realistic"/"dry"/"rain"/"variable"/"dynamic"),
##          format ("full"/"race_only"), seed, incident_rate, teams/drivers (grid da campanha), category ("F1"/"F2"/"F3").
func _init(circuit_id: String, options: Dictionary = {}) -> void:
	_init_circuit = circuit_id
	_init_options = options.duplicate(true)
	circuit = GameData.circuit(circuit_id)
	track = TrackModel.new(circuit)
	tyres = TyreModel.new(GameData.tyres())
	category = String(options.get("category", "F1"))
	var feeder := CategoryRules.is_feeder(category)
	var grid: Dictionary = CategoryRules.feeder_grid(category) if feeder and not options.has("teams") else {}
	teams = options.get("teams", grid.get("teams", GameData.teams()))  # campanha: grid com a equipe criada
	drivers = options.get("drivers", grid.get("drivers", GameData.drivers()))
	if feeder or bool(CategoryRules.of(category).get("restrict_tyres", false)):
		tyres.restrict_to(category)
	dry_pair = options.get("dry_pair", [])
	if dry_pair.size() == 2:  # 2012: só os dois compostos secos que a Pirelli levou para este GP
		tyres.allowed = dry_pair + (CategoryRules.of(category)["wet"] as Dictionary).keys()
		if bool(CategoryRules.of(category).get("pair_wear", false)):
			tyres.scale_pair_wear(dry_pair)
	if feeder:
		for t: Dictionary in teams:
			t["category"] = category
	player_team = options.get("player_team", "")
	grid_penalties = options.get("grid_penalties", {})
	seed_value = int(options.get("seed", 1))
	# forma do fim de semana: cada equipe chega um pouco acima/abaixo da nota do carro (CarForm); "form": 0 desliga
	# F2/F3: chassi igual — a forma da equipe no GP pesa bem menos (senão engoliria a diferença pequena entre os carros)
	var form_scale := float(options.get("form", 1.0)) * float(CategoryRules.of(category).get("form_scale", 1.0))
	if feeder:
		teams = CarForm.apply(teams, circuit_id, seed_value, form_scale, {})
	else:  # F1: forma do carro e meta de paradas sorteados (RaceMeta); campanha/Mundial mandam o sorteio da temporada
		meta = options.get("meta", {})
		if not meta.has("stops"):
			meta = RaceMeta.single_draw(teams.map(func(t: Dictionary) -> String: return String(t["id"])), seed_value)
		_init_options["meta"] = meta  # o save do fim de semana guarda o sorteio
		teams = RaceMeta.apply_car(teams, meta.get("car", {}), form_scale, CarParts.profile_of(circuit))
	for t: Dictionary in teams:  # fora da campanha: diretor de pista e engenheiros de corrida de 2026 acertam o carro
		if not t.has("practice_skills"):
			var ids: Array = drivers.filter(func(d: Dictionary) -> bool: return d["team"] == t["id"]).map(func(d: Dictionary) -> String: return d["id"])
			t["practice_skills"] = Personnel.practice_skills_for(null, String(t["id"]), ids)
	duration_pct = float(options.get("duration_pct", 1.0))
	weather_mode = options.get("weather", "realistic")
	race_only = options.get("format", "full") == "race_only"
	incident_rate = float(options.get("incident_rate", 1.0))
	campaign = bool(options.get("campaign", false))
	world = bool(options.get("world", false))
	seed_value = int(options.get("seed", 1))
	championship = options.get("championship", {})
	tech = options.get("tech", {})
	rng.seed = seed_value
	sprint_weekend = bool(options.get("sprint", circuit.get("sprint", false)))  # campanha: o Conselho pode mudar quais GPs têm sprint
	points_race = options.get("points_race", CategoryRules.of(category).get("points_race", RaceSim.RACE_POINTS))  # 1986: 9-6-4-3-2-1
	points_sprint = options.get("points_sprint", RaceSim.SPRINT_POINTS)
	if feeder:  # F2/F3: pontos da categoria; sempre tem sprint (grid invertido) e corrida principal
		var sd: Dictionary = Series.data()["series"][category]
		points_race = sd["points_feature"]
		points_sprint = sd["points_sprint"]
		sprint_weekend = false
	tyres.min_dry_compounds = int(options.get("min_dry_compounds", tyres.min_dry_compounds))
	if feeder and not bool(CategoryRules.of(category).get("compound_rule", true)):
		tyres.min_dry_compounds = 1
	if race_only:
		sessions = ["race"]
	elif feeder:
		sessions.assign(FEEDER_FORMAT)
	else:
		sessions.assign(SPRINT_FORMAT if sprint_weekend else NORMAL)
	tyre_alloc = TyreAllocation.make(drivers.map(func(x: Dictionary) -> String: return x["id"]), sprint_weekend, category, dry_pair)
	for d: Dictionary in drivers:
		setups[d["id"]] = CarSetup.random_start(rng)
		points[d["id"]] = 0
	if weather_mode == "dynamic":
		weather_mode = dynamic_weather(track.rain_probability, rng)
	_make_forecast()


## Clima Dinâmico do Grande Prêmio (pedido de 2026-12-17, padrão): o fim de semana sai sempre seco, sempre molhado ou
## variável (pancadas que vêm e vão), sorteado pela chance de chuva da pista: chance p → molhado p×35%, variável p×65%,
## seco o resto. Ex.: pista com 45% de chance → molhado 16%, variável 29%, seco 55%; com 5% → quase sempre seco.
static func dynamic_weather(rain_probability: float, r: RandomNumberGenerator) -> String:
	var p := clampf(rain_probability, 0.0, 1.0)
	var x := r.randf()
	if x < p * 0.35:
		return "rain"
	if x < p:
		return "variable"
	return "dry"


func _make_forecast() -> void:
	for day in 3:
		match weather_mode:
			"dry":
				forecast.append(0.0)
			"rain":
				forecast.append(1.0)
			"variable":
				forecast.append(0.6)
			_:
				var p := track.rain_probability + rng.randf_range(-0.15, 0.2)
				forecast.append(snappedf(clampf(p, 0.0, 0.95), 0.05))


## Previsão do fim de semana VISTA PELA EQUIPE (2026-11-13): para cada dia, {chance, confidence}. A chance real fica
## em `forecast` (é ela que sorteia a chuva); a equipe erra conforme o pessoal e a distância (dias à frente).
## Nunca é exata: confiança no máximo 92%.
func team_forecast(team_id: String) -> Array:
	var team := GameData.team_by_id(teams, team_id)
	var ids: Array = drivers.filter(func(d: Dictionary) -> bool: return String(d["team"]) == team_id).map(func(d: Dictionary) -> String: return String(d["id"]))
	var skill := TeamForecast.skill_for(team, ids) if not team.is_empty() else 62.0
	var s := clampf((skill - 50.0) / 40.0, 0.0, 1.0)
	var today := day_of(session_id()) if not is_over() else 2
	var rng := RandomNumberGenerator.new()
	var out: Array = []
	for day in forecast.size():
		rng.seed = hash("%s|%d|%d|%d" % [team_id, int(_init_options.get("seed", 0)), day, today])  # muda a cada dia
		var ahead := maxi(day - today, 0)
		var sigma := lerpf(0.32, 0.12, s) * (0.45 + 0.35 * ahead)
		var est := clampf(float(forecast[day]) + rng.randfn(0.0, 1.0) * sigma, 0.02, 0.95)
		var conf := clampf(lerpf(0.45, 0.85, s) - 0.13 * ahead, 0.2, TeamForecast.CONF_MAX)
		out.append({"chance": snappedf(est, 0.05), "confidence": conf})
	return out


# --- sessão atual -----------------------------------------------------------------------

func session_id() -> String:
	return sessions[current] if current < sessions.size() else ""


func is_over() -> bool:
	return current >= sessions.size()


func day_of(id: String) -> int:
	if id == "race":
		return 2
	if CategoryRules.is_feeder(category):
		return 0 if id in ["fp1", "quali"] else (1 if id == "sprint" else 2)
	if sprint_weekend:
		return 0 if id in ["fp1", "sprint_quali"] else 1
	return 0 if id in ["fp1", "fp2"] else 1


func is_practice(id: String) -> bool:
	return id.begins_with("fp")


func is_quali(id: String) -> bool:
	return id in ["quali", "sprint_quali"]


func is_race(id: String) -> bool:
	return id in ["race", "sprint"]


## Opções comuns às simulações da sessão: semente própria e clima do dia.
func session_options(id: String) -> Dictionary:
	var opts := {
		"seed": seed_value * 1000 + sessions.find(id) * 17 + 3,
		"player_team": player_team,
		"incident_rate": incident_rate,
	}
	match weather_mode:
		"dry":
			opts["weather"] = "dry"
		"rain":
			opts["weather"] = "rain"
		"variable":
			opts["weather"] = "variable"
		_:
			opts["rain_probability"] = forecast[day_of(id)]
	return opts


## Programa do treino para um piloto do jogador (os outros usam o da IA).
func set_program(driver_id: String, blocks: Array) -> void:
	programs[driver_id] = PracticeSession.valid_program(blocks, practice_minutes())


## Duração do treino livre (F1 60 min; F2/F3 45 min).
func practice_minutes() -> int:
	return int(CategoryRules.of(category)["practice_min"])


## Nome da sessão na categoria ("Corrida principal" na F2/F3).
func session_name(id: String) -> String:
	if CategoryRules.is_feeder(category):
		match id:
			"fp1":
				return "Treino livre"
			"race":
				return "Corrida principal"
	return String(SESSION_NAMES.get(id, id))


func session_short(id: String) -> String:
	if CategoryRules.is_feeder(category):
		match id:
			"fp1":
				return "TL"
			"race":
				return "PRINCIPAL"
	return String(SESSION_SHORT.get(id, id))


func program_of(driver_id: String) -> Array:
	return programs.get(driver_id, PracticeSession.DEFAULT_PROGRAM)


func make_practice() -> PracticeSession:
	var own: Dictionary = {}
	for d: Dictionary in drivers:
		if d["team"] == player_team:
			own[d["id"]] = program_of(d["id"])
	var opts := session_options(session_id())
	opts["minutes"] = practice_minutes()
	return PracticeSession.new(track, tyres, teams, drivers, setups, own, opts)


func make_quali(auto_player: bool = false) -> QualiSim:
	var opts := session_options(session_id())
	opts["sprint"] = session_id() == "sprint_quali"
	opts["auto_player"] = auto_player
	opts["championship"] = championship
	opts["tech"] = tech
	opts["tyre_alloc"] = tyre_alloc
	if CategoryRules.is_feeder(category) or CategoryRules.of(category).get("quali", "") == "single":  # F2/F3 e 1986: sessão única
		opts["single"] = true
		opts["single_minutes"] = float(CategoryRules.of(category)["quali_min"])
	return QualiSim.new(track, tyres, teams, drivers, setups, opts)


## Contexto para montar a estratégia da corrida (ou sprint) atual: voltas, desgaste e perda no box.
func race_context() -> Dictionary:
	var id := session_id()
	var is_sprint := id == "sprint"
	var total := maxi(3, roundi(track.laps * duration_pct / (RaceSim.SPRINT_DISTANCE if is_sprint else 1.0)))
	if CategoryRules.is_feeder(category):
		total = maxi(3, roundi(CategoryRules.race_laps(category, track, is_sprint) * duration_pct))
	var base := plan_wear_factor() if id == "race" else track.tyre_wear_factor  # corrida: os engenheiros planejam às cegas
	var wear := base / pow(duration_pct, RaceSim.WEAR_SHORT_RACE_EXP) * float(TechRules.knobs(tech)["wear_k"]) \
		* float(CategoryRules.of(category).get("tyre_wear_k", 1.0))
	var no_rule := is_sprint or not bool(CategoryRules.of(category).get("compound_rule", true))
	var ctx := RaceStrategy.context(total, wear, track.pit_lane_loss_s, no_rule, RaceSim.tyre_pace_k_for(duration_pct))
	ctx["is_sprint"] = is_sprint
	return ctx


## Planos dos engenheiros para os pilotos do jogador (a tela de estratégia começa por eles).
func engineer_strategy() -> Dictionary:
	var ctx := race_context()
	var stocks := race_tyre_stock(session_id() != "sprint")
	var out := {}
	for d: Dictionary in drivers:
		if d["team"] == player_team:
			out[d["id"]] = RaceStrategy.plans_by_stops(tyres, ctx, stocks[d["id"]])  # sempre 1/2/3 paradas (v41)
			if session_id() == "race" and start_rule.has(d["id"]):  # 2012: largada obrigatória com o pneu do Q2
				var kept: Array = []
				var seen := {}
				for plan: Dictionary in out[d["id"]]:
					_force_start(plan, String(start_rule[d["id"]]))
					RaceStrategy.assign_sets(plan["stints"], stocks[d["id"]])
					var st0: Dictionary = (stocks[d["id"]] as Dictionary).get(start_rule[d["id"]], {})
					if int(st0.get("used", 0)) > 0:
						plan["stints"][0]["new"] = false  # larga com o jogo usado na melhor volta do Q2
					var key := str(plan["stints"])
					if seen.has(key):
						continue  # dois planos que viraram o mesmo depois da troca
					seen[key] = true
					var desc := String(plan["desc"])
					var tag := desc.get_slice(" · ", 1) if desc.contains(" · ") else ""
					var made := RaceStrategy.make(plan["stints"], tyres, tag)
					made["stops"] = plan.get("stops", (plan["stints"] as Array).size() - 1)
					made["default"] = plan.get("default", false)
					kept.append(made)
				out[d["id"]] = kept
	return out


## Largada obrigatória (pneu do Q2): o stint com esse composto vai para o início, com as voltas dele ("duro 9 → macio 4"
## vira "macio 4 → duro 9"), e o plano continua com dois compostos secos e dentro da vida de cada pneu. Se o plano não
## tinha esse composto, só o 1º stint troca de pneu.
static func _force_start(plan: Dictionary, forced: String) -> void:
	var stints: Array = plan["stints"]
	if String(stints[0]["compound"]) == forced:
		return
	for i in range(1, stints.size()):
		if String(stints[i]["compound"]) == forced:
			stints.insert(0, stints.pop_at(i))
			return
	stints[0]["compound"] = forced


## Desgaste da corrida principal pelo meta sorteado (F1); sem sorteio, o da pista.
func race_wear_factor() -> float:
	if not meta.has("stops"):
		return track.tyre_wear_factor
	return RaceMeta.wear_factor(int(meta["stops"]), track, tyres, duration_pct)


## O que os engenheiros (e a IA, antes de ver o pneu na pista) supõem: o desgaste "médio", de 2 paradas.
func plan_wear_factor() -> float:
	if not meta.has("stops"):
		return track.tyre_wear_factor
	return RaceMeta.wear_factor(RaceMeta.NOMINAL_STOPS, track, tyres, duration_pct)


func make_race(extra: Dictionary = {}) -> RaceSim:
	var id := session_id()
	var opts := session_options(id)
	if not strategy.is_empty():  # estratégia do jogador: pneu de largada e voltas planejadas das paradas (só avisa)
		var starts := {}
		var plans := {}
		for did: String in strategy:
			var p: Dictionary = strategy[did]
			starts[did] = String(p["stints"][0]["compound"])
			plans[did] = p
		opts["start_tyres"] = starts
		opts["player_plans"] = plans
	if id == "race" and not start_rule.is_empty():  # 2012: o top 10 larga com o pneu da melhor volta do Q2 (vale para todos)
		var forced: Dictionary = opts.get("start_tyres", {})
		forced.merge(start_rule, true)
		opts["start_tyres"] = forced
	opts["duration_pct"] = duration_pct
	opts["sprint"] = id == "sprint"
	opts["category"] = category
	if CategoryRules.is_feeder(category):
		opts["laps"] = race_context()["total_laps"]
	opts["setups"] = setups
	opts["tyre_stock"] = race_tyre_stock(id != "sprint")
	opts["tech"] = tech
	if grids.has(id):
		opts["grid"] = grids[id]
	if id == "race" and meta.has("stops"):  # meta de paradas sorteado; a IA começa planejando às cegas
		opts["wear_factor"] = race_wear_factor()
		opts["wear_nominal"] = plan_wear_factor()
	if id == "race" and not grid_penalties.is_empty():  # motor/câmbio além do limite (só a corrida principal)
		opts["grid_penalties"] = grid_penalties
	opts.merge(extra, true)
	return RaceSim.new(track, tyres, teams, drivers, opts)


# --- fim de cada sessão -----------------------------------------------------------------

func finish_practice(p: PracticeSession) -> void:
	var own := {}
	for c in p.cars:
		if c.team["id"] == player_team:
			own[c.driver["id"]] = p.summary_of(c.driver["id"])
	var times: Array = []
	for c in p.standings():
		times.append({"id": c.driver["id"], "code": String(c.driver.get("code", "")), "team": c.team["id"], "best": c.best_lap_time})
	last_practice = {"session": session_id(), "drivers": own, "times": times}
	for did: String in p.block_log:  # o treino gasta jogos sozinho e devolve 2 no fim (regra real)
		tyre_alloc.consume_practice(did, p.block_log[did])
		tyre_alloc.return_after_practice(did)
	_store(p.standings())
	_next()


func finish_quali(q: QualiSim) -> void:
	if session_id() == "quali":  # quem disputou o Q3 devolve o macio guardado
		for car in q.cars:
			tyre_alloc.after_quali(car.driver["id"], q.eliminated_in[car] < 0 and not q.crashed.has(car))
	var order := q.standings()
	_store(order)
	var times := {}
	for car in q.cars:
		var part: int = q.eliminated_in[car] if q.eliminated_in[car] >= 0 else q.segments.size() - 1
		var t: float = q.best[car][part]
		if t < INF:
			times[car.driver["id"]] = {"time": t, "part": String(q.segments[part]["name"])}
	quali_times["sprint" if session_id() == "sprint_quali" else "race"] = times
	if session_id() == "quali" and bool(CategoryRules.of(category).get("q2_tyre_rule", false)):
		start_rule = {}
		for car in q.cars:
			if q.eliminated_in[car] < 0 and q.q2_tyre.has(car) and tyres.is_dry(String(q.q2_tyre[car])):
				start_rule[car.driver["id"]] = String(q.q2_tyre[car])
	grids["sprint" if session_id() == "sprint_quali" else "race"] = q.grid_ids()
	var rev := int(CategoryRules.of(category).get("reverse_top", 0))
	if rev > 0 and CategoryRules.is_feeder(category):  # F2/F3: a sprint larga com os N primeiros invertidos
		var g: Array = q.grid_ids()
		var top := g.slice(0, rev)
		top.reverse()
		grids["sprint"] = top + g.slice(rev)
	_next()


## Pontos da posição pela tabela do regulamento deste fim de semana.
func points_for(position: int, is_sprint_race: bool) -> int:
	var table: Array = points_sprint if is_sprint_race else points_race
	return int(table[position - 1]) if position >= 1 and position <= table.size() else 0


func finish_race(sim: RaceSim) -> void:
	strategy = {}
	sheets[session_id()] = race_sheet(sim, self)
	var order := sim.standings()
	_store(order)
	if sim.fastest_lap_car != null and sim.fastest_lap_time < INF:
		fastest_laps[session_id()] = {"id": sim.fastest_lap_car.driver["id"], "time": sim.fastest_lap_time}
	retired[session_id()] = order.filter(func(c: CarState) -> bool: return c.retired or c.disqualified).map(func(c: CarState) -> String: return c.driver["id"])
	if sim.sprint:  # depois da sprint: os jogos gastos viram usados e o de mais voltas é devolvido
		for car in sim.cars:
			tyre_alloc.after_sprint(car.driver["id"], car.stint_history())
	for i in order.size():
		var car := order[i]
		if not (car.retired or car.disqualified):
			points[car.driver["id"]] += points_for(i + 1, sim.sprint)
	_next()


## Folha do resultado de uma corrida/sprint (v51), só com dados (a tela formata): ordem final com largada, tempos,
## paradas, pneus de cada trecho, melhor volta e pontos; mais a pole e a melhor volta da prova. Serve à corrida jogada
## e à simulada, e vai no save do fim de semana.
static func race_sheet(sim: RaceSim, w: WeekendSim = null) -> Dictionary:
	var order := sim.standings()
	var key := "sprint" if sim.sprint else "race"
	var grid: Array = w.grids.get(key, []) if w != null else []
	var rows: Array = []
	for i in order.size():
		var car := order[i]
		var out := car.retired or car.disqualified
		var did := String(car.driver["id"])
		var tyres_used: Array = []
		for st: Dictionary in car.stint_history():
			if int(st.get("laps", 0)) > 0 or tyres_used.is_empty():
				tyres_used.append(String(st["compound"]))
		var pts := 0
		if not out:
			pts = w.points_for(i + 1, sim.sprint) if w != null else RaceSim.points_for(i + 1, sim.sprint)
		rows.append({"id": did, "name": String(car.driver["name"]), "code": car.code(), "team": String(car.team["id"]),
			"team_name": String(car.team["name"]), "color": String(car.team.get("color", "#888888")), "player": car.is_player or car.team["id"] == (w.player_team if w != null else ""),
			"out": out, "dsq": car.disqualified, "reason": car.retire_reason,
			"grid": grid.find(did) + 1 if grid.has(did) else 0, "time": car.finish_time,
			"gap": sim.gap_to_leader_s(car), "laps_down": sim.laps_behind_leader(car) if not out else 0,
			"penalty": car.penalty_pending_s if car.finished else 0.0, "stops": car.pit_stops,
			"best": car.best_lap_time if car.best_lap_time < INF else 0.0, "tyres": tyres_used, "pts": pts})
	var sheet := {"sprint": sim.sprint, "laps": sim.total_laps, "gp": sim.track.grand_prix, "rows": rows, "fastest": {}, "pole": {}}
	if sim.fastest_lap_car != null and sim.fastest_lap_time < INF:
		sheet["fastest"] = {"id": String(sim.fastest_lap_car.driver["id"]), "time": sim.fastest_lap_time}
	if w != null and not grid.is_empty():
		var qt: Dictionary = w.quali_times.get(key, {})
		var pid := String(grid[0])
		sheet["pole"] = {"id": pid, "time": float((qt.get(pid, {}) as Dictionary).get("time", 0.0))}
	return sheet


## Estoque de pneus de cada piloto na corrida (o que sobrou dos jogos do fim de semana; 0 volta = novo).
## Na sprint o macio guardado para o Q3 ainda não entra.
func race_tyre_stock(include_q3: bool = true) -> Dictionary:
	var out := {}
	for d: Dictionary in drivers:
		out[d["id"]] = tyre_alloc.race_stock(d["id"], include_q3)
	return out


## Pula a sessão atual simulando tudo (treinos com os programas atuais).
func simulate_current() -> void:
	var id := session_id()
	show_result_sheet = id if is_quali(id) or is_race(id) else ""
	if is_practice(id):
		var p := make_practice()
		p.run_to_end()
		finish_practice(p)
	elif is_quali(id):
		var q := make_quali(true)
		q.run_to_end()
		finish_quali(q)
	elif is_race(id):
		# simulando, a estratégia da equipe decide também pelos carros do jogador
		var sim := make_race({"radio": false, "player_team": ""})
		sim.run_to_end()
		finish_race(sim)


func _store(order: Array) -> void:
	var id := session_id()
	var ids: Array[String] = []
	var mine: Array[String] = []
	for i in order.size():
		var car: CarState = order[i]
		ids.append(car.driver["id"])
		if car.team["id"] == player_team:
			mine.append("%s %dº" % [car.code(), i + 1])
	results[id] = ids
	summaries[id] = ", ".join(mine)


func _next() -> void:
	current += 1
	session_done.emit()


# --- salvamento automático (entre as sessões) ------------------------------------------------------------

## Estado do fim de semana para o save: as opções de criação (a semente refaz clima e forma dos carros) mais o que as
## sessões já produziram. A corrida em andamento NÃO é salva (se travar, volta ao início da corrida).
func to_save() -> Dictionary:
	var setups_d := {}
	for id: String in setups:
		var s: CarSetup = setups[id]
		setups_d[id] = {"aero": s.aero, "mech": s.mech, "balance": s.balance, "race_prep": s.race_prep, "quali_prep": s.quali_prep}
	return {"circuit": _init_circuit, "options": _init_options, "state": {
		"current": current, "results": results, "summaries": summaries, "grids": grids, "points": points, "forecast": Array(forecast),
		"retired": retired, "fastest_laps": fastest_laps, "quali_times": quali_times, "start_rule": start_rule, "strategy": strategy, "programs": programs,
		"show_practice_report": show_practice_report, "last_practice": last_practice, "sheets": sheets,
		"show_result_sheet": show_result_sheet, "setups": setups_d,
		"tyre_sets": tyre_alloc.sets, "tyre_feeder": tyre_alloc.feeder, "tyre_return_after": tyre_alloc.return_after,
		"rng_state": rng.state}}


static func from_save(d: Dictionary) -> WeekendSim:
	var w := WeekendSim.new(String(d["circuit"]), (d["options"] as Dictionary).duplicate(true))
	var st: Dictionary = d["state"]
	w.current = int(st["current"])
	w.results = st["results"]
	w.summaries = st["summaries"]
	w.grids = st["grids"]
	w.points = st["points"]
	w.forecast.assign(st["forecast"])
	w.retired = st["retired"]
	w.fastest_laps = st["fastest_laps"]
	w.quali_times = st["quali_times"]
	w.start_rule = st.get("start_rule", {})
	w.strategy = st["strategy"]
	w.programs = st["programs"]
	w.show_practice_report = bool(st["show_practice_report"])
	w.last_practice = st["last_practice"]
	w.sheets = st.get("sheets", {})
	w.show_result_sheet = String(st.get("show_result_sheet", ""))
	for id: String in st["setups"]:
		var s := CarSetup.new()
		var sd: Dictionary = st["setups"][id]
		s.aero = float(sd["aero"])
		s.mech = float(sd["mech"])
		s.balance = float(sd["balance"])
		s.race_prep = float(sd["race_prep"])
		s.quali_prep = float(sd["quali_prep"])
		w.setups[id] = s
	w.tyre_alloc.sets = st["tyre_sets"]
	w.tyre_alloc.feeder = bool(st["tyre_feeder"])
	w.tyre_alloc.return_after = st["tyre_return_after"]
	w.rng.state = int(st["rng_state"])
	return w


## Pontos do fim de semana em ordem decrescente: [[id, pontos], ...].
func points_table() -> Array:
	var rows: Array = []
	for id: String in points:
		rows.append([id, points[id]])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	return rows
