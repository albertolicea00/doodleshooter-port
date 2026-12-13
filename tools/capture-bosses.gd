extends SceneTree

const OUTPUT_DIR = "res://../docs/screenshots/bosses"
const CARD_SIZE = Vector2i(368, 228)
const FILE_NAMES = ["the-doodler.png", "the-eraser.png", "the-inkblot.png"]
const PAPER = Color("#fffcf3")
const BOSS_IDS = ["boss", "eraser", "inkblot"]

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	var output_dir := ProjectSettings.globalize_path(OUTPUT_DIR).simplify_path()
	var directory_error := DirAccess.make_dir_recursive_absolute(output_dir)
	if directory_error != OK:
		push_error("Could not create boss capture directory: %s" % error_string(directory_error))
		quit(directory_error)
		return
	root.size = Vector2i(CARD_SIZE.x * BOSS_IDS.size(), CARD_SIZE.y)
	root.content_scale_size = root.size
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	var page := ColorRect.new()
	page.color = PAPER
	page.size = Vector2(root.content_scale_size)
	root.add_child(page)
	for index in BOSS_IDS.size():
		var id: String = BOSS_IDS[index]
		var card := Control.new()
		card.position = Vector2(card_origin(index))
		card.size = Vector2(CARD_SIZE)
		page.add_child(card)
		add_portrait(card, id)
	for frame in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var capture_image := root.get_texture().get_image()
	var result := OK
	for index in BOSS_IDS.size():
		var path := output_dir.path_join(FILE_NAMES[index])
		var card_image := capture_image.get_region(Rect2i(card_origin(index), CARD_SIZE))
		var save_error := card_image.save_png(path)
		if save_error == OK:
			print("Boss capture saved to ", path)
		else:
			push_error("Could not save boss capture to %s: %s" % [path, error_string(save_error)])
			result = save_error
	ReferenceAssets.dispose()
	quit(result)

func card_origin(index: int) -> Vector2i:
	return Vector2i(index * CARD_SIZE.x, 0)

func add_portrait(card: Control, id: String) -> void:
	var view := SubViewport.new()
	view.size = Vector2i(360, 220)
	view.own_world_3d = true
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.msaa_3d = Viewport.MSAA_4X
	card.add_child(view)
	var portrait := TextureRect.new()
	portrait.position = Vector2(4, 4)
	portrait.texture = view.get_texture()
	card.add_child(portrait)
	var model := ReferenceAssets.model("enemies", id)
	view.add_child(model)
	var bounds := AABB()
	for child in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := child as MeshInstance3D
		if mesh.is_visible_in_tree():
			var mesh_bounds := mesh.global_transform * mesh.get_aabb()
			bounds = mesh_bounds if not bounds.has_surface() else bounds.merge(mesh_bounds)
	var center := bounds.get_center()
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = maxf(bounds.size.y * 1.18, bounds.size.x * 0.8)
	view.add_child(camera)
	camera.position = center + Vector3(0.4, 0.12, 5.0)
	camera.look_at(center)
	ReferenceAssets.add_camera_outline(camera)
	camera.make_current()
