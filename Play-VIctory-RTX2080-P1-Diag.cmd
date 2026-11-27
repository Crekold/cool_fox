@echo off
setlocal EnableExtensions DisableDelayedExpansion
if not defined VICTORY_GAME_DIR set "VICTORY_GAME_DIR=C:\Games\GTA6"
set "runner=%~dp0target\diag\victory.exe"
if not exist "%runner%" (
  echo Build target\diag\victory.exe first. 1>&2
  exit /b 2
)

rem Usage:
rem   Play-VIctory-RTX2080-P1-Diag.cmd            -> baseline (all barriers ON + compare GPU timer + barrier_groups dump)
rem   Play-VIctory-RTX2080-P1-Diag.cmd groups     -> VICTORY_BARRIER_TEST=groups (state.synced preserved)
rem   Play-VIctory-RTX2080-P1-Diag.cmd indirect   -> VICTORY_BARRIER_TEST=indirect (single + batch UAV skipped)
rem   Play-VIctory-RTX2080-P1-Diag.cmd both       -> VICTORY_BARRIER_TEST=both
set "mode=%~1"
if "%mode%"=="" set "mode=baseline"

set "VICTORY_DISPLAY_MODE=1920x1080"
set "VICTORY_CARD_ROOM_FOR_TARGETS_MB=3072"
set "VICTORY_TEXTURE_ROOM_PERCENT=92"
set "VICTORY_TEXTURE_BUDGET_MB=1600"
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

rem P1 instrumentation: 3-stamp GPU spans (work + CARD_COMPARE isolated),
rem granular barrier counters, and safe raw dump of first 24 barrier_groups headers.
set "VICTORY_CARD_SPANS=1"
set "VICTORY_DUMP_BARRIER_GROUPS=1"
if /i not "%mode%"=="baseline" set "VICTORY_BARRIER_TEST=%mode%"
set "VICTORY_LOG=info"

set "logfile=%~dp0rtx2080-p1-%mode%.log"
echo Running RTX 2080 P1 diagnostic [%mode%] -> %logfile%
echo Reach the world scene, let ~10-15s of stable gameplay run, then close the window.
"%runner%" run "%VICTORY_GAME_DIR%\game_scarlett_master.exe" --console series-x --execute > "%logfile%" 2>&1
exit /b %errorlevel%
