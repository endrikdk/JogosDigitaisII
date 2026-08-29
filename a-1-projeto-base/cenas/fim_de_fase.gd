extends Area2D

## Colisor de fim de fase.
##
## Uma cena so, usada quatro vezes no projeto. O que muda de um colisor para o
## outro sao apenas os dois campos abaixo, preenchidos no inspetor -- nao existe
## nome de cena escrito dentro deste script.
##
## O destino e um caminho de arquivo, e nao um PackedScene, de proposito: como a
## fase 1 leva a fase 2 e a fase 2 volta para a fase 1, guardar a cena de destino
## embutida criaria uma dependencia circular, e cada uma tentaria carregar a
## outra na abertura.

@export_file("*.tscn") var destino: String = ""

## Nome do Marker2D dentro de "PontosDeChegada" na fase de destino. Vazio faz o
## jogador nascer na posicao padrao daquela fase.
@export var ponto_de_chegada: String = ""


func _ready() -> void:
	body_entered.connect(_ao_entrar)


func _ao_entrar(_corpo: Node2D) -> void:
	if destino.is_empty():
		push_warning("Colisor de fim de fase sem destino no inspetor: %s" % get_path())
		return

	# A troca nao pode acontecer aqui dentro. Este metodo roda no meio do passo
	# de fisica, com a arvore da cena atual em uso pelo servidor de fisica;
	# liberar essa arvore agora deixaria o servidor iterando sobre corpos que
	# acabaram de ser apagados. O call_deferred empurra a troca para o fim do
	# quadro, com a fisica ja encerrada.
	set_deferred("monitoring", false)
	Transicao.ir_para.call_deferred(destino, ponto_de_chegada)
