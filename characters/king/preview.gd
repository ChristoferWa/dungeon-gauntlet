extends SceneTree
# Development preview. Read the original GLBs outside the game's import pipeline.
const SETS := ["Dawn", "Ash", "Thorn"]
const CLIPS := ["FIGHTIDLE", "WALK_player", "run_player", "Player_Sneak", "A_Pose"]
var actor: Node3D
var player: AnimationPlayer
var selected := 0
var motion := 0
var title: Label

func _initialize() -> void:
    start.call_deferred()

func start() -> void:
    if "--check" in OS.get_cmdline_user_args():
        for i in SETS.size():
            if not load_set(i):
                quit(1)
                return
            for clip in CLIPS:
                player.play(clip)
                player.advance(player.current_animation_length * 0.4)
                if player.current_animation != clip:
                    quit(1)
                    return
            print(SETS[i], " OK, 32 bones and five clips")
        quit()
        return
    root.content_scale_size = Vector2i(480, 800)
    root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
    var camera := Camera3D.new()
    root.add_child(camera)
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.size = 2.85
    camera.position = Vector3(-1.38, 0.56, -4)
    camera.look_at(Vector3.ZERO)
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color("222437")
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color("afb3db")
    env.ambient_light_energy = 1.05
    camera.environment = env
    for data in [[Vector3(-8,175,0),"dbeaff",.74],[Vector3(-38,140,0),"ffdfb6",1.25],
            [Vector3(-20,-50,0),"85daff",1.4],[Vector3(10,-132,0),"d2dcff",1.0]]:
        var light := DirectionalLight3D.new()
        light.rotation_degrees = data[0]
        light.light_color = Color(data[1])
        light.light_energy = data[2]
        root.add_child(light)
    title = Label.new()
    root.add_child(title)
    title.position.y = 25
    title.size.x = 480
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 22)
    for i in 3:
        var button := Button.new()
        root.add_child(button)
        button.position = Vector2(12 + i*155, 722)
        button.size = Vector2(146, 56)
        button.text = ["Armor", "Motion", "Turn"][i]
        button.pressed.connect(change.bind(i))
    if not load_set(0):
        quit(1)

func load_set(index: int) -> bool:
    var doc := GLTFDocument.new()
    var state := GLTFState.new()
    var path := "res://characters/king/%s.glb" % SETS[index]
    if doc.append_from_file(path, state) != OK:
        return false
    var next := doc.generate_scene(state) as Node3D
    if not next:
        return false
    var rigs := next.find_children("*", "Skeleton3D", true, false)
    var players := next.find_children("*", "AnimationPlayer", true, false)
    if rigs.size()!=1 or rigs[0].get_bone_count()!=32 or players.size()!=1:
        next.free()
        return false
    for clip in CLIPS:
        if not players[0].has_animation(clip):
            next.free()
            return false
    if actor:
        actor.free()
    actor = next
    root.add_child(actor)
    selected = index
    player = players[0]
    play_clip()
    return true

func play_clip() -> void:
    var clip: String = CLIPS[motion]
    player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
    player.play(clip)
    if title:
        title.text = SETS[selected] + "   /   " + clip

func change(action: int) -> void:
    match action:
        0: load_set((selected + 1) % SETS.size())
        1:
            motion = (motion + 1) % CLIPS.size()
            play_clip()
        2: actor.rotate_y(PI / 4)
