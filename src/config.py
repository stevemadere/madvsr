import os

# Default Paths
BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUTPUT_DIR = os.path.join(BASE_DIR, "output")
TEMP_DIR = os.path.join(BASE_DIR, "temp")

# Model Settings
DEFAULT_MODEL = "RealBasicVSR"
DEVICE = "cuda"  # Will fallback to cpu if not available, but targeting 4090

# FFmpeg Settings
FFMPEG_BIN = "ffmpeg"
