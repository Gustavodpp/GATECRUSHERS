extends Area2D

#velocidad de la bala gigante
@export var speed: float = 700.0

#cosas para que rote
var angular_speed: float = PI
var velRotacion: float = 6.0

#direccion hacia donde fue disparada
var direccion: Vector2 = Vector2.ZERO

#lista para guardar los enemigos ya golpeados en este disparo y no repetir daño
var enemigos_golpeados: Array = []

func _ready() -> void:
	top_level = true

func inicializar(posicion_inicial: Vector2, objetivo: Vector2) -> void:
	global_position = posicion_inicial
	#calculamos la direccion hacia el raton
	
	direccion = (objetivo - posicion_inicial).normalized()
	rotation = direccion.angle()

func _process(delta: float) -> void:
	#giro
	rotation += angular_speed * delta * velRotacion
	
	#mover la bala en linea recta en la direccion calculada
	global_position += direccion * speed * delta
	
	#comprobar impactos con enemigos en cada frame mientras avanza
	comprobarImpacto()

func comprobarImpacto() -> void:
	var cuerpos_tocados = get_overlapping_bodies()
	
	for cuerpo in cuerpos_tocados:
		#comprobar si el objeto golpeado tiene la funcion para recibir daño
		if cuerpo.has_method("recibirGolpe"):
			
			#comprobar si este enemigo ya ha sido golpeado por esta misma bala
			if cuerpo not in enemigos_golpeados:
				
				#si no esta en la lista, lo añadimos para que no se le vuelva a golpear
				enemigos_golpeados.append(cuerpo)
				#hacemos el daño, se añade el daño como segundo parametro
				cuerpo.recibirGolpe(global_position, 2)
