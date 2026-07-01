# Komorebi — Release guide

Desktop game, Godot 4.7 Forward+. Shipped **free** on itch.io as a download for
Windows, macOS, and Linux. This is the repeatable path from a clean checkout to a
published build.

## 0. One-time setup

- **Godot 4.7 stable** on PATH (`godot --version` → `4.7.stable`).
- **Export templates** (needed for CLI builds — ~1.3 GB, once per Godot version):
  ```bash
  godot/tools/install_templates.sh
  ```
  Or in the editor: *Editor ▸ Manage Export Templates ▸ Download and Install*.
- **butler** (itch.io uploader) for publishing:
  ```bash
  brew install butler        # or grab from https://itch.io/docs/butler/
  butler login               # opens a browser once; stores the API key
  ```
  Headless/CI instead: set `BUTLER_API_KEY` (from itch.io ▸ Settings ▸ API keys).

## 1. Verify green before building

```bash
godot/tools/test.sh          # must print ALL TESTS PASS
```

## 2. Build the binaries

```bash
godot/tools/export.sh        # all three presets → dist/{linux,windows,macos}/
godot/tools/export.sh Linux  # or a single preset by name
```

Presets live in `godot/export_presets.cfg`. Outputs:

| Preset            | Output                          |
|-------------------|---------------------------------|
| `Linux`           | `dist/linux/komorebi.x86_64`    |
| `Windows Desktop` | `dist/windows/komorebi.exe`     |
| `macOS`           | `dist/macos/komorebi.zip`       |

`tests/*` and `tools/*` are excluded from the packed game. Binaries are **unsigned** —
acceptable for itch.io downloads (users clear Gatekeeper/SmartScreen once). Sign +
notarize the macOS build only if distributing outside itch.

## 3. Smoke-test each build

Launch the exported binary once, reach the title, start the game, confirm it renders
and quits cleanly. On macOS the first launch needs right-click ▸ Open (unsigned).

## 4. Publish to itch.io

Create the project page at itch.io (kind: *Downloadable*, price: *No payment /
free*). Then push each channel with butler — channels let itch pick the right build
per OS automatically:

```bash
butler push dist/linux   <user>/komorebi:linux
butler push dist/windows <user>/komorebi:windows
butler push dist/macos   <user>/komorebi:macos
butler status <user>/komorebi
```

Replace `<user>` with the itch account name. Re-running `butler push` uploads only the
diff and bumps the build; tag a release with `--userversion 1.0.0`.

## 5. Store page checklist

- [ ] Title, short tagline ("komorebi — la luce fra gli alberi"), description.
- [ ] Cover image (630×500) + 3–5 screenshots (use `godot/tools/shoot.sh`).
- [ ] Trailer (optional).
- [ ] Genre/tags: exploration, atmospheric, relaxing, first-person, zen.
- [ ] Platforms ticked to match the uploaded channels; "This file will be run in
      the browser" **off** (desktop download).
- [ ] Set the page to *Public* when ready.

## Version bumps

Bump `config/version` in `godot/project.godot` and the `application/*version` keys in
`export_presets.cfg`, then re-export and `butler push --userversion <x.y.z>`.
