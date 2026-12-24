extends SceneTree

const Mixer = preload("res://audio/worlds/mixer.gd")
var failed := false

func _initialize():
	call_deferred("run")

func check(ok:bool, message:String):
	if not ok:
		failed = true
		push_error(message)

func run():
	var mixer := Mixer.new()
	root.add_child(mixer)
	var original := mixer.settings.duplicate()
	var prefs := {"master":.75,"music":.34,"effects":.62,"mute":true}
	mixer.set_audio_settings(prefs)
	var reload := Mixer.new()
	root.add_child(reload)
	check(reload.settings==prefs and AudioServer.is_bus_mute(0),"Settings reload")
	check(db_to_linear(AudioServer.get_bus_volume_db(0))==0.0,"Muted output gain")
	reload.set_audio_settings(original)
	reload.queue_free()
	mixer.unlock()
	for id in Mixer.TEMPO:
		mixer.set_world_audio(id,false)
		mixer.play_cue(id)
		check(mixer.cue.playing and mixer.cue.stream==mixer.streams[id+"_cue"],"Cue "+id)
		for key in [id,id+"_air",id+"_siege"]:
			check(mixer.tracks[key].playing and mixer.tracks[key].stream!=null,"Playback "+key)
		var track: AudioStreamPlayer = mixer.tracks[id]
		await create_timer(.85).timeout
		check(track.get_playback_position()>0 and mixer.tracks.size()==3,"Playback clock and crossfade "+id)
		mixer.set_world_audio(id,true)
		await create_timer(.85).timeout
		check(mixer.tracks[id]==track and mixer.tracks[id+"_siege"].volume_linear>.1,"Boss stem "+id)
	mixer.set_world_audio("",false)
	await create_timer(1.).timeout
	check(mixer.tracks.is_empty(),"Menu stop")
	mixer.cue.stop()
	OS.delay_msec(100)
	mixer.queue_free()
	await process_frame
	print("World audio failed = ",failed)
	quit(int(failed))
