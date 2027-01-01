shader_type spatial;
render_mode diffuse_toon, specular_toon;

uniform vec4 base_color : source_color = vec4(1.0);

void fragment() {
	ALBEDO = base_color.rgb;
	ROUGHNESS = 1.0;
}
