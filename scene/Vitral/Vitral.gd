# Vitral.gd
# Guarda qué colores ha recuperado el mundo. Todas las salas comparten los mismos
# materiales, así que al encender un color cambian todas a la vez.
extends Node

const FONDO: ShaderMaterial = preload("res://scene/Vitral/vitral_material.tres")
# Capa del jugador y cristales rotos.
const TINTE: ShaderMaterial = preload("res://scene/Vitral/tinte_material.tres")
const COLORES: Array[String] = ["azul", "rojo", "amarillo"]
const DURACION: float = 1.4

var encendido: Vector3 = Vector3.ZERO
var recuperados: Array[String] = []
var animacion: Tween

func _ready() -> void:
	_actualizar()

func reiniciar() -> void:
	if animacion:
		animacion.kill()
	recuperados.clear()
	encendido = Vector3.ZERO
	_actualizar()

func tiene(color: String) -> bool:
	return color in recuperados

# Enciende un color; la luz se extiende desde `origen` (posición en pantalla).
func recuperar(color: String, origen: Vector2) -> void:
	if tiene(color) or not color in COLORES:
		return
	recuperados.append(color)
	FONDO.set_shader_parameter("origen", origen)
	animacion = create_tween()
	animacion.tween_method(_encender.bind(COLORES.find(color)), 0.0, 1.0, DURACION)

func _encender(valor: float, indice: int) -> void:
	encendido[indice] = valor
	_actualizar()

func _actualizar() -> void:
	FONDO.set_shader_parameter("encendido", encendido)
	TINTE.set_shader_parameter("encendido", encendido)
