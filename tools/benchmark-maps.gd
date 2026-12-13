extends SceneTree

const MAIN_GAME = preload("res://scripts/game.gd")
const RESOLUTION = Vector2i(1280, 720)
const WARMUP_FRAMES = 60
const SAMPLE_FRAMES = 180

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Map benchmarking requires a graphical desktop session.")
		quit(1)
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	root.size = RESOLUTION
	var view := SubViewport.new()
	view.size = RESOLUTION
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_2X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var preview := TextureRect.new()
	preview.texture = view.get_texture()
	root.add_child(preview)
	print("Map, Ground width, Ground depth, Mesh instances, Colliders, Draw calls, Median frame ms")
	for map in MAIN_GAME.MAPS:
		await measure_map(view, map.key)
	ReferenceAssets.dispose()
	quit()

func measure_map(view: SubViewport, key: String) -> void:
	var level := DoodleLevel.new()
	view.add_child(level)
	level.set_physics_process(false)
	level.load_map(key)
	var camera := Camera3D.new()
	view.add_child(camera)
	camera.fov = 70
	camera.position = Vector3(68, 42, 92) if key == "jungle" else Vector3(26, 13, 40)
	camera.look_at(Vector3(0, 12, 0) if key == "jungle" else Vector3(0, 3, -6))
	ReferenceAssets.add_camera_outline(camera)
	camera.make_current()
	for frame in WARMUP_FRAMES:
		await RenderingServer.frame_post_draw
	var frame_times: Array[float] = []
	var draw_calls: Array[int] = []
	var previous := Time.get_ticks_usec()
	for frame in SAMPLE_FRAMES:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		frame_times.append((now - previous) / 1000.0)
		draw_calls.append(view.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
		previous = now
	frame_times.sort()
	draw_calls.sort()
	var mid := SAMPLE_FRAMES / 2
	var floor_box: Dictionary = level.data.boxes[0]
	print("%s, %d, %d, %d, %d, %d, %.2f" % [
		key, floor_box.max[0] - floor_box.min[0], floor_box.max[2] - floor_box.min[2],
		level.find_children("*", "MeshInstance3D", true, false).size(),
		level.find_children("*", "CollisionShape3D", true, false).size(),
		draw_calls[mid], (frame_times[mid - 1] + frame_times[mid]) / 2.0,
	])
	camera.free()
	level.free()
