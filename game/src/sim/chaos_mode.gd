class_name ChaosMode
extends RefCounted
## Corrida Caótica — "Roleta do Caos" (conceito P8; mockup v43-1/2 aprovado em 2026-11-29). Sem dependência de tela.
## Corre por cima de uma corrida normal (RaceSim, guardado em WeakRef) e é atualizada a cada quadro (update()):
##  - ROLETA: a cada `interval` voltas sorteia um evento que vale para todos. O evento é anunciado 1 volta antes
##    (next_event / next_lap) e fica ativo algumas voltas;
##  - CARTAS: o jogador começa com 3 e ganha mais a cada ultrapassagem e a cada 5 voltas (máx. 5); usa quando quiser
##    (tecla 1–5 no PC). As equipes da IA também têm cartas e usam com regras simples;
##  - VARIANTES: Caos total, Só chuva, Embaralhado e Personalizada (o jogador liga/desliga cada evento).
## A "pista invertida" fica para uma segunda versão (decisão do usuário, 2026-11-29).

signal event_announced(id: String, lap: int)
signal event_fired(id: String, text: String)
signal event_ended(id: String)
signal card_used(car: CarState, card: String, text: String)
signal card_gained(card: String)

const EVENTS := {
	"storm": {"name": "Tempestade", "icon": "storm", "laps": 3, "desc": "Chuva forte de repente: nenhum pneu é perfeito."},
	"tyre_roulette": {"name": "Roleta de pneus", "icon": "tyre", "laps": 0, "desc": "Todos recebem, à força, o mesmo composto sorteado."},
	"slipstream": {"name": "Vácuo gigante", "icon": "wind", "laps": 3, "desc": "Por 3 voltas ultrapassar fica fácil demais."},
	"pit_closed": {"name": "Pit lane fechado", "icon": "lock", "laps": 3, "desc": "Ninguém para no box por 3 voltas."},
	"shuffle": {"name": "Grid embaralhado", "icon": "swap", "laps": 0, "desc": "Uma bandeira vermelha maluca reordena quem está na mesma volta."},
	"invasion": {"name": "Invasão de pista", "icon": "leaf", "laps": 1, "desc": "Animais da região atravessam a pista: todos desaceleram."},
	"bonus_lap": {"name": "Volta bônus", "icon": "trophy", "laps": 1, "desc": "Quem liderar no fim da volta ganha 5 s de bônus no resultado."},
	"driver_swap": {"name": "Troca de pilotos", "icon": "users", "laps": 0, "desc": "Dois pilotos de equipes diferentes trocam de carro até o fim."},
}
const EVENT_ORDER := ["storm", "tyre_roulette", "slipstream", "pit_closed", "shuffle", "invasion", "bonus_lap", "driver_swap"]
const CARDS := {
	"oil": {"name": "Óleo na pista", "icon": "spin", "short": "Atrasa quem passa", "desc": "Deixa uma mancha onde seu carro está: quem passar nas próximas 2 voltas perde tempo."},
	"shield": {"name": "Escudo", "icon": "shield", "short": "Imune a um evento ruim", "desc": "Seu carro ignora o próximo evento ruim (óleo, roleta de pneus, embaralhamento)."},
	"turbo": {"name": "Turbo de bateria", "icon": "bolt", "short": "Bateria cheia e ataque", "desc": "Bateria cheia na hora e modo de ataque."},
	"fresh": {"name": "Pneu novo", "icon": "tyre", "short": "Pneu novo sem parar", "desc": "O pneu do seu carro volta a ficar novo, sem parar no box."},
}
const CARD_ORDER := ["oil", "shield", "turbo", "fresh"]
const VARIANTS := {
	"total": {"name": "Caos total", "desc": "Todos os eventos e cartas. Roleta a cada 4 voltas.", "interval": 4,
		"events": ["storm", "tyre_roulette", "slipstream", "pit_closed", "shuffle", "invasion", "driver_swap"]},
	"rain": {"name": "Só chuva", "desc": "Tempestades e pneus na roleta, a cada 3 voltas.", "interval": 3, "events": ["storm", "tyre_roulette", "pit_closed"]},
	"shuffle": {"name": "Embaralhado", "desc": "Grid embaralhado e troca de pilotos mais vezes.", "interval": 3, "events": ["shuffle", "driver_swap", "slipstream", "bonus_lap"]},
	"custom": {"name": "Personalizada", "desc": "Você liga e desliga cada evento.", "interval": 4, "events": []},
}
## Animais por país do circuito (invasão de pista); fictício e bem-humorado, sem marcas.
const ANIMALS := {"BR": "capivaras", "AU": "cangurus", "CA": "marmotas", "US": "guaxinins", "MX": "iguanas", "JP": "macacos",
	"IT": "javalis", "GB": "raposas", "MC": "gaivotas", "AE": "camelos", "SA": "camelos", "QA": "camelos", "BH": "camelos",
	"NL": "coelhos", "BE": "javalis", "AT": "vacas", "HU": "lebres", "AZ": "gatos", "SG": "lagartos", "MY": "macacos",
	"ES": "cabras", "CN": "patos"}
