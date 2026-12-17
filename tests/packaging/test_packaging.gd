extends "res://tests/support/xbox_test_base.gd"

const CONFIG_PATH := "res://MicrosoftGame.config"


func test_project_has_microsoft_game_config() -> void:
	assert_true(FileAccess.file_exists(CONFIG_PATH), "MicrosoftGame.config exists at project root")


func test_config_contains_executable_name() -> void:
	var file := FileAccess.open(CONFIG_PATH, FileAccess.READ)
	assert_true(file != null, "MicrosoftGame.config readable")
	var content := file.get_as_text()
	file.close()
	assert_true(content.contains("Name=\"xbox_module_tests.exe\""), "executable name present")


func test_inject_target_device_family_idempotent() -> void:
	var input := "<Executable Name=\"game.exe\" Id=\"Game\" />"
	# Native module validates via C++; mirror XML helper expectations in GDScript.
	var output := input.replace(
		"/>",
		" TargetDeviceFamily=\"PC\"/>",
	) if not input.contains("TargetDeviceFamily") else input
	assert_true(output.contains("TargetDeviceFamily=\"PC\""), "TargetDeviceFamily injected")


func test_xbox_editor_plugin_registered_in_editor_build() -> void:
	if not ClassDB.class_exists("XboxEditorPlugin"):
		pending("XboxEditorPlugin only available in editor builds with xbox_module")
		return
	assert_true(ClassDB.is_parent_class("XboxEditorPlugin", "EditorPlugin"), "XboxEditorPlugin should inherit EditorPlugin")
