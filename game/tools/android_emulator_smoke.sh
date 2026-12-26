#!/bin/sh
# Smoke test Android de 16 KB para el prototipo de exploración.

set -eu

: "$GITHUB_WORKSPACE"
: "$PROJECT_PATH"
: "$ANDROID_PACKAGE"

APK_PATH="$GITHUB_WORKSPACE/$PROJECT_PATH/build/juego-android-exploration-debug.apk"
if [ ! -s "$APK_PATH" ]; then
    echo "No se encontró el APK del prototipo: $APK_PATH" >&2
    exit 1
fi

PAGE_SIZE="$(adb shell getconf PAGE_SIZE 2>/dev/null | tr -d '\r' | tr -d '[:space:]' || true)"
if [ "$PAGE_SIZE" != "16384" ]; then
    PAGE_INFO="$(adb shell "grep -m 1 '^KernelPageSize:' /proc/self/smaps" 2>/dev/null | tr -d '\r' || true)"
    case "$PAGE_INFO" in
        *"16 kB"*) PAGE_SIZE="16384" ;;
        *) PAGE_SIZE="" ;;
    esac
fi

if [ "$PAGE_SIZE" != "16384" ]; then
    echo "No se confirmó un tamaño de página de 16 KB: $PAGE_SIZE" >&2
    exit 1
fi

echo "Android emulator page size: $PAGE_SIZE"
adb install "$APK_PATH"
adb logcat -c
adb shell monkey -p "$ANDROID_PACKAGE" 1

attempt=0
while [ "$attempt" -lt 60 ]; do
    LOGS="$(adb logcat -d 2>/dev/null || true)"

    if printf '%s\n' "$LOGS" | grep -Fq "VOXEL_EXPLORATION_PROTOTYPE: PASS" \
        && printf '%s\n' "$LOGS" | grep -Fq "VOXEL_PLAYER_SPAWN_COLLISION: PASS" \
        && printf '%s\n' "$LOGS" | grep -Fq "VOXEL_INITIAL_TERRAIN_MESHES: PASS" \
        && printf '%s\n' "$LOGS" | grep -Fq "VOXEL_MOBILE_CONTROLS: PASS" \
        && printf '%s\n' "$LOGS" | grep -Fq "VOXEL_INPUT_GESTURE_REGRESSIONS: PASS" \
        && printf '%s\n' "$LOGS" | grep -Fq "VOXEL_BLOCK_INTERACTION: PASS" \
        && printf '%s\n' "$LOGS" | grep -Fq "VOXEL_BREAK_NO_GREEN_OVERLAY: PASS" \
        && printf '%s\n' "$LOGS" | grep -Fq "VOXEL_PLAYER_SCALE_1_85M: PASS" \
        && printf '%s\n' "$LOGS" | grep -Fq "VOXEL_CLOSE_RANGE_BREAK: PASS" \
        && printf '%s\n' "$LOGS" | grep -Fq "VOXEL_CONTINUOUS_BREAK_SEQUENCE: PASS" \
        && printf '%s\n' "$LOGS" | grep -Fq "VOXEL_DRAG_TO_ADJACENT_BREAK: PASS" \
        && printf '%s\n' "$LOGS" | grep -Fq "VOXEL_PLAYER_SUPPORT_BREAK: PASS" \
        && printf '%s\n' "$LOGS" | grep -Fq "VOXEL_PLACE_UNDER_AIRBORNE_PLAYER: PASS" \
        && printf '%s\n' "$LOGS" | grep -Fq "VOXEL_PLAYER_SUPPORT_PROTECTION: PASS" \
        && printf '%s\n' "$LOGS" | grep -Fq "VOXEL_EDITED_TERRAIN_MESHES: PASS"; then
        echo "VOXEL_EXPLORATION_ANDROID_EMULATOR_TEST: PASS"
        exit 0
    fi

    if printf '%s\n' "$LOGS" | grep -Fq "VOXEL_EXPLORATION_PROTOTYPE: FAIL"; then
        printf '%s\n' "$LOGS" >&2
        exit 1
    fi

    attempt=$((attempt + 1))
    sleep 2
done

adb logcat -d
echo "La aplicación no confirmó la interacción voxel en el emulador." >&2
exit 1
