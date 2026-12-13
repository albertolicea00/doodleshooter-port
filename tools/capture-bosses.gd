extends SceneTree

const SCREENSHOT_DIR = "res://../docs/screenshots"
const CARD_SIZE = Vector2i(368, 228)
const BOSS_FILE_NAMES = ["the-doodler.png", "the-eraser.png", "the-inkblot.png",
	"the-ruler.png", "the-compass.png", "the-stapler.png",
	"the-highlighter.png", "the-paper-plane.png", "the-binder.png"]
const PAPER = Color("#fffcf3")
const ENEMY_IDS = ["grunt", "rusher", "bomber", "sniper", "flyer", "heavy", "shield"]
const WEAPON_IDS = ["rifle", "shotgun", "sniper", "katana", "revolver", "smg", "bazooka"]
const COLUMNS = 3

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	var args := OS.get_cmdline_user_args()
	var capture_weapons := "--weapons" in args
	var capture_enemies := "--enemies" in args
	var ids: Array = WEAPON_IDS if capture_weapons else (ENEMY_IDS + PortEnemyDesigns.STATS.keys() if capture_enemies else PortBossDesigns.ROTATION)
	var folder := "weapons" if capture_weapons else ("enemies" if capture_enemies else "bosses")
	var output_dir := ProjectSettings.globalize_path(SCREENSHOT_DIR.path_join(folder)).simplify_path()
	var directory_error := DirAccess.make_dir_recursive_absolute(output_dir)
	if directory_error != OK:
		push_error("Could not create portrait directory: %s" % error_string(directory_error))
		quit(directory_error)
		return
	var sheet_size := Vector2i(CARD_SIZE.x * COLUMNS, CARD_SIZE.y * ceili(float(ids.size()) / COLUMNS))
	root.size = sheet_size.min(Vector2i(1200, 720))
	var sheet := SubViewport.new()
	sheet.size = sheet_size
	sheet.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sheet)
	var page := ColorRect.new()
	page.color = PAPER
	page.size = Vector2(sheet_size)
	sheet.add_child(page)
	for index in ids.size():
		var id: String = ids[index]
		var card := Control.new()
		card.position = Vector2(card_origin(index))
		card.size = Vector2(CARD_SIZE)
		page.add_child(card)
		add_portrait(card, id, "weapons" if capture_weapons else "enemies")
	for frame in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var capture_image := sheet.get_texture().get_image()
	var result := OK
	for index in ids.size():
		var file_name: String = str(ids[index]) + ".png" if capture_enemies or capture_weapons else BOSS_FILE_NAMES[index]
		var path := output_dir.path_join(file_name)
		var card_image := capture_image.get_region(Rect2i(card_origin(index), CARD_SIZE))
		var save_error := card_image.save_png(path)
		if save_error == OK:
			print("Portrait saved to ", path)
		else:
			push_error("Could not save portrait capture to %s: %s" % [path, error_string(save_error)])
			result = save_error
	ReferenceAssets.dispose()
	quit(result)

func card_origin(index: int) -> Vector2i:
	return Vector2i((index % COLUMNS) * CARD_SIZE.x, int(index / COLUMNS) * CARD_SIZE.y)

func add_portrait(card: Control, id: String, collection: String) -> void:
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
	var model := ReferenceAssets.model(collection, id)
	view.add_child(model)
	if collection == "enemies" and id == "scrap_spider":
		model.scale *= float(PortEnemyDesigns.STATS[id].scale)
	var bounds := AABB()
	for child in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := child as MeshInstance3D
		if mesh.is_visible_in_tree():
			var mesh_bounds := mesh.global_transform * mesh.get_aabb()
			bounds = mesh_bounds if not bounds.has_surface() else bounds.merge(mesh_bounds)
	var center := bounds.get_center()
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 1.85 if id == "scrap_spider" else maxf(bounds.size.y * 1.18, bounds.size.x * 0.8)
	view.add_child(camera)
	var angle := Vector3(1.0, 4.3, 4.0) if id == "paper_plane" else Vector3(0.4, 0.12, 5.0)
	if collection == "weapons":
		# Side view with the muzzle (-Z) pointing right.
		var aspect := float(view.size.x) / view.size.y
		camera.size = maxf(bounds.size.y * 1.4, maxf(bounds.size.z, bounds.size.x) * 1.15 / aspect)
		angle = Vector3(5.0, 0.6, 0.0)
	if id == "scrap_spider":
		angle = Vector3(1.1, 2.6, 4.2)
	if id == "pocket_picker":
		angle = Vector3(4.5, 0.6, 1.9)
	camera.position = center + angle
	camera.look_at(center)
	ReferenceAssets.add_camera_outline(camera)
	camera.make_current()
