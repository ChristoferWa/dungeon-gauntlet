extends Node

const RATE = 22050
var sounds: Dictionary = {}
var voices: Array[AudioStreamPlayer] = []
var cursor: int = 0

func _ready() -> void:
	for i in range(8):
		var player := AudioStreamPlayer.new()
		player.volume_db = -12.0
		add_child(player)
		voices.append(player)

func play_sound(id: String) -> void:
	if not sounds.has(id):
		sounds[id] = synthesize(id)
	var player: AudioStreamPlayer = voices[cursor]
	cursor = (cursor+1)%voices.size()
	player.stream = sounds[id]
	player.play()

func synthesize(id: String) -> AudioStreamWAV:
	var settings: Dictionary = {
		"hit":[.13,180.0,65.0,.72],
		"cleave":[.27,660.0,100.0,.65],
		"pummel":[.14,125.0,50.0,.85],
		"slam":[.24,420.0,85.0,.7],
		"block":[.25,1100.0,450.0,.35],
		"execute":[.32,210.0,42.0,.8],
		"wrath":[.55,110.0,35.0,.72],
		"cast":[.38,310.0,850.0,.05],
		"warning":[.19,150.0,240.0,.16],
		"interrupt":[.22,950.0,130.0,.25],
		"magic":[.30,780.0,170.0,.22],
		"death":[.36,95.0,35.0,.58],
		"loot":[.58,523.0,1046.0,.02]
	}
	var p: Array = settings.get(id,settings["hit"])
	var count := int(float(p[0])*RATE)
	var data := PackedByteArray()
	data.resize(count*2)
	var phase: float = 0.0
	for i in range(count):
		var t: float = float(i)/float(count)
		var frequency: float = lerpf(float(p[1]),float(p[2]),t)
		if id == "loot":
			frequency = 523.25 if t < .33 else (659.25 if t < .66 else 1046.5)
		phase += TAU*frequency/RATE
		var envelope: float = minf(t*55.0,1.0)*pow(1.0-t,1.6)
		var mix: float = float(p[3])
		var noise: float = randf_range(-1.0,1.0)
		var tone: float = sin(phase)*.7+sin(phase*2.71)*.22
		var value: float = (tone*(1.0-mix)+noise*mix)*envelope
		data.encode_s16(i*2,int(clampf(value,-1.0,1.0)*26000))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	return stream
