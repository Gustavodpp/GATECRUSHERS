#REVISA LOS COMENTARIOS DEL ENEMIGO TIERRA

extends CharacterBody2D
@export var speed: float = 75.0
@export var maxVidas: int = 5

const COLLECTIBLE_SCENE = preload("res://Scenes/alma.tscn")

var vidas: int
var player: CharacterBody2D = null

var retrocediendo: bool = false

func _ready() -> void:
	vidas = maxVidas
	player = get_tree().get_first_node_in_group("Player")
	$Vida.text = "hp: " + str(vidas)

func _physics_process(delta: float) -> void:
	
	if retrocediendo:
		move_and_slide()
		return
	if player:
		var direccion = global_position.direction_to(player.global_position)
		velocity = direccion * speed
		move_and_slide()
		
func recibirGolpe(posImpacto: Vector2, dano_recibido: int = 1) -> void:
	vidas -= dano_recibido
	$Vida.text = "hp: " + str(vidas)
	
	if vidas <= 0:
		morir()
	else:
		retroceder(posImpacto)

func retroceder(posImpacto: Vector2) -> void:
	retrocediendo = true

	var dirEmpuje = posImpacto.direction_to(global_position)
	velocity = dirEmpuje * 200.0
	
	move_and_slide()
	
	await get_tree().create_timer(0.20).timeout
	retrocediendo = false

func morir() -> void:
	soltar_objeto()
	queue_free() #morir
	
func soltar_objeto() -> void:
	var objeto = COLLECTIBLE_SCENE.instantiate()

	objeto.global_position = global_position

	get_tree().current_scene.add_child(objeto)
