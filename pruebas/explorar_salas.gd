# explorar_salas.gd
# Juega solo cada sala, desde cada entrada, hasta alcanzar todas sus salidas (y
# el hueco del fragmento, si lo hay). Sirve para comprobar salas nuevas:
#   godot --headless --fixed-fps 60 res://pruebas/explorar_salas.tscn -- reto_fosa
# Sin nombre las prueba todas. Si una salida no aparece en el límite de tiempo,
# la sala es imposible o demasiado difícil.
extends Node

const SALA := preload("res://scene/Salas/Sala.gd")
const LIMITE := 250000   # frames por entrada
const NOMBRES := {1: "izquierda", 2: "derecha", 4: "arriba", 8: "abajo", 16: "fragmento"}
const ACCIONES := ["move_left", "move_right", "move_up", "move_down", "ui_accept", "dash"]

var p: CharacterBody2D
var fallos := 0

func _ready() -> void:
	seed(int(OS.get_environment("SEMILLA")) if OS.has_environment("SEMILLA") else 1)
	var filtro := OS.get_cmdline_user_args()
	for m in Partida.catalogo():
		var nombre: String = m.ruta.get_file().get_basename()
		if not filtro.is_empty() and not nombre in filtro: continue
		if m.tipo == "puerta":
			await _probar(m, nombre, true)
		await _probar(m, nombre, false)
	print("FALLOS: ", fallos)
	get_tree().quit(mini(fallos, 1))

func _probar(m: Dictionary, nombre: String, poder: bool) -> void:
	for entrada in Generador.PASO:
		if not m.salidas & entrada: continue
		# Sin el poder, la puerta tiene que cerrar el paso hacia delante.
		var debe_cerrar: bool = m.tipo == "puerta" and not poder
		if debe_cerrar and entrada == Generador.DERECHA: continue
		# Que no quede pulsada ninguna tecla de la sala anterior.
		for i in 3: await get_tree().physics_frame
		var sala = load(m.ruta).instantiate()
		add_child(sala)
		sala.set_physics_process(false)
		sala.abrir(m.salidas)
		sala.aparecer(entrada)
		p = sala.player
		PlayerInventory.items["double_dash_cooldown"] = poder
		var metas: int = m.salidas & ~entrada
		var fragmento = sala.get_node_or_null("Fragmento")
		if fragmento: metas |= 16
		var r: Array = await _explorar(metas, fragmento.position if fragmento else Vector2.INF)
		var faltan := []
		for meta in NOMBRES:
			if metas & meta & ~r[0]: faltan.append(NOMBRES[meta])
		var bien: bool = faltan.is_empty() != debe_cerrar
		if not bien: fallos += 1
		print("OK    " if bien else "FALLA ", nombre, " desde ", NOMBRES[entrada],
			" [doble dash]" if poder else "", " no llega a %s" % [faltan] if faltan else "", "  (", r[1], " frames)")
		sala.free()

# Guarda los estados alcanzados y sigue al azar desde los menos explorados.
func _explorar(metas: int, fragmento: Vector2) -> Array:
	var estados := {}
	var claves := []
	var logradas := 0
	var frames := 0
	for i in 40: await get_tree().physics_frame   # asentarse
	_guardar(estados, claves)
	if claves.is_empty(): return [0, 0]   # muere nada más entrar
	while frames < LIMITE and logradas != metas:
		var e = estados[claves.pick_random()]
		for i in 2:
			var otro = estados[claves.pick_random()]
			if otro.visto < e.visto: e = otro
		e.visto += 1
		_restaurar(e)
		for tramo in 3:
			var x := randi_range(-1, 1)
			var y := randi_range(-1, 1)
			_pulsar("move_left", x < 0)
			_pulsar("move_right", x > 0)
			_pulsar("move_up", y < 0)
			_pulsar("move_down", y > 0)
			_pulsar("ui_accept", randf() < 0.45)
			_pulsar("dash", randf() < 0.35)
			var fin := false
			for i in randi_range(3, 14):
				await get_tree().physics_frame
				frames += 1
				if i == 1:
					_pulsar("ui_accept", false)
					_pulsar("dash", false)
				if p.is_dead or _en_peligro():
					fin = true
					break
				if p.position.distance_to(fragmento) < 12: logradas |= 16 & metas
				var lado: int = SALA.lado_de_salida(p.position)
				if lado:
					logradas |= lado & metas
					fin = true
					break
			if fin: break
			_guardar(estados, claves)
		for a in ACCIONES: _pulsar(a, false)
	return [logradas, frames]

# El aviso del Hurtbox llega un frame tarde y no se repite si al restaurar ya se
# estaba dentro, así que aquí se pregunta directamente a la física.
func _en_peligro() -> bool:
	var forma: CollisionShape2D = p.get_node("Hurtbox/CollisionShape2D")
	var q := PhysicsShapeQueryParameters2D.new()
	q.shape = forma.shape
	q.transform = forma.global_transform
	q.collision_mask = 2
	return not p.get_world_2d().direct_space_state.intersect_shape(q, 1).is_empty()

func _pulsar(accion: String, si: bool) -> void:
	if si: Input.action_press(accion)
	else: Input.action_release(accion)

func _guardar(estados: Dictionary, claves: Array) -> void:
	if p.is_dashing or p.is_dead: return
	# Un destello gastado o una repisa rota cuentan como otro estado: así no se
	# aprovecha dos veces lo mismo.
	var objetos := get_tree().get_nodes_in_group("reiniciable").map(func(n): return n.estado())
	var usados := objetos.map(func(o): return o[1] > 0.0 if o is Array else o > 0.0)
	var clave := [Vector2i(p.position / 8.0), p.dashes_used, p.jumps_left, p.velocity.y < 0, p.can_double_dash, usados]
	if estados.has(clave): return
	claves.append(clave)
	estados[clave] = {visto = 0, pos = p.position, vel = p.velocity, saltos = p.jumps_left,
		coyote = p.coyote_left, dashes = p.dashes_used, doble = p.can_double_dash, objetos = objetos}

func _restaurar(e: Dictionary) -> void:
	var nodos := get_tree().get_nodes_in_group("reiniciable")
	for i in nodos.size(): nodos[i].poner_estado(e.objetos[i])
	p.respawn()
	p.wait_for_release = false
	p.position = e.pos
	p.velocity = e.vel
	p.move_and_slide()   # actualiza suelo y paredes para la posición nueva
	p.jumps_left = e.saltos
	p.coyote_left = e.coyote
	p.dashes_used = e.dashes
	p.can_double_dash = e.doble
