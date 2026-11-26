@echo off
setlocal EnableExtensions DisableDelayedExpansion
if not defined VICTORY_GAME_DIR set "VICTORY_GAME_DIR=C:\Games\GTA6"
set "runner=%~dp0target\diag\victory.exe"
if not exist "%runner%" (
  echo Build target\diag\victory.exe first. 1>&2
  exit /b 2
)

rem Phase 3-A Experiment (RTX 2080):
rem - Eliminate 79-88 ms/frame BEHIND_PLACED settle via VICTORY_PLACED_ORDER=1
rem - Eliminate 13-22 ms/frame WHY_MOST settle via 4 MiB card_results + LATE_WAIT_LISTS=512
rem - Give ~300 MB free VRAM headroom back to textures (TEXTURE_BUDGET_MB=1700)
set "VICTORY_DISPLAY_MODE=1920x1080"
set "VICTORY_CARD_ROOM_FOR_TARGETS_MB=3072"
set "VICTORY_TEXTURE_ROOM_PERCENT=92"
set "VICTORY_TEXTURE_BUDGET_MB=1700"
set "VICTORY_HELD_LEVELS=1"
set "VICTORY_LEVELS_ON_DEMAND=0"
set "VICTORY_CARD_BUFFERS_MIN_KB=256"
set "VICTORY_CARD_BUFFERS_MB=1024"
set "VICTORY_CARD_WINDOWS_MB=256"
set "VICTORY_PLACED_ORDER=1"
set "VICTORY_LATE_WAIT_LISTS=512"
set "VICTORY_RDNA_FLOAT=7"
set "VICTORY_SHADER_OPT=127"
set "VICTORY_AMBIENT_AIR=1.5"
set "VICTORY_CACHE_DIR=%LOCALAPPDATA%\VIctory\cache-pareto"
set "VICTORY_TEXTURE_NO_WAIT=1"
set "VICTORY_RELAY=2"
set "VICTORY_WIDE_BACK=1"
set "VICTORY_CARD_REHASH_RUNS=1"
set "VICTORY_JOIN_COPIES=1"
set "VICTORY_INDIRECT_WINDOW=1"
set "VICTORY_RELAY_COPY=1"
set "VICTORY_CARD_STEPS=2"
set "VICTORY_INDIRECT_BATCH=2"
set "VICTORY_MAP_THREADS=1"
set "VICTORY_CARD_AWAKE=1"
set "VICTORY_SHOW_AFTER=1"
set "VICTORY_AMBIENT=constant:0.8"
set "VICTORY_TEXTURE_GUARD=0"
set "VICTORY_THIN=0"
set "VICTORY_JOIN_PARTS=0"
set "VICTORY_UPLOAD_AHEAD=1"
set "VICTORY_CARD_SPANS=1"
set "VICTORY_CARD_ACCOUNTING=1"
set "VICTORY_LOG=info"

echo Running RTX 2080 Phase 3-A (PLACED_ORDER + 4 MiB card_results + 512 lists) -> rtx2080-p3a.log
echo Play 30-60s in the same world scene, then close the window.
"%runner%" run "%VICTORY_GAME_DIR%\game_scarlett_master.exe" --console series-x --execute > "%~dp0rtx2080-p3a.log" 2>&1
exit /b %errorlevel%