const MAX_HAND := 5
const START_CARDS := 3
const OIL_LOSS_S := 1.2
const BONUS_S := 5.0
const AI_CARD_CHANCE := 0.18  ## chance por volta de uma equipe da IA usar uma carta (quando faz sentido)

var _sim: WeakRef
var variant := "total"
var events: Array = []  ## eventos ligados
var interval := 4
var rng := RandomNumberGenerator.new()
var next_event := ""
var next_lap := 0  ## volta (do líder) em que o próximo evento começa
var active: Array = []  ## [{id, until_lap, ...}]
var hands: Dictionary = {}  ## id da equipe -> [cartas]
var shields: Dictionary = {}  ## índice do carro -> true
var oil: Array = []  ## [{frac, until_lap, owner}]
var player_team := ""
var log: Array = []  ## mensagens recentes (mais nova primeiro)
var _last_lap := -1
var _prev_dist: Dictionary = {}  ## índice do carro -> distância no quadro anterior (óleo)
var _saved_difficulty := -1.0
var _player_overtakes := 0


## cfg: {variant, events (para "custom"), seed}
func setup(sim: RaceSim, cfg: Dictionary) -> void:
	_sim = weakref(sim)
	variant = String(cfg.get("variant", "total"))
	var v: Dictionary = VARIANTS.get(variant, VARIANTS["total"])
	interval = int(cfg.get("interval", v["interval"]))
	events = (cfg.get("events", []) as Array).duplicate() if variant == "custom" or cfg.has("events") else (v["events"] as Array).duplicate()
	if events.is_empty():
		events = (VARIANTS["total"]["events"] as Array).duplicate()
	rng.seed = hash("chaos|%d|%s" % [int(cfg.get("seed", 1)), variant])
	player_team = String(cfg.get("player_team", ""))
	for car: CarState in sim.cars:
		var tid := String(car.team["id"])
		if hands.has(tid):
			continue
		var hand: Array = []
		for i in START_CARDS:
			hand.append(CARD_ORDER[rng.randi() % CARD_ORDER.size()])
		hands[tid] = hand
	next_lap = 2  # o primeiro evento logo no começo (anunciado na 1ª volta)
	next_event = _roll_event()
	sim.overtake.connect(_on_overtake)


func sim() -> RaceSim:
	return _sim.get_ref() as RaceSim if _sim != null else null


func _roll_event() -> String:
	return String(events[rng.randi() % events.size()]) if not events.is_empty() else ""


func is_active(id: String) -> bool:
	for a: Dictionary in active:
		if a["id"] == id:
			return true
	return false


## Chamado a cada quadro (depois de sim.advance) ou a cada passo nos testes.
func update() -> void:
	var s := sim()
	if s == null or s.is_over():
		return
	var lap := s.leader_lap()
	if lap != _last_lap:
		_last_lap = lap
		_on_new_lap(s, lap)
	_check_oil(s)


func _on_new_lap(s: RaceSim, lap: int) -> void:
	# fim dos eventos ativos
	for a: Dictionary in active.duplicate():
		if lap >= int(a["until_lap"]):
			_end_event(s, a)
			active.erase(a)
	oil = oil.filter(func(o: Dictionary) -> bool: return lap < int(o["until_lap"]))
	if lap == next_lap - 1 and next_event != "":
		event_announced.emit(next_event, next_lap)
	if lap >= next_lap and next_event != "" and lap < s.total_laps:
		_fire(s, next_event, lap)
		next_lap = lap + interval
		next_event = _roll_event() if next_lap < s.total_laps else ""
	if lap > 0 and lap % 5 == 0:  # a cada 5 voltas, uma carta para todos
		for tid: String in hands:
			_give(tid, CARD_ORDER[rng.randi() % CARD_ORDER.size()])
	_ai_cards(s)


