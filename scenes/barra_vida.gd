extends HBoxContainer

@export var textura_lleno: Texture2D
@export var textura_vacio: Texture2D

@onready var player: Node = get_node_or_null("/root/Node2D/Jugador")
@onready var texto_oleada: Label = $NumOleada
@onready var texto_energia: Label = $Energia

func _ready() -> void:
	if player:
		actualizar_vida(player.vidaMax, player.vidaActual)
		if "energia" in player:
			texto_energia.text = "Energía: " + str(player.energia) + "/10"

func _process(_delta: float) -> void:
	if player and "energia" in player:
		texto_energia.text = "Energía: " + str(player.energia) + "/10"

func actualizar_vida(vida_maxima: int, vida_actual: int) -> void:
	for hijo in get_children():
		hijo.queue_free()
		
	for i in range(vida_maxima):
		var texture_rect = TextureRect.new()
		texture_rect.custom_minimum_size = Vector2(40, 40)
		texture_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		
		if i < vida_actual:
			texture_rect.texture = textura_lleno
		else:
			texture_rect.texture = textura_vacio
			
		add_child(texture_rect)

func actualizar_oleada(numero_oleada: int) -> void:
	if texto_oleada:
		texto_oleada.text = "Oleada: " + str(numero_oleada)
