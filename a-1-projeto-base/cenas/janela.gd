extends Node

## Autoload. O jogo abre em tela cheia
## (Configuracoes do Projeto -> display/window/size/mode = 3), e em tela cheia
## nao existe barra de titulo para fechar a janela. Estas duas teclas existem
## por isso, e ajudam na hora de gravar o video da entrega.
##
## Esc  encerra o jogo
## F11  alterna entre tela cheia e janela


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel"):
		get_tree().quit()
		return

	if evento is InputEventKey and evento.pressed and not evento.echo \
			and evento.keycode == KEY_F11:
		var cheia := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_WINDOWED if cheia
			else DisplayServer.WINDOW_MODE_FULLSCREEN)
