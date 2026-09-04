extends CharacterBody2D

## Maquina de estados do personagem.
##
## Cada estado tem duas funcoes:
##
## * `go_to_<estado>()` roda uma vez, no instante da troca. E o unico lugar do
##   arquivo que atribui `estado`, e e onde ficam as coisas que acontecem "na
##   virada": trocar a animacao, encolher ou devolver o colisor.
## * `estado_<estado>()` roda a cada quadro enquanto o estado durar. Le a
##   entrada, move, e decide se e hora de trocar.
##
## Toda chamada de `go_to_` dentro de um `estado_` e seguida de `return`. Sem
## isso o resto da funcao continuaria rodando ja com o estado novo no lugar, e
## um quadro so acabaria executando as regras de dois estados diferentes.

enum Estado { PARADO, ANDANDO, PULANDO, AGACHADO }

const SPEED := 200.0
const JUMP_VELOCITY := -300.0

## Pulos que cabem numa ida ao ar: o do chao mais um no ar.
const PULOS_MAX := 2

## Altura do colisor de pe e agachado, em pixels. O colisor encolhe pelo topo:
## a metade de baixo nao se mexe, entao os pes continuam na linha do chao.
const ALTURA_EM_PE := 24.0
const ALTURA_AGACHADO := 12.0

## Altura do quadro do sprite. Serve para achatar o desenho junto com o colisor
## sem que ele fique flutuando: o personagem nao tem sprite de agachado, entao
## agachar e o quadro de parado reduzido.
const ALTURA_SPRITE := 32.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var colisor: CollisionShape2D = $CollisionShape2D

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
		Estado.AGACHADO:
			estado_agachado()

	move_and_slide()


# --- parado ------------------------------------------------------------------

func go_to_parado() -> void:
	estado = Estado.PARADO
	_levantar()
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

	# `is_action_pressed`, e nao `just_pressed`: o personagem fica agachado
	# enquanto a tecla estiver segurada, e nao por um quadro so.
	if Input.is_action_pressed("crouch"):
		go_to_agachado()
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


# --- agachado ----------------------------------------------------------------

func go_to_agachado() -> void:
	estado = Estado.AGACHADO
	_agachar()
	anim.play("crouch")


func estado_agachado() -> void:
	# Agachado nao anda. A unica saida e soltar a tecla, e ela leva ao parado --
	# que e quem devolve o colisor ao tamanho de pe.
	mover(0.0)

	if not Input.is_action_pressed("crouch"):
		go_to_parado()
		return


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


func _agachar() -> void:
	_ajustar_altura(ALTURA_AGACHADO)


func _levantar() -> void:
	_ajustar_altura(ALTURA_EM_PE)


## Encolhe ou devolve colisor e desenho de uma vez so, sempre ancorados nos pes.
func _ajustar_altura(altura: float) -> void:
	var forma := colisor.shape as RectangleShape2D
	forma.size = Vector2(forma.size.x, altura)
	colisor.position.y = (ALTURA_EM_PE - altura) / 2.0

	var fator := altura / ALTURA_EM_PE
	anim.scale.y = fator
	anim.position.y = ALTURA_SPRITE / 2.0 * (1.0 - fator)
