class_name CarState
extends RefCounted
## Estado de um carro durante a corrida. Só dados: quem decide e movimenta é a RaceSim.

enum PaceMode { CONSERVE, NORMAL, ATTACK }
enum EnergyMode { HARVEST, BALANCED, DEPLOY }
enum TeamOrder { FREE, NO_ATTACK, NO_DEFEND }  ## briga liberada · não atacar o companheiro · não defender do companheiro (2026-11-10)

var index := 0
var driver: Dictionary = {}
var team: Dictionary = {}
var is_player := false
var grid_position := 0
var ai_order_retry_lap := -1  ## IA: piloto recusou a ordem de equipe; só pede de novo a partir desta volta
var approach := 0  ## abordagem na direção (2026-11-12): −1 sem riscos, 0 normal, +1 agressivo
var start_gain := 0.0  ## fator de largada sorteado (StartModel): + largada boa, − largada ruim
var start_kind := ""  ## "great", "bad" ou "" (largada normal)

# posição na corrida
var distance := 0.0  ## metros percorridos desde a linha (negativo no grid de largada)
var speed := 0.0  ## m/s no passo atual
var gap_ahead_s := -1.0  ## segundos até o carro à frente na mesma faixa (-1 = ninguém)
var laps_done := 0
var lap_start_time := 0.0
var last_lap_time := 0.0
var best_lap_time := INF
var lap_times := PackedFloat32Array()  ## histórico de tempos de volta (menu DADOS)
var lap_positions := PackedInt32Array()  ## posição ao fim de cada volta (menu DADOS: gráfico de posições)
var lap_gaps := PackedFloat32Array()  ## distância para o líder (s) ao fim de cada volta (gráfico de distância)
var passes_made := 0  ## ultrapassagens feitas na corrida
var passes_lost := 0  ## ultrapassagens sofridas
var lap_noise := 0.0  ## variação aleatória do ritmo nesta volta
var setup_penalty_s := 0.0  ## tempo perdido por volta pelo acerto (CarSetup)
var wear_factor := 1.0  ## multiplicador de desgaste (simulação de corrida nos treinos)

# pneus e energia
var tyre := "medium"
var tyre_wear := 0.0  ## 0 = novo, 1 = totalmente gasto
var tyre_laps := 0
var compounds_used: Array[String] = []
var battery := 0.8  ## carga da bateria (0..1)
var kers := 1.0  ## 2012: carga do KERS nesta volta (0..1; enche na linha de chegada)
var kers_on := false  ## 2012: usando o KERS agora
var kers_plan := "exits"  ## 2012: como o piloto gasta o KERS — defend | exits | attack | max (vem do Ritmo)
var fuel := 0.0  ## 1986: combustível no tanque, em voltas de referência (FuelModel; 0 sem regra de tanque)
var fuel_policy := ""  ## 1986: resposta do rádio sobre o consumo — "" automático, "save" conservador, "push" seguir atacando
var fuel_asked := false  ## 1986: o rádio já perguntou sobre o consumo
var boost_lap := -1  ## última volta em que usou o modo de ultrapassagem (no máximo uma vez por volta)

# ordens (definidas pelo jogador nos carros dele; pela IA nos demais)
var pace_mode := PaceMode.NORMAL
var energy_mode := EnergyMode.BALANCED

# pit stop
var pit_requested := false
var pit_compound := "hard"
var in_pit := false
var pit_speed := 0.0
var pit_service_done := false
var pit_stationary_s := 2.4
var wear_learned := false  ## a equipe já viu o desgaste real do pneu nesta corrida (RaceMeta: plano às cegas até lá)
var pit_error_text := ""  ## erro de pit da IA a anunciar quando o carro para no box
var pit_stops := 0
var ai_pit_wear := 0.7  ## desgaste em que a IA decide parar (varia por carro)
var ai_plan: Array[int] = []  ## voltas planejadas das próximas paradas (IA; refeito depois de cada parada fora do plano)
var ai_plan_stops := -1  ## pit_stops quando o plano foi feito (muda → refaz o plano)
var threat_idx := -1  ## índice do carro logo atrás a menos de 2,5 s (ameaça de undercut)
var last_threat_idx := -1  ## último carro que ameaçava (para saber se ele parou)
var last_pit_lap := -1  ## volta em que fez a última parada
var stuck_laps := 0  ## voltas seguidas colado no carro da frente sem passar
var ai_gamble := 0.0  ## 0..1: quanto a equipe aposta (estratégia alternativa, ficar fora no safety car)
var ai_style := ""  ## plano da IA: "padrao" (mínimo de paradas), "menos" (estica o pneu), "mais" (uma parada a mais)
var ai_compounds: Array[String] = []  ## compostos planejados para os próximos stints (IA)
var player_plan: Dictionary = {}  ## estratégia do jogador (RaceStrategy): só avisa na volta planejada
var plan_notified: Array = []  ## voltas de parada do plano já avisadas
var mission_base: Dictionary = {}  ## missão do stint (Missions; decisões de 2026-11-09)
var mission_short: Dictionary = {}  ## missão curta com fim automático (volta à base)
var manual_modes := false  ## ritmo/bateria postos à mão (testes/desenvolvimento): o piloto não decide sozinho
var stints: Array = []  ## stints já encerrados: [{compound, laps}] (devolução de pneus depois da sprint)
var plan: Dictionary = {}  ## plano da parada (PitStop.make_plan); vazio = parada padrão
var tyre_stock: Dictionary = {}  ## composto -> {"new": n, "used": n}; vazio = estoque ilimitado (IA)
var box_hold_s := 0.0  ## tempo que ainda fica parado no box
var box_wait_s := 0.0  ## parte desse tempo que é fila (box ocupado pelo companheiro)
var box_tapped := false  ## o jogador já tocou no mini-jogo desta parada
var pit_defer_laps := -1  ## volta (voltas completas) em que o pedido de box volta a valer; -1 = sem adiamento

