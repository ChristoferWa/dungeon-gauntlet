extends Node2D
## One canvas item, fixed particle budget and local clock. No gameplay RNG.
const COLORS := {
	&"cave": Color("85faff"), &"crypt": Color("66ffbc"),
	&"forge": Color("ffac42"), &"frost": Color("ffffff"), &"abyss": Color("f688ff")
}
var biome: StringName
var elapsed := 0.0
var pending := 0.0

func _init(id: StringName) -> void:
	biome = id

func _process(delta: float) -> void:
	pending += delta
	if pending >= 1.0 / 30.0:
		elapsed += pending
		pending = 0.0
		queue_redraw()

func _draw() -> void:
	var ink: Color = COLORS[biome]
	for i in 36:
		var seed_angle := i * 2.4
		var phase := fposmod(i * 0.618 + elapsed * (0.06 + i % 5 * 0.011), 1.0)
		var pulse := sin(phase * PI)
		var x := 18.0 + (i * 197 % 444)
		var p := Vector2(x, 475 - phase * 405)
		var radius := 0.9 + (i % 4) * 0.36
		match biome:
			&"cave":
				p.y = 270 - phase * 150
				p.x += 8 * sin(seed_angle + elapsed)
				if i % 4 == 0:
					p.y = 85 + phase * 190
					draw_line(p, p + Vector2.UP * 8, Color(ink, pulse * 0.35), 1.2, true)
			&"crypt":
				p.y = 310 - phase * 190
				p.x += 6 * sin(elapsed * 3 + seed_angle)
				radius *= 1.4 + 0.5 * sin(elapsed * 7 + i)
			&"forge":
				p.x += 11 * sin(seed_angle + elapsed * 2)
				draw_line(p, p + Vector2.DOWN * 5, Color(ink, pulse * 0.38), 1.5, true)
			&"frost":
				p.y = 50 + phase * 510
				p.x += 16 * sin(seed_angle + elapsed * 1.4)
			&"abyss":
				var angle := seed_angle + elapsed * 0.35
				p = Vector2(240, 194) + Vector2(cos(angle), sin(angle) * 0.55) * (75 + i * 4)
		draw_circle(p, radius * 2.6, Color(ink, pulse * 0.12), true, -1, true)
		draw_circle(p, radius, Color(ink, pulse * 0.83), true, -1, true)
