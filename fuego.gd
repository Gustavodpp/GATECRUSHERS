extends Area2D

@export var dano: int = 1

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	$Timer.timeout.connect(_on_timer_timeout)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Jugador" or body.is_in_group("Jugador"):
		if body.has_method("recibirGolpe"):
			body.recibirGolpe(global_position, dano)
		elif body.has_method("recibir_dano"):
			body.recibir_dano(dano, global_position)

func _on_timer_timeout() -> void:
	queue_free()
