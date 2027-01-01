# Meta.gd
# Fragmento final: al tocarlo muestra el mensaje de fin.
extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		$Fragmento.hide()
		$Mensaje.show()
		Vitral.recuperar("amarillo", get_global_transform_with_canvas().origin)
