extends Node

const FILE = "user://depths.cfg"
const TEMPO = {"cave":.75,"crypt":1.0,"forge":.5,"frost":.875,"abyss":.625}
var settings := {"master":1.0,"music":.8,"effects":1.0,"mute":false}
var unlocked := false
var world := ""
var boss := false
var tracks := {}
var streams := {}
var cue := AudioStreamPlayer.new()

func _ready() -> void:
	for bus in ["DepthsMusic","DepthsEffects"]:
		if AudioServer.get_bus_index(bus)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,bus)
	var cfg := ConfigFile.new()
	if cfg.load(FILE)==OK:
		for key in settings:
			settings[key] = cfg.get_value("audio",key,settings[key])
	_apply()
	cue.bus = "DepthsEffects"
	cue.volume_db = -15
	add_child(cue)
	for id in TEMPO:
		for suffix in ["","_air","_cue"]:
			var key:String = id+suffix
			streams[key] = load("res://audio/worlds/"+key+".ogg")
	streams.siege = preload("siege.ogg")

func _apply() -> void:
	for key in ["master","music","effects"]:
		settings[key] = clampf(settings[key],0,1)
		var bus := AudioServer.get_bus_index({"master":"Master","music":"DepthsMusic","effects":"DepthsEffects"}[key])
		# Web sample playback updates the gain node when volume changes.
		# Apply mute last so a volume write cannot restore audible output.
		var gain: float = 0.0 if settings.mute else settings[key]
		AudioServer.set_bus_volume_db(bus,linear_to_db(gain))
	AudioServer.set_bus_mute(0,settings.mute)

func set_audio_settings(values:Dictionary) -> void:
	for key in settings:
		if values.has(key):
			settings[key] = values[key]
	_apply()
	var cfg := ConfigFile.new()
	for key in settings:
		cfg.set_value("audio",key,settings[key])
	if cfg.save(FILE)!=OK:
		push_warning("Audio preferences could not be saved")

func bind_combat(combat:Node) -> void:
	for voice in combat.voices:
		voice.bus = "DepthsEffects"

func _input(event:InputEvent) -> void:
	if not unlocked and event.is_pressed() and (event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventKey):
		unlock()

func unlock() -> void:
	if unlocked:
		return
	unlocked = true
	_sync()

func play_cue(id:String) -> void:
	if unlocked:
		cue.stream = streams[id+"_cue"]
		cue.play()

func set_world_audio(id:String,is_boss:bool) -> void:
	if world==id and boss==is_boss:
		return
	world = id
	boss = is_boss
	if unlocked:
		_sync()

func _sync() -> void:
	var wanted := {}
	if TEMPO.has(world):
		wanted[world] = .15
		wanted[world+"_air"] = .045
		# Keep percussion phase locked even while inaudible.
		wanted[world+"_siege"] = .125 if boss else 0.0
	for key in wanted:
		if not tracks.has(key):
			var player := AudioStreamPlayer.new()
			player.bus = "DepthsEffects" if key.ends_with("_air") else "DepthsMusic"
			player.stream = streams.siege if key.ends_with("_siege") else streams[key]
			if key.ends_with("_siege"):
				player.pitch_scale = .5/TEMPO[world]
			player.volume_db = -80
			add_child(player)
			tracks[key] = player
			player.play()
	for key in tracks:
		var player:AudioStreamPlayer = tracks[key]
		var old:Tween = player.get_meta("fade") if player.has_meta("fade") else null
		if old:
			old.kill()
		var fade := create_tween()
		player.set_meta("fade",fade)
		fade.tween_property(player,"volume_linear",wanted.get(key,0.0),.75)
		if not wanted.has(key):
			fade.tween_callback(_retire.bind(key))

func _retire(key:String) -> void:
	tracks[key].queue_free()
	tracks.erase(key)
