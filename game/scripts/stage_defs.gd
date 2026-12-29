extends RefCounted
## Tabela das 4 fases: fundos, rolagem, linha do tempo de spawns e chefe.
## Spawn: [tempo_s, tipo, y_fracao(0..1 na faixa de voo), quantidade, intervalo_s].

const PLAY_TOP: float = 195.0
const PLAY_BOTTOM: float = 660.0

const STAGES: Array = [
	{
		"name": "FASE 1 — CIDADE DO DESERTO",
		"far": "res://assets/art/bg_f1_far.jpg",
		"near": "res://assets/art/bg_f1_near.jpg",
		"scroll": 90.0, "near_scroll": 220.0, "duration": 70.0,
		"shot_color": "magenta", "boss": "witch",
		"timeline": [
			[2.0, "vulture", 0.3, 3, 0.8], [8.0, "vulture", 0.6, 3, 0.8],
			[14.0, "scarab", 0.5, 1, 0.0], [18.0, "vulture", 0.2, 2, 0.7],
			[22.0, "parrot", 0.7, 2, 1.0], [28.0, "vulture", 0.5, 4, 0.6],
			[34.0, "scarab", 0.3, 2, 2.0], [40.0, "parrot", 0.4, 3, 0.8],
			[46.0, "vulture", 0.7, 3, 0.7], [52.0, "scarab", 0.6, 2, 2.0],
			[58.0, "parrot", 0.3, 2, 1.0], [63.0, "vulture", 0.5, 4, 0.5],
		],
	},
	{
		"name": "FASE 2 — JARDINS DO PALÁCIO",
		"far": "res://assets/art/bg_f2_far.jpg",
		"near": "res://assets/art/bg_f2_near.jpg",
		"near_tint": "#d1cce0",
		"scroll": 100.0, "near_scroll": 240.0, "duration": 75.0,
		"shot_color": "magenta", "boss": "snake",
		"timeline": [
			[2.0, "parrot", 0.4, 3, 0.7], [8.0, "genie", 0.6, 1, 0.0],
			[13.0, "automaton", 0.3, 1, 0.0], [19.0, "parrot", 0.6, 3, 0.6],
			[25.0, "genie", 0.3, 2, 1.5], [31.0, "vulture", 0.5, 4, 0.5],
			[37.0, "automaton", 0.6, 1, 0.0], [43.0, "parrot", 0.3, 3, 0.6],
			[49.0, "genie", 0.5, 2, 1.2], [55.0, "scarab", 0.4, 2, 1.5],
			[61.0, "automaton", 0.5, 1, 0.0], [66.0, "parrot", 0.6, 4, 0.5],
		],
	},
	{
		"name": "FASE 3 — MARES DE NUVENS",
		"far": "res://assets/art/bg_f3_far.jpg",
		"near": "res://assets/art/bg_f3_near.jpg",
		"scroll": 110.0, "near_scroll": 260.0, "duration": 80.0,
		"shot_color": "cyan", "boss": "skull",
		"timeline": [
			[2.0, "vulture", 0.3, 4, 0.5], [8.0, "genie", 0.5, 2, 1.0],
			[14.0, "scarab", 0.6, 2, 1.2], [20.0, "automaton", 0.3, 1, 0.0],
			[26.0, "parrot", 0.5, 3, 0.5], [32.0, "genie", 0.7, 2, 1.0],
			[38.0, "vulture", 0.4, 4, 0.4], [44.0, "automaton", 0.6, 2, 2.5],
			[51.0, "scarab", 0.3, 2, 1.0], [57.0, "parrot", 0.6, 4, 0.5],
			[63.0, "genie", 0.4, 2, 1.0], [69.0, "vulture", 0.6, 4, 0.4],
		],
	},
	{
		"name": "FASE 4 — ESPAÇO PROFUNDO",
		"far": "res://assets/art/bg_f4_far.jpg",
		"near": "res://assets/art/bg_f4_near.jpg",
		"scroll": 120.0, "near_scroll": 280.0, "duration": 85.0,
		"shot_color": "cyan", "boss": "lips",
		"timeline": [
			[2.0, "parrot", 0.5, 4, 0.4], [7.0, "genie", 0.3, 2, 1.0],
			[12.0, "automaton", 0.5, 2, 2.0], [18.0, "vulture", 0.6, 4, 0.4],
			[24.0, "scarab", 0.4, 3, 1.0], [30.0, "genie", 0.6, 2, 0.8],
			[36.0, "parrot", 0.3, 4, 0.4], [42.0, "automaton", 0.4, 2, 2.0],
			[48.0, "vulture", 0.5, 5, 0.35], [54.0, "genie", 0.5, 3, 0.8],
			[60.0, "scarab", 0.6, 2, 1.0], [66.0, "automaton", 0.6, 1, 0.0],
			[71.0, "parrot", 0.4, 4, 0.4], [77.0, "genie", 0.5, 2, 0.8],
		],
	},
]
