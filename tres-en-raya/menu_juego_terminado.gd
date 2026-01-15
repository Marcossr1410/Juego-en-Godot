extends CanvasLayer

signal restart



func _on_boton_reiniciar_pressed() -> void:
	restart.emit()
