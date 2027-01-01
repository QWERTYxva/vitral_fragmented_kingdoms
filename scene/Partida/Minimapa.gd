# Minimapa.gd
# Salas visitadas, puertas sin explorar y fragmentos vistos.
extends Control

const CELDA := Vector2(7, 5)
const MARGEN := Vector2(6, 5)
const COLORES := {"azul": Color("468cff"), "rojo": Color("e83c54"), "amarillo": Color("ffc846")}

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if Partida.mapa.is_empty(): return
	var conocidas := {}
	for c in Partida.visitadas:
		conocidas[c] = true
		for d in Generador.PASO:
			if Partida.mapa[c].salidas & d:
				conocidas[c + Generador.PASO[d]] = true
	var r := Generador.limites(conocidas)
	var origen := Vector2(size.x - MARGEN.x - r.size.x * CELDA.x, MARGEN.y)
	draw_rect(Rect2(origen - Vector2(2, 2), Vector2(r.size) * CELDA + Vector2(3, 3)), Color(0.04, 0.03, 0.08, 0.8))
	for c in conocidas:
		var sala: Dictionary = Partida.mapa[c]
		var p: Vector2 = origen + Vector2(c - r.position) * CELDA
		var caja := Rect2(p, CELDA - Vector2.ONE)
		if c in Partida.visitadas:
			draw_rect(caja, Color("7a6c9c"))
			if sala.salidas & Generador.DERECHA: draw_rect(Rect2(p + Vector2(6, 2), Vector2(1, 1)), Color("7a6c9c"))
			if sala.salidas & Generador.ABAJO: draw_rect(Rect2(p + Vector2(2, 4), Vector2(2, 1)), Color("7a6c9c"))
			if sala.color != "" and not Vitral.tiene(sala.color):
				draw_rect(Rect2(p + Vector2(2, 1), Vector2(2, 2)), COLORES[sala.color])
			if sala.tipo == "final":
				draw_rect(Rect2(p + Vector2(2, 1), Vector2(2, 2)), Color.WHITE)
		else:
			draw_rect(caja, Color("3a3350"))
		if c == Partida.actual and fmod(Time.get_ticks_msec() / 1000.0, 1.0) < 0.7:
			draw_rect(caja, Color("fff6e0"))
