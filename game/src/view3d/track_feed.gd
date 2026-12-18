class_name TrackFeed
extends RefCounted
## Adaptador entre uma simulação e a pista 3D: a vista só pergunta "quais carros, onde estão, qual o
## clima" e não precisa saber se é a corrida (RaceSim) ou a classificação (QualiSim).

var track: TrackModel
var cars: Array[CarState]
var weather: WeatherModel
var _race: RaceSim
var _quali: QualiSim


static func of_race(sim: RaceSim) -> TrackFeed:
	var f := TrackFeed.new()
	f._race = sim
	f.track = sim.track
	f.cars = sim.cars
	f.weather = sim.weather
	return f


static func of_quali(q: QualiSim) -> TrackFeed:
	var f := TrackFeed.new()
	f._quali = q
	f.track = q.track
	f.cars = q.cars
	f.weather = q.weather
	return f


func standings() -> Array[CarState]:
	return _race.standings() if _race != null else _quali.standings()


## Distância (m) em que o carro deve ser desenhado; na corrida pode ser negativa (grid).
func render_distance(car: CarState) -> float:
	return _race.render_distance(car) if _race != null else _quali.render_distance(car)


func marker_visible(car: CarState) -> bool:
	return not car.retired if _race != null else _quali.marker_visible(car)


func safety_car_ending() -> bool:
	return _race != null and _race.control.flag == RaceControl.Flag.SC and _race.control.neutralization_ending()


func sim_time() -> float:
	return _race.time_s if _race != null else 0.0


func safety_car_out() -> bool:
	return _race != null and _race.control.flag == RaceControl.Flag.SC and not _race.control.restart_lap  # 1986: sem SC


## Segunda informação da etiqueta do piloto na pista (v46): na corrida, BOX, LÍDER ou a distância para o carro da
## frente ("+1,2"); na classificação, vazio (só posição e nome).
func tag_line(car: CarState) -> String:
	if _race == null or _race.time_s <= 0.0:
		return ""  # classificação ou grid antes das luzes: só posição e nome
	if car.retired:
		return "FORA"
	if car.in_pit:
		return "BOX"
	if _race.standings()[0] == car:
		return "LÍDER"
	var g := _race.gap_to_car_ahead_s(car)
	if g < 0.0:
		g = _race.gap_to_leader_s(car)
	return ("+%.1f" % g).replace(".", ",")


## Posição atual (1 = primeiro).
func position_of(car: CarState) -> int:
	return standings().find(car) + 1
