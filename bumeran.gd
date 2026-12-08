extends Area2D

# velocidad bumeran
@export var speed: float = 800.0 

#cosas para que rote
var angular_speed = PI
var velRotacion = 8

#puntuacion al golpear enemigos
var score: int = 0

#comprobar si esta volando o volviendo en ese momento
var volando: bool = false
var volviendo: bool = false

#vectores del comienzo y el objetivo
var objetivo : Vector2 = Vector2.ZERO
var comienzo : Vector2 = Vector2.ZERO

#lista para guardar los enemigos ya golpeado en ese lanzamiento
var enemigos_golpeados: Array = []

@onready var player: Node2D = get_parent()

func _ready() -> void:
	comienzo = position

func _unhandled_input(event: InputEvent) -> void:
	# lanzar si no esta volando o volviendo en ese momento
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if volando == false and not volviendo:
			lanzar()

func lanzar() -> void:
	volando = true
	
	#se reinician los enemigos golpeados al lanzarlo
	enemigos_golpeados.clear()
	objetivo = get_global_mouse_position()
	
	#cosas para que no comience en el 0,0
	var posActual = global_position
	top_level = true
	global_position = posActual

func _process(delta: float) -> void:
	#rotar el bumeran al estar en el aire
	if volando or volviendo:
		rotation += angular_speed * delta * velRotacion
	
	
	#comprobar impactos al lanzar y al volver
	if volando:
		global_position = global_position.move_toward(objetivo, speed * delta)
		comprobarImpacto()
		
		#cambiar estado al volver
		if global_position.distance_to(objetivo) < 5.0:
			volando = false
			volviendo = true
	
	elif volviendo:
		var posicion_jugador = player.global_position if player else global_position
		global_position = global_position.move_toward(posicion_jugador, speed * delta)
		comprobarImpacto()
		
		#cuando toca al jugador se reinicia
		if global_position.distance_to(posicion_jugador) < 15.0:
			volverAlPlayer()


func volverAlPlayer() -> void: #reinciiar todo cuando toque al jugador
	volando = false
	volviendo = false
	top_level = false
	position = Vector2.ZERO
	enemigos_golpeados.clear()

func update_status() -> void: #actualizar el puntaje
	var label_puntos = get_node_or_null("/root/Node2D/EnemigosMuerte")
	if label_puntos:
		label_puntos.text = "Puntos: " + str(score)
	

#comprobar si golpea enemigos
func comprobarImpacto() -> void:
	var cuerpos_tocados = get_overlapping_bodies()
	
	for cuerpo in cuerpos_tocados:
		#comprobar si hemos golpeado a un enemigo
		if cuerpo.has_method("recibirGolpe"):
			
			#comprobar si ese enmigo ya ha sido golpeado
			if cuerpo not in enemigos_golpeados:
				
				#si no esta lo añadimos
				enemigos_golpeados.append(cuerpo)
				
				#lo golpeamos una vez
				cuerpo.recibirGolpe(global_position, 1)
				score += 1
				update_status()
				
				#devoler el bumeran si golpea a alguien
				if volando:
					volando = false
					volviendo = true
					break
