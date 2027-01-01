# ItemDobleDash.gd
extends Area2D

# El nombre del ítem que otorga este objeto.
var item_name: String = "double_dash_cooldown"

func _ready() -> void:
	# Al volver a esta pantalla no reaparece si ya lo tienes.
	if PlayerInventory.has_item(item_name):
		queue_free()

func _on_body_entered(body):
	# Comprobamos si el cuerpo que entró pertenece al grupo "Player".
	if body.is_in_group("Player"):
		
		# Añadimos el ítem al inventario global.
		PlayerInventory.add_item(item_name)
		# El fragmento azul devuelve su color a todas las salas.
		Vitral.recuperar("azul", get_global_transform_with_canvas().origin)
		
		# Aquí podrías añadir un sonido de "poder adquirido".
		# Ejemplo: $PickupSound.play()
		
		# El ítem se autodestruye.
		queue_free()