func _fire(s: RaceSim, id: String, lap: int) -> void:
	var laps := int(EVENTS[id]["laps"])
	var text := String(EVENTS[id]["name"])
	for a: Dictionary in active:  # o mesmo evento ainda ativo: só estende (não reaplica — o vácuo perderia o valor original)
		if a["id"] == id:
			a["until_lap"] = lap + maxi(laps, 1)
			text = "%s continua por mais %d volta%s." % [text, maxi(laps, 1), "" if maxi(laps, 1) == 1 else "s"]
			_log(text)
			event_fired.emit(id, text)
			return
	match id:
		"storm":
			s.weather.segments.append({"start_s": s.time_s, "end_s": s.time_s + s.track.base_lap_time_s * laps, "intensity": 0.85})
			text = "Tempestade! Chuva forte por %d voltas." % laps
		"tyre_roulette":
			var dry: Array = s.tyres.dry_compounds()
			var c: String = dry[rng.randi() % dry.size()]
			for car: CarState in s.cars:
				if car.finished or car.retired or car.in_pit or _shielded(car):
					continue
				car.tyre = c
				car.tyre_wear = 0.0
				car.tyre_laps = 0
				if not car.compounds_used.has(c):
					car.compounds_used.append(c)
			text = "Roleta de pneus: todos de %s!" % {"soft": "macio", "medium": "médio", "hard": "duro"}.get(c, c)
		"slipstream":
			_saved_difficulty = s.track.overtaking_difficulty
			s.track.overtaking_difficulty = 0.0
			text = "Vácuo gigante: ultrapassar fica fácil por %d voltas." % laps
		"pit_closed":
			s.pit_closed = true
			text = "Pit lane fechado por %d voltas!" % laps
		"shuffle":
			_shuffle(s)
			text = "Bandeira vermelha maluca: as posições foram embaralhadas!"
		"invasion":
			var animal: String = ANIMALS.get(s.track.country_code, "cachorros")
			s.control.deploy_vsc("Invasão de pista: %s atravessando!" % animal)
			text = "Invasão de pista: %s na pista! Todos desaceleram." % animal
		"bonus_lap":
			text = "Volta bônus: quem liderar no fim da volta ganha %d s." % int(BONUS_S)
		"driver_swap":
			text = _swap_drivers(s)
	if laps > 0 or id == "bonus_lap":
		active.append({"id": id, "until_lap": lap + maxi(laps, 1)})
	_log(text)
	event_fired.emit(id, text)


func _end_event(s: RaceSim, a: Dictionary) -> void:
	match String(a["id"]):
		"slipstream":
			if _saved_difficulty >= 0.0:
				s.track.overtaking_difficulty = _saved_difficulty
		"pit_closed":
			s.pit_closed = false
			_log("Pit lane reaberto.")
		"bonus_lap":
			var lead: CarState = s.standings()[0] if not s.standings().is_empty() else null
			if lead != null:
				lead.chaos_bonus_s += BONUS_S
				_log("%s leva a volta bônus (−%d s no resultado)." % [lead.display_name(), int(BONUS_S)])
	event_ended.emit(String(a["id"]))


## Embaralha quem está na mesma volta do líder (troca as distâncias entre eles: as voltas continuam certas).
func _shuffle(s: RaceSim) -> void:
	var lead_laps := -1
	for car: CarState in s.standings():
		if not car.retired and not car.finished:
			lead_laps = car.laps_done
			break
	var group: Array = s.cars.filter(func(c: CarState) -> bool: return not c.retired and not c.finished and not c.in_pit and c.laps_done == lead_laps and not _shielded(c))
	var dists: Array = group.map(func(c: CarState) -> float: return c.distance)
	for i in range(group.size() - 1, 0, -1):
		var j := rng.randi() % (i + 1)
		var t: float = dists[i]
		dists[i] = dists[j]
		dists[j] = t
	for i in group.size():
		(group[i] as CarState).distance = float(dists[i])
		_prev_dist[(group[i] as CarState).index] = float(dists[i])


func _swap_drivers(s: RaceSim) -> String:
	var pool: Array = s.cars.filter(func(c: CarState) -> bool: return not c.retired and not c.finished and not c.is_player)
	if pool.size() < 2:
		return "Troca de pilotos cancelada."
	var a: CarState = pool[rng.randi() % pool.size()]
	var others: Array = pool.filter(func(c: CarState) -> bool: return String(c.team["id"]) != String(a.team["id"]))
	if others.is_empty():
		return "Troca de pilotos cancelada."
	var b: CarState = others[rng.randi() % others.size()]
	var d := a.driver
	a.driver = b.driver
	b.driver = d
	return "Troca de pilotos: %s e %s trocam de carro!" % [a.display_name(), b.display_name()]


