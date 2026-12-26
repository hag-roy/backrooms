// Mueve brazos y piernas de un modelo sin huesos (de pie, brazos abiertos, mirando a +Z)
shader_type spatial;

uniform sampler2D textura : source_color, filter_linear_mipmap;
uniform float h = 1.9;      // altura del modelo
uniform float base = 0.0;
uniform float fase = 0.0;   // avance del paso
uniform float amp = 0.0;    // qué tanto se mueve
uniform float bajar = 0.4;      // cuánto bajar los brazos
uniform float brazo_bajo = 0.2;  // distancia al centro donde empieza el brazo
uniform float brazo_desde = 0.4; // altura mínima del brazo
uniform float alcance = 0.0; // 1 = brazos hacia adelante (monstruo)

vec3 girar_x(vec3 p, vec3 piv, float a) {
	vec3 q = p - piv;
	return piv + vec3(q.x, q.y * cos(a) - q.z * sin(a), q.y * sin(a) + q.z * cos(a));
}

void vertex() {
	vec3 p = VERTEX - vec3(0.0, base, 0.0);
	float x = p.x / h;
	float y = p.y / h;
	float s = sign(x);

	float limite = mix(brazo_bajo, 0.1, smoothstep(0.55, 0.75, y));
	float brazo = smoothstep(limite - 0.015, limite + 0.015, abs(x)) * step(brazo_desde, y) * (1.0 - smoothstep(0.84, 0.87, y));
	vec3 hombro = vec3(s * 0.11 * h, 0.78 * h, 0.0);
	float a = -s * bajar; // baja los brazos
	vec3 q = p - hombro;
	q = vec3(q.x * cos(a) - q.y * sin(a), q.x * sin(a) + q.y * cos(a), q.z) + hombro;
	float giro = s * sin(fase) * amp * 0.6 * (1.0 - alcance) - alcance * 1.35;
	q = girar_x(q, hombro, giro);
	p = mix(p, q, brazo);

	float pierna = (1.0 - smoothstep(0.44, 0.52, y)) * (1.0 - brazo) * smoothstep(0.0, 0.025, abs(x) + step(y, 0.4));
	float rodilla = max(0.0, s * cos(fase + 1.2)) * amp * 0.8 * (1.0 - smoothstep(0.24, 0.3, y));
	q = girar_x(p, vec3(p.x, 0.27 * h, 0.0), rodilla);
	float cadera = -s * sin(fase) * amp * 0.55;
	q = girar_x(q, vec3(p.x, 0.5 * h, 0.0), cadera);
	p = mix(p, q, pierna);

	NORMAL = normalize(mix(NORMAL, girar_x(NORMAL, vec3(0.0), giro), brazo));
	NORMAL = normalize(mix(NORMAL, girar_x(NORMAL, vec3(0.0), cadera), pierna));
	p.y += abs(cos(fase)) * amp * 0.015 * h + sin(TIME * 2.0) * 0.003 * h * y;
	VERTEX = p + vec3(0.0, base, 0.0);
}

void fragment() {
	ALBEDO = texture(textura, UV).rgb;
	ROUGHNESS = 0.7;
}
