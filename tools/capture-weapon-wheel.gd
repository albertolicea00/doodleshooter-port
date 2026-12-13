extends SceneTree

# Renders the port-only radial weapon wheel with a full starting loadout for the README.

const OUTPUT = "res://../docs/screenshots/weapons/weapon-wheel.png"
const SIZE = Vector2i(480, 480)

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = SIZE
	root.content_scale_size = SIZE
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.transparent_bg = true
	var holder_script := GDScript.new()
	holder_script.source_code = "extends Node3D\nvar player\n"
	holder_script.reload()
	var game := Node3D.new()
	game.set_script(holder_script)
	var player := DoodlePlayer.new()
	game.set("player", player)
	root.add_child(game)
	var wheel := DoodleWeaponWheel.new()
	wheel.game = game
	root.add_child(wheel)
	wheel.set_process(false)
	wheel.visible = true
	wheel.open = true
	wheel.queue_redraw()
	for frame in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var path := ProjectSettings.globalize_path(OUTPUT).simplify_path()
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var result := image.save_png(path)
	if result == OK:
		print("Weapon wheel saved to ", path)
	else:
		push_error("Could not save weapon wheel to %s: %s" % [path, error_string(result)])
	player.free()
	quit(result)
