extends "res://tests/support/xbox_test_base.gd"

const CONFIG_FILE := "MicrosoftGame.config"


func test_config_has_executable_element() -> void:
	var file := FileAccess.open("res://" + CONFIG_FILE, FileAccess.READ)
	assert_true(file != null, "config readable")
	var content := file.get_as_text()
	file.close()
	assert_true(content.contains("<Executable"), "Executable element present")
	assert_true(content.contains("TargetDeviceFamily=\"PC\""), "PC device family set")


func test_inject_target_device_family_on_self_closing_tag() -> void:
	var input := "<Executable Name=\"game.exe\" Id=\"Game\" />"
	var output := input
	if not input.contains("TargetDeviceFamily"):
		output = input.replace("/>", " TargetDeviceFamily=\"PC\"/>")
	assert_true(output.contains("TargetDeviceFamily=\"PC\""), "family injected on self-closing tag")


func test_inject_target_device_family_idempotent() -> void:
	var input := "<Executable Name=\"game.exe\" TargetDeviceFamily=\"PC\" Id=\"Game\" />"
	var output := input
	if not input.contains("TargetDeviceFamily"):
		output = input.replace("/>", " TargetDeviceFamily=\"PC\"/>")
	assert_eq(output, input, "already tagged config unchanged")
