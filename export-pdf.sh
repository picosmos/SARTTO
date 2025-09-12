#!/bin/bash

SVG_PATH="$(pwd)/sartto.svg"
DETAILED_TARGET_PATH="$(pwd)/sartto-detaljert.pdf"
DETAILED_WITH_SUM_TARGET_PATH="$(pwd)/sartto-detaljert-med-sum.pdf"
COMPACT_TARGET_PATH="$(pwd)/sartto-kompakt.pdf"


FONTS_DIR="$HOME/.local/share/fonts"

ensure_installed_inkscape() {
    # Check if inkscape is installed
    if command -v inkscape &> /dev/null; then
        echo "Inkscape is already installed."
        return 0
    fi
    
    echo "Inkscape not found. Installing via snap..."
    
    # Check if snap is available
    if ! command -v snap &> /dev/null; then
        echo "Error: snap is not available on this system."
        echo "Please install inkscape manually or install snapd first."
        exit 1
    fi
    
    # Install inkscape via snap
    sudo snap install inkscape --classic --quiet
    
    if command -v inkscape &> /dev/null; then
        echo "Inkscape installation completed successfully!"
    else
        echo "Error: Inkscape installation failed."
        exit 1
    fi
}

ensure_installed_fonts() {
    echo "Installing fonts from Assets/Fonts/ directory..."

    mkdir -p "$FONTS_DIR"

    find "$(pwd)/Assets/Fonts" -name "*.ttf" -type f | while read font_file; do
        echo "Installing: $(basename "$font_file")"
        cp --update=none "$font_file" "$FONTS_DIR/"
    done

    echo "Rebuilding font cache..."
    fc-cache -fv

    echo "Font installation completed!"
}

export_pdfs(){
    echo "Exporting PDFs..."

    inkscape "$SVG_PATH" --actions="select-by-id:tabell-innhold-detaljert; select-by-id:tabell-innhold-detaljert-sum-linjer; select-by-id:tabell-innhold-kompakt; object-set-attribute:style, display:none; select-clear; select-by-id:tabell-innhold-detaljert; object-set-attribute:style, display:inline" --export-type="pdf" --export-filename="$DETAILED_TARGET_PATH"

    inkscape "$SVG_PATH" --actions="select-by-id:tabell-innhold-detaljert; select-by-id:tabell-innhold-detaljert-sum-linjer; select-by-id:tabell-innhold-kompakt; object-set-attribute:style, display:none; select-clear; select-by-id:tabell-innhold-detaljert; select-by-id:tabell-innhold-detaljert-sum-linjer; object-set-attribute:style, display:inline" --export-type="pdf" --export-filename="$DETAILED_WITH_SUM_TARGET_PATH"

    inkscape "$SVG_PATH" --actions="select-by-id:tabell-innhold-detaljert; select-by-id:tabell-innhold-detaljert-sum-linjer; select-by-id:tabell-innhold-kompakt; object-set-attribute:style, display:none; select-clear; select-by-id:tabell-innhold-kompakt; object-set-attribute:style, display:inline" --export-type="pdf" --export-filename="$COMPACT_TARGET_PATH"

    echo "PDF export completed!"
}

ensure_installed_inkscape
ensure_installed_fonts
export_pdfs


