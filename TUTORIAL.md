# Complete Step-by-Step Tutorial: Blender MCP, TouchDesigner MCP, Kinect v2 SLAM & Audio-Reactive LiDAR Room

This tutorial walks through **every single step** we executed on a **MacBook Air (Apple Silicon M5, macOS 26.7.3 Tahoe)** — from wiring MCP servers into Antigravity and Visual Studio Code, to building 3D scenes in Blender 5.3.0, creating a 65,536-grain audio-reactive cosmic sand visualizer in TouchDesigner Pro 2023.11880, compiling `libfreenect2` and `RTAB-Map 0.24.2` natively for Kinect v2 on Apple Silicon, scanning a real room into a 777k-point `.ply`, animating the room with a Metal GLSL spherical audio shockwave, and exporting a full-song `1080×1920 @ 60 FPS` social video.

---

## Table of Contents

1. [Chapter 1 — Blender 5.3.0 MCP Setup & Pink-Glazed 3D Doughnut](#chapter-1--blender-530-mcp-setup--pink-glazed-3d-doughnut)
2. [Chapter 2 — TouchDesigner MCP Setup (macOS Apple Silicon)](#chapter-2--touchdesigner-mcp-setup-macos-apple-silicon)
3. [Chapter 3 — Audio-Reactive Cosmic Neon Sand Visualizer + 3D X/Y/Z Axes](#chapter-3--audio-reactive-cosmic-neon-sand-visualizer--3d-xyz-axes)
4. [Chapter 4 — Kinect v2 Drivers (`libfreenect2`) & Room SLAM (`RTAB-Map 0.24.2`) on Apple Silicon](#chapter-4--kinect-v2-drivers-libfreenect2--room-slam-rtab-map-0242-on-apple-silicon)
5. [Chapter 5 — White Grainy LiDAR Room + Metal GLSL Radial Audio Shockwave](#chapter-5--white-grainy-lidar-room--metal-glsl-radial-audio-shockwave)
6. [Chapter 6 — Full-Song High-Res Vertical 9:16 Export (`1080×1920 @ 60 FPS`)](#chapter-6--full-song-high-res-vertical-916-export-10801920--60-fps)
7. [Appendix — Real-World Gotchas & Fixes Hit During This Session](#appendix--real-world-gotchas--fixes-hit-during-this-session)

---

## Chapter 1 — Blender 5.3.0 MCP Setup & Pink-Glazed 3D Doughnut

### 1.1 Install & Enable `mcp-for-blender` (formerly `blender-mcp`)

The official repo [`ahujasid/blender-mcp`](https://github.com/ahujasid/mcp-for-blender) was renamed to **`mcp-for-blender`** (v2.5.2). Using `/opt/homebrew/bin/uvx` automatically downloads a managed Python `>=3.10` runtime (even when macOS system Python is 3.9.6).

```bash
# 1. Pre-warm uvx & verify detected Blender 5.3 addons path
/opt/homebrew/bin/uvx mcp-for-blender addon-paths

# 2. Install bundled addon -> ~/Library/Application Support/Blender/5.3/scripts/addons/blender_mcp.py
/opt/homebrew/bin/uvx mcp-for-blender install-addon

# 3. Enable blender_mcp persistently in Blender 5.3.0 headlessly
/Applications/Blender.app/Contents/MacOS/Blender --background --python-expr "
import addon_utils, bpy
addon_utils.modules_refresh()
res = addon_utils.enable('blender_mcp', default_set=True, persistent=True)
assert res is not None, 'Failed to enable blender_mcp'
bpy.ops.wm.save_userpref()
print('ENABLED_OK:', res.__name__)
"
```

### 1.2 Register Blender MCP in Antigravity & VS Code

Always use the **absolute path** (`/opt/homebrew/bin/uvx`) so GUI apps don't fail with `spawn uvx ENOENT`:

```bash
# Antigravity CLI -> writes ~/.gemini/config/mcp_config.json
agy mcp add -e BLENDER_HOST=localhost -e BLENDER_PORT=9876 blender -- /opt/homebrew/bin/uvx mcp-for-blender
```

For **Visual Studio Code** (`~/Library/Application Support/Code/User/mcp.json` — note VS Code uses `"servers"` with `"type": "stdio"`, not `"mcpServers"`):

```json
{
  "servers": {
    "blender": {
      "type": "stdio",
      "command": "/opt/homebrew/bin/uvx",
      "args": ["mcp-for-blender"],
      "env": {
        "BLENDER_HOST": "localhost",
        "BLENDER_PORT": "9876"
      }
    }
  }
}
```

Launch Blender (`open -a /Applications/Blender.app`). The addon auto-starts its TCP socket on `127.0.0.1:9876`. In Antigravity CLI, run `/mcp` to load the 12 Blender MCP tools (`get_scene_info`, `execute_blender_code`, `look`, etc.).

### 1.3 Build the Pink-Glazed 3D Doughnut via MCP

Using `execute_blender_code` + visual verification with `look(mode="camera", shading="rendered")` and `look(mode="angles", shading="rendered")`:

1. **Studio Setup**: Clear default `Cube` and `Light`, set `BLENDER_EEVEE` with `AgX - Medium High Contrast`, add a matte warm-cream `Backdrop_Floor` at `z = 0`, 3-point Area lighting (`Key_Light`, `Fill_Light`, `Rim_Light`), and a 50mm hero `Camera`.
2. **Baked Dough (`Donut_Base`)**: Torus (`major_radius=1.0`, `minor_radius=0.42`, flattened `z *= 0.86` with gentle 3D Perlin perturbation + `Subsurf` level 2) shifted so `min_z = 0.0`. Procedural `Mat_Dough` uses `Object Z` absolute distance + `ColorRamp` to create the authentic lighter pale fried middle ring + subtle pore bump.
3. **Pink Glaze (`Donut_Icing`)**: Duplicate `Donut_Base`, delete faces with `center.z < -0.01`, pull boundary & near-boundary rings smoothly downward along multi-harmonic sinusoidal drip waves (`atan2(y, x)`), snap tightly onto `Donut_Base` via `closest_point_on_mesh`, then stack **`Solidify`** (`thickness=0.052`, `offset=1.0`) **before** **`Subsurf`** (`levels=2`) so the drip edge rounds into a pillowy glossy lip.
4. **Rainbow Sprinkles (`Sprinkles`)**: Single shared rounded capsule mesh instanced across 115 Poisson-spaced top-facing icing polygons, oriented tangent to each surface normal, colored via `ShaderNodeObjectInfo → Color` across a 7-color rainbow palette.
5. **Viewport Color Tip**: Blender opens in **Solid** shading by default (which ignores shader nodes and shows gray `diffuse_color`). Set `space.shading.type = 'MATERIAL'` (with `use_scene_lights = True`) AND set matching `material.diffuse_color` values so it looks pink in every shading mode.

![Blender 5.3.0 pink-glazed doughnut with rainbow sprinkles](./assets/01_blender_donut.png)

---

## Chapter 2 — TouchDesigner MCP Setup (macOS Apple Silicon)

### 2.1 Download & Extract the TouchDesigner Bridge (`v2.3.0`)

```bash
mkdir -p "$HOME/Documents/touchdesigner-mcp"
curl -LsSf -o /tmp/touchdesigner-mcp-td.zip \
  "https://github.com/8beeeaaat/touchdesigner-mcp/releases/download/v2.3.0/touchdesigner-mcp-td.zip"
unzip -o -q /tmp/touchdesigner-mcp-td.zip -d "$HOME/Documents/touchdesigner-mcp"
rm -f /tmp/touchdesigner-mcp-td.zip
```

> **CRITICAL**: Never move `mcp_webserver_base.tox` (or `.toe` projects using `/mcp_webserver_base`) away from its sibling `modules/` folder — the WebServer DAT resolves `modules/` relative to `project.folder`.

### 2.2 Register TouchDesigner MCP in Antigravity & VS Code

Include `PATH=/opt/homebrew/bin:...` in `env` so `npx` always locates Homebrew's `node` (`v26+`) from GUI launches:

```bash
agy mcp add -e PATH=/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin touchdesigner -- \
  /opt/homebrew/bin/npx -y touchdesigner-mcp-server@latest
```

Add the matching `"touchdesigner"` block under `"servers"` in `~/Library/Application Support/Code/User/mcp.json`:

```json
"touchdesigner": {
  "type": "stdio",
  "command": "/opt/homebrew/bin/npx",
  "args": ["-y", "touchdesigner-mcp-server@latest"],
  "env": {
    "PATH": "/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"
  }
}
```

### 2.3 Launch TouchDesigner with MCP Pre-Loaded

Opening the `.tox` directly as a document starts a fresh project with `/mcp_webserver_base` already loaded and listening on `http://127.0.0.1:9981`:

```bash
open -a /Applications/TouchDesigner.app "$HOME/Documents/touchdesigner-mcp/mcp_webserver_base.tox"
```

Run `/mcp` in Antigravity CLI to activate all 14 TouchDesigner MCP tools (`get_td_info`, `get_td_nodes`, `execute_python_script`, `get_td_node_errors`, `get_top_image`, etc.).

---

## Chapter 3 — Audio-Reactive Cosmic Neon Sand Visualizer + 3D X/Y/Z Axes

All visualizer operators live under a single top-level **`/audio_visualizer`** (`containerCOMP`) wired to `/perform` (`F1` full-screen).

### 3.1 Multi-Band Audio Analysis (`/audio_visualizer/audio_engine`)

- `audio_in` (`audiofileinCHOP`, `repeat='on'`) loads `~/Downloads/Her's - Under Wraps.mp3` and feeds `audio_vol → audio_out` (`audiodeviceoutCHOP`) for synced playback.
- `mono_mix` (`mathCHOP`, `chanop='avg'`) splits into 3 calibrated frequency lanes merged via `merge_signals.setInputs([...])` into **`audio_signals`**:
  1. **`bass`** (`audiofilterCHOP` Lowpass `130 Hz` → `analyzeCHOP(function='rmspower')` → `lagCHOP(0.03, 0.22)` → `gain=2.2`, clamped `0..1.5`).
  2. **`synth` & `synth_phase`** (`audiofilterCHOP` Bandpass `850 Hz`, `resonance=0.45` → RMS → silky `lagCHOP(0.14, 0.52)` → `gain=2.6`, plus `speedCHOP` integrating `Flowspeed + synth * Synthgain * 0.85` into continuous `synth_phase`).
  3. **`sharp` & `sharp_spike`** (`audiofilterCHOP` Highpass `4000 Hz` → `mathCHOP(preop='pos')` → `analyzeCHOP(function='maximum')` → fast `lagCHOP(0.008, 0.09)` minus slow `lagCHOP(0.06, 0.28)` → `gain=2.4`, clamped `0..1.6`) — cleanly isolates jangly guitar plucks, hi-hats, and sharp overtones without pegging at max.

### 3.2 Evolution: Cosmic Stardust → 65,536 Grainy Sand Lump → Fluid Organic Blob

1. **Initial Stardust (`160×160` = `25,600` motes)**: Built with 32-bit float `noiseTOP` filaments + scatter, cosmic indigo→violet→magenta→cyan `rampTOP`, selective cyan-white sharp-tone sparkles, additive `constantMAT`, and `maximum` feedback trails + 2-stage bloom over a `#000000` void:

   ![Initial 25,600-particle cosmic stardust visualizer](./assets/02_td_cosmic_stardust.png)

2. **Grainy Sand Lump + Sparse Outer Halo (`256×256` = `65,536` ultra-fine grains)**:
   - Generated a per-particle uniform random scalar `density_rand` mapped through `density_ramp` (`lookupTOP`, `rgba32float`) so **~70% of grains pack tightly inside a small sculptural mound** at `(0, 0, 0)` (`radius 0.02..0.19 × 3.6`), ~15% form a powdery transition, and **~15% scatter sparsely far out into the dark void**.
   - Replaced spheres with tiny 3D micro-grains (`boxSOP`, `Dustsize = 0.0029–0.0038`), shortened trails, tightened bloom, and set `cam1.par.near = 2.2` to prevent close-up grain lens clipping:

   ![65,536 grainy cosmic neon sand particles with compact center lump and sparse outer grains](./assets/03_td_grainy_sand_lump.png)

3. **2-Stage Domain-Warped Fluid Motion, Wandering Drift & Non-Uniform Reactivity**:
   - **Domain Warp**: `flow_warp` (`simplex3d`) added to `base_lump` → `warped_coords` → sampled by `flow_field` (`inputConnectors[1]`), creating liquid, asymmetrically folding cosmic tendrils.
   - **Wandering Center Drift (`blob_drift`)**: Smooth Lissajous X/Y/Z drift (`±0.48`) driven by `synth_phase` + `me.time.seconds` so the central blob glides organically inside the room instead of sitting pinned.
   - **Non-Uniform Reactivity Mask (`react_mask`)**: Slowly evolving 3D `react_patch` (`simplex3d`) × `react_rand` (`random`) multiplied onto `expand_delta`, `flow_field`, and `sharp_shimmer` so distant particles react unevenly across pockets.

### 3.3 Crisp, Trail-Free 3D `X`, `Y`, `Z` Coordinate Axes (`/audio_visualizer/render_fx`)

- Built `axis_x_geo` (coral red), `axis_y_geo` (mint green), and `axis_z_geo` (electric blue) using `tubeSOP` (`orient='x'|'y'|'z'`, `±1.25` shafts + outward cone arrowheads) plus camera-facing `axis_*_label` (`textSOP` rotated `ry = 180°` with `lookat = 'cam1'` so `X`, `Y`, `Z` always face upright toward the orbiting camera).
- Rendered in a dedicated **`render_axes`** (`renderTOP`, `geometry='axis_*'`, sharing `cam1`) composited **after** feedback trails (`axes_comp`) so the axes stay razor-sharp with zero trail smearing:

![Grainy sand lump with crisp trail-free red X, green Y, and blue Z axes](./assets/04_td_xyz_axes.png)

---

## Chapter 4 — Kinect v2 Drivers (`libfreenect2`) & Room SLAM (`RTAB-Map 0.24.2`) on Apple Silicon

### 4.1 Verify Kinect v2 on macOS 26 Tahoe USB 3.1

Connect the Kinect v2 to its **12V wall power brick** and plug its USB 3.0 cable into a Thunderbolt/USB4 port via a USB 3.0 (5 Gb/s) adapter. On macOS 26 (Tahoe), use **`SPUSBHostDataType`** (legacy `SPUSBDataType` returns empty):

```bash
system_profiler SPUSBHostDataType | grep -i -E -C 6 "xbox|nui|kinect|microsoft|0x045e"
```

Confirm **`Xbox NUI Sensor`** (`Vendor ID: 0x045e`, `Product ID: 0x02c4`) enumerates at **`Link Speed: 5 Gb/s`**.

### 4.2 Build `OpenKinect/libfreenect2` & `Protonect` Natively (`arm64`)

`libfreenect2` is **not** in `homebrew-core` (only `libfreenect` for Kinect v1 is). Build it natively from source (note `-DCMAKE_POLICY_VERSION_MINIMUM=3.5` for CMake 4.x):

```bash
brew install cmake pkgconf libusb jpeg-turbo glfw

mkdir -p ~/src && git clone --depth 1 https://github.com/OpenKinect/libfreenect2.git ~/src/libfreenect2
mkdir -p ~/src/libfreenect2/build && cd ~/src/libfreenect2/build

cmake .. \
  -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
  -DCMAKE_BUILD_TYPE=RelWithDebInfo \
  -DCMAKE_INSTALL_PREFIX="$HOME/freenect2" \
  -DCMAKE_PREFIX_PATH="/opt/homebrew;/opt/homebrew/opt/jpeg-turbo;/opt/homebrew/opt/glfw;/opt/homebrew/opt/libusb" \
  -DBUILD_EXAMPLES=ON \
  -DENABLE_CUDA=OFF -DENABLE_VAAPI=OFF -DENABLE_TEGRAJPEG=OFF \
  -DLibUSB_INCLUDE_DIR=/opt/homebrew/include \
  -DLibUSB_LIBRARY=/opt/homebrew/lib/libusb-1.0.dylib \
  -DTurboJPEG_INCLUDE_DIR=/opt/homebrew/opt/jpeg-turbo/include \
  -DTurboJPEG_LIBRARY=/opt/homebrew/opt/jpeg-turbo/lib/libturbojpeg.dylib

cmake --build . --target install -j"$(sysctl -n hw.ncpu)"
mkdir -p ~/freenect2/bin && cp bin/Protonect ~/freenect2/bin/Protonect
```

Test live RGB / IR / Depth streaming using the **Apple M5 OpenCL GPU** depth processor (`Ctrl + C` to exit):

```bash
~/freenect2/bin/Protonect cl
```

### 4.3 Build `RTAB-Map 0.24.2` with `Freenect2` Enabled on Apple Silicon

The official pre-built macOS Tahoe `.dmg` of RTAB-Map 0.24.2 only bundles Kinect v1 (`Freenect`), **not** `Freenect2`. Compiling RTAB-Map against Homebrew's pre-built ARM64 dependency bottles + our `~/freenect2` takes ~2.5 minutes on M5:

```bash
# 1. Raise open-files limit (macOS default 256 trips Homebrew with 180 dependency bottles)
ulimit -n 8192
brew install --only-dependencies rtabmap

# 2. Clone RTAB-Map 0.24.2 & apply official upstream OpenCV 5.1 compatibility patch
git clone --depth 1 --branch 0.24.2 https://github.com/introlab/rtabmap.git ~/src/rtabmap
cd ~/src/rtabmap
curl -LsSf "https://github.com/introlab/rtabmap/commit/606d29dfdaac80fde22e9a49120e011b4a2d8bf4.patch?full_index=1" | git apply

# 3. Configure with Freenect2 linked to ~/freenect2 (confirm "With Freenect2 = YES")
mkdir -p ~/src/rtabmap/build && cd ~/src/rtabmap/build
cmake .. \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX="$HOME/rtabmap-app" \
  -DCMAKE_PREFIX_PATH="/opt/homebrew;$HOME/freenect2;/opt/homebrew/opt/qtbase;/opt/homebrew/opt/qtsvg" \
  -Dfreenect2_DIR="$HOME/freenect2/lib/cmake/freenect2" \
  -DWITH_FREENECT2=ON -DWITH_QT=ON -DRTABMAP_QT_VERSION=6 \
  -DWITH_REALSENSE2=OFF -DWITH_PDAL=OFF \
  -DBUILD_EXAMPLES=OFF -DBUILD_TOOLS=OFF -DBUILD_TESTING=OFF

cmake --build . -j"$(sysctl -n hw.ncpu)"

# 4. Ensure @rpath finds ~/freenect2/lib and launch RTAB-Map
install_name_tool -add_rpath "$HOME/freenect2/lib" ~/src/rtabmap/build/bin/rtabmap 2>/dev/null || true
install_name_tool -add_rpath "$HOME/freenect2/lib" ~/src/rtabmap/build/bin/librtabmap_core.dylib 2>/dev/null || true
~/src/rtabmap/build/bin/rtabmap
```

### 4.4 Scan Your Room & Export `room_scan.ply`

1. **Preferences → Source → RGB-D Camera → Driver** → choose **`Freenect2`**.
2. **File → New database…** → click **Start (`▶`)**, sweep slowly across walls, floor, ceiling, and furniture, and return to your starting corner to trigger **loop closure** (green flash).
3. Click **Stop (`■`)**, then **File → Export 3D clouds…**:
   - Check **Assemble clouds**
   - Set **Voxel size** = `0.005–0.01` (5–10 mm)
   - Save as **`~/Documents/room_scan.ply`** (ours produced `777,234` vertices, `24.1 MB`).

---

## Chapter 5 — White Grainy LiDAR Room + Metal GLSL Radial Audio Shockwave

### 5.1 Load, Orient Upright, Center & Metal-Safe Downsample (`/audio_visualizer/room_scan`)

1. **`room_ply_in`** (`pointfileinTOP`): Load `~/Documents/room_scan.ply` with `red='x'`, `green='y'`, `blue='z'`, `alpha='active'` (`882×882` 32-bit float RGBA on Metal).
2. **`room_xform`** (`pointtransformTOP`, `xord='trs'`): Translate by `(+0.35, +0.88, -0.39)` to place the 5th–95th percentile room centroid at `(0, 0, 0)`, rotate **`rx = -90°`** to convert RTAB-Map's Z-up to TouchDesigner's Y-up, and scale by `Roomscale`.
3. **`room_fit`** (`fitTOP`, `512×512`, `rgba32float`, **`inputfiltertype='nearest'`**, **`filtertype='nearest'`**): Downsamples cleanly to **`262,144` exact points** (3× lighter on Metal GPU memory than 777k points, keeping every point sharp without coordinate interpolation!).
4. **White Grainy LiDAR Color (`room_col_mult`)**: `room_grain_rand` (`random`) × `room_grain_cloud` (`simplex3d`, coordinate-mapped from **`room_fit`** — never `room_pos_out`, to avoid cook loops!) × cool-white `room_white_tint` (`0.94, 0.96, 1.00`, alpha = `Roomopacity`).
5. **Point Sprite Geometry (`room_geo`)**: `addSOP` (1 point at origin) → `convertSOP(totype='particlesperpoint', prtype='pointsprites')` + additive `pointspriteMAT` (`attenpscale=0.0`, `pointscale=1.55`) rendered in dedicated **`render_room`** (`0.17 ms`!).

![262,144 white grainy LiDAR room particles wrapping around the fluid cosmic neon pulse](./assets/05_lidar_room_white.png)

### 5.2 Metal 2-Buffer GLSL Non-Uniform Radial Audio Shockwave

The complete Metal-compatible fragment shader is saved in **[shaders/room_pulse.glsl](./shaders/room_pulse.glsl)** and loaded into **`room_pulse_glsl`** (`glslmultiTOP`, `512×512`, `rgba32float`, `numcolorbufs = 2`):

- **Inputs**: `sTD2DInputs[0] = room_fit` (base XYZ + active), `sTD2DInputs[1] = room_col_mult` (white grainy base color).
- **Uniforms**:
  - `uAudio1` = `(bass, synth, synth_phase, sharp)`
  - `uAudio2` = `(sharp_spike, Pulseradius, Displace, me.time.seconds)`
  - `uBlobCenter` = `(blob_drift.r, blob_drift.g, blob_drift.b, Roomopacity)`
- **Outputs**:
  - Buffer `0` (`fragPos`) → `room_pos_out` (radially displaced XYZ + active mask with outlier cutoff `dist > 4.2..5.8`)
  - Buffer `1` (`fragCol`) → `renderselectTOP(top='room_pulse_glsl', index=1)` → `room_col_out` (surging white LiDAR luminance + localized sharp-tone cyan-white shimmer)
- **Performance**: `room_pulse_glsl` cooks in **`0.05–0.16 ms`** on Apple M5 Metal!

![Spherical non-uniform radial audio shockwave sweeping across the white LiDAR room](./assets/06_lidar_radial_shockwave.png)

---

## Chapter 6 — Full-Song High-Res Vertical 9:16 Export (`1080×1920 @ 60 FPS`)

### 6.1 Non-Destructive `Export` Tab & Timeline-Locked Determinism

1. Add a separate **`Export`** custom parameter page (`Exportpreset`, `Exportfile`, `Record`) so your tuned **`Controls`** page is never altered.
2. Bind `render1`, `render_room`, `render_axes`, `void_bg`, and `/audio_visualizer` `w`/`h` dynamically to `Exportpreset`, and set `cam1` horizontal `fov = 44°` / `dist = 8.2` for Vertical 9:16 so the room fills ~80% of the portrait width with pure black void above and below.
3. Replace all `absTime.seconds` expressions with timeline **`me.time.seconds`** so non-realtime offline rendering (`project.realTime = False`) produces identical motion at any render speed.

<p align="center">
  <img src="./assets/07_vertical_social_1080x1920.png" alt="Verified 1080x1920 Vertical 9:16 framing before full-song offline render" width="340" />
</p>

### 6.2 Frame-Accurate Offline ProRes Render (`18,941` Frames @ 60 FPS)

Wire `export_movie` (`moviefileoutTOP`, `videocodec='prores'`, `fps=60`) to `out1` and drop an `executeDAT` (`export_watcher`, `frameend=True`) that automatically stops recording at frame `18941` (`315.68s × 60 fps`), restores `project.realTime = True`, restores `audio_in.par.playmode = 'sequential'`, and un-bypasses `audio_out`.

During offline recording:
- `root.time.rate = 60`, `start = 1`, `end = 18941`, `frame = 1`
- `audio_in.par.playmode = 'locked'` (100% sample-accurate sync to timeline)
- `audio_out.bypass = True` (mutes sped-up speaker audio while rendering faster than real time)
- `project.realTime = False` + `viz.par.Record = True`

On Apple M5, all **`18,941` frames** rendered cleanly in **4m 02s** (`17.2 GB` ProRes master, zero dropped frames).

### 6.3 High-Bitrate Social `.mp4` Transcode with Original Studio Audio

Using `ffmpeg` with `-crf 15` preserves microscopic cosmic sand & LiDAR grain against Instagram/TikTok/YouTube re-compression, while muxing the original untouched `.mp3` directly to `AAC 320 kbps`:

```bash
/opt/homebrew/bin/ffmpeg -y -v warning -stats \
  -i "$HOME/Movies/under_wraps_lidar_vertical_1080x1920.mov" \
  -i "$HOME/Downloads/Her's - Under Wraps.mp3" \
  -map 0:v:0 -map 1:a:0 \
  -c:v libx264 -preset medium -crf 15 -pix_fmt yuv420p \
  -color_primaries bt709 -color_trc bt709 -colorspace bt709 \
  -c:a aac -b:a 320k -ar 48000 \
  -movflags +faststart \
  -shortest \
  "$HOME/Movies/under_wraps_lidar_vertical_1080x1920.mp4"
```

Verify with `ffprobe` and remove the temporary 17.2 GB `.mov`:

```bash
/opt/homebrew/bin/ffprobe -v error \
  -show_entries stream=codec_type,codec_name,width,height,r_frame_rate,pix_fmt,bit_rate,duration \
  -of default=noprint_wrappers=1 \
  "$HOME/Movies/under_wraps_lidar_vertical_1080x1920.mp4"
rm -f "$HOME/Movies/under_wraps_lidar_vertical_1080x1920.mov"
```

---

## Appendix — Real-World Gotchas & Fixes Hit During This Session

| Issue Encountered | Root Cause | Exact Fix Used |
| :--- | :--- | :--- |
| **Blender doughnut looked gray in viewport** | Default 3D Viewport opens in `SOLID` shading, which reads `material.diffuse_color` (gray) instead of shader nodes | Set `space.shading.type = 'MATERIAL'` (`use_scene_lights=True`) and set matching `diffuse_color` on all materials |
| **TD `mergeCHOP` / `compositeTOP` only kept 1 wire** | Calling `inputConnectors[0].connect(src)` in a loop replaces input 0 instead of appending | Use `op.setInputs([op1, op2, ...])` on multi-input CHOPs/TOPs |
| **TD feedback trails exploded to white or went black** | `levelTOP.par.opacity` only scales **Alpha**, not RGB, while `compositeTOP(add)` sums raw RGB; later, `screen` (`1-(1-a)(1-b)`) diverged to `±Inf/NaN` on HDR `>1.0` pixels in `rgba16float` | Decay RGB via `trail_fade.par.brightness1` and use mathematically bounded `compositeTOP(operand='maximum')` |
| **TD `audiofileinCHOP` stopped after one pass** | `repeat` menu uses `'on'`/`'off'` (not `'repeat'`/`'cycle'`) | Set `a_in.par.repeat = 'on'` |
| **macOS 26 `SPUSBDataType` returned empty** | macOS 26 (Tahoe) moved USB enumeration | Use `system_profiler SPUSBHostDataType` or `ioreg -p IOUSB` |
| **`libfreenect2` missing from Homebrew & CMake 4.x error** | `homebrew-core` only has `libfreenect` (Kinect v1); CMake 4.5 rejects legacy `cmake_minimum_required(2.8)` | Build `OpenKinect/libfreenect2` from source with `-DCMAKE_POLICY_VERSION_MINIMUM=3.5` |
| **Official RTAB-Map `.dmg` lacked Kinect v2** | macOS Tahoe `.dmg` only bundles `Freenect` (v1), not `Freenect2` | Install deps (`ulimit -n 8192 && brew install --only-dependencies rtabmap`), apply OpenCV 5.1 commit `606d29df`, build with `-DWITH_FREENECT2=ON` |
| **TD `pointspriteMAT` rendered blank on Metal** | `convertSOP(totype='part')` + `attenpscale=1.0` without `PointScale` attribute collapsed point size to `0` | Use `convertSOP(totype='particlesperpoint', prtype='pointsprites')` and `attenpscale = 0.0` |
| **TD crashed on Metal with 777k point sprites** | Instancing all `882×882` (`777,234`) point sprites spiked Metal GPU command buffers | Downsample `room_xform` via `fitTOP(512×512, filtertype='nearest')` → `262,144` crisp points (3× lighter, `<0.2 ms`) |
| **TD MCP returned `NOT_FOUND` after `project.save()` to `~/Documents/`** | `/mcp_webserver_base` resolves `modules/` relative to `project.folder` | Save `.toe` inside `~/Documents/touchdesigner-mcp/room_lidar_visualizer.toe` right beside `modules/` |
| **TD cook dependency loops in `get_td_node_errors`** | `room_grain_cloud` sampled `room_pos_out` (post-GLSL) and `room_mat.pointscale` read `op('render_room').height` | Wire `room_grain_cloud` to pre-GLSL `room_fit` and drive `pointscale` from `parent(2).par.Exportpreset` |
| **Vertical 9:16 looked tiny with giant white dots** | TD `cameraCOMP.par.fov` is horizontal FOV, and scaling `pointscale` by `1920/720` enlarged dots `2.67×` | Set `fov=44°`, `dist=8.2` for 9:16 portrait and keep `pointscale=1.55` at 1080p (`2.9` at 4K) |
