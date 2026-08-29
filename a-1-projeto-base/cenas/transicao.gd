extends Node

## Autoload. Guarda uma unica informacao entre uma cena e outra: em qual ponto
## de chegada o jogador deve nascer na fase de destino.
##
## Sem isso, trocar de cena sempre devolve o jogador para a posicao do no
## "Player" salvo no arquivo da fase -- ou seja, sempre para o inicio. Saindo da
## sala do tesouro, o jogador reaparecia no comeco da fase 1 em vez de voltar
## para dentro da caverna de onde tinha entrado.

var _ponto_pedido := ""


func ir_para(cena: String, ponto: String = "") -> void:
	_ponto_pedido = ponto
	get_tree().change_scene_to_file(cena)


## Le e zera. E de uso unico: se a fase for recarregada depois, o jogador volta
## a nascer na posicao padrao em vez de repetir a ultima chegada.
func consumir_ponto() -> String:
	var p := _ponto_pedido
	_ponto_pedido = ""
	return p
