extends CharacterBody2D

@onready var MenuMuerte: CanvasLayer = $MenuMuerte # O ajusta la ruta si lo pusiste en la escena principal
#velocidad de movimiento
@export var speed: float = 400.0
@export var aceleracion: float = 2000.0  #que tan rapido alcanza la velocidad máxima
@export var friccion: float = 2000.0     #que tanto se desliza al soltar las teclas

#contadorAlmas
var contadorAlmas: int = 0

#vida maxima y la vida actual
var vidaMax: int = 10
var vidaActual: int = vidaMax

#numeros de direccion (se cuenta el 0 por eso es 3)
@export var framesDireccion: int = 4

#velocidad de la animacion
@export var velocidadAnimacion: float = 7.0

#variables para controlar animaciones y frames
var filaActual: int = 0
var frameAnimacion: float = 0.0

#retroceder al jugador
var retrocediendo_jugador: bool = false

@onready var sprite: Sprite2D = $Sprite2D

# Arrastra aquí tu nodo ProgressBar desde el árbol de nodos, o ajusta la ruta
@onready var barra_poder: ProgressBar = $ProgressBar 

var contador_poder: int = 0
const MAX_PODER: int = 10

# Precargamos la escena de la bala gigante (ajusta la ruta según donde la guardes)
const BALA_GIGANTE_SCENE = preload("res://Scenes/BumeranGigante.tscn")

func _ready() -> void:
	#mostrar vida al iniciar
	#$Vida.text = "hp: " + str(vidaActual)
	barra_poder.max_value = MAX_PODER
	barra_poder.value = contador_poder

func _process(_delta: float) -> void:
	# Verificamos si la barra está llena Y si se presiona el Clic Derecho del ratón
	if contador_poder >= MAX_PODER and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		# O si prefieres que se active solo al *hacer clic* (just_pressed):
		# if contador_poder >= MAX_PODER and Input.is_action_just_pressed("ui_right_click"):
		tirar_poder()

#se usa _physics_process para que funcionen las colisiones igual que el enemigo
func _physics_process(delta: float) -> void:
	
	#ignoramos el movimiento normal un momento si se retrocede
	if retrocediendo_jugador:
		move_and_slide()
		return

	#movimiento del personaje
	var hor := Input.get_axis("left", "right")
	var ver := Input.get_axis("up", "down")
	
	var direccion := Vector2(hor, ver).normalized()
	
	if direccion != Vector2.ZERO:
		# Si estamos pulsando teclas, aceleramos progresivamente hacia la velocidad máxima
		velocity = velocity.move_toward(direccion * speed, aceleracion * delta)
	else:
		# Si soltamos las teclas, frenamos poco a poco (efecto deslizamiento)
		velocity = velocity.move_toward(Vector2.ZERO, friccion * delta)
		
	move_and_slide()
	
	#comprobar si hemos chocado contra un enemigo en este frame
	for i in get_slide_collision_count():
		var colision = get_slide_collision(i)
		var cuerpo = colision.get_collider()
		
		#si el objeto con el que chocamos tiene el metodo recibirGolpe es un enemigo
		if cuerpo and cuerpo.has_method("recibirGolpe"):
			
			#le pasamos la posicion global del enemigo para calcular el retroceso opuesto
			recibir_dano(1, cuerpo.global_position)
			break

	#Animaciones
	var enMov : bool = (hor != 0 or ver != 0)
	
	#si se encuentra en movimiento comprobamos si es horizontal o vertical
	if enMov:
		if abs(hor) > abs(ver):
			if hor > 0:
				filaActual = 1 #fila de mirar a la derecha
			else:
				filaActual = 3 #fila de mirar a la izquierda
		else:
			if ver > 0:
				filaActual = 0 #fila de mirar abajo
			else:
				filaActual = 2 #fila de mirar arriba
				
		frameAnimacion += velocidadAnimacion * delta
		if frameAnimacion >= framesDireccion:
			frameAnimacion = 0.0
	else:
		#si no nos estamos moviendo mostramos al personaje mirando hacia abajo quieto
		filaActual = 0
		frameAnimacion = 1
		
	sprite.frame = (filaActual * sprite.hframes) + int(frameAnimacion)

func recibir_dano(cantidad: int, posEnemigo: Vector2) -> void:
	if retrocediendo_jugador: return #evitar el daño multiple seguido
	
	#restar el daño que se le envia
	vidaActual -= cantidad
	vidaActual = clamp(vidaActual, 0, vidaMax)

	#$Vida.text = "hp: " + str(vidaActual)
	
	#actualizar la barra de vida grafica en pantalla
	var barra = get_node_or_null("/root/Node2D/CanvasLayer/barraVida")
	if barra:
		barra.actualizar_vida(vidaMax, vidaActual)
	
	#si la vida es menor o igual que 0 muere, si es mayor retrocede
	if vidaActual <= 0:
		morir_jugador()
	else:
		retroceder_jugador_func(posEnemigo)

func retroceder_jugador_func(posEnemigo: Vector2) -> void:
	retrocediendo_jugador = true
	
	#calcula la direccion contraria a donde estaba el enemigo
	var dirEmpuje = posEnemigo.direction_to(global_position)
	velocity = dirEmpuje * 300.0 #fuerza del retroceso
	move_and_slide()
	
	#espera un momento para volver a tomar el control
	await get_tree().create_timer(0.20).timeout
	retrocediendo_jugador = false

func morir_jugador() -> void:
	if MenuMuerte and MenuMuerte.has_method("mostrar_muerte"):
		MenuMuerte.mostrar_muerte()
		set_physics_process(false)
		set_process_input(false)
		velocity = Vector2.ZERO
	
		if has_node("CollisionShape2D"):
			$CollisionShape2D.set_deferred("disabled", true)
	else:
		var nodo_muerte = get_node_or_null("/root/scenes/Muerte") # Cambia "Nivel1" por el nombre de tu nodo principal
		if nodo_muerte:
			nodo_muerte.mostrar_muerte()

#funcion para curarse (no se usa aun)
func curarse(cantidad: int) -> void:
	vidaActual += cantidad
	vidaActual = clamp(vidaActual, 0, vidaMax)
	#$Vida.text = "hp: " + str(vidaActual)
	
	var barra = get_node_or_null("/root/Node2D/CanvasLayer/barraVida")
	if barra:
		barra.actualizar_vida(vidaMax, vidaActual)
		
func recoger_objeto() -> void:
	if contador_poder < MAX_PODER:
		contador_poder += 1
		barra_poder.value = contador_poder
		print("Carga de poder: ", contador_poder, "/", MAX_PODER)

func tirar_poder() -> void:
	#vaciamos el contador y actualizamos la barra visual
	contador_poder = 0
	barra_poder.value = contador_poder
	#instanciamos la escena
	var bala = BALA_GIGANTE_SCENE.instantiate()

	var raton_pos = get_global_mouse_position()

	bala.inicializar(global_position, raton_pos)
	
	get_tree().current_scene.add_child(bala)
	
	#vaciar la barra de poder del jugador
	contador_poder = 0
	barra_poder.value = contador_poder
	barra_poder.modulate = Color(1, 1, 1) # Restablecemos color si usaste el brillo
