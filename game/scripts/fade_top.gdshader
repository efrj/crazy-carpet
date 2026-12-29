shader_type canvas_item;

// dissolve a borda superior (mistura com a camada de trás) e, opcionalmente,
// as bordas laterais (crossfade da junta do tiling espelhado com sobreposição)
uniform float fade_top : hint_range(0.0, 0.5) = 0.28;
uniform float fade_edge : hint_range(0.0, 0.3) = 0.0;

void fragment() {
	float a = smoothstep(0.0, fade_top, UV.y);
	if (fade_edge > 0.001) {
		a *= smoothstep(0.0, fade_edge, UV.x) * smoothstep(0.0, fade_edge, 1.0 - UV.x);
	}
	COLOR.a *= a;
}
