# Creative MCP + Kinect v2 LiDAR Audio-Reactive Room Visualizer

> End-to-end Apple Silicon (macOS 26 Tahoe / M5) creative-coding session connecting **Antigravity** and **Visual Studio Code** to **Blender 5.3.0** and **TouchDesigner Pro 2023.11880** via MCP, scanning a real room into a 3D point cloud with a **Kinect v2 + RTAB-Map**, turning the room into **262,144 grainy white LiDAR particles** pulsing around a **65,536-grain fluid cosmic neon audio center**, and exporting a full-song **Vertical 9:16 (`1080×1920 @ 60 FPS`)** social video.

📖 **Want the complete step-by-step build guide, commands, shader math, and Apple Silicon troubleshooting?** Read **[TUTORIAL.md](./TUTORIAL.md)**.

---

## Visual Progression Gallery

| 1. Blender MCP Doughnut (`EEVEE / AgX`) | 2. TouchDesigner Cosmic Stardust | 3. Grainy Sand Lump + Sparse Halo |
| :---: | :---: | :---: |
| ![Blender pink-glazed doughnut with rainbow sprinkles](./assets/01_blender_donut.png) | ![Cosmic neon stardust visualizer in TouchDesigner](./assets/02_td_cosmic_stardust.png) | ![65,536 grainy cosmic sand particles in dark void](./assets/03_td_grainy_sand_lump.png) |

| 4. Trail-Free 3D `X / Y / Z` Axes | 5. Scanned Room as White LiDAR Dust | 6. Non-Uniform Radial Audio Shockwave |
| :---: | :---: | :---: |
| ![Grainy sand lump with red X, green Y, blue Z 3D axes](./assets/04_td_xyz_axes.png) | ![Kinect v2 RTAB-Map room scan styled as 262k white grainy LiDAR particles](./assets/05_lidar_room_white.png) | ![Spherical non-uniform Metal GLSL audio shockwave illuminating the room](./assets/06_lidar_radial_shockwave.png) |

### 7. Final Vertical 9:16 Social Export (`1080×1920 @ 60 FPS`, Full 5:15 Song)

<p align="center">
  <img src="./assets/07_vertical_social_1080x1920.png" alt="Final 1080x1920 60 FPS Vertical 9:16 render for Reels/TikTok/Shorts" width="380" />
</p>

---

## System Architecture

```mermaid
flowchart TB
    subgraph Clients["AI MCP Clients"]
        AGY["Antigravity CLI / IDE<br/>~/.gemini/config/mcp_config.json"]
        VSC["Visual Studio Code<br/>~/Library/Application Support/Code/User/mcp.json"]
    end

    subgraph BlenderStack["Blender 5.3.0 Pipeline"]
        BMCP["mcp-for-blender v2.5.2<br/>(uvx / stdio)"]
        BL["Blender 5.3.0 + blender_mcp.py<br/>(TCP localhost:9876)"]
    end

    subgraph ScanStack["Kinect v2 Room SLAM (Apple Silicon ARM64)"]
        K2["Kinect v2 (Xbox NUI Sensor)<br/>12V Brick + USB 3.1 (5 Gb/s)"]
        F2["libfreenect2 + Protonect<br/>(Apple M5 OpenCL GPU Depth)"]
        RTAB["RTAB-Map 0.24.2<br/>(Compiled with Freenect2 + OpenCV 5.1 Patch)"]
        PLY["room_scan.ply<br/>(777,234 vertices, 24.1 MB)"]
    end

    subgraph TDStack["TouchDesigner Pro 2023.11880 (Metal)"]
        TDMCP["touchdesigner-mcp-server v2.3.0<br/>(npx / stdio)"]
        TD["TouchDesigner + mcp_webserver_base.tox<br/>(HTTP 127.0.0.1:9981)"]
        AUD["audio_engine (MP3 3-Band Analysis)<br/>bass · synth · synth_phase · sharp · sharp_spike"]
        SAND["particle_gpu (256x256 = 65,536 grains)<br/>Fluid Domain Warp + Wandering Drift + Non-Uniform Mask"]
        ROOM["room_scan (512x512 = 262,144 pts)<br/>Point File In + Metal GLSL Radial Shockwave"]
        FX["render_fx (render1 + render_room + render_axes)<br/>Bounded Trails + Soft Bloom + ProRes Export"]
    end

    subgraph ExportStack["High-Res Social Video Pipeline"]
        MOV["Offline Apple ProRes Master (.mov)<br/>18,941 frames @ 60 FPS (0 dropped)"]
        FFM["ffmpeg (libx264 -crf 15 + AAC 320k)<br/>1080x1920 Vertical 9:16 .mp4"]
    end

    AGY & VSC <--> BMCP <--> BL
    AGY & VSC <--> TDMCP <--> TD
    K2 --> F2 --> RTAB --> PLY --> ROOM
    TD --- AUD & SAND & ROOM & FX
    AUD --> SAND & ROOM
    SAND & ROOM --> FX --> MOV --> FFM
```

---

## Hardware & Software Stack Verified

| Layer | Version / Details |
| :--- | :--- |
| **Machine / OS** | MacBook Air Apple Silicon (**M5**), **macOS 26.7.3 (Tahoe)** |
| **Package Managers** | Homebrew `7.0.20` (`/opt/homebrew`), `uv` / `uvx` `0.13.13`, Node.js `v26.13.0` / `npm 11.20.0` |
| **Blender + MCP** | Blender `5.3.0` + `ahujasid/mcp-for-blender` `v2.5.2` (port `9876`) |
| **TouchDesigner + MCP** | TouchDesigner Pro `099.2023.11880` (Metal) + `8beeeaaat/touchdesigner-mcp` `v2.3.0` / API `1.6.1` (port `9981`) |
| **Depth Sensor & SLAM** | Microsoft Kinect v2 (`0x045e:0x02c4`, USB 3.1 `5 Gb/s`) + native `arm64` `OpenKinect/libfreenect2` + `RTAB-Map 0.24.2` |
| **Video Encoding** | TouchDesigner `moviefileoutTOP` (Apple ProRes 60 FPS) + `ffmpeg 9.1` (`libx264` `-crf 15`, `yuv420p`, `AAC 320k`) |

