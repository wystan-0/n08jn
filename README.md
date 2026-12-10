# jrkrk

**This is not a game.** It is a Godot 4.7 animation project: short 3D scenes are
built in Godot and rendered to PNG/MP4 with Godot's Movie Maker mode, usually
from GitHub Actions. There is no gameplay, UI, save system, or export preset.

## What is here

| Path | Purpose |
| --- | --- |
| `node_3d.tscn` / `node_3d.gd` | Main scene: shark swim clip |
| `por.tscn` / `por.gd` | Human character + portal-shader experiment |
| `sh.tscn` / `sh.gd` | Shark + portal variant |
| `hiu.gltf`, `human.gltf` | Blockbench model exports |
| `new_shader.gdshader` | Pixel/tear portal shader |
| `.github/workflows/render-*.yml` | The actual "build": render and encode |

The scenes are experiments and may be unfinished. `node_3d.tscn` is the
project's main scene.

## AI assistance

This is an AI-assisted project: the scripting, workflows, and documentation
were written with help from AI tools. **The animation itself is all made by
hand** — the modeling, posing, keyframes, timing, and lighting are the author's
own work.

## Rendering

Movie Maker writes a lossless PNG sequence (`frame00000000.png`,
`frame00000001.png`, ...) plus a WAV file with the scene audio. The GitHub
Actions workflow then encodes those to an H.264/AAC MP4 with ffmpeg.

The project is portrait **1080x1920** with `stretch/mode="viewport"`, so Movie
Maker output is always the 1080x1920 viewport. The workflow's `width`/`height`
inputs only size the virtual X display; they do not change the video
resolution.

`frames` is a **safety cap**, not a fixed length. A scene can end itself with
`get_tree().quit()`; the workflow encodes however many frames were actually
written. If the scene never quits, `--quit-after` stops it at the cap.

Movie Maker cannot run with `--headless`. On a headless Linux machine, run it
under `xvfb-run` with Mesa software drivers.

### Render with GitHub Actions

```sh
# Video: PNG sequence -> MP4
gh workflow run render-video.yml \
  -f scene=res://node_3d.tscn \
  -f fps=30 \
  -f frames=90

# Single still frame
gh workflow run render-image.yml \
  -f scene=res://node_3d.tscn \
  -f frame=2
```

Download the `video.mp4`, `render.png`, or `render-log` artifact from the run.
The video workflow also fails if Godot logs a script or shader error, or if the
encoded duration does not match the actual frame count.

### Render locally

```sh
# Refresh Godot's import cache first
godot --headless --path . --import

# Render a PNG sequence + WAV (stop early with get_tree().quit(), or at 90 frames)
rm -rf renders
mkdir -p renders
xvfb-run -a -s "-screen 0 1080x1920x24" godot --path . \
  --rendering-method gl_compatibility \
  --rendering-driver opengl3 \
  --resolution 1080x1920 \
  --write-movie renders/frame.png \
  --fixed-fps 30 \
  --quit-after 90 \
  --scene res://node_3d.tscn

# Encode to MP4
ffmpeg -y -framerate 30 -start_number 0 -i renders/frame%08d.png \
  -i renders/frame.wav -af apad -c:a aac -b:a 192k -shortest \
  -vf "pad=ceil(iw/2)*2:ceil(ih/2)*2" \
  -c:v libx264 -preset medium -crf 18 -pix_fmt yuv420p \
  -movflags +faststart video.mp4
```

If Movie Maker did not write `renders/frame.wav`, drop the audio input and the
audio flags from the ffmpeg command.

Requires Godot 4.7.x and ffmpeg. There are no tests or lint steps; validate
changes by importing the project and rendering a short clip.

## License

Free to use, copy, modify, and share for **non-commercial purposes only**.
Commercial use requires permission. Rendered videos and images are covered by
the same non-commercial restriction. See [LICENSE](LICENSE).

This is a source-available non-commercial license, not an OSI-approved open
source license. Third-party material keeps its own license; for example,
`icon.svg` is the Godot Engine logo by Andrea Calabró, licensed
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
