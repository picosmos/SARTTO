#!/bin/bash

FONTS_DIR="/root/.local/share/fonts"

ensure_installed_fonts() {
    echo "Installing fonts from Assets/Fonts/ directory..."

    mkdir -p "$FONTS_DIR"

    find "/repository/Assets/Fonts" -name "*.ttf" -type f | while read font_file; do
        echo "Installing: $(basename "$font_file")"
        cp "$font_file" "$FONTS_DIR/"
    done

    echo "Rebuilding font cache..."
    fc-cache -fv

    echo "Font installation completed!"
}

export_pdfs(){
    echo "Exporting PDFs..."
    
    SVG_PATH="/repository/sartto.svg"
    DETAILED_TARGET_PATH="/export/sartto-detaljert.pdf"
    DETAILED_WITH_SUM_TARGET_PATH="/export/sartto-detaljert-med-sum.pdf"
    COMPACT_TARGET_PATH="/export/sartto-kompakt.pdf"

    inkscape "$SVG_PATH" --actions="select-by-id:tabell-innhold-detaljert; select-by-id:tabell-innhold-detaljert-sum-linjer; select-by-id:tabell-innhold-kompakt; object-set-attribute:style, display:none; select-clear; select-by-id:tabell-innhold-detaljert; object-set-attribute:style, display:inline" --export-type="pdf" --export-filename="$DETAILED_TARGET_PATH"

    inkscape "$SVG_PATH" --actions="select-by-id:tabell-innhold-detaljert; select-by-id:tabell-innhold-detaljert-sum-linjer; select-by-id:tabell-innhold-kompakt; object-set-attribute:style, display:none; select-clear; select-by-id:tabell-innhold-detaljert; select-by-id:tabell-innhold-detaljert-sum-linjer; object-set-attribute:style, display:inline" --export-type="pdf" --export-filename="$DETAILED_WITH_SUM_TARGET_PATH"

    inkscape "$SVG_PATH" --actions="select-by-id:tabell-innhold-detaljert; select-by-id:tabell-innhold-detaljert-sum-linjer; select-by-id:tabell-innhold-kompakt; object-set-attribute:style, display:none; select-clear; select-by-id:tabell-innhold-kompakt; object-set-attribute:style, display:inline" --export-type="pdf" --export-filename="$COMPACT_TARGET_PATH"

    echo "PDF export completed!"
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

# Run the PDF export
export_pdfs

echo "Container execution completed!"
