shader_type spatial;
render_mode unshaded, cull_disabled;

uniform int warna : hint_enum("Hitam", "Putih") = 0;
uniform float buka : hint_range(0.0, 1.0) = 0.0;
uniform float rusak : hint_range(0.0, 1.0) = 0.6;
uniform vec2 jumlah_piksel = vec2(32.0, 64.0);
uniform float fps_gerak = 12.0;
uniform float benih = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 kotak = floor(UV * jumlah_piksel);
	vec2 p = (kotak + 0.5) / jumlah_piksel * 2.0 - 1.0;
	float t = floor(TIME * fps_gerak);
	float piksel_x = 2.0 / jumlah_piksel.x;

	// potongan yang kegeser
	float pita = floor(kotak.y / 4.0);
	float kena = step(1.0 - rusak * 0.4, hash(vec2(pita, t + benih)));
	float geser = (hash(vec2(t, pita)) - 0.5) * 0.6 * kena;
	p.x += floor(geser / piksel_x) * piksel_x;

	// bentuk sobekan
	float baris = floor((p.y + 1.0) * 10.0);
	float gerigi = hash(vec2(baris, benih)) - 0.5;
	float lebar = mix(0.04, 0.55, buka) + gerigi * 0.35 * mix(0.2, 1.0, buka);
	float jarak = abs(p.x) - lebar * (1.0 - p.y * p.y);

	// blok nyasar
	vec2 blok = floor(kotak / 3.0);
	bool nyasar = buka > 0.05 && jarak < 0.4
		&& hash(blok + vec2(t, benih)) > 1.0 - rusak * 0.08;

	if (jarak > 0.0 && !nyasar) discard;
	ALBEDO = vec3(float(warna));
}