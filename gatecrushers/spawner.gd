extends Node2D

@export var lista_de_enemigos: Array[PackedScene] = []
@export var tiempo_spawn: float = 1.0
@export var activo: bool = true

var temporizador: float = 0.0

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	if not activo:
		return
		
	temporizador += delta
	if temporizador >= tiempo_spawn:
		temporizador = 0.0
		generar_enemigo()

func generar_enemigo() -> void:
	if lista_de_enemigos.is_empty():
		return
	
	var escena_elegida = lista_de_enemigos.pick_random()
	var instancia = escena_elegida.instantiate()
	
	instancia.global_position = global_position
	
	get_tree().current_scene.add_child(instancia)
