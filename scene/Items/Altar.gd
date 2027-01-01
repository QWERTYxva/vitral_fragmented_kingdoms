# Altar.gd
# En la sala final: con los tres fragmentos se completa el vitral.
extends Area2D

const CLAROS := [Color("468cff"), Color("e83c54"), Color("ffc846")]
const OSCUROS := [Color("2854c8"), Color("a81e40"), Color("de9228")]

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	# Pedestal
	draw_rect(Rect2(-17, 4, 34, 4), Color("7a6c9c"))
	draw_rect(Rect2(-17, 4, 34, 1), Color("d6c7f0"))
	draw_rect(Rect2(-13, 8, 26, 8), Color("4d4466"))
	# Un hueco por fragmento
	for i in 3:
		var tiene: bool = Vitral.tiene(Vitral.COLORES[i])
		var alto: float = -4.0 + (round(sin(Time.get_ticks_msec() / 400.0 + i)) if tiene else 0.0)
		for y in range(-6, 7):
			var w := int(round(3.0 * (1.0 - absf(y) / 7.0)))
			var x := (i - 1) * 10
			var claro: Color = CLAROS[i] if tiene else Color("2a2440")
			var oscuro: Color = OSCUROS[i] if tiene else Color("1c182e")
			draw_rect(Rect2(x - w, alto + y, w, 1), claro)
			draw_rect(Rect2(x, alto + y, w + 1, 1), oscuro)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("Player"): return
	var faltan := Vitral.COLORES.size() - Vitral.recuperados.size()
	$Mensaje.show()
	if faltan > 0:
		$Mensaje/Label.text = "Falta 1 fragmento" if faltan == 1 else "Faltan %d fragmentos" % faltan
		return
	Partida.terminar()
	body.celebrar()
	$Mensaje/Label.text = "¡Vitral completo!\nTiempo %s   Muertes %d\nCódigo %s\nEnter: otra partida" % [
		Partida.tiempo_texto(), Partida.muertes, Partida.codigo]

func _on_body_exited(_body: Node2D) -> void:
	if Partida.en_curso:
		$Mensaje.hide()

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and event.keycode in [KEY_ENTER, KEY_KP_ENTER] and $Mensaje.visible and not Partida.en_curso:
		get_tree().change_scene_to_file(Partida.MENU)
