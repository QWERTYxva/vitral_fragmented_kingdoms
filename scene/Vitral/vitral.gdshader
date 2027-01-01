shader_type canvas_item;

// Cuánto se ha encendido cada color (azul, rojo, amarillo), de 0 a 1.
uniform vec3 encendido = vec3(0.0);
// Punto desde el que se extiende la luz, en píxeles.
uniform vec2 origen = vec2(160.0, 90.0);

const vec2 PANTALLA = vec2(320.0, 180.0);
const float PIEZA = 30.0;   // tamaño medio de cada cristal
const float PLOMO = 1.0;    // media anchura de las líneas
const float ALCANCE = 400.0;

const vec3 AZUL = vec3(0.13, 0.38, 0.92);
const vec3 ROJO = vec3(0.88, 0.14, 0.24);
const vec3 AMARILLO = vec3(1.1, 0.78, 0.16);

vec2 azar2(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.xx + q.yz) * q.zy);
}

void fragment() {
	vec2 px = floor(UV * PANTALLA) + 0.5;
	vec2 p = px / PIEZA;
	vec2 celda = floor(p);

	// Pieza de cristal más cercana.
	float cerca = 100.0;
	vec2 id = celda;
	vec2 centro = p;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 c = celda + vec2(float(x), float(y));
			vec2 q = c + 0.1 + 0.8 * azar2(c);
			float d = distance(p, q);
			if (d < cerca) { cerca = d; id = c; centro = q; }
		}
	}
	// Distancia al borde con las piezas vecinas: ahí va el plomo.
	float borde = 100.0;
	for (int y = -2; y <= 2; y++) {
		for (int x = -2; x <= 2; x++) {
			vec2 c = id + vec2(float(x), float(y));
			vec2 q = c + 0.1 + 0.8 * azar2(c);
			if (distance(q, centro) > 0.001) {
				borde = min(borde, dot((centro + q) * 0.5 - p, normalize(q - centro)));
			}
		}
	}

	vec2 r = azar2(id + 71.0);
	float tono = mix(0.72, 1.0, r.y);
	vec3 color;
	float progreso;
	if (r.x < 0.36) { color = AZUL; progreso = encendido.x; }
	else if (r.x < 0.68) { color = ROJO; progreso = encendido.y; }
	else { color = AMARILLO; progreso = encendido.z; }

	// La luz avanza desde el origen y enciende las piezas enteras.
	float radio = progreso * ALCANCE;
	float d_origen = distance(centro * PIEZA, origen);
	float luz = progreso >= 1.0 ? 1.0 : clamp((radio - d_origen) / 30.0, 0.0, 1.0);

	// Más claro hacia el centro de la ventana y hacia el borde superior de cada pieza.
	float ventana = 1.0 - 0.45 * smoothstep(40.0, 190.0, distance(px, vec2(160.0, 70.0)));
	float relieve = 1.0 + 0.25 * floor(clamp((centro.y - p.y) * 2.0 + 0.5, 0.0, 1.0) * 3.0) / 3.0;
	vec3 gris = mix(vec3(0.20, 0.21, 0.27), vec3(0.42, 0.44, 0.52), r.y * r.y);
	vec3 vivo = color * tono * 0.62;
	vec3 salida = mix(gris, vivo, luz) * ventana * relieve;
	// Destello en el frente de la luz.
	if (progreso < 1.0) {
		salida += vec3(0.35) * luz * (1.0 - smoothstep(30.0, 90.0, radio - d_origen));
	}
	// Reflejo diagonal del cristal.
	float brillo = step(0.86, fract((px.x + px.y) / 46.0 + r.x * 3.0));
	salida *= 1.0 + 0.16 * brillo;
	// El plomo, y la franja de 4 px que queda bajo la última fila de tiles.
	if (borde * PIEZA < PLOMO || px.y > 176.0) { salida = vec3(0.035, 0.03, 0.055); }
	COLOR = vec4(salida, 1.0);
}
