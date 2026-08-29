extends Node2D

## Script da raiz de cada fase. Faz duas coisas na abertura:
##
## 1. coloca o jogador no ponto de chegada pedido pela transicao;
## 2. mede o cenario e usa a medida como limite da camera.
##
## Nessa ordem: mover o jogador depois de acertar a camera faria a camera
## deslizar do ponto antigo ate o novo na frente do jogador.

@export var caminho_do_terreno: NodePath = ^"Terreno"

## Tiles de ceu deixados acima do ponto mais alto pintado, para a camera nao
## colar no topo do cenario durante a subida.
@export var folga_topo_tiles: int = 4


func _ready() -> void:
	_posicionar_jogador()
	_aplicar_limites()


func _posicionar_jogador() -> void:
	var nome := Transicao.consumir_ponto()
	if nome.is_empty():
		return

	var ponto := get_node_or_null(NodePath("PontosDeChegada/%s" % nome)) as Marker2D
	if ponto == null:
		push_warning("Fase %s nao tem o ponto de chegada '%s'" % [name, nome])
		return

	var jogador := get_tree().get_first_node_in_group("jogador") as Node2D
	if jogador:
		jogador.global_position = ponto.global_position


func _aplicar_limites() -> void:
	var terreno := get_node_or_null(caminho_do_terreno) as TileMapLayer
	if terreno == null:
		push_warning("Fase sem terreno ligado no inspetor: %s" % name)
		return

	var camera := _camera_do_jogador()
	if camera == null:
		push_warning("Fase sem camera do jogador: %s" % name)
		return

	var celulas := terreno.get_used_rect()
	if celulas.size == Vector2i.ZERO:
		return

	var tile: Vector2i = terreno.tile_set.tile_size
	var canto_inicial := terreno.to_global(Vector2(celulas.position * tile))
	var canto_final := terreno.to_global(Vector2(celulas.end * tile))

	camera.limit_left = int(canto_inicial.x)
	camera.limit_top = int(canto_inicial.y) - folga_topo_tiles * tile.y
	camera.limit_right = int(canto_final.x)
	camera.limit_bottom = int(canto_final.y)
	camera.limit_smoothed = true
	camera.reset_smoothing()


func _camera_do_jogador() -> Camera2D:
	var jogador := get_tree().get_first_node_in_group("jogador")
	if jogador == null:
		return null
	return jogador.get_node_or_null("Camera2D")
