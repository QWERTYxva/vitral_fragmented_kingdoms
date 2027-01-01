shader_type canvas_item;

// Cuánto se ha encendido cada color (azul, rojo, amarillo), de 0 a 1.
uniform vec3 encendido = vec3(0.0);
// Punto desde el que se extiende la luz, en píxeles.
uniform vec2 origen = vec2(160.0, 90.0);
// R: color al que pertenece el vidrio (0 = piedra o plomo). GB: su centro.
uniform sampler2D mapa : filter_nearest;

const vec2 PANTALLA = vec2(320.0, 180.0);
const float ALCANCE = 400.0;

// Rayo de luz que baja en diagonal desde una ventana.
float rayo(vec2 px, float centro, float ancho) {
	float baja = max(px.y - 60.0, 0.0);
	float d = abs(px.x - centro - baja * 0.45) - ancho - baja * 0.1;
	return step(60.0, px.y) * step(px.y, 176.0) * (step(d, 0.0) * 0.6 + step(d, -6.0) * 0.4);
}

void fragment() {
	vec2 px = floor(UV * PANTALLA) + 0.5;
	vec3 color = texture(TEXTURE, UV).rgb;
	vec3 dato = texture(mapa, UV).rgb;
	int familia = int(round(dato.r * 255.0 / 80.0));

	if (familia > 0) {
		float progreso = familia == 1 ? encendido.x : (familia == 2 ? encendido.y : encendido.z);
		// La luz avanza desde el origen y enciende los vidrios enteros.
		float frente = progreso * ALCANCE - distance(dato.gb * PANTALLA, origen);
		float luz = progreso >= 1.0 ? 1.0 : clamp(frente / 30.0, 0.0, 1.0);
		float l = dot(color, vec3(0.35, 0.5, 0.15));
		vec3 gris = (0.07 + l * 0.72) * vec3(0.93, 0.96, 1.1);
		color = mix(gris, color, luz);
		if (progreso < 1.0) {
			color += vec3(0.35) * luz * (1.0 - smoothstep(30.0, 90.0, frente));
		}
	}

	vec3 apagado = vec3(0.50, 0.52, 0.62);
	color += 0.085 * rayo(px, 54.0, 25.0) * mix(apagado, vec3(0.35, 0.45, 1.3), encendido.x);
	color += 0.085 * rayo(px, 160.0, 38.0) * mix(apagado, vec3(1.3, 0.35, 0.45), encendido.y);
	color += 0.085 * rayo(px, 266.0, 25.0) * mix(apagado, vec3(1.2, 0.85, 0.35), encendido.z);
	COLOR = vec4(color, 1.0);
}
