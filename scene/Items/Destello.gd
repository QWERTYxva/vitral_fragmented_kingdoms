# Destello.gd
# Recarga el dash en el aire. Vuelve a aparecer al rato.
extends Area2D

const ESPERA := 2.5

# Segundos que faltan para volver; 0 = disponible.
var espera: float = 0.0

func _physics_process(delta: float) -> void:
	if espera > 0.0:
		espera = maxf(espera - delta, 0.0)
	else:
		for body in get_overlapping_bodies():
			if body.is_in_group("Player") and body.dashes_used > 0 and not body.is_dead:
				body.recargar_dash()
				espera = ESPERA
	queue_redraw()

func reiniciar() -> void:
	espera = 0.0

func estado():
	return espera

func poner_estado(valor) -> void:
	espera = valor

func _draw() -> void:
	var y0 := roundf(sin(Time.get_ticks_msec() / 300.0))
	for y in range(-6, 7):
		var w := 6 - absi(y)
		if espera > 0.0:   # solo el contorno mientras vuelve
			draw_rect(Rect2(-w, y, 1, 1), Color("7a6c9c"))
			draw_rect(Rect2(w, y, 1, 1), Color("7a6c9c"))
		else:
			draw_rect(Rect2(-w - 1, y0 + y, 2 * w + 3, 1), Color("0e0a18"))
			draw_rect(Rect2(-w, y0 + y, w, 1), Color("f4fff8"))
			draw_rect(Rect2(0, y0 + y, w + 1, 1), Color("7fe8c4"))
