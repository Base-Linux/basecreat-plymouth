#!/bin/bash
# basecreat Plymouth Theme Installation Script
# Run with sudo: sudo ./install.sh

set -e

THEME_NAME="basecreat"
THEME_DIR="/usr/share/plymouth/themes/$THEME_NAME"
SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing Plymouth theme: $THEME_NAME"
echo "Source: $SOURCE_DIR"
echo "Destination: $THEME_DIR"

# Check if running as root
if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root (use sudo)"
   exit 1
fi

# Verify frames exist
if [[ ! -d "$SOURCE_DIR/frames" ]]; then
    echo "Error: frames/ directory not found"
    exit 1
fi

frame_count=$(ls "$SOURCE_DIR/frames"/*.png 2>/dev/null | wc -l)
echo "Found $frame_count frames"

if [[ $frame_count -lt 50 ]]; then
    echo "Error: Too few frames ($frame_count). Expected 136."
    exit 1
fi

# Create theme directory
mkdir -p "$THEME_DIR"

# Copy all PNG frames
echo "Copying $frame_count frames..."
cp "$SOURCE_DIR/frames"/*.png "$THEME_DIR/"

# Copy theme files
echo "Copying theme configuration..."
cp "$SOURCE_DIR/basecreat.plymouth" "$THEME_DIR/"
cp "$SOURCE_DIR/basecreat.script" "$THEME_DIR/"

# Fix permissions
chmod 644 "$THEME_DIR"/*.png
chmod 644 "$THEME_DIR"/*.plymouth
chmod 644 "$THEME_DIR"/*.script

# Update the .plymouth file with correct paths
sed -i "s|ImageDir=.*|ImageDir=$THEME_DIR|" "$THEME_DIR/basecreat.plymouth"
sed -i "s|ScriptFile=.*|ScriptFile=$THEME_DIR/basecreat.script|" "$THEME_DIR/basecreat.plymouth"

# Register the theme with Plymouth (also rebuilds initramfs)
echo "Registering theme with Plymouth..."
plymouth-set-default-theme -R "$THEME_NAME"

echo ""
echo "✅ Theme '$THEME_NAME' installed successfully!"
echo ""
echo "Theme size: ~1.8 MB | 136 frames | native 2048x1080 | 16-color PNG8 | 24 FPS"
echo ""
echo "To test without rebooting:"
echo "  sudo plymouthd --debug --debug-file=/dev/stdout"
echo "  sudo plymouth --show-splash"
echo "  sleep 10"
echo "  sudo plymouth quit"
echo ""
echo "To change theme later:"
echo "  sudo plymouth-set-default-theme $THEME_NAME -R"
echo ""
echo "To list available themes:"
echo "  plymouth-set-default-theme --list"