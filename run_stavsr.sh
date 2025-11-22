#!/bin/bash
# Wrapper script to run ST-AVSR
# Usage: ./run_stavsr.sh INPUT_VIDEO OUTPUT_VIDEO [--scale 2|4] [--fps FPS]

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
conda activate stavsr

# Parse arguments
INPUT_VIDEO=$(realpath "$1")
OUTPUT_VIDEO=$(realpath -m "$2")
shift 2

# Default scale
SCALE=2
FPS=30

# Parse optional arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --scale)
            SCALE="$2"
            shift 2
            ;;
        --fps)
            FPS="$2"
            shift 2
            ;;
        *)
            echo "Unknown argument: $1"
            shift
            ;;
    esac
done

# Create temporary directories
WORK_DIR=$(mktemp -d)
FRAMES_DIR="$WORK_DIR/frames"
RESULTS_DIR="$WORK_DIR/results"
mkdir -p "$FRAMES_DIR" "$RESULTS_DIR"

echo "Processing video: $INPUT_VIDEO"
echo "Scale: ${SCALE}x"
echo "Work dir: $WORK_DIR"

# 1. Extract frames
echo "Extracting frames..."
ffmpeg -i "$INPUT_VIDEO" -vsync 0 "$FRAMES_DIR/%05d.png" >/dev/null 2>&1

# 2. Run Inference
echo "Running ST-AVSR inference..."
cd /workspace/ST-AVSR

# ST-AVSR expects a directory structure like data_path/VIDEO_NAME/frames
# So we need to move our frames into a subdirectory
VIDEO_NAME=$(basename "$INPUT_VIDEO" .mp4)
mkdir -p "$FRAMES_DIR/$VIDEO_NAME"
mv "$FRAMES_DIR"/*.png "$FRAMES_DIR/$VIDEO_NAME/"

python /workspace/ST-AVSR/test_seq_yours.py \
    --data_path "$FRAMES_DIR" \
    --model_path "/workspace/ST-AVSR/refsrrnn_cuf_siren_adists_allstage_only_future_t2.pth" \
    --result_path "$RESULTS_DIR" \
    --space_scale "${SCALE},${SCALE}" \
    --max_patch 256

# 3. Assemble Video
echo "Assembling video..."
# The output structure is RESULTS_DIR/VIDEO_NAME/frame.png
OUTPUT_FRAMES_DIR="$RESULTS_DIR/$VIDEO_NAME"

if [ ! -d "$OUTPUT_FRAMES_DIR" ]; then
    echo "Error: Output directory not found at $OUTPUT_FRAMES_DIR"
    ls -R "$RESULTS_DIR"
    exit 1
fi

# Assemble with ffmpeg
ffmpeg -framerate "$FPS" -i "$OUTPUT_FRAMES_DIR/%05d.png" \
    -i "$INPUT_VIDEO" \
    -map 0:v:0 -map 1:a:0? \
    -c:v libx264 -pix_fmt yuv420p -crf 18 \
    -c:a copy \
    -y "$OUTPUT_VIDEO"

# Cleanup
rm -rf "$WORK_DIR"

echo "Done! Output saved to: $OUTPUT_VIDEO"
