#!/bin/bash
# basecreat Plymouth Theme Preview Script
# Tests the theme without installing it

set -e

SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/optimized"
THEME_NAME="basecreat"

if [[ ! -d "$SOURCE_DIR" ]]; then
    echo "Error: optimized/ directory not found at $SOURCE_DIR"
    exit 1
fi

echo "Starting preview of $THEME_NAME..."
echo "Frames: $(ls "$SOURCE_DIR"/*.png 2>/dev/null | wc -l)"
echo ""

# Method 1: plymouth-preview
if command -v plymouth-preview &> /dev/null; then
    TEMP_DIR="/tmp/plymouth-preview-$THEME_NAME"
    rm -rf "$TEMP_DIR"
    mkdir -p "$TEMP_DIR"
    cp "$SOURCE_DIR"/*.png "$TEMP_DIR/"
    cp "$(dirname "${BASH_SOURCE[0]}")/basecreat.plymouth" "$TEMP_DIR/"
    cp "$(dirname "${BASH_SOURCE[0]}")/basecreat.script" "$TEMP_DIR/"
    sed -i "s|ImageDir=.*|ImageDir=$TEMP_DIR|" "$TEMP_DIR/basecreat.plymouth"
    sed -i "s|ScriptFile=.*|ScriptFile=$TEMP_DIR/basecreat.script|" "$TEMP_DIR/basecreat.plymouth"
    sudo plymouth-preview --theme-dir="$TEMP_DIR" --theme="$THEME_NAME"
    exit 0
fi

# Method 2: plymouthd
if command -v plymouthd &> /dev/null; then
    echo "Using plymouthd (run: sudo plymouth --show-splash in another terminal)"
    TEMP_DIR="/tmp/plymouth-preview-$THEME_NAME"
    rm -rf "$TEMP_DIR"
    mkdir -p "$TEMP_DIR"
    cp "$SOURCE_DIR"/*.png "$TEMP_DIR/"
    cp "$(dirname "${BASH_SOURCE[0]}")/basecreat.plymouth" "$TEMP_DIR/"
    cp "$(dirname "${BASH_SOURCE[0]}")/basecreat.script" "$TEMP_DIR/"
    sed -i "s|ImageDir=.*|ImageDir=$TEMP_DIR|" "$TEMP_DIR/basecreat.plymouth"
    sed -i "s|ScriptFile=.*|ScriptFile=$TEMP_DIR/basecreat.script|" "$TEMP_DIR/basecreat.plymouth"
    sudo plymouthd --debug --debug-file=/dev/stdout --theme="$THEME_NAME" --theme-dir="$TEMP_DIR" &
    PLYMOUTH_PID=$!
    sleep 1
    sudo plymouth --show-splash
    echo "Press Enter to stop..."
    read
    sudo plymouth quit
    sudo kill $PLYMOUTH_PID 2>/dev/null || true
    exit 0
fi

echo "Error: Neither plymouth-preview nor plymouthd found"
exit 1