# ordens de equipe e rádio
var team_order := TeamOrder.FREE
var let_by_cooldown_lap := -1  ## não defender: só abre de novo depois desta volta (evita troca sem fim)
# ultrapassagem em andamento (RaceSim._start_pass): o atacante passa pelo lado em ~2,5 s, sem teletransporte
var pass_idx := -1  ## índice do carro que está passando agora; -1 = nenhum
var pass_elapsed := 0.0  ## segundos desde o início da ultrapassagem
var pass_zone := ""  ## zona onde começou ("" = abertura de ordem de equipe: não conta nem avisa)
var pass_slow_s := 0.0  ## tempo que o carro passado ainda perde (tira o pé um pouco durante a manobra)
var defend_hard := false  ## resposta "defender forte" no rádio: mais difícil passar, mais risco
var confidence := 0  ## +1 confiante / -1 irritado (efeito no ritmo por algumas voltas)
var confidence_until_lap := 0

# incidentes, danos e punições
var stall_s := 0.0  ## rodou/saiu da pista: parado ou fora do traçado por alguns segundos
## Danos por peça (0..1). Só a asa dianteira se troca no box; as outras ficam até o fim da prova (pedido de 2026-11-10).
var damage_wing := 0.0  ## asa dianteira (reparável no box)
var damage_rear := 0.0  ## asa traseira
var damage_floor := 0.0  ## assoalho
var damage_susp := 0.0  ## suspensão
var damage_pu := 0.0  ## motor/câmbio (dano de batida; as quebras parciais entram em `power_loss_s`)
var punctured := false  ## pneu estourado: volta lenta até o box (troca obrigatória); anda fora do traçado e não segura ninguém
var power_loss_s := 0.0  ## quebra parcial: segundos por volta perdidos até o fim da corrida
var repair_wing := false  ## trocar a asa na próxima parada
var penalty_pending_s := 0.0  ## punição de tempo ainda não cumprida
var chaos_bonus_s := 0.0  ## Corrida Caótica: bônus de tempo (volta bônus), descontado na classificação final
var investigation: Dictionary = {}  ## {until_s, secs, reason, guilty}; vazio = sem investigação
var penalties_total_s := 0.0
var drive_through := false
var license_points := 0
var grid_penalty := 0  ## posições perdidas no grid (motor/câmbio além do limite)
var retired := false
var retire_reason := ""

# final
var finished := false
var finish_time := 0.0
var disqualified := false


## Tempo que vale para a classificação: chegada + punições não cumpridas.
func classified_time() -> float:
	return finish_time + penalty_pending_s - chaos_bonus_s


## Fora da disputa por posição neste momento (no box ou fora do traçado).
func lane() -> int:
	if in_pit:
		return 1
	if stall_s > 0.0:
		return 2
	return 0


const PARTS := ["front_wing", "rear_wing", "floor", "susp", "pu"]


func damage_of(part: String) -> float:
	match part:
		"front_wing": return damage_wing
		"rear_wing": return damage_rear
		"floor": return damage_floor
		"susp": return damage_susp
		"pu": return damage_pu
	return 0.0


func add_damage(part: String, amount: float) -> void:
	var v := clampf(damage_of(part) + amount, 0.0, 1.0)
	match part:
		"front_wing": damage_wing = v
		"rear_wing": damage_rear = v
		"floor": damage_floor = v
		"susp": damage_susp = v
		"pu": damage_pu = v


## Estado da peça para a tela: 0 = ok, 1 = desgaste leve, 2 = danificada (ou com mau funcionamento).
func part_state(part: String) -> int:
	if part == "pu" and power_loss_s > 0.0:
		return 2
	var d := damage_of(part)
	return 0 if d < 0.05 else (1 if d < 0.4 else 2)


## Segundos por volta perdidos por todos os danos (e pela quebra parcial).
func damage_loss_s() -> float:
	var t := power_loss_s
	for p: String in PARTS:
		t += damage_of(p) * float(RaceControl.PART_PENALTY_S[p])
	return t


## Soma dos danos que não se consertam (sobe a chance de quebra mais tarde).
func permanent_damage() -> float:
	return damage_rear + damage_floor + damage_susp + damage_pu


func code() -> String:
	return driver["code"]


func display_name() -> String:
	return driver["name"]


func team_color() -> Color:
	return Color(team["color"])


func team_color2() -> Color:
	return Color(team["color2"])


## Stints da prova até agora, incluindo o atual.
func stint_history() -> Array:
	var out := stints.duplicate()
	out.append({"compound": tyre, "laps": tyre_laps})
	return out
