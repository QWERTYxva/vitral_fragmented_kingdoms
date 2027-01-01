shader_type canvas_item;

// Los píxeles muy saturados azules, rojos o amarillos se ven grises hasta
// que se recupera ese color. El resto del dibujo no cambia.
uniform vec3 encendido = vec3(0.0);

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float maximo = max(c.r, max(c.g, c.b));
	float minimo = min(c.r, min(c.g, c.b));
	if (maximo > 0.3 && (maximo - minimo) / maximo > 0.6) {
		float luz = encendido.y;
		if (c.b > c.r) { luz = encendido.x; }
		else if (c.g > c.r * 0.5) { luz = encendido.z; }
		vec3 gris = (0.30 + 0.62 * dot(c.rgb, vec3(0.4, 0.4, 0.2))) * vec3(0.97, 0.98, 1.1);
		c.rgb = mix(gris, c.rgb, luz);
	}
	COLOR = c;
}
