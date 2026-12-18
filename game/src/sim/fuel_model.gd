class_name FuelModel
extends RefCounted
## Combustível da F1 1986 (decisão de 2026-12-18): tanque limitado (195 L), sem reabastecimento. Sem tela.
##
## O combustível é medido em "voltas": 1,0 = o que um motor de referência gasta numa volta no ritmo normal. O tanque
## cheio dá `tank_laps` × voltas da corrida (CategoryRules "fuel"), então andar sempre forte não chega ao fim.
## Ritmo mais forte = mais pressão do turbo = mais consumo (e mais quebra, RaceControl). Bandeira e chuva gastam menos.
## Cada motor tem o seu consumo (`fuel_eff` da equipe: TAG-Porsche econômico, BMW e Renault gastões). Se o tanque
## seca, o carro para (pane seca). A IA e o piloto do jogador usam a mesma conta (`manage`); o jogador recebe a
## pergunta no rádio quando o computador de bordo diz que não chega (RadioSystem).

const SAFE_MARGIN := 0.25  ## voltas de sobra que o piloto quer ver no computador (IA e "automático")
const SAVE_MARGIN := 0.6  ## "Conservador até o fim": sobra maior
const GAMBLE_MARGIN := 0.4  ## a IA que mais aposta aceita até 0,15 volta a menos no computador
const DRIVER_K := 0.0015  ## cada ponto de consistência abaixo de 80 gasta 0,15% a mais (pé mais pesado)


static func enabled(cat: String) -> bool:
	return CategoryRules.of(cat).has("fuel")


static func cfg(cat: String) -> Dictionary:
	return CategoryRules.of(cat).get("fuel", {})


## Tanque cheio, em voltas de referência.
static func tank(sim: RaceSim) -> float:
	return sim.total_laps * float(cfg(sim.category).get("tank_laps", 1.03))


## Consumo por volta deste carro num ritmo (−1 = o atual), com a pista e a bandeira de agora.
static func burn_per_lap(sim: RaceSim, car: CarState, pace: int = -1) -> float:
	var c := cfg(sim.category)
	var mode: int = car.pace_mode if pace < 0 else pace
	var b := float((c.get("pace", {}) as Dictionary).get(str(mode), 1.0))
	b *= float(car.team.get("fuel_eff", 1.0))
	b *= clampf(1.0 + (80.0 - DriverStats.attr(car.driver, "consistency")) * DRIVER_K, 0.96, 1.05)
	b *= lerpf(1.0, float(c.get("wet", 0.86)), clampf(sim.weather.wetness, 0.0, 1.0))
	if sim.control.is_neutralized() or sim.control.flag == RaceControl.Flag.RED:
		b *= float(c.get("neutral", 0.55))
	return b


## Voltas que o tanque ainda dá neste ritmo (o número do computador de bordo).
static func laps_on_tank(sim: RaceSim, car: CarState, pace: int = -1) -> float:
	return car.fuel / maxf(burn_per_lap(sim, car, pace), 0.01)


## Voltas (com fração) que faltam para a bandeirada deste carro.
static func laps_to_go(sim: RaceSim, car: CarState) -> float:
	return maxf(0.0, sim.total_laps - car.distance / sim.track.length_m)


## Sobra (voltas) no fim da corrida mantendo este ritmo; negativo = pane seca antes da bandeirada.
static func margin(sim: RaceSim, car: CarState, pace: int = -1) -> float:
	return laps_on_tank(sim, car, pace) - laps_to_go(sim, car)


## O computador diz que não chega no ritmo normal (gatilho da pergunta no rádio).
static func short(sim: RaceSim, car: CarState) -> bool:
	return margin(sim, car, CarState.PaceMode.NORMAL) < 0.0


## Gasta o combustível do trecho andado; tanque seco = pane seca.
static func burn(sim: RaceSim, car: CarState, lap_part: float) -> void:
	if car.retired or car.finished:
		return
	car.fuel -= burn_per_lap(sim, car) * lap_part
	if car.fuel <= 0.0:
		car.fuel = 0.0
		sim.retire_car(car, "pane seca")
		sim.incident.emit(car, "fuel_out", "%s fica sem combustível e para na pista!" % car.display_name())


## Depois da missão: o piloto alivia o turbo quando o computador diz que não chega. "push" (jogador mandou seguir
## atacando) ignora a conta; "save" quer mais sobra. Só desce o ritmo, nunca sobe (quem sobe é a missão).
static func manage(sim: RaceSim, car: CarState) -> void:
	if car.fuel_policy == "push" or (car.is_player and car.fuel_policy == "" and sim.radio.enabled):
		return  # jogador ainda não respondeu: o rádio pergunta antes de o piloto mudar o ritmo
	var want := SAVE_MARGIN if car.fuel_policy == "save" else SAFE_MARGIN
	if not car.is_player:  # a IA que aposta aceita menos sobra (às vezes seca na última volta, como em 1986)
		want -= GAMBLE_MARGIN * car.ai_gamble
	while car.pace_mode > CarState.PaceMode.CONSERVE and margin(sim, car) < want:
		car.pace_mode = (car.pace_mode - 1) as CarState.PaceMode
