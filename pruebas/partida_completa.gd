# partida_completa.gd
# Comprueba el generador con muchas semillas y recorre una partida entera.
#   godot --headless --fixed-fps 60 res://pruebas/partida_completa.tscn
extends Node

const VANOS := {1: Vector2(4, 132), 2: Vector2(316, 132), 4: Vector2(160, 6), 8: Vector2(160, 184)}

var fallos := 0
var errores := []

func ok(bien: bool, que: String) -> void:
	if not bien: fallos += 1
	print("OK    " if bien else "FALLA ", que)

func _ready() -> void:
	_generador()
	_recorrer.call_deferred()

func _generador() -> void:
	var catalogo: Array = Partida.catalogo()
	var malos := 0
	var distintos := {}
	var usos := {}
	for s in 2000:
		var m := Generador.crear(s, catalogo)
		if not _valido(m): malos += 1
		distintos[str(m.keys())] = true
		for c in m: usos[m[c].ruta.get_file()] = usos.get(m[c].ruta.get_file(), 0) + 1
	ok(malos == 0, "2000 mapas válidos (malos: %d, trazados distintos: %d)" % [malos, distintos.size()])
	ok(usos.size() == catalogo.size(), "se usan todas las salas %s" % usos)
	ok(str(Generador.crear(77, catalogo)) == str(Generador.crear(77, catalogo)), "misma semilla, mismo mapa")
	ok(Partida.limpiar_codigo("ab-c 1x") == "ABCX" and Partida.semilla_de("AB") != Partida.semilla_de("BA"), "códigos")

# Recorre el mapa como un jugador: sin el azul no se pasa la puerta.
func _valido(m: Dictionary) -> bool:
	if m.is_empty(): return false
	var vistas := {Vector2i.ZERO: true}
	var colores := {}
	for vuelta in 2:
		var cola := vistas.keys()
		while cola:
			var c = cola.pop_back()
			if m[c].color: colores[m[c].color] = true
			if vuelta == 0 and m[c].tipo == "puerta": continue
			for d in Generador.PASO:
				if m[c].salidas & d:
					var v = c + Generador.PASO[d]
					if not m.has(v) or not m[v].salidas & Generador.OPUESTA[d]: return false
					if not vistas.has(v):
						vistas[v] = true
						cola.append(v)
		if vuelta == 0 and colores.keys() != ["azul"]: return false
	return vistas.size() == m.size() and colores.size() == 3

func esperar(n: int) -> void:
	for i in n: await get_tree().physics_frame

func sala() -> Node:
	return get_tree().current_scene

func _recorrer() -> void:
	# Fuera de la escena actual, para sobrevivir a los cambios de sala.
	var raiz := get_tree().root
	get_parent().remove_child(self)
	raiz.add_child(self)
	Partida.nueva("VTRAL7")
	await esperar(5)
	var codigo := Partida.codigo
	var final: Vector2i
	for c in Partida.mapa:
		if Partida.mapa[c].tipo == "final": final = c
	await _visitar(0)
	ok(errores.is_empty(), "todas las salas conectan %s" % [errores])
	ok(Partida.visitadas.size() == Partida.mapa.size(), "%d salas visitadas" % Partida.visitadas.size())
	ok(Vitral.recuperados.size() == 3, "tres fragmentos")
	ok(PlayerInventory.has_item("double_dash_cooldown"), "el azul da el doble dash")
	ok(Partida.en_curso, "la partida no acaba antes de tiempo")
	Partida._entrar(final, Partida.mapa[final].salidas)
	await esperar(6)
	sala().player.die()
	await esperar(40)
	ok(Partida.muertes == 1, "cuenta las muertes")
	sala().player.global_position = sala().get_node("Altar").position
	await esperar(4)
	ok(not Partida.en_curso and sala().get_node("Altar/Mensaje").visible, "el altar termina la partida")
	print(sala().get_node("Altar/Mensaje/Label").text)
	Partida.nueva(codigo)
	await esperar(5)
	ok(Vitral.recuperados.is_empty() and not PlayerInventory.has_item("double_dash_cooldown") and Partida.muertes == 0,
		"otra partida empieza de cero")
	print("FALLOS: ", fallos)
	get_tree().quit(mini(fallos, 1))

# Visita todas las salas en profundidad, atravesando cada vano de ida y de vuelta.
func _visitar(desde: int) -> void:
	var c: Vector2i = Partida.actual
	var datos: Dictionary = Partida.mapa[c]
	if sala().scene_file_path != datos.ruta or sala().abiertas != datos.salidas: errores.append(c)
	if datos.color:
		sala().player.global_position = sala().get_node("Fragmento").position
		await esperar(4)
		if not Vitral.tiene(datos.color): errores.append([c, "fragmento"])
	for d in Generador.PASO:
		if d == desde or not datos.salidas & d: continue
		await _cruzar(d)
		await _visitar(Generador.OPUESTA[d])
		await _cruzar(Generador.OPUESTA[d])
		if Partida.actual != c: errores.append([c, "vuelta", d])

func _cruzar(d: int) -> void:
	sala().player.global_position = VANOS[d]
	await esperar(6)
	if Partida.entrada != Generador.OPUESTA[d]: errores.append([Partida.actual, "salida", d])
