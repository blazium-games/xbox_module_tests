extends SceneTree

func _initialize() -> void:
	var autowork = ClassDB.instantiate("Autowork")
	root.add_child(autowork)
	autowork.run_tests()
	# Headless Autowork calls SceneTree.quit() from _on_test_over when async tests finish.
