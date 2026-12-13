extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var output = ProjectSettings.globalize_path("res://").path_join("../docs/screenshots/touch-layout-editor.png").simplify_path()
	DirAccess.make_dir_recursive_absolute(output.get_base_dir())
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.show_layout_editor()
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	var err = root.get_texture().get_image().save_png(output)
	if err == OK:
		print("Saved: ", output)
	else:
		push_error("Failed: ", err)
	quit(err)
