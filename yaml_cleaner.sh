#!/bin/bash

# Directory containing YAML files
SEARCH_DIR="$1"

# Function to clean YAML files
clean_yaml() {
    local file="$1"
    echo "Processing $file..."

    # Remove UTF-8 BOM if present
    awk '{if(NR==1)sub(/^\xef\xbb\xbf/,"");print}' "$file" > "$file.clean"
    mv "$file.clean" "$file"

    # Replace tabs with two spaces
    sed -i 's/\t/  /g' "$file"

    # Optionally add YAML start marker if it seems like it's a YAML file and missing the marker
    if ! grep -q "^---" "$file"; then
      sed -i '1s/^/---\n/' "$file"
    fi

    # Remove any non-printable characters
    sed -i 's/[^[:print:]\t]//g' "$file"
}

# Export the function so it can be accessed by find
export -f clean_yaml

# Find all YAML files and clean them
find "$SEARCH_DIR" -type f -name '*.yaml' -exec bash -c 'clean_yaml "$0"' {} \;
