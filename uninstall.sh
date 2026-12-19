#!/bin/bash
# basecreat Plymouth Theme Uninstallation Script
# Run with sudo: sudo ./uninstall.sh

set -e

THEME_NAME="basecreat"
THEME_DIR="/usr/share/plymouth/themes/$THEME_NAME"

echo "Uninstalling Plymouth theme: $THEME_NAME"

# Check if running as root
if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root (use sudo)"
   exit 1
fi

# Check if theme is currently set as default
current_theme=$(plymouth-set-default-theme 2>/dev/null || echo "")
if [[ "$current_theme" == "$THEME_NAME" ]]; then
    echo "Theme is currently active. Switching to bgrt (fallback)..."
    plymouth-set-default-theme -R bgrt 2>/dev/null || plymouth-set-default-theme -R spinner 2>/dev/null || true
fi

# Remove theme directory
if [[ -d "$THEME_DIR" ]]; then
    echo "Removing theme files from $THEME_DIR"
    rm -rf "$THEME_DIR"
    echo "✅ Theme files removed"
else
    echo "Theme directory not found at $THEME_DIR"
fi

echo ""
echo "✅ Theme '$THEME_NAME' uninstalled successfully!"
echo ""
echo "To set a different theme:"
echo "  sudo plymouth-set-default-theme <theme-name> -R"
echo ""
echo "To list available themes:"
echo "  plymouth-set-default-theme --list"