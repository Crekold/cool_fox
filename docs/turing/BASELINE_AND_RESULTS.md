# RTX 2080 (Turing SM75) Optimization Baseline & Experimental Results

- **Base commit:** `81a5b31` (`DoubleGhosty/cool_fox`)
- **Date:** 2026-11-26
- **Hardware:** NVIDIA GeForce RTX 2080 (Turing SM75, 8192 MiB VRAM, DXGI budget ~7.1–7.2 GB, `WaveLaneCountMin/Max = 32/32`, Shader Model 6.8, Mesh Shader Tier 1), AMD Ryzen 7 9800X3D, 32 GB RAM, Windows 11 (`10.0.26300`), NVIDIA Driver `621.35`.

## Implemented Changes on `perf/turing-rtx2080`

1. **NVIDIA float fast-path opt-in** ([crates/victory-shader/src/emit/mod.rs](../../crates/victory-shader/src/emit/mod.rs), [crates/victory-shader/src/emit/lower.rs](../../crates/victory-shader/src/emit/lower.rs)):
   - Allows explicit `VICTORY_RDNA_FLOAT` overrides on non-RDNA hosts (tested with `7` = `MAX_MIN | LEGACY | MED3`, keeping `FRACT` safe for NVIDIA).
2. **Per-submission Top-5 GPU timestamp tracking** ([crates/victory-gpu/src/host/spans.rs](../../crates/victory-gpu/src/host/spans.rs), [crates/victory-gpu/src/host.rs](../../crates/victory-gpu/src/host.rs)):
   - Extends `VICTORY_CARD_SPANS=1` to log the 5 slowest GPU submissions with list counts and bound pipelines without extra RAM or disk capture.
3. **Hotness-aware read-only window residency & eviction** ([crates/victory-gpu/src/shadow.rs](../../crates/victory-gpu/src/shadow.rs)):
   - Configurable `VICTORY_CARD_WINDOWS_PERCENT` (default `93%` instead of hardcoded `80%`), `Shadow::asks` lookup counter, fast 3-frame eviction of unreferenced cold VRAM windows, and heat-per-byte (`asks / len`) promotion of hot read-only RAM windows.
4. **4 MiB card-compare results buffer** ([crates/victory-gpu/src/host.rs](../../crates/victory-gpu/src/host.rs)):
   - Raised `RESULTS` from `1 MiB` to `4 MiB` (1,048,576 pieces) to eliminate `card_results_low` (`WHY_MOST` / `lists in the air`) blocking settles when >50k pieces/frame are in flight.
5. **RTX 2080 tuned launchers**: [Play-VIctory-RTX2080-1080p.cmd](../../Play-VIctory-RTX2080-1080p.cmd), [Play-VIctory-RTX2080-P3A.cmd](../../Play-VIctory-RTX2080-P3A.cmd), [Play-VIctory-RTX2080-ShaderRank.cmd](../../Play-VIctory-RTX2080-ShaderRank.cmd).

## Verified A/B Progression (Live World Scene, Series X Profile)

| Stage | Frame time (`diag`+logs) | FPS | GPU hardware (`spans`) | Longest GPU submit | `>=1 MiB` buffers on CPU | VRAM used / budget | Textures alive |
|---|---|---|---|---|---|---|---|
| Default `Play-VIctory.cmd` (`LEVELS_ON_DEMAND=1`) | ~277–330 ms | ~3.0–3.6 | >250 ms | — | >400 MB/f | **10,217 / 7,151 MB** (+3 GB overflow) | 5,853 |
| `HELD_LEVELS=1`, `LEVELS_ON_DEMAND=0` | 206–262 ms | 3.8–4.8 | 240–251 ms | **103.9 ms** | 349–379 MB/f | 6,938 / 7,136 MB | 13,882 |
| P1-A (`MIN_KB=256, MB=768, WIN=128`) | 146–162 ms | 6.2–6.8 | 162–182 ms | 57.1 ms | 181 MB/f | 7,073 / 7,138 MB | 13,620 |
| P1-B (`TEX=1400, MB=1024, WIN=256`) | **120–137 ms** | **7.3–8.3** | 108–138 ms | 28.3–30.6 ms | **0.0 MB/f** | 6,805 / 7,209 MB | 14,546 |
| P3-A (`PLACED_ORDER=1`, `RESULTS=4MiB`, `LISTS=512`, `TEX=1700`) | 122–139 ms | 7.2–8.2 | **100.9–133.8 ms** | **25.9–33.8 ms** | **0.0 MB/f** | 7,208 / 7,139 MB (tuned to `TEX=1600`) | **16,094** |

- `lists in the air` settle wait dropped from **13.5–22.0 ms → 0.0 ms**.
- `title memory read` settle wait dropped from **79.5–87.9 ms → 60.0 ms**.
- Note: Series X internally renders viewports at `2560x1440` and composites at `3840x2160` regardless of `VICTORY_DISPLAY_MODE`.

## Phase 4 GPU Profiling Findings (`VICTORY_GPU_TIMING=1` + `copystat`)

### Top 5 GPU Submission Groups
1. **8.3–9.9 ms/frame (~10 submits):** 7 BVH skinning compute shaders (`17af15c4015cb4b6`, `24317e785c8688e3`, `4fb416369fc50b6e`, `55679a0547649d0b`, `91b10a73e48b2192`, `b83629b90cd2b7bc`, `c1488f485ad606fb`).
2. **10.4–14.6 ms/frame:** Compute group (`00e6aef268b1ef81`, `03e3e26783a5799b`, `06bb6e728c7c99bf`, `08055d95e9ee79c0`, `0a5d4f9047b3dce4`, `0b66319d2ec8ee68`, ...).
3. **12.5 ms/frame:** Geometry/mesh/vertex group (`0a5ecfee6b79e13b`, `0ea6fac38d096770`, `vertex 1d7b30217b395cd8`, `mesh 97280daf29849c04`).
4. **6.5 ms/frame:** Compute group (`0184869d6e47e5fa`, `022eb4531da1421b`, ...).
5. **4.5 ms/frame:** Compute group (`0c0380d9ec648626`, `0ccc14877cbec21e`, ...).

### Primary Remaining GPU & Runtime Bottlenecks
1. **1,919.13 MB/frame hash-compared on one 174 MB heap:** `0x1350000+0xae00000` is compared **10.5×/frame** to write back only **2.004 MB/frame**; two additional 22–25 MB buffers compare 47 MB/frame with **0.000 MB** written back.
2. **~1,111 global `UAVBarrier(NULL)` flushes/frame:** `793` from title barrier groups (`crates/victory-gpu/src/list.rs:2142`) + `159 × 2 = 318` from indirect argument clamps (`crates/victory-gpu/src/indirect.rs:592`).
3. **CPU write-tracker guard lock contention:** `463 waits = 35.81 ms/frame` across recording threads.
4. **Phase 5 pipeline coverage:** In live gameplay, only **1 shader** failed Wave32 lowering (`compute 02384a60fda6f2d0`, `1.0 draw/frame`). The other `194.6/frame` dropped draws are from the disabled RT BVH builder (`VICTORY_BVH_BUILDER=0`), and `623.9/frame` were cold pipelines still compiling (`being made`).
