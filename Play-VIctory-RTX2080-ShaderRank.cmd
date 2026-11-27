@echo off
setlocal EnableExtensions DisableDelayedExpansion
if not defined VICTORY_GAME_DIR set "VICTORY_GAME_DIR=C:\Games\GTA6"
set "runner=%~dp0target\diag\victory.exe"
if not exist "%runner%" (
  echo Build target\diag\victory.exe first. 1>&2
  exit /b 2
)

rem Usage:
rem   Play-VIctory-RTX2080-ShaderRank.cmd           -> Series S Top 40 GPU shader ranking -> rtx2080-shaderrank-seriess.log
rem   Play-VIctory-RTX2080-ShaderRank.cmd series-x  -> Series X 1080p Top 40 GPU ranking -> rtx2080-shaderrank.log
set "console=series-s"
set "logfile=%~dp0rtx2080-shaderrank-seriess.log"
if /i "%~1"=="series-x" (
  set "console=series-x"
  set "logfile=%~dp0rtx2080-shaderrank.log"
  if not defined VICTORY_OUTPUT set "VICTORY_OUTPUT=1920x1080"
  if not defined VICTORY_RENDER_SCALE set "VICTORY_RENDER_SCALE=1.0"
  if not defined VICTORY_CARD_ROOM_FOR_TARGETS_MB set "VICTORY_CARD_ROOM_FOR_TARGETS_MB=2200"
) else (
  if not defined VICTORY_CARD_ROOM_FOR_TARGETS_MB set "VICTORY_CARD_ROOM_FOR_TARGETS_MB=1600"
  if not defined VICTORY_UPSCALER set "VICTORY_UPSCALER=6"
)

set "VICTORY_DISPLAY_MODE=1920x1080"
set "VICTORY_TEXTURE_ROOM_PERCENT=92"
set "VICTORY_HELD_LEVELS=1"
set "VICTORY_LEVELS_ON_DEMAND=0"
set "VICTORY_REUPLOAD_WHEN_FULL=1"
if not defined VICTORY_CARD_BUFFERS_MIN_KB set "VICTORY_CARD_BUFFERS_MIN_KB=64"
if not defined VICTORY_CARD_BUFFERS_MB set "VICTORY_CARD_BUFFERS_MB=1600"
if not defined VICTORY_CARD_WINDOWS_MB set "VICTORY_CARD_WINDOWS_MB=512"
if not defined VICTORY_RDNA_FLOAT set "VICTORY_RDNA_FLOAT=7"
set "VICTORY_SHADER_OPT=127"
set "VICTORY_ALIAS_CAST=1"
set "VICTORY_AMBIENT=constant:0.1"
set "VICTORY_AMBIENT_AIR=0.8"
set "VICTORY_AMBIENT_SHADE=1.0,0.6"
if not defined VICTORY_HAIR set "VICTORY_HAIR=1"
if not defined VICTORY_SKIP_RT_SHADOW set "VICTORY_SKIP_RT_SHADOW=1"
set "VICTORY_PIPELINE_COMPUTE_WAIT=0"
set "VICTORY_CACHE_DIR=%LOCALAPPDATA%\VIctory\cache-pareto"
set "VICTORY_TEXTURE_NO_WAIT=1"
set "VICTORY_CARD_REHASH_RUNS=1"
set "VICTORY_JOIN_COPIES=1"
set "VICTORY_INDIRECT_WINDOW=1"
set "VICTORY_INDIRECT_BATCH=2"
set "VICTORY_MAP_THREADS=1"
set "VICTORY_CARD_AWAKE=0"
set "VICTORY_SHOW_AFTER=1"
set "VICTORY_TEXTURE_GUARD=0"
set "VICTORY_THIN=0"
set "VICTORY_JOIN_PARTS=0"
set "VICTORY_PORT_CONSTANTS=1"
set "VICTORY_PORT_CBV=0"
set "VICTORY_PORT_RT=1"
set "VICTORY_PORT_GUARD=0"
set "VICTORY_LIBRARY_STORE_LATER=1"
set "VICTORY_UPLOAD_AHEAD=1"
set "VICTORY_GPU_TIMING=1"
set "VICTORY_D3D12_DRED=1"
set "VICTORY_LOG=info"

echo Running RTX 2080 per-shader hardware GPU profiler [%console%] -> %logfile%
echo Reach the world scene, let ~10-15 frames render, then close the window.
"%runner%" run "%VICTORY_GAME_DIR%\game_scarlett_master.exe" --console %console% --execute > "%logfile%" 2>&1
exit /b %errorlevel%
