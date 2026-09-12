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

enum Estado { PARADO, ANDANDO, PULANDO }

const SPEED := 200.0
const JUMP_VELOCITY := -300.0

## Pulos que cabem numa ida ao ar: o do chao mais um no ar.
const PULOS_MAX := 2

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var estado: Estado = Estado.PARADO

## Quantos pulos ja foram gastos desde a ultima vez que encostou no chao.
var pulos_usados := 0


func _ready() -> void:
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

	move_and_slide()


# --- parado ------------------------------------------------------------------

func go_to_parado() -> void:
	estado = Estado.PARADO
	anim.play("idle")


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


# --- pecas usadas por mais de um estado --------------------------------------

func mover(direcao: float) -> void:
	if direcao != 0.0:
		velocity.x = direcao * SPEED
		anim.flip_h = direcao < 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)


func pular() -> void:
	velocity.y = JUMP_VELOCITY
	pulos_usados += 1
