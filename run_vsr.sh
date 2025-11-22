#!/bin/bash
# Wrapper script to run RealBasicVSR using the working installation
# Usage: ./run_vsr.sh INPUT OUTPUT [--scale 2|4] [--fps FPS]

set -e

# Source conda
if [ -f "/opt/miniforge3/etc/profile.d/conda.sh" ]; then
    source /opt/miniforge3/etc/profile.d/conda.sh
elif [ -f "$HOME/miniconda3/etc/profile.d/conda.sh" ]; then
    source $HOME/miniconda3/etc/profile.d/conda.sh
elif [ -f "$HOME/anaconda3/etc/profile.d/conda.sh" ]; then
    source $HOME/anaconda3/etc/profile.d/conda.sh
fi

# Activate environment
conda activate realbasicvsr

# Parse arguments
INPUT_PATH=$(realpath "$1")
OUTPUT_PATH=$(realpath -m "$2")
shift 2

# Default scale
SCALE=2

# Parse optional arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --scale)
            SCALE="$2"
            shift 2
            ;;
        *)
            EXTRA_ARGS="$EXTRA_ARGS $1"
            shift
            ;;
    esac
done

# Select config and checkpoint based on scale
if [ "$SCALE" = "2" ]; then
    CONFIG="/workspace/madvsr/configs/realbasicvsr_x2.py"
    CHECKPOINT="/workspace/madvsr/checkpoints/RealBasicVSR_x2.pth"
elif [ "$SCALE" = "4" ]; then
    CONFIG="/workspace/madvsr/configs/realbasicvsr_x4.py"
    CHECKPOINT="/workspace/madvsr/checkpoints/RealBasicVSR_x4.pth"
else
    echo "Error: Invalid scale. Use --scale 2 or --scale 4"
    exit 1
fi

# Run RealBasicVSR from madvsr directory
cd /workspace/madvsr
echo "Running ${SCALE}x VSR inference..."
python /workspace/RealBasicVSR/inference_realbasicvsr.py \
    "$CONFIG" \
    "$CHECKPOINT" \
    "$INPUT_PATH" \
    "$OUTPUT_PATH" \
    $EXTRA_ARGS

# Copy audio from source to output
echo "Copying audio from source video..."
TEMP_OUTPUT="${OUTPUT_PATH}.temp.mp4"
mv "$OUTPUT_PATH" "$TEMP_OUTPUT"

ffmpeg -i "$TEMP_OUTPUT" -i "$INPUT_PATH" \
    -c:v copy -c:a copy -map 0:v:0 -map 1:a:0? \
    -y "$OUTPUT_PATH" 2>/dev/null

rm "$TEMP_OUTPUT"

echo "Done! Output saved to: $OUTPUT_PATH"
