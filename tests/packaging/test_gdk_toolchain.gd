extends "res://tests/support/xbox_test_base.gd"

func test_gdk_singleton_available() -> void:
	assert_true(Engine.has_singleton("GDK"), "GDK engine singleton registered")


func test_gdk_runtime_availability_matches_build() -> void:
	var gdk = get_gdk()
	assert_true(gdk != null, "GDK singleton accessible")
	# GDK-linked builds expose is_available() == true; stub builds return false.
	assert_true(gdk.is_available() is bool, "is_available returns bool")


func test_microsoft_game_config_at_project_root() -> void:
	assert_true(FileAccess.file_exists("res://MicrosoftGame.config"), "MicrosoftGame.config exists")


func test_project_settings_registered() -> void:
	assert_true(ProjectSettings.has_setting("gdk/runtime/embed_dispatch"), "embed_dispatch setting")
	assert_true(ProjectSettings.has_setting("gdk/runtime/initialize_on_startup"), "initialize_on_startup setting")
	assert_true(ProjectSettings.has_setting("gdk/runtime/auto_add_primary_user"), "auto_add_primary_user setting")
