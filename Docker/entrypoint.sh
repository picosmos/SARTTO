#!/bin/bash

FONTS_DIR="/root/.local/share/fonts"
SVG_PATH="/repository/sartto.svg"
EXPORT_DIRECTORY="/export"
DETAILED_TARGET_PATH="$EXPORT_DIRECTORY/sartto-detaljert.pdf"
DETAILED_WITH_SUM_TARGET_PATH="$EXPORT_DIRECTORY/sartto-detaljert-med-sum.pdf"
COMPACT_TARGET_PATH="$EXPORT_DIRECTORY/sartto-kompakt.pdf"

ensure_installed_fonts() {
    echo "Installing fonts from Assets/Fonts/ directory..."

    mkdir -p "$FONTS_DIR"

    find "/repository/Assets/Fonts" -name "*.ttf" -type f | while read font_file; do
        echo "Installing: $(basename "$font_file")"
        cp "$font_file" "$FONTS_DIR/"
    done

    echo "Rebuilding font cache..."
    fc-cache -fv
    
    # Verify font installation
    echo "Available fonts: $(fc-list | wc -l)"
    echo "Sample fonts:"
    fc-list | head -5

    echo "Font installation completed!"
}

function export_pdfs() {
    echo "=== Exporting detailed PDF from sartto.svg ==="
    inkscape "$SVG_PATH" --actions="select-by-id:tabell-innhold-detaljert; select-by-id:tabell-innhold-detaljert-sum-linjer; select-by-id:tabell-innhold-kompakt; object-set-attribute:style, display:none; select-clear; select-by-id:tabell-innhold-detaljert; object-set-attribute:style, display:inline" --export-type="pdf" --export-filename="$DETAILED_TARGET_PATH"
    
    echo "=== Exporting detailed with sum PDF from sartto.svg ==="
    inkscape "$SVG_PATH" --actions="select-by-id:tabell-innhold-detaljert; select-by-id:tabell-innhold-detaljert-sum-linjer; select-by-id:tabell-innhold-kompakt; object-set-attribute:style, display:none; select-clear; select-by-id:tabell-innhold-detaljert; select-by-id:tabell-innhold-detaljert-sum-linjer; object-set-attribute:style, display:inline" --export-type="pdf" --export-filename="$DETAILED_WITH_SUM_TARGET_PATH"
    
    echo "=== Exporting compact PDF from sartto.svg ==="
    inkscape "$SVG_PATH" --actions="select-by-id:tabell-innhold-detaljert; select-by-id:tabell-innhold-detaljert-sum-linjer; select-by-id:tabell-innhold-kompakt; object-set-attribute:style, display:none; select-clear; select-by-id:tabell-innhold-kompakt; object-set-attribute:style, display:inline" --export-type="pdf" --export-filename="$COMPACT_TARGET_PATH"

    echo "=== Exporting other svg files ==="
    find /repository -name "*.svg" -not -name "sartto.svg" -type f | while read svg_file; do
        filename=$(basename "$svg_file" .svg)
        echo "Exporting: $svg_file -> $EXPORT_DIRECTORY/${filename}.pdf"
        inkscape "$svg_file" --export-type="pdf" --export-filename="$EXPORT_DIRECTORY/${filename}.pdf"
    done
}

# Main execution
echo "Starting SARTTO PDF export container..."

# Ensure latest repository state if it's a persistent volume
if [ -d "/repository/.git" ]; then
    echo "Updating repository..."
    cd /repository
    git pull 2>/dev/null || echo "Could not update repository"
fi

# Install fonts on every startup
ensure_installed_fonts

# Test Inkscape functionality
echo "Testing Inkscape..."
inkscape --version
echo "Inkscape test completed."

# Clean up any existing PDF files in export directory
echo "Cleaning up existing PDF files..."
rm -f /export/*.pdf

# Run the PDF export
export_pdfs

echo "Container execution completed!"