---

## Key Performance & Output Numbers

- **Active 3D Particles Rendered Live**: **`327,680` particles** (`262,144` white LiDAR room grains + `65,536` fluid cosmic neon sand grains) + 3D `X`/`Y`/`Z` axes.
- **Total GPU Render Time (Apple M5 Metal)**: **`~1.3 ms`** (`room_pulse_glsl: 0.16 ms`, `render_room: 0.17 ms`, `render1: 0.54 ms`, `render_axes: 0.43 ms`) — locked **60 FPS**.
- **Final Social Export**: `1080 × 1920` Vertical 9:16, `60 fps`, `5m 15s` (`18,940` frames), `H.264 yuv420p` (`~69.4 Mbps`), `AAC 307 kbps` synced studio audio, `2.6 GB`.

---

## Repository Structure

```text
creative-mcp-lidar-guide/
├── README.md                              # Overview, architecture, and parameter reference
├── TUTORIAL.md                            # Complete 6-chapter tutorial + troubleshooting appendix
├── .gitignore                             # Ignores large local media/point-cloud binaries
├── shaders/
│   └── room_pulse.glsl                    # Metal-safe 2-buffer GLSL radial audio shockwave shader
└── assets/
    ├── 01_blender_donut.png
    ├── 02_td_cosmic_stardust.png
    ├── 03_td_grainy_sand_lump.png
    ├── 04_td_xyz_axes.png
    ├── 05_lidar_room_white.png
    ├── 06_lidar_radial_shockwave.png
    └── 07_vertical_social_1080x1920.png
```

### Local Generated Files on This Mac (Not Committed)

| File / Folder | Purpose |
| :--- | :--- |
| `~/Documents/touchdesigner-mcp/room_lidar_visualizer.toe` | Complete TouchDesigner project (kept next to `modules/` so MCP works on reopen) |
| `~/Documents/room_scan.ply` | Exported 777,234-point Kinect v2 room SLAM point cloud (`24.1 MB`) |
| `~/Movies/under_wraps_lidar_vertical_1080x1920.mp4` | Final full-song `1080×1920 @ 60 FPS` vertical social video (`2.6 GB`) |
| `~/freenect2/` | Native Apple Silicon `libfreenect2` library & `Protonect` test binary |
| `~/src/rtabmap/build/bin/rtabmap` | Native Apple Silicon `RTAB-Map 0.24.2` built with `Freenect2` enabled |

---

## TouchDesigner `/audio_visualizer` Parameter Reference

### `Controls` Tab

| Parameter | Default / Tuned | What It Controls |
| :--- | :---: | :--- |
| `Audiofile` | `Her's - Under Wraps.mp3` | Path to any `.mp3` / `.wav` track |
| `Play` / `Volume` | `True` / `0.68` | Live playback toggle & speaker output gain |
| `Synthgain` | `1.75` | Mid-band synth expansion & smooth fluid flow reactivity |
| `Sharpgain` | `1.63` | High-band transient shimmer & cyan-white sparkle intensity |
| `Flowspeed` | `1.28` | Baseline fluid advection drift speed |
| `Trails` | `0.12` | Bounded `maximum` feedback trail decay (decays cleanly to `#000000`) |
| `Bloom` | `0.64` | Two-stage soft halo glow around cosmic dust clusters |
| `Dustsize` | `0.0029` | Ultra-fine micro-grain scale of central cosmic sand |
| `Showaxes` / `Axisopacity` | `True` / `0.52` | Toggle & opacity of trail-free 3D `X` / `Y` / `Z` axes |
| `Roomfile` / `Roomscale` | `room_scan.ply` / `1.39` | `.ply` point-cloud path & uniform room scale around `(0, 0, 0)` |
| `Roomgrain` / `Roomopacity` | `1.00` / `0.31` | LiDAR sand grain contrast & base white visibility |
| `Pulseradius` / `Displace` | `4.52` / `0.52` | Reach & outward displacement strength of the radial audio shockwave |

### `Export` Tab

| Parameter | Options / Default | What It Controls |
| :--- | :--- | :--- |
| `Exportpreset` | `Vertical 9:16 (1080×1920)`, `Landscape 16:9 (1920×1080)`, `Portrait 4:5 (1080×1350)`, `4K Vertical (2160×3840)`, `4K Landscape (3840×2160)`, `Preview HD (1280×720)` | Dynamically updates all Render TOPs, container dimensions, LiDAR point size, and adaptive vertical/landscape camera framing |
| `Exportfile` | `~/Movies/under_wraps_lidar_vertical_1080x1920.mov` | ProRes master output path |
| `Record` | `False` | Toggles `moviefileoutTOP` recording (`Apple ProRes`, `60 FPS`) |

---

## Quick Reopen & Live Use

1. **Reopen TouchDesigner with MCP intact**:
   ```bash
   open -a /Applications/TouchDesigner.app "$HOME/Documents/touchdesigner-mcp/room_lidar_visualizer.toe"
   ```
2. Press **`F1`** in TouchDesigner for full-screen Perform Mode (**`Esc`** to exit).
3. Select `/audio_visualizer` to live-tune the **`Controls`** and **`Export`** tabs.
4. For the full step-by-step tutorial, see **[TUTORIAL.md](./TUTORIAL.md)**.
