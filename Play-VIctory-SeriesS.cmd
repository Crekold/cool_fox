@echo off
setlocal EnableExtensions DisableDelayedExpansion
if not defined VICTORY_GAME_DIR set "VICTORY_GAME_DIR=C:\Games\GTA6"
if not exist "%VICTORY_GAME_DIR%\game_scarlett_master.exe" (
  echo Set VICTORY_GAME_DIR to your own dump folder containing game_scarlett_master.exe. 1>&2
  exit /b 2
)

rem Usage:
rem   Play-VIctory-SeriesS.cmd          -> diag build with full RTX 2080 metrics -> rtx2080-seriess.log
rem   Play-VIctory-SeriesS.cmd release  -> release build for live FPS check
set "runner=%~dp0target\diag\victory.exe"
if /i "%~1"=="release" set "runner=%~dp0target\release\victory.exe"
if not exist "%runner%" (
  echo Build victory.exe first. 1>&2
  exit /b 2
)

set "VICTORY_DISPLAY_MODE=1920x1080"
if not defined VICTORY_UPSCALER set "VICTORY_UPSCALER=6"
if not defined VICTORY_CARD_ROOM_FOR_TARGETS_MB set "VICTORY_CARD_ROOM_FOR_TARGETS_MB=1600"
set "VICTORY_TEXTURE_ROOM_PERCENT=92"
rem Leave VICTORY_TEXTURE_BUDGET_MB unset so resource::room() dynamically uses DXGI VRAM up to 92% with pool/target reserves.
set "VICTORY_HELD_LEVELS=1"
set "VICTORY_LEVELS_ON_DEMAND=0"
set "VICTORY_REUPLOAD_WHEN_FULL=1"
if not defined VICTORY_CARD_BUFFERS_MIN_KB set "VICTORY_CARD_BUFFERS_MIN_KB=64"
if not defined VICTORY_CARD_BUFFERS_MB set "VICTORY_CARD_BUFFERS_MB=1600"
if not defined VICTORY_CARD_WINDOWS_MB set "VICTORY_CARD_WINDOWS_MB=512"
set "VICTORY_PLACED_ORDER=1"
set "VICTORY_LATE_WAIT_LISTS=512"
if not defined VICTORY_RDNA_FLOAT set "VICTORY_RDNA_FLOAT=7"
if not defined VICTORY_SHADER_OPT set "VICTORY_SHADER_OPT=127"
if not defined VICTORY_ALIAS_CAST set "VICTORY_ALIAS_CAST=1"
if not defined VICTORY_AMBIENT set "VICTORY_AMBIENT=constant:0.1"
if not defined VICTORY_AMBIENT_AIR set "VICTORY_AMBIENT_AIR=0.8"
if not defined VICTORY_AMBIENT_SHADE set "VICTORY_AMBIENT_SHADE=1.0,0.6"
if not defined VICTORY_HAIR set "VICTORY_HAIR=1"
if not defined VICTORY_SKIP_RT_SHADOW set "VICTORY_SKIP_RT_SHADOW=1"
if not defined VICTORY_PIPELINE_COMPUTE_WAIT set "VICTORY_PIPELINE_COMPUTE_WAIT=0"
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
if not defined VICTORY_CARD_AWAKE set "VICTORY_CARD_AWAKE=0"
set "VICTORY_SHOW_AFTER=1"
if not defined VICTORY_TEXTURE_GUARD set "VICTORY_TEXTURE_GUARD=0"
set "VICTORY_THIN=0"
set "VICTORY_JOIN_PARTS=0"
if not defined VICTORY_PORT_CONSTANTS set "VICTORY_PORT_CONSTANTS=1"
if not defined VICTORY_PORT_CBV set "VICTORY_PORT_CBV=0"
if not defined VICTORY_PORT_RT set "VICTORY_PORT_RT=1"
if not defined VICTORY_PORT_GUARD set "VICTORY_PORT_GUARD=0"
if not defined VICTORY_PORT_JOURNAL set "VICTORY_PORT_JOURNAL=1"
if not defined VICTORY_LAND_THREADS set "VICTORY_LAND_THREADS=8"
if not defined VICTORY_LIBRARY_STORE_LATER set "VICTORY_LIBRARY_STORE_LATER=1"
set "VICTORY_UPLOAD_AHEAD=1"

if /i "%~1"=="release" (
  set "VICTORY_LOG=warn"
  echo Running RTX 2080 Series S [RELEASE] with all Turing optimizations...
  "%runner%" run "%VICTORY_GAME_DIR%\game_scarlett_master.exe" --console series-s --execute
  exit /b %errorlevel%
)

set "VICTORY_CARD_SPANS=1"
set "VICTORY_LOG=info"
set "logfile=%~dp0rtx2080-seriess.log"
echo Running RTX 2080 Series S [DIAG] with all Turing optimizations -> %logfile%
echo Reach gameplay, check faces/skin/textures/FPS for 10-15s, then close the window.
"%runner%" run "%VICTORY_GAME_DIR%\game_scarlett_master.exe" --console series-s --execute > "%logfile%" 2>&1
exit /b %errorlevel%
