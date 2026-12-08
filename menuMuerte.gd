extends CanvasLayer

func _ready() -> void:
	visible = false

func mostrar_muerte() -> void:
	visible = true
	get_tree().paused = false

func _on_volver_inicio_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MenuInicial.tscn")


func _on_reiniciar_pressed() -> void:
	get_tree().reload_current_scene()
