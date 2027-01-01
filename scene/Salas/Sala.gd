# Sala.gd
# Una sala de una pantalla (20 x 11 tiles). Para crear otra: clic derecho en
# sala_base.tscn > Nueva escena heredada, pinta el TileMap dentro del marco,
# marca qué salidas admite y guárdala en esta carpeta. Entra sola en el mapa.
#
# Deja libre el paso hacia cada salida que marques:
#   izquierda / derecha: filas 7 y 8, con suelo en la fila 9
#   arriba: columnas 9 y 10 del techo
#   abajo:  columnas 9 y 10 del suelo; al subir se aparece en la columna 7
# La escena pruebas/explorar_salas.tscn comprueba que se puede pasar.
extends Node2D

@export_flags("Izquierda", "Derecha", "Arriba", "Abajo") var salidas: int = 3
@export_enum("inicio", "reto", "tesoro", "puerta", "final") var tipo: String = "reto"

const VANO := {
	Generador.IZQUIERDA: [Vector2i(0, 7), Vector2i(0, 8)],
	Generador.DERECHA: [Vector2i(19, 7), Vector2i(19, 8)],
	Generador.ARRIBA: [Vector2i(9, 0), Vector2i(10, 0)],
	Generador.ABAJO: [Vector2i(9, 9), Vector2i(10, 9), Vector2i(9, 10), Vector2i(10, 10)],
}
const LLEGADA := {
	0: Vector2(120, 132),
	Generador.IZQUIERDA: Vector2(28, 132),
	Generador.DERECHA: Vector2(292, 132),
	Generador.ARRIBA: Vector2(160, 24),
	Generador.ABAJO: Vector2(120, 132),
}
const FRAGMENTO := preload("res://scene/Items/fragmento.tscn")

var abiertas: int = 0
var saliendo: bool = false

@onready var player: CharacterBody2D = $Player

func _ready() -> void:
	var datos := Partida.sala_actual()
	# Si se abre la sala suelta desde el editor, queda cerrada para probarla.
	if datos.get("ruta", "") == scene_file_path:
		abiertas = datos.salidas
		if datos.color != "" and not Vitral.tiene(datos.color):
			var f = FRAGMENTO.instantiate()
			f.color = datos.color
			f.position = $Fragmento.position
			add_child(f)
	abrir(abiertas)
	aparecer(Partida.entrada if abiertas else 0)
	player.murio.connect(_al_morir)

func _al_morir() -> void:
	Partida.muertes += 1
	for n in get_tree().get_nodes_in_group("reiniciable"):
		n.reiniciar()

func abrir(lados: int) -> void:
	for lado in VANO:
		if lados & lado:
			for celda in VANO[lado]:
				$TileMap.erase_cell(0, celda)

func aparecer(lado: int) -> void:
	player.spawn_position = LLEGADA[lado]
	player.respawn()
	player.animated_sprite.flip_h = lado == Generador.DERECHA

func _physics_process(_delta: float) -> void:
	if saliendo or player.is_dead: return
	var lado := lado_de_salida(player.global_position)
	if lado & abiertas:
		saliendo = true
		Partida.salir(lado)

static func lado_de_salida(p: Vector2) -> int:
	if p.x < 6: return Generador.IZQUIERDA
	if p.x > 314: return Generador.DERECHA
	if p.y < 8: return Generador.ARRIBA
	if p.y > 182: return Generador.ABAJO
	return 0
