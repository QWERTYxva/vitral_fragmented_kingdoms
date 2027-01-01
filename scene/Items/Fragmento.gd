# Fragmento.gd
# Fragmento de vitral: devuelve un color al mundo y da un poder.
extends Area2D

const PODER := {"azul": "double_dash_cooldown"}   # rojo y amarillo: fase 3
const DIBUJO := {
	"azul": preload("res://assets/SpriteSheets/fragment-Sheet.png"),
	"rojo": preload("res://assets/SpriteSheets/fragment_rojo-Sheet.png"),
	"amarillo": preload("res://assets/SpriteSheets/fragment_amarillo-Sheet.png"),
}

@export_enum("azul", "rojo", "amarillo") var color: String = "azul"

func _ready() -> void:
	$Sprite2D.texture = DIBUJO[color]

func _process(_delta: float) -> void:
	$Sprite2D.frame = int(Time.get_ticks_msec() / 200) % 5

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		Vitral.recuperar(color, get_global_transform_with_canvas().origin)
		if color in PODER:
			PlayerInventory.add_item(PODER[color])
		queue_free()
