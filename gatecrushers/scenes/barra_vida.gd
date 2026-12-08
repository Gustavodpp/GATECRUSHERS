extends HBoxContainer

@export var textura_lleno: Texture2D
@export var textura_vacio: Texture2D

@onready var player: Node = get_node_or_null("/root/Node2D/Jugador")

func _ready() -> void:
	#actualizar la vida
	if player: #comprobar que el jugador existe
		actualizar_vida(player.vidaMax, player.vidaActual)

func actualizar_vida(vida_maxima: int, vida_actual: int) -> void:
	#mostrar vida
	print("vida: ", vida_maxima, " actual: ", vida_actual)
	 
	for hijo in get_children():
		hijo.queue_free()
	
	#cosas para mostrar la vidaaa
	for i in range(vida_maxima):
		var texture_rect = TextureRect.new()

		texture_rect.custom_minimum_size = Vector2(40, 40) 
		texture_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		
		if i < vida_actual:
			texture_rect.texture = textura_lleno
		else:
			texture_rect.texture = textura_vacio
		add_child(texture_rect)
