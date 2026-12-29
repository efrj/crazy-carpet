extends RefCounted
## Tabela de inimigos e chefes do Crazy Carpet (dados, não lógica).
## behavior: sine | diver | hover | tank | teleport | boss_<id>
## Escalas calibradas p/ sprites de até 512px em tela 1280x720.

const ENEMIES: Dictionary = {
	"vulture": {
		"tex": "res://assets/art/enemy_vulture.png", "hp": 1, "speed": 190.0,
		"score": 100, "radius": 26.0, "scale": 0.32, "behavior": "sine",
		"amp": 70.0, "waves": 2.2, "fire": 0.0, "tier": "kill_small",
	},
	"scarab": {
		"tex": "res://assets/art/enemy_scarab.png", "hp": 3, "speed": 110.0,
		"score": 200, "radius": 30.0, "scale": 0.34, "behavior": "tank",
		"fire": 2.4, "shot_speed": 260.0, "tier": "kill_big",
	},
	"genie": {
		"tex": "res://assets/art/enemy_genie.png", "hp": 2, "speed": 140.0,
		"score": 250, "radius": 28.0, "scale": 0.34, "behavior": "teleport",
		"fire": 2.0, "shot_speed": 220.0, "shots": 5, "tier": "kill_small",
	},
	"parrot": {
		"tex": "res://assets/art/enemy_parrot.png", "hp": 1, "speed": 260.0,
		"score": 150, "radius": 24.0, "scale": 0.3, "behavior": "diver",
		"dive_x": 900.0, "dive_speed": 520.0, "fire": 0.0, "tier": "kill_small",
		"flip_h": true,
	},
	"automaton": {
		"tex": "res://assets/art/enemy_automaton.png", "hp": 6, "speed": 70.0,
		"score": 400, "radius": 38.0, "scale": 0.36, "behavior": "hover",
		"hover_x": 1020.0, "fire": 1.8, "shot_speed": 280.0, "tier": "kill_big",
		"flip_h": true,
	},
	"mini_skull": {
		"tex": "res://assets/art/boss_skull.png", "hp": 1, "speed": 230.0,
		"score": 150, "radius": 22.0, "scale": 0.18, "behavior": "diver",
		"dive_x": 1000.0, "dive_speed": 480.0, "fire": 0.0, "tier": "kill_small",
	},
}

const BOSSES: Dictionary = {
	"witch": {
		"name": "BRUXA DA AREIA", "tex": "res://assets/art/boss_witch.png",
		"hp": 90, "score": 5000, "radius": 70.0, "scale": 0.62,
		"behavior": "boss_witch", "tier": "boss_die",
		"flip_h": true, "anchor_x": 1000.0,
	},
	"snake": {
		"name": "SERPENTE DO JARRO", "tex": "res://assets/art/boss_snake.png",
		"hp": 100, "score": 6000, "radius": 78.0, "scale": 0.66,
		"behavior": "boss_snake", "tier": "boss_die",
		"anchor_x": 1050.0,
	},
	"skull": {
		"name": "CAVEIRA DAS NUVENS", "tex": "res://assets/art/boss_skull.png",
		"hp": 115, "score": 7000, "radius": 88.0, "scale": 0.72,
		"behavior": "boss_skull", "tier": "boss_die",
		"anchor_x": 990.0,
	},
	"lips": {
		"name": "BEIJO CÓSMICO", "tex": "res://assets/art/boss_lips.png",
		"hp": 130, "score": 9000, "radius": 92.0, "scale": 0.78,
		"behavior": "boss_lips", "tier": "boss_die",
		"anchor_x": 970.0,
	},
}
