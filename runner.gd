extends Autowork

func _ready() -> void:
	add_directory("res://tests")
	run_tests()
	get_tree().quit()
