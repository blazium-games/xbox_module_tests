# xbox_module_tests

<p align="center"><img src=".github/readme/card.png" width="100%" alt="Microsoft GDK module tests for Blazium Engine"></p>

**Microsoft GDK:** Microsoft GDK for PC and Xbox: Xbox services sign-in and achievements. Off by default.

Main classes: `GDK`, `GDKResult`.

## Watch it run

<a href="https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-xbox-walkthrough.mp4"><img src=".github/readme/results.png" width="100%" alt="The Microsoft GDK tests running on Blazium 0.9.83"></a>

Recorded on 2026-12-19 with the released Blazium 0.9.83 editor for Windows (Godot 4.8 line): **76 tests run, 16 checks passing, 85 failing.** [Watch the walkthrough](https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-xbox-walkthrough.mp4) (31 s). It shows the test files, the code of one test and the real run, with nothing typed by hand.

> **Known issue:** The Microsoft GDK module is off by default. On the released 0.9.83 editor, which is built without it, 85 asserts fail because the GDK singleton is missing. Build with `module_xbox_module_enabled=yes` and the GDK installed to run these tests for real.

Run the same tests yourself from this folder. The [Blazium CLI](https://blazium.app/download/cli) downloads the exact editor version and gives you its path, so you test on the same build as the recording:

```bash
blazium-cli install 0.9.83
"$(blazium-cli editors path 0.9.83)" --headless --path . -s run_tests.gd
```

In PowerShell:

```powershell
blazium-cli install 0.9.83
& (blazium-cli editors path 0.9.83) --headless --path . -s run_tests.gd
```

To try another build, install it by version number (`blazium-cli install <version>`) and pass that number to `editors path`. `blazium-cli editors` lists what you have installed.

Read more: [Microsoft GDK on the Blazium blog](https://blazium.app/news/gdk-module).

Autowork integration tests for the native Blazium [`xbox_module`](https://github.com/blazium-games/blazium/tree/xbox-module/modules/xbox_module).

Ports GDK coverage from [XBOX-Godot-Sample](https://github.com/blazium-games/XBOX-Godot-Sample) to the engine's built-in Xbox module. Live Xbox Live scenarios are gated on environment variables so CI and local dev can run without credentials.

## Requirements

- Windows (xbox_module is Windows-only)
- [Microsoft Gaming GDK](https://learn.microsoft.com/en-us/gaming/gdk/) installed (default: `C:\Program Files (x86)\Microsoft GDK`)
- Blazium editor build with:
  - `module_xbox_module_enabled=yes`
  - `module_autowork_enabled=yes`

Build Blazium from the [`xbox-module`](https://github.com/blazium-games/blazium/tree/xbox-module) branch:

```powershell
cd path\to\blazium
python -m SCons module_xbox_module_enabled=yes module_autowork_enabled=yes platform=windows target=editor tests=yes windows_subsystem=console -j8
```

GDK runtime DLLs (`Microsoft.Xbox.Services.C.Thunks.dll`, `libHttpClient.dll`, `XCurl.dll`) are staged into `blazium/bin/` automatically when GDK is detected.

## Setup

Clone this repo next to your Blazium checkout (paths in the commands below assume that layout):

```powershell
git clone https://github.com/blazium-games/xbox_module_tests.git
# sibling to blazium/
```

## Running tests

From the project root:

```powershell
..\blazium\bin\blazium.windows.editor.tests.x86_64.exe --headless -s run_tests.gd
```

Or use the console wrapper if present:

```powershell
..\blazium\bin\blazium.windows.editor.tests.x86_64.console.exe --headless -s run_tests.gd
```

### Test tiers

| Tier | Env vars | Description |
|------|----------|-------------|
| 0/1 | *(none)* | Class registration, validation, packaging, runtime lifecycle — no Xbox account |
| Live read | `LIVE_TESTS=1` | Signed-in user flows, achievements, presence, etc. |
| Live write | `LIVE_TESTS=1` and `LIVE_WRITE_TESTS=1` | Stateful Xbox Live writes |

```powershell
$env:LIVE_TESTS = "1"
..\blazium\bin\blazium.windows.editor.tests.x86_64.exe --headless -s run_tests.gd
```

For sandbox testing, see [Microsoft GDK custom-engine PC guidance](https://learn.microsoft.com/en-us/gaming/gdk/docs/gdk-dev/pc-dev/tutorials/get-started-with-custom-engine/gc-get-started-with-custom-engine-pc).

Exit code equals the Autowork failure count (`0` = success).

## Project layout

```
xbox_module_tests/
├── .autoworkconfig.json   # Autowork discovery (tests/**/test_*.gd)
├── run_tests.gd           # Headless entry point
├── MicrosoftGame.config   # Fixture for GDK init-with-config tests
├── project.godot
└── tests/
    ├── support/           # xbox_test_base.gd, test_env.gd
    ├── packaging/         # MicrosoftGame.config / toolchain smoke
    └── test_*.gd          # Service and runtime suites
```

## License

MIT — see [LICENSE](LICENSE).
