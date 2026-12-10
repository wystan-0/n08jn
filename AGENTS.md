# jrkrk

Godot 4.7 **animation** repo, not a game: short Blockbench-style 3D clips are composed in scenes and rendered to PNG/MP4 with Godot Movie Maker in GitHub Actions. There is no gameplay, tests, lint, or export presets; the deliverable is rendered media. Main scene: `node_3d.tscn` (`run/main_scene` in `project.godot`).

## Scenes (each is one clip)

| Scene | Script | Content |
| --- | --- | --- |
| `node_3d.tscn` | `node_3d.gd` | Main clip: shark swim + fade/fly-off |
| `por.tscn` | `por.gd` | Human character + portal-shader reveal |
| `sh.tscn` | `sh.gd` | Alternate shark + portal reveal |

Sequences are hand-sequenced in `_ready()`/`_physics_process()` with `create_tween()`, `await`, and `CanvasLayer/ColorRect` alpha fades; cameras and lighting are baked into each scene.

## Assets and imports

- Models are Blockbench GLTF exports: `hiu.gltf` (shark), `human.gltf`. Textures (`hiu_0.png`, `human_*.png`) are tracked.
- **`node_3d.tscn` and `por.tscn` embed their model meshes/animations**; editing the `.gltf` only affects `sh.tscn`, which instances `res://hiu.gltf`. Re-exporting requires updating the embedded scenes.
- `.import` and `.uid` files are tracked because scenes and `project.godot` reference UIDs. Commit them; never delete or hand-edit. `.godot/` is generated and gitignored — rebuild with `godot --headless --path . --import`.
- Animation names are brittle. Scripts play `"swim "` (trailing space; the `resource_name` is `"swim -loop"`) in `node_3d.gd`/`sh.gd`, and `"animation"` in `por.gd`. Keep these exact when re-importing GLTF.
- Shader (`new_shader.gdshader`) is driven from scripts via `shader_parameter/buka` (0 closed → 1 open); other uniforms are `rusak`, `warna`, `jumlah_piksel`.

## Rendering (the "build")

Rendering runs only in GitHub Actions (manual dispatch):

```sh
gh workflow run render-image.yml -f scene=res://node_3d.tscn -f renderer=gl_compatibility \
  -f frame=2 -f width=1080 -f height=1920
gh workflow run render-video.yml -f scene=res://node_3d.tscn -f renderer=gl_compatibility \
  -f fps=30 -f frames=90 -f width=1080 -f height=1920
```

- Artifacts: `render.png` (image), `video.mp4` (H.264 + AAC), and `render-log` (always uploaded in the video workflow).
- Workflow defaults are `node_3d.tscn`, `gl_compatibility`, 30 fps, a 90-frame cap, and 1080×1920 for video (1920×1080 for image). **`width`/`height` do not change Movie Maker output**: `project.godot` uses `stretch/mode="viewport"`, so renders are always the 1080×1920 viewport; the inputs only size the Xvfb window.
- Scenes should end themselves with `get_tree().quit()`. `frames` is only a safety cap; the workflow encodes however many frames were actually rendered and validates duration against that count. `quit(1)` fails the job.
- The video workflow fails on `SCRIPT ERROR`/`SHADER ERROR`/`USER ERROR` in `render.log` and on an encoded duration mismatch, then uploads `render-log` for debugging.
- Movie Maker needs a real renderer and **cannot run with `--headless`**. CI wraps `godot` in `xvfb-run` with Mesa software drivers (`LIBGL_ALWAYS_SOFTWARE` for GL, lavapipe for Vulkan).
- Output is a `frame%08d.png` sequence starting at frame 0 (frame 0 can be warm-up; image workflow defaults to frame 2) plus `frame.wav` used for the audio track.
- Godot is pinned to **4.7.2** in `.github/actions/setup-godot-render/action.yml`; bump it there, not in the workflows.
- Local equivalent with Godot 4.7 and `xvfb-run`:

```sh
godot --headless --path . --import
xvfb-run -a -s "-screen 0 1080x1920x24" godot --path . \
  --rendering-method gl_compatibility --rendering-driver opengl3 \
  --resolution 1080x1920 --write-movie renders/frame.png \
  --fixed-fps 30 --quit-after 90 --scene res://node_3d.tscn
```

A `--headless` run is still useful to catch scene/script parse errors, but it will not validate shaders or the rendered look.

## Known quirks

- `por.gd` references `$blockbench_export2`, which does not exist in `por.tscn` (only `blockbench_export`), so that scene errors when it tries to `show()` the shark. Confirm the node path before assuming the clip renders.
- `node_3d.gd` runs its sequence from `_physics_process`, re-awaiting a 3 s timer every physics tick, so many timers/tweens can stack.
- `sh.gd` restores `pink.modulate.a = 255`; alpha is 0–1 (effectively opaque, but inconsistent with the other fades).
- Scene files mix `format=4` (`node_3d`, `por`) and `format=3` (`sh`). Do not normalize by hand; let the editor save.
- `project.godot` is editor-generated: prefer the Godot editor over direct edits.
