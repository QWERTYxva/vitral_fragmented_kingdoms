# Generador.gd
# Crea el mapa de una partida: qué salas hay, dónde están y cómo se conectan.
# La misma semilla da siempre el mismo mapa.
#
#   zona 1 (inicio, retos, fragmento azul) -> puerta (exige doble dash)
#   -> zona 2 (retos, fragmentos rojo y amarillo, sala final)
#
# El mapa es un árbol y el azul está siempre antes de la puerta, así que toda
# partida se puede terminar.
class_name Generador
extends RefCounted

const IZQUIERDA := 1
const DERECHA := 2
const ARRIBA := 4
const ABAJO := 8

const PASO := {
	IZQUIERDA: Vector2i.LEFT, DERECHA: Vector2i.RIGHT,
	ARRIBA: Vector2i.UP, ABAJO: Vector2i.DOWN,
}
const OPUESTA := {IZQUIERDA: DERECHA, DERECHA: IZQUIERDA, ARRIBA: ABAJO, ABAJO: ARRIBA}

const RETOS_ZONA_1 := 4
const RETOS_ZONA_2 := 4
# Para que el minimapa quepa en una esquina.
const ANCHO_MAXIMO := 9
const ALTO_MAXIMO := 5
const INTENTOS := 500

var rng := RandomNumberGenerator.new()
var celdas: Dictionary = {}

# catalogo: lista de {ruta, tipo, salidas}.
# Devuelve {posición: {tipo, zona, color, salidas, ruta, fondo}}, o vacío si falla.
static func crear(semilla: int, catalogo: Array) -> Dictionary:
	var g := Generador.new()
	g.rng.seed = semilla
	for i in INTENTOS:
		if g._trazar() and g._elegir_salas(catalogo):
			return g.celdas
	return {}

func _trazar() -> bool:
	celdas = {}
	_poner(Vector2i.ZERO, "inicio", 1)
	for i in RETOS_ZONA_1:
		if not _brotar("reto", 1, false): return false

	# La puerta va siempre de izquierda a derecha: su fosa está hecha así.
	var opciones := _celdas_de(1).filter(func(c): return not celdas.has(c + Vector2i.RIGHT) and not celdas.has(c + Vector2i.RIGHT * 2))
	if opciones.is_empty(): return false
	var antes: Vector2i = opciones[rng.randi_range(0, opciones.size() - 1)]
	_poner(antes + Vector2i.RIGHT, "puerta", 0, antes, DERECHA)
	_poner(antes + Vector2i.RIGHT * 2, "reto", 2, antes + Vector2i.RIGHT, DERECHA)

	if not _brotar("tesoro", 1, true, "azul"): return false
	for i in RETOS_ZONA_2 - 1:
		if not _brotar("reto", 2, false): return false
	var resto := ["rojo", "amarillo"]
	if rng.randi() % 2: resto.reverse()
	for color in resto:
		if not _brotar("tesoro", 2, false, color): return false
	if not _brotar("final", 2, true): return false

	var r := limites(celdas)
	return r.size.x <= ANCHO_MAXIMO and r.size.y <= ALTO_MAXIMO

static func limites(mapa: Dictionary) -> Rect2i:
	var r := Rect2i(mapa.keys()[0], Vector2i.ONE)
	for c in mapa:
		r = r.merge(Rect2i(c, Vector2i.ONE))
	return r

func _poner(pos: Vector2i, tipo: String, zona: int, desde = null, direccion := 0, color := "") -> void:
	celdas[pos] = {tipo = tipo, zona = zona, color = color, salidas = 0, ruta = "", fondo = 0}
	if desde != null:
		celdas[desde].salidas |= direccion
		celdas[pos].salidas |= OPUESTA[direccion]
		celdas[pos].fondo = celdas[desde].fondo + 1

# Salas de una zona desde las que se puede seguir; los tesoros y el final no continúan.
func _celdas_de(zona: int) -> Array:
	return celdas.keys().filter(func(c): return celdas[c].zona == zona and celdas[c].tipo in ["inicio", "reto"])

# Añade una sala junto a otra de la zona. Con `lejos`, junto a la más alejada posible.
func _brotar(tipo: String, zona: int, lejos: bool, color := "") -> bool:
	var huecos := []
	for c in _celdas_de(zona):
		for d in PASO:
			if not celdas.has(c + PASO[d]):
				# Los pasos a los lados salen más que los verticales.
				for i in (2 if d in [IZQUIERDA, DERECHA] else 1):
					huecos.append([c, d])
	if lejos:
		var maximo: int = huecos.reduce(func(m, h): return max(m, celdas[h[0]].fondo), 0)
		huecos = huecos.filter(func(h): return celdas[h[0]].fondo == maximo)
	if huecos.is_empty(): return false
	var h: Array = huecos[rng.randi_range(0, huecos.size() - 1)]
	_poner(h[0] + PASO[h[1]], tipo, zona, h[0], h[1], color)
	return true

# Elige para cada hueco una sala que admita sus salidas, repitiendo lo menos posible.
func _elegir_salas(catalogo: Array) -> bool:
	var usos := {}
	for c in celdas:
		var sala: Dictionary = celdas[c]
		var mejores := []
		var minimo := 1000
		for m in catalogo:
			if m.tipo != sala.tipo or (m.salidas & sala.salidas) != sala.salidas: continue
			var n: int = usos.get(m.ruta, 0)
			if n < minimo:
				minimo = n
				mejores = []
			if n == minimo: mejores.append(m)
		if mejores.is_empty(): return false
		sala.ruta = mejores[rng.randi_range(0, mejores.size() - 1)].ruta
		usos[sala.ruta] = usos.get(sala.ruta, 0) + 1
	return true
