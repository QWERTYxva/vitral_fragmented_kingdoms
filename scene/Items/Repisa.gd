# Repisa.gd
# Repisa de vidrio: se rompe poco después de pisarla y luego vuelve.
extends StaticBody2D

const AGUANTE := 0.45
const ESPERA := 2.0

var pisada: float = 0.0   # tiempo desde que se pisó
var rota: float = 0.0     # segundos que faltan para volver; 0 = entera

func _physics_process(delta: float) -> void:
	if rota > 0.0:
		rota -= delta
		if rota <= 0.0: reiniciar()
	elif pisada > 0.0:
		pisada += delta
		if pisada > AGUANTE: poner_estado([0.0, ESPERA])
	else:
		for body in $Encima.get_overlapping_bodies():
			if body.is_in_group("Player") and body.is_on_floor() and body.velocity.y >= 0.0:
				pisada = delta
	queue_redraw()

func reiniciar() -> void:
	poner_estado([0.0, 0.0])

func estado():
	return [pisada, rota]

func poner_estado(valor) -> void:
	pisada = valor[0]
	rota = valor[1]
	$CollisionShape2D.set_deferred("disabled", rota > 0.0)

func _draw() -> void:
	if rota > 0.0:
		for x in range(-15, 16, 6):
			draw_rect(Rect2(x, 0, 2, 1), Color("4d4466"))
		return
	var dx := float(int(pisada * 40.0) % 2) if pisada > 0.0 else 0.0
	draw_rect(Rect2(-16 + dx, 0, 32, 6), Color("0e0a18"))
	for i in 4:
		var tono := Color("a9bfe6") if i % 2 else Color("c9dcf7")
		draw_rect(Rect2(-15 + i * 8 + dx, 1, 6, 4), tono)
		if pisada > 0.0:   # grietas
			draw_rect(Rect2(-13 + i * 8 + dx, 1 + i % 2, 1, 3), Color("0e0a18"))
	draw_rect(Rect2(-16 + dx, 0, 32, 1), Color("ffffff"))
