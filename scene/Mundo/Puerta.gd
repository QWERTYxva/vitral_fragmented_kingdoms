# Puerta.gd
# Lleva al jugador a otra escena y lo coloca junto a la puerta indicada.
extends Area2D

@export_file("*.tscn") var escena_destino: String
# Nombre del nodo Puerta por el que se aparece en la otra escena.
@export var puerta_destino: String
# Dónde aparece el jugador al llegar por esta puerta, relativo a ella.
@export var llegada: Vector2

# Sobrevive al cambio de escena: por qué puerta hay que aparecer.
static var puerta_pendiente: String = ""

func _ready() -> void:
	if puerta_pendiente == name:
		puerta_pendiente = ""
		_colocar_jugador.call_deferred()

func _colocar_jugador() -> void:
	var player = get_tree().get_first_node_in_group("Player")
	player.spawn_position = global_position + llegada
	player.respawn()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		puerta_pendiente = puerta_destino
		get_tree().change_scene_to_file.call_deferred(escena_destino)
