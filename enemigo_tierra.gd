extends CharacterBody2D
#velocidad del enemigo
@export var speed: float = 140.0


# exportar el fueguito
@export var escena_fuego: PackedScene


#cargar escena alma
const COLLECTIBLE_SCENE = preload("res://Scenes/alma.tscn")

#vidas maximas y actuales
@export var maxVidas: int = 3
var vidas: int

#var que tendra al player
var player: CharacterBody2D = null

#var para retroceder
var retrocediendo: bool = false

func _ready() -> void:
	#asignar las vidas actuales al iniciar
	vidas = maxVidas
	
	#guardar al player
	player = get_tree().get_first_node_in_group("Player")
	
	#mostrar vidas en el label
	$Vida.text = "hp: " + str(vidas)

func _physics_process(_delta: float) -> void:
	#retroceder al enemigo si es golpeado
	if retrocediendo:
		move_and_slide()
		return
		
	if player:
		#obtener la direccióon desde el enemigo hacia el jugador
		var direccion = global_position.direction_to(player.global_position)
		
		#asignar la velocidad multiplicada por la direccion
		velocity = direccion * speed
		
		#mover al enemigo respetando fisicas y colisiones
		move_and_slide()
		
		
func recibirGolpe(posImpacto: Vector2, dano_recibido: int = 1) -> void:
	#restamos el daño exacto que nos mando
	vidas -= dano_recibido
	$Vida.text = "hp: " + str(vidas)
	
	#si las vidas llegan a 0 o menos, muere
	if vidas <= 0:
		morir()
	else:
		#si no es 0, retrocede pasando la posición del impacto
		retroceder(posImpacto)

func retroceder(posImpacto: Vector2) -> void:
	retrocediendo = true
	
	#Calcular la dirección contraria a donde estaba el objeto que golpeo
	var dirEmpuje = posImpacto.direction_to(global_position)
	velocity = dirEmpuje * 200.0 #fuerza del retroceso
	
	move_and_slide()
	
	await get_tree().create_timer(0.20).timeout
	retrocediendo = false

func morir() -> void:
	soltar_objeto()
	
	if escena_fuego and randf() <= 1:
		var fuego = escena_fuego.instantiate()
		fuego.global_position = global_position
		get_parent().call_deferred("add_child", fuego)

	queue_free() #morir
	
func soltar_objeto() -> void:
	#creamos un alma
	var objeto = COLLECTIBLE_SCENE.instantiate()
	objeto.global_position = global_position
	
	get_tree().current_scene.add_child(objeto)
