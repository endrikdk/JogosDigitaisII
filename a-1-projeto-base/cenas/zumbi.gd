extends CharacterBody2D

## Maquina de estados do zumbi.
##
## Tem o mesmo formato da do jogador -- enum, variavel `estado`, `match` e as
## funcoes `go_to_` / `estado_`. A unica diferenca e quem decide a troca: no
## jogador e o `Input`; aqui e a distancia ate o alvo.

enum Estado { PARADO, PERSEGUINDO, ATACANDO, FERIDO, MORTO }

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var area_ataque: Area2D = $AreaAtaque
@export var quadro_do_golpe: int = 3

@export var tempo_entre_ataques: float = 1.2
@export var vida_maxima: int = 3
@export var velocidade: float = 40.0
@export var dano: int = 1
@export var distancia_de_ataque: float = 60.0
@export var distancia_de_visao: float = 130.0
@export var animacao_de_andar: String = "walk"
@export var duracao_ferido: float = 0.25

var vida: int
var tempo_do_ataque: float = 0.0
var golpe_aplicado: bool = false
var tempo_no_ferido: float = 0.0
var estado: Estado


func _ready() -> void:
	vida = vida_maxima
	go_to_parado()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	match estado:
		Estado.PARADO:
			estado_parado()
		Estado.PERSEGUINDO:
			estado_perseguindo()
		Estado.ATACANDO:
			estado_atacando()
		Estado.FERIDO:
			estado_ferido()
		Estado.MORTO:
			pass

	move_and_slide()

# --- achar o alvo ------------------------------------------------------------

func alvo() -> Node2D:
	return get_tree().get_first_node_in_group("jogador")

# --- parado ------------------------------------------------------------------

func go_to_parado() -> void:
	estado = Estado.PARADO
	anim.play("idle")
	velocity.x = 0


func estado_parado() -> void:
	var p := alvo()
	if p == null:
		return

	if global_position.distance_to(p.global_position) <= distancia_de_visao:
		go_to_perseguindo()
		return

# --- perseguindo -------------------------------------------------------------

func go_to_perseguindo() -> void:
	estado = Estado.PERSEGUINDO
	anim.play(animacao_de_andar)

func estado_perseguindo() -> void:
	var p := alvo()
	if p == null:
		go_to_parado()
		return

	var distancia := global_position.distance_to(p.global_position)

	if distancia > distancia_de_visao:
		go_to_parado()
		return

	if distancia <= distancia_de_ataque:
		go_to_atacando()
		return

	var lado := signf(p.global_position.x - global_position.x)
	velocity.x = lado * velocidade
	anim.flip_h = lado < 0
	area_ataque.position.x = abs(area_ataque.position.x) * lado


# --- atacando -----------------------------------------------------

func go_to_atacando() -> void:
	estado = Estado.ATACANDO
	anim.play("attack")
	velocity.x = 0
	tempo_do_ataque = 0.0
	area_ataque.monitoring = true
	golpe_aplicado = false


func estado_atacando() -> void:
	tempo_do_ataque += get_physics_process_delta_time()

	if not golpe_aplicado and anim.frame >= quadro_do_golpe:
		golpe_aplicado = true
		for corpo in area_ataque.get_overlapping_bodies():
			if corpo != self and corpo.is_in_group("jogador") and corpo.has_method("levar_dano"):
				corpo.levar_dano(dano)

	if tempo_do_ataque >= tempo_entre_ataques:
		area_ataque.monitoring = false

		var p := alvo()
		if p != null and global_position.distance_to(p.global_position) <= distancia_de_ataque:
			go_to_atacando()
		else:
			go_to_perseguindo()
		return


# --- ferido ------------------------------------------------------------------

func go_to_ferido() -> void:
	estado = Estado.FERIDO
	anim.play("hurt")
	velocity.x = 0
	tempo_no_ferido = 0.0
	# Se ele apanhar no meio do proprio golpe, o estado_atacando() nunca chega
	# na linha que desliga a area -- ela ficaria ligada esperando um ataque
	# que ja foi interrompido.
	area_ataque.monitoring = false


func estado_ferido() -> void:
	tempo_no_ferido += get_physics_process_delta_time()

	if tempo_no_ferido >= duracao_ferido:
		go_to_perseguindo()
		return


# --- morto -------------------------------------------------------------------

func go_to_morto() -> void:
	estado = Estado.MORTO
	anim.play("death")
	velocity.x = 0
	area_ataque.monitoring = false
	# Desligar um colisor no meio do calculo de fisica trava a Godot com
	# "Can't change this state while flushing queries". O set_deferred adia a
	# mudanca para depois do quadro.
	$CollisionShape2D.set_deferred("disabled", true)
	# Parece redundante -- o estado MORTO nao faz nada no match -- mas nao e.
	# Desligar o colisor faz is_on_floor() virar falso, e o comeco do
	# _physics_process nao olha o estado: a gravidade voltaria a somar e o
	# corpo afundaria no chao durante a animacao de morte.
	set_physics_process(false)
	# Sinal de animacao nao depende de fisica, entao o await continua valendo.
	# Sem ele o zumbi sumiria no primeiro quadro e ninguem veria que morreu.
	await anim.animation_finished
	queue_free()


# --- vida e dano -------------------------------------------------------------

func levar_dano(quantidade: int) -> void:
	if estado == Estado.MORTO or estado == Estado.FERIDO:
		return

	vida -= quantidade

	if vida <= 0:
		go_to_morto()
		return

	go_to_ferido()
