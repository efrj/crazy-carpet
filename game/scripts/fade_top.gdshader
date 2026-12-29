shader_type canvas_item;

// dissolve a borda superior da faixa (mistura com o fundo distante)
uniform float fade_top : hint_range(0.0, 0.5) = 0.28;

void fragment() {
	COLOR.a *= smoothstep(0.0, fade_top, UV.y);
}
