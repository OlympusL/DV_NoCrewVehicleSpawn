#!/usr/bin/env bash

set -euo pipefail

SCRIPT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NO_ARCHIVE=false
OUTPUT_DIRECTORY="$SCRIPT_ROOT"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --no-archive)
            NO_ARCHIVE=true
            shift
            ;;
        --output-directory)
            OUTPUT_DIRECTORY="$2"
            shift 2
            ;;
        *)
            echo "Unknown argument: $1" >&2
            exit 1
            ;;
    esac
done

cd "$SCRIPT_ROOT"

OUTPUT_DIRECTORY="$(realpath -m "$OUTPUT_DIRECTORY")"

FILES_TO_INCLUDE=(info.json build/* LICENSE)

MOD_ID="$(jq -r '.Id' info.json)"
MOD_VERSION="$(jq -r '.Version' info.json)"

DIST_DIR="$OUTPUT_DIRECTORY/dist"

if [[ "$NO_ARCHIVE" == true ]]; then
    ZIP_WORK_DIR="$OUTPUT_DIRECTORY"
else
    ZIP_WORK_DIR="$DIST_DIR/tmp"
fi

ZIP_OUT_DIR="$ZIP_WORK_DIR/$MOD_ID"

mkdir -p "$ZIP_OUT_DIR"
cp -f "${FILES_TO_INCLUDE[@]}" "$ZIP_OUT_DIR/"

if [[ "$NO_ARCHIVE" == false ]]; then
    FILE_NAME="$DIST_DIR/${MOD_ID}_v${MOD_VERSION}.zip"

    (
        cd "$ZIP_OUT_DIR"
        zip -r -1 "$FILE_NAME" *
    )
fi
