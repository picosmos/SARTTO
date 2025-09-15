#!/bin/bash

FONTS_DIR="/root/.local/share/fonts"

REPOSITORY_DIRECTORY="/repository"
EXPORT_DIRECTORY="/export"

SARTTO_SVG_PATH="$REPOSITORY_DIRECTORY/sartto.svg"
SARTTO_TARGET_PATH_DETAILED="$EXPORT_DIRECTORY/sartto-detaljert.pdf"
SARTTO_TARGET_PATH_DETAILED_WITH_SUM="$EXPORT_DIRECTORY/sartto-detaljert-med-sum.pdf"
SARTTO_TARGET_PATH_COMPACT="$EXPORT_DIRECTORY/sartto-kompakt.pdf"

ensure_installed_fonts() {
    echo "Installing fonts from Assets/Fonts/ directory..."

    mkdir -p "$FONTS_DIR"

    find "$REPOSITORY_DIRECTORY/Assets/Fonts" -name "*.ttf" -type f | while read font_file; do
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
    inkscape "$SARTTO_SVG_PATH" \
        --actions="select-by-id:tabell-innhold-detaljert; select-by-id:tabell-innhold-detaljert-sum-linjer; select-by-id:tabell-innhold-kompakt; object-set-attribute:style, display:none; select-clear; select-by-id:tabell-innhold-detaljert; object-set-attribute:style, display:inline" \
        --export-type="pdf" \
        --export-filename="$SARTTO_TARGET_PATH_DETAILED"

    echo "=== Exporting detailed with sum PDF from sartto.svg ==="
    inkscape "$SARTTO_SVG_PATH" \
        --actions="select-by-id:tabell-innhold-detaljert; select-by-id:tabell-innhold-detaljert-sum-linjer; select-by-id:tabell-innhold-kompakt; object-set-attribute:style, display:none; select-clear; select-by-id:tabell-innhold-detaljert; select-by-id:tabell-innhold-detaljert-sum-linjer; object-set-attribute:style, display:inline" \
        --export-type="pdf" \
        --export-filename="$SARTTO_TARGET_PATH_DETAILED_WITH_SUM"
    
    echo "=== Exporting compact PDF from sartto.svg ==="
    inkscape "$SARTTO_SVG_PATH" \
        --actions="select-by-id:tabell-innhold-detaljert; select-by-id:tabell-innhold-detaljert-sum-linjer; select-by-id:tabell-innhold-kompakt; object-set-attribute:style, display:none; select-clear; select-by-id:tabell-innhold-kompakt; object-set-attribute:style, display:inline" \
        --export-type="pdf" \
        --export-filename="$SARTTO_TARGET_PATH_COMPACT"

    echo "=== Exporting other svg files ==="
    find "$REPOSITORY_DIRECTORY" -name "*.svg" -not -path "$SARTTO_SVG_PATH" -type f | while read svg_file; do
        filename=$(basename "$svg_file" .svg)
        echo "Exporting: $svg_file -> $EXPORT_DIRECTORY/${filename}.pdf"
        inkscape "$svg_file" \
            --export-type="pdf" \
            --export-filename="$EXPORT_DIRECTORY/${filename}.pdf"
    done
}

# Main execution
echo "Starting SARTTO PDF export container..."

# Ensure latest repository state if it's a persistent volume
if [ -d "$REPOSITORY_DIRECTORY/.git" ]; then
    echo "Updating repository..."
    cd "$REPOSITORY_DIRECTORY"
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
