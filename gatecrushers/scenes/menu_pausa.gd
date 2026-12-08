extends CanvasLayer

@onready var panel_pausa: Control = $Control

func _ready() -> void:
	visible = false
	get_tree().paused = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		toggle_pausa()

func toggle_pausa() -> void:
	get_tree().paused = not get_tree().paused
	
	visible = get_tree().paused

func _on_button_pressed() -> void:
	toggle_pausa()


func _on_volver_inicio_pressed() -> void:
	pass # Replace with function body.
	get_tree().paused = false
	
	get_tree().change_scene_to_file("res://Scenes/MenuInicial.tscn")
