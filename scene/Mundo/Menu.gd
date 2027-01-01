# Menu.gd
extends Node2D

func _ready() -> void:
	$UI/Codigo.grab_focus()

func _on_codigo_text_submitted(texto: String) -> void:
	Partida.nueva(texto)

func _on_jugar_pressed() -> void:
	Partida.nueva($UI/Codigo.text)
