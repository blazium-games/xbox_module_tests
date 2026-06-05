#!/usr/bin/env python3
"""Port GUT GDK tests to Autowork format for xbox_module_tests."""

import re
import sys
from pathlib import Path

SRC_ROOT = Path(r"d:\ai_platforms\engine_modules\XBOX-Godot-Sample\tests\godot\gdk\tests")
DST_ROOT = Path(r"d:\ai_platforms\engine_modules\xbox_module_tests\tests")

SKIP_FILES = {
    "bootstrap/run_skip_when_check_only.gd",
    "bootstrap/run_initialize_on_startup_false.gd",
    "bootstrap/run_initialize_on_startup_true.gd",
    "bootstrap/run_auto_add_primary_user_false.gd",
    "bootstrap/run_auto_add_primary_user_true.gd",
}

# Packaging tests that depend on GDScript addon internals - use adapted stubs.
SKIP_PACKAGING = {
    "packaging/test_wdapp_manager.gd",
    "packaging/test_tutorial_wizard_state.gd",
    "packaging/test_packaging_content_preparer.gd",
    "packaging/test_packaging_plugin_lifecycle.gd",
    "packaging/test_packaging_result.gd",
    "packaging/test_packaging_service.gd",
    "packaging/test_packaging_settings_store.gd",
    "packaging/test_headless_runner.gd",
    "packaging/test_makepkg_executor.gd",
    "packaging/test_packaging_cli.gd",
    "packaging/test_packaging_config_resolver.gd",
    "packaging/test_packaging.gd",
    "packaging/test_gdkpkg_forwarder.gd",
    "packaging/test_config_import_plugin.gd",
    "packaging/test_game_config_manager.gd",
    "packaging/test_export_preset_catalog.gd",
}


def transform(content: str, rel_path: str) -> str:
    content = content.replace(
        'extends "res://addons/godot_gdk_tests/gdk_test_base.gd"',
        'extends "res://tests/support/xbox_test_base.gd"',
    )
    content = re.sub(
        r"const TestEnv = preload\(\"res://addons/godot_gdk_tests/test_env\.gd\"\)\n?",
        "",
        content,
    )
    content = re.sub(
        r"const GDK_BOOTSTRAP_SCRIPT_PATH := .*?\n",
        "",
        content,
    )
    content = re.sub(
        r"const GDK_EXTENSION_PATH := .*?\n",
        "",
        content,
    )

    # assert_not_null(x, "msg") -> assert_true(x != null, "msg")
    content = re.sub(
        r"assert_not_null\(([^,]+),\s*([^)]+)\)",
        r"assert_true(\1 != null, \2)",
        content,
    )
    # assert_not_null(x) without message
    content = re.sub(
        r"assert_not_null\(([^)]+)\)",
        r"assert_true(\1 != null)",
        content,
    )

    # Remove GUT wave comments (optional cleanup)
    content = re.sub(r"^## Wave .*?\n", "", content, flags=re.MULTILINE)

    return content


def main() -> int:
    if not SRC_ROOT.is_dir():
        print(f"Source not found: {SRC_ROOT}", file=sys.stderr)
        return 1

    count = 0
    for src in sorted(SRC_ROOT.rglob("test_*.gd")):
        rel = src.relative_to(SRC_ROOT).as_posix()
        if rel in SKIP_FILES or rel in SKIP_PACKAGING:
            continue
        if rel == "test_packaging.gd":
            continue  # root packaging duplicates packaging/

        dst = DST_ROOT / rel
        dst.parent.mkdir(parents=True, exist_ok=True)
        text = src.read_text(encoding="utf-8")
        dst.write_text(transform(text, rel), encoding="utf-8")
        count += 1
        print(f"Ported {rel}")

    print(f"Done: {count} files")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
