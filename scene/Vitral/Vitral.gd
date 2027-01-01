# Vitral.gd
# Guarda qué colores ha recuperado el mundo. Todas las salas comparten el mismo
# material de fondo, así que al encender un color cambian todas a la vez.
extends Node

const MATERIAL: ShaderMaterial = preload("res://scene/Vitral/vitral_material.tres")
const COLORES: Array[String] = ["azul", "rojo", "amarillo"]
const DURACION: float = 1.4

var encendido: Vector3 = Vector3.ZERO
var recuperados: Array[String] = []

func _ready() -> void:
	_actualizar()

func tiene(color: String) -> bool:
	return color in recuperados

# Enciende un color; la luz se extiende desde `origen` (posición en pantalla).
func recuperar(color: String, origen: Vector2) -> void:
	if tiene(color) or not color in COLORES:
		return
	recuperados.append(color)
	MATERIAL.set_shader_parameter("origen", origen)
	create_tween().tween_method(_encender.bind(COLORES.find(color)), 0.0, 1.0, DURACION)

func _encender(valor: float, indice: int) -> void:
	encendido[indice] = valor
	_actualizar()

func _actualizar() -> void:
	MATERIAL.set_shader_parameter("encendido", encendido)
