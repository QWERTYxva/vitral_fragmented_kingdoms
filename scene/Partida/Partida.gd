# Partida.gd
# Estado de la partida en curso: mapa, sala actual, tiempo y muertes.
extends Node

const CARPETA_SALAS := "res://scene/Salas/"
const MENU := "res://scene/Mundo/menu.tscn"
# Sin I, O, 0 ni 1, que se confunden al copiar el código.
const LETRAS := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
const LARGO_CODIGO := 6

var codigo: String = ""
var mapa: Dictionary = {}
var actual: Vector2i
var visitadas: Dictionary = {}
# Por qué lado se entró en la sala actual (0 al empezar).
var entrada: int = 0
var tiempo: float = 0.0
var muertes: int = 0
var en_curso: bool = false

func _process(delta: float) -> void:
	if en_curso:
		tiempo += delta

# --- EMPEZAR Y TERMINAR ---
func nueva(texto: String = "") -> void:
	codigo = limpiar_codigo(texto)
	if codigo.is_empty():
		for i in LARGO_CODIGO:
			codigo += LETRAS[randi() % LETRAS.length()]
	mapa = Generador.crear(semilla_de(codigo), catalogo())
	assert(not mapa.is_empty(), "No hay salas suficientes para crear el mapa")
	PlayerInventory.reiniciar()
	Vitral.reiniciar()
	tiempo = 0.0
	muertes = 0
	visitadas = {}
	en_curso = true
	_entrar(Vector2i.ZERO, 0)

func terminar() -> void:
	en_curso = false

func tiempo_texto() -> String:
	return "%02d:%02d" % [int(tiempo) / 60, int(tiempo) % 60]

static func limpiar_codigo(texto: String) -> String:
	var limpio := ""
	for l in texto.to_upper():
		if l in LETRAS and limpio.length() < LARGO_CODIGO:
			limpio += l
	return limpio

static func semilla_de(texto: String) -> int:
	var n := 0
	for l in texto:
		n = n * LETRAS.length() + LETRAS.find(l) + 1
	return n

# --- SALAS ---
# Todas las escenas de la carpeta Salas entran solas en el juego.
static func catalogo() -> Array:
	var lista := []
	var archivos := Array(ResourceLoader.list_directory(CARPETA_SALAS))
	archivos.sort()
	for archivo in archivos:
		if not archivo.ends_with(".tscn") or archivo == "sala_base.tscn": continue
		var ruta: String = CARPETA_SALAS + archivo
		var sala = load(ruta).instantiate()
		lista.append({ruta = ruta, tipo = sala.tipo, salidas = sala.salidas})
		sala.free()
	return lista

func sala_actual() -> Dictionary:
	return mapa.get(actual, {})

func salir(direccion: int) -> void:
	_entrar(actual + Generador.PASO[direccion], Generador.OPUESTA[direccion])

func _entrar(pos: Vector2i, lado: int) -> void:
	actual = pos
	entrada = lado
	visitadas[pos] = true
	get_tree().change_scene_to_file.call_deferred(mapa[pos].ruta)
