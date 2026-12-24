extends Control

const S = preload("../skin.gd")
const Mixer = preload("res://audio/worlds/mixer.gd")
const DATA = {
	"cave":["Hollow Caverns","A river sings beneath the stone.","52f4ee",3],
	"crypt":["Forgotten Crypt","The dead remember every footfall.","96ffaf",310],
	"forge":["The Molten Forge","The mountain beats like a heart.","ff994b",618],
	"frost":["Frostbound Citadel","Winter has sealed the gates.","9ddfff",926],
	"abyss":["The Abyss","Beyond the veil, a king awaits.","ec96ff",1233]
}
const ROOMS = {"shop":["Merchant","shop"],"campfire":["Campfire","campfire"],"treasure":["Treasure room","treasure"],"event":["Mystery encounter","event"]}
signal completed(kind:String)
signal skipped(kind:String)
signal menu_requested
signal new_run_requested
var audio := Mixer.new()
var page:Control
var motion:Tween
var active := ""

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	size = Vector2(480,800)
	add_child(audio)

func set_world_audio(biome_id:String,is_boss:bool) -> void:
	audio.set_world_audio(biome_id,is_boss)

func set_audio_settings(settings:Dictionary) -> void:
	audio.set_audio_settings(settings)

static func map_texture(biome_id:String) -> AtlasTexture:
	var t := AtlasTexture.new()
	t.atlas = preload("../art/worlds/depths.webp")
	t.region = Rect2(DATA[biome_id][3],40,300,580)
	t.filter_clip = true
	return t

static func backdrop(parent:Control,id:String,dim:=.46) -> TextureRect:
	var art := TextureRect.new()
	art.texture = map_texture(id)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	S.put(parent,art,Rect2(0,0,480,800))
	parent.move_child(art,0)
	art.modulate = Color(dim,dim,dim)
	return art

static func room_header(parent:Control,id:String,room:String) -> Control:
	var c := Control.new()
	S.put(parent,c,Rect2(0,0,480,414))
	c.clip_contents = true
	var accent := Color(DATA[id][2])
	var art := backdrop(c,id,.85)
	art.position.y = -100
	S.panel(c,Rect2(163,165,154,154),S.INK,accent,78,4,14)
	S.pic(c,ROOMS[room][1],Rect2(176,178,128,128))
	S.label(c,DATA[id][0],Rect2(0,319,480,35),23,accent)
	S.label(c,ROOMS[room][0],Rect2(0,350,480,57),40)
	return c

func clear() -> void:
	if motion:
		motion.kill()
	if page:
		# Touch release still traverses this page until input dispatch ends.
		page.hide()
		page.queue_free()
		page = null
	active = ""

func _open(kind:String,id:String) -> void:
	clear()
	active = kind
	page = Control.new()
	S.put(self,page,Rect2(0,0,480,800))
	page.mouse_filter = MOUSE_FILTER_STOP
	backdrop(page,id,1.0 if kind in ["intro","boss","defeated"] else .54)

func show_intro(biome_id:String,act:int) -> void:
	_reveal("intro",biome_id,"ACT  %d" % act,DATA[biome_id][0],DATA[biome_id][1])

func show_boss_intro(biome_id:String,boss_name:String) -> void:
	_reveal("boss",biome_id,"BOSS ENCOUNTER",boss_name,DATA[biome_id][0])

func show_boss_defeated(biome_id:String,boss_name:String) -> void:
	_reveal("defeated",biome_id,"BOSS DEFEATED",boss_name,"The path opens.")

func _reveal(kind:String,id:String,badge:String,title:String,line:String) -> void:
	_open(kind,id)
	audio.play_cue(id)
	var accent := Color(DATA[id][2])
	var card := Control.new()
	S.put(page,card,Rect2(0,498,480,195))
	S.panel(card,Rect2(14,0,452,169),Color("100f26e8"),accent,24,3,10)
	S.panel(card,Rect2(118,-22,244,45),S.PANEL,S.GOLD,22)
	S.label(card,badge,Rect2(118,-22,244,45),23,S.GOLD)
	S.label(card,title,Rect2(20,25,440,92),42 if title.length()<20 else 32)
	S.label(card,line,Rect2(18,110,444,40),22,accent)
	S.button(page,"Skip",Rect2(172,718,136,54),_finish.bind(true))
	card.modulate.a = 0
	motion = create_tween()
	motion.tween_property(card,"position:y",457,.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	motion.parallel().tween_property(card,"modulate:a",1,.32)
	motion.tween_interval(1.65)
	motion.tween_property(page,"modulate:a",0,.28)
	motion.tween_callback(_finish.bind(false))

func _finish(early:bool) -> void:
	var kind := active
	clear()
	if early:
		skipped.emit(kind)
	else:
		completed.emit(kind)

func show_settings(id:String) -> void:
	_open("settings",id)
	S.panel(page,Rect2(28,110,424,580),S.PANEL,Color(DATA[id][2]),22,3)
	S.label(page,"Audio",Rect2(0,136,480,68),44,S.GOLD)
	var y := 213
	for key in ["master","music","effects"]:
		S.label(page,key.capitalize(),Rect2(0,y,480,34),24)
		var bar := HSlider.new()
		bar.max_value = 1
		bar.step = .01
		bar.value = audio.settings[key]
		S.put(page,bar,Rect2(74,y+34,332,52))
		bar.mouse_filter = MOUSE_FILTER_STOP
		bar.value_changed.connect(func(v): set_audio_settings({key:v}))
		y += 94
	var mute := CheckButton.new()
	mute.text = "Mute"
	mute.add_theme_font_override("font",S.FONT)
	mute.add_theme_font_size_override("font_size",25)
	mute.button_pressed = audio.settings.mute
	mute.toggled.connect(func(v): set_audio_settings({"mute":v}))
	S.put(page,mute,Rect2(74,503,332,58))
	S.button(page,"Done",Rect2(126,588,228,64),_finish.bind(false),true)

func show_victory(run_summary:Dictionary) -> void:
	_open("victory","abyss")
	audio.play_cue("abyss")
	S.label(page,"THE ABYSSAL KING HAS FALLEN",Rect2(0,28,480,44),23,S.GOLD)
	S.label(page,"Victory!",Rect2(0,62,480,90),68)
	if run_summary.has("gear"):
		var hero := preload("../stage.gd").new()
		page.add_child(hero)
		hero.fighter(0,230,363,172)
		hero.dress(run_summary.gear)
	var lines := PackedStringArray()
	var fields := {"encounters":"Encounters cleared","acts":"Acts completed","gold":"Gold collected","relics":"Relics collected","duration":"Run time"}
	for key in fields:
		if run_summary.has(key):
			lines.append("%s   •   %s" % [fields[key],run_summary[key]])
	if run_summary.has("equipment"):
		lines.append("Equipped   •   "+", ".join(run_summary.equipment))
	S.panel(page,Rect2(18,391,444,294),S.PANEL,S.GOLD,22,3)
	var scroll := ScrollContainer.new()
	S.put(page,scroll,Rect2(30,409,420,256))
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var info := S.label(scroll,"\n".join(lines),Rect2(0,0,400,252),23)
	info.custom_minimum_size = Vector2(400,252)
	S.button(page,"Main menu",Rect2(20,706,208,65),_leave.bind(false))
	S.button(page,"New run",Rect2(252,706,208,65),_leave.bind(true),true)

func _leave(restart:bool) -> void:
	clear()
	if restart:
		new_run_requested.emit()
	else:
		menu_requested.emit()
