extends Area2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var target: Node2D = null
var estaTomado: bool = false

#velocidad de movimiento al volar
var speed: float = 450.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	animated_sprite.play("default")

func _physics_process(delta: float) -> void:
	#si ya fue tomado y tenemos al jugador localizado lo seguimos
	if estaTomado and target:
		#calculamos la direccion hacia el jugador y movemos el alma
		global_position = global_position.move_toward(target.global_position, speed * delta)
		
		#si esta muy cerca del jugador, lo destruimos y sumamos el punto
		if global_position.distance_to(target.global_position) < 15.0:
			if target.has_method("recoger_objeto"):
				target.recoger_objeto()
			queue_free()

func _on_body_entered(body: Node2D) -> void:
	#evitar que se recolecte dos veces si ya esta en camino
	if estaTomado:
		return
		
	if body.is_in_group("Player"):
		estaTomado = true
		target = body
		monitoring = false 