func _shielded(car: CarState) -> bool:
	if shields.has(car.index):
		shields.erase(car.index)
		_log("%s usa o escudo." % car.display_name())
		return true
	return false


# --- cartas ---------------------------------------------------------------------------------------

func hand(team_id: String) -> Array:
	return hands.get(team_id, [])


func _give(team_id: String, card: String) -> void:
	var h: Array = hands.get(team_id, [])
	if h.size() < MAX_HAND:
		h.append(card)
		hands[team_id] = h
		if team_id == player_team:
			card_gained.emit(card)


func _on_overtake(attacker: CarState, _defender: CarState, _zone: String) -> void:
	if attacker.is_player:
		_player_overtakes += 1
		_give(String(attacker.team["id"]), CARD_ORDER[rng.randi() % CARD_ORDER.size()])


## Carro do jogador que recebe a carta: o mais bem colocado da equipe que ainda corre.
func player_car() -> CarState:
	var s := sim()
	if s == null:
		return null
	for car: CarState in s.standings():
		if String(car.team["id"]) == player_team and not car.retired and not car.finished:
			return car
	return null


## Usa a carta i da mão da equipe (jogador: car = null → carro mais bem colocado). Devolve o texto ou "".
func use_card(team_id: String, i: int, car: CarState = null) -> String:
	var s := sim()
	var h: Array = hands.get(team_id, [])
	if s == null or i < 0 or i >= h.size():
		return ""
	if car == null:
		car = player_car() if team_id == player_team else null
	if car == null:
		return ""
	var card := String(h[i])
	h.remove_at(i)
	var text := ""
	match card:
		"oil":
			oil.append({"frac": fposmod(car.distance, s.track.length_m) / s.track.length_m, "until_lap": s.leader_lap() + 2, "owner": car.index})
			text = "%s deixa óleo na pista!" % car.display_name()
		"shield":
			shields[car.index] = true
			text = "%s está com escudo." % car.display_name()
		"turbo":
			car.battery = 1.0
			car.energy_mode = CarState.EnergyMode.DEPLOY
			text = "%s: turbo de bateria!" % car.display_name()
		"fresh":
			car.tyre_wear = 0.0
			car.tyre_laps = 0
			text = "%s ganha pneu novo!" % car.display_name()
	_log(text)
	card_used.emit(car, card, text)
	return text


## Óleo: quem cruza a mancha (menos o dono e quem tem escudo) perde tempo uma vez.
func _check_oil(s: RaceSim) -> void:
	if oil.is_empty():
		for car: CarState in s.cars:
			_prev_dist[car.index] = car.distance
		return
	for car: CarState in s.cars:
		var prev := float(_prev_dist.get(car.index, car.distance))
		_prev_dist[car.index] = car.distance
		if car.retired or car.finished or car.in_pit or car.distance <= prev:
			continue
		for o: Dictionary in oil:
			if int(o["owner"]) == car.index or (o.get("hit", {}) as Dictionary).has(car.index):
				continue
			var mark := float(o["frac"]) * s.track.length_m
			var a := fposmod(prev, s.track.length_m)
			var b := fposmod(car.distance, s.track.length_m)
			var crossed := (a <= mark and mark < b) or (b < a and (mark >= a or mark < b))
			if not crossed:
				continue
			var hit: Dictionary = o.get("hit", {})
			hit[car.index] = true
			o["hit"] = hit
			if _shielded(car):
				continue
			var speed := s.track.length_m / maxf(s.track.base_lap_time_s, 1.0)
			car.distance -= speed * OIL_LOSS_S
			_prev_dist[car.index] = car.distance


## IA: cada equipe usa uma carta de vez em quando, quando faz sentido.
func _ai_cards(s: RaceSim) -> void:
	for tid: String in hands:
		if tid == player_team:
			continue
		var h: Array = hands[tid]
		if h.is_empty() or rng.randf() > AI_CARD_CHANCE:
			continue
		var car: CarState = null
		for c: CarState in s.standings():
			if String(c.team["id"]) == tid and not c.retired and not c.finished and not c.in_pit:
				car = c
				break
		if car == null:
			continue
		var pick := -1
		for i in h.size():
			var c := String(h[i])
			if (c == "fresh" and car.tyre_wear > 0.55) or (c == "turbo" and car.gap_ahead_s >= 0.0 and car.gap_ahead_s < 1.5) \
					or (c == "oil" and s.standings().find(car) < 10) or c == "shield":
				pick = i
				break
		if pick >= 0:
			use_card(tid, pick, car)


func _log(text: String) -> void:
	log.push_front(text)
	while log.size() > 8:
		log.pop_back()
