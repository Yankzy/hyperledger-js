#!/bin/bash

# Add binaries to PATH
export PATH=${PWD}/../bin:${PWD}:$PATH

CRYPTOGEN_DIR="organizations/cryptogen"
OUTPUT_DIR="organizations"

# Check if cryptogen tool is available
if ! command -v cryptogen &> /dev/null; then
    echo "cryptogen tool not found. Please ensure it is in your PATH."
    exit 1
fi

if [ ! -d "$CRYPTOGEN_DIR" ]; then
    echo "Directory $CRYPTOGEN_DIR not found."
    exit 1
fi

echo "Generating crypto material..."

for FILE in "$CRYPTOGEN_DIR"/*.yaml; do
    if [ -f "$FILE" ]; then
        echo "Processing $FILE..."
        cryptogen generate --config="$FILE" --output="$OUTPUT_DIR"
        if [ $? -ne 0 ]; then
            echo "Failed to generate crypto material for $FILE"
            exit 1
        fi
    fi
done

echo "All crypto material generated successfully."
