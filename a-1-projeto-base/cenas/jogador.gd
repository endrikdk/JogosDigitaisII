extends CharacterBody2D

## Maquina de estados do personagem.
##
## Cada estado tem duas funcoes:
##
## * `go_to_<estado>()` roda uma vez, no instante da troca. E o unico lugar do
##   arquivo que atribui `estado`, e e onde ficam as coisas que acontecem "na
##   virada": trocar a animacao, zerar contadores, parar o movimento.
## * `estado_<estado>()` roda a cada quadro enquanto o estado durar. Le a
##   entrada, move, e decide se e hora de trocar.
##
## Toda chamada de `go_to_` dentro de um `estado_` e seguida de `return`. Sem
## isso o resto da funcao continuaria rodando ja com o estado novo no lugar, e
## um quadro so acabaria executando as regras de dois estados diferentes.

enum Estado { PARADO, ANDANDO, PULANDO, FERIDO, ATACANDO }

const SPEED := 200.0
const JUMP_VELOCITY := -300.0

## Pulos que cabem numa ida ao ar: o do chao mais um no ar.
const PULOS_MAX := 2

## Quanto tempo o personagem fica travado depois de levar um golpe.
@export var duracao_ferido: float = 0.4

## Quanto ja passou desde que entrou no estado.
var tempo_no_ferido: float = 0.0

@export var vida_maxima: int = 5
var vida: int

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var estado: Estado = Estado.PARADO

## Quantos pulos ja foram gastos desde a ultima vez que encostou no chao.
var pulos_usados := 0

@onready var area_golpe: Area2D = $AreaGolpe

@export var dano_do_golpe: int = 2
@export var quadro_do_golpe: int = 6
var golpe_aplicado: bool = false

func _ready() -> void:
	vida = vida_maxima
	go_to_parado()


func _physics_process(delta: float) -> void:
	# Gravidade e contador ficam fora do match porque valem para todos os
	# estados: nenhum deles quer cair de um jeito diferente.
	if is_on_floor():
		pulos_usados = 0
	else:
		velocity += get_gravity() * delta

	match estado:
		Estado.PARADO:
			estado_parado()
		Estado.ANDANDO:
			estado_andando()
		Estado.PULANDO:
			estado_pulando()
		Estado.FERIDO:
			estado_ferido()
		Estado.ATACANDO:
			estado_atacando()

	move_and_slide()


# --- parado ------------------------------------------------------------------

func go_to_parado() -> void:
	estado = Estado.PARADO
	anim.play("idle")
	anim.modulate = Color(1, 1, 1)


func estado_parado() -> void:
	mover(0.0)

	if not is_on_floor():
		pulos_usados = 1
		go_to_pulando()
		return

	if Input.is_action_just_pressed("jump"):
		pular()
		go_to_pulando()
		return

	if Input.get_axis("left", "right") != 0.0:
		go_to_andando()
		return
		
	if Input.is_action_just_pressed("attack"):
		go_to_atacando()
		return


# --- andando -----------------------------------------------------------------

func go_to_andando() -> void:
	estado = Estado.ANDANDO
	anim.play("walk")


func estado_andando() -> void:
	var direcao := Input.get_axis("left", "right")
	mover(direcao)

	if not is_on_floor():
		pulos_usados = 1
		go_to_pulando()
		return

	if Input.is_action_just_pressed("jump"):
		pular()
		go_to_pulando()
		return

	if direcao == 0.0:
		go_to_parado()
		return
		
	if Input.is_action_just_pressed("attack"):
		go_to_atacando()
		return


# --- pulando -----------------------------------------------------------------

func go_to_pulando() -> void:
	estado = Estado.PULANDO
	anim.play("jump")


func estado_pulando() -> void:
	var direcao := Input.get_axis("left", "right")
	mover(direcao)

	# A aterrissagem vem antes do pulo duplo de proposito: no quadro em que
	# encosta no chao o contador ja zerou, e testar o pulo primeiro gastaria um
	# pulo de ar em cima de um personagem que esta pisando no chao.
	if is_on_floor():
		if direcao != 0.0:
			go_to_andando()
			return
		go_to_parado()
		return

	if Input.is_action_just_pressed("jump") and pulos_usados < PULOS_MAX:
		pular()

# --- ferido ------------------------------------------------------------------

func go_to_ferido() -> void:
	estado = Estado.FERIDO
	anim.play("hurt")
	tempo_no_ferido = 0.0
	velocity.x = 0
	anim.modulate = Color(1, 0.4, 0.4)
	area_golpe.monitoring = false


func estado_ferido() -> void:
	tempo_no_ferido += get_physics_process_delta_time()

	if tempo_no_ferido >= duracao_ferido:
		go_to_parado()
		return

# --- pecas usadas por mais de um estado --------------------------------------

func mover(direcao: float) -> void:
	if direcao != 0.0:
		velocity.x = direcao * SPEED
		anim.flip_h = direcao < 0.0
		area_golpe.position.x = abs(area_golpe.position.x) * signf(direcao)
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)


func pular() -> void:
	velocity.y = JUMP_VELOCITY
	pulos_usados += 1

# --- vida e dano -------------------------------------------------------------

func levar_dano(quantidade: int) -> void:
	if estado == Estado.FERIDO:
		return

	vida -= quantidade
	print("vida: ", vida)

	if vida <= 0:
		morrer()
		return

	go_to_ferido()

func morrer() -> void:
	estado = Estado.FERIDO
	anim.play("death")
	velocity.x = 0
	set_physics_process(false)

# --- atacando ----------------------------------------------------------------

func go_to_atacando() -> void:
	estado = Estado.ATACANDO
	anim.play("attack")
	velocity.x = 0
	golpe_aplicado = false
	area_golpe.monitoring = true


func estado_atacando() -> void:
	if not golpe_aplicado and anim.frame >= quadro_do_golpe:
		golpe_aplicado = true
		for corpo in area_golpe.get_overlapping_bodies():
			if corpo != self and corpo.has_method("levar_dano"):
				corpo.levar_dano(dano_do_golpe)

	if not anim.is_playing():
		area_golpe.monitoring = false
		go_to_parado()
		return
