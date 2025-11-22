# Video Super-Resolution CLI

A command-line tool to upscale videos using multi-frame deep learning models (VSR), specifically **RealBasicVSR**.

## Features
- **Multi-frame VSR**: Uses information from adjacent frames for better temporal consistency and detail.
- **Chunked Processing**: Handles long videos by processing in chunks with overlap to manage memory.
- **Audio Sync**: Preserves original audio by copying the stream to the output.
- **FFmpeg Integration**: Robust frame extraction and reassembly.

## Installation

### Option 1: Automated Setup (Recommended)

The easiest way to set up the environment is using the provided setup script:

```bash
cd /workspace/madvsr  # or wherever you cloned the repo
chmod +x setup.sh
./setup.sh
```

This script will:
- Calculate optimal `MAX_JOBS` based on available CPU/RAM
- Install system dependencies (FFmpeg, etc.)
- Install Python dependencies with pinned versions
- Download the RealBasicVSR model checkpoint
- Verify the installation

### Option 2: Manual Installation

1. **Prerequisites**:
   - Python 3.8+
   - FFmpeg installed and in your PATH
   - NVIDIA GPU (RTX 4090 recommended) with CUDA drivers

2. **Install Dependencies**:
   ```bash
   # Install system dependencies
   apt-get update && apt-get install -y ffmpeg libgl1 libglib2.0-0
   
   # Install Python dependencies with pinned versions
   pip install -U pip setuptools wheel openmim
   mim install mmengine
   mim install 'mmcv>=2.0.0,<2.2.0'
   pip install -r requirements_pinned.txt
   ```

3. **Download Model**:
   ```bash
   mkdir -p checkpoints
   wget -O checkpoints/model.pth https://download.openmmlab.com/mmediting/restorers/real_basicvsr/realbasicvsr_c64b20_1x30x8_lr5e-5_150k_reds_20211104-52f77c2c.pth
   ```

### vast.ai Deployment

This project works well on vast.ai GPU instances. Recommended templates:

- **CUDA Base Image**: [Template](https://cloud.vast.ai/template/readme/2a1c958c8aad882422f1f9d26d5d5176) - Has CUDA pre-installed
- **Ubuntu 22.04**: [Template](https://cloud.vast.ai/template/readme/d24247558c10c277bd04b3d37b872bcb) - Clean Ubuntu base

**Quick Start on vast.ai:**
```bash
# 1. SSH into your instance
ssh root@<instance_ip> -p <port>

# 2. Clone the repo
cd /workspace
git clone <your-repo-url> madvsr
cd madvsr

# 3. Run setup script
chmod +x setup.sh
./setup.sh

# 4. Run test
python -m src.main fixtures/short/TodayShowCanoeShort240p.mp4 \
  --config checkpoints/config.py \
  --checkpoint checkpoints/model.pth \
  --chunk_size 5 --padding 2
```

## Usage

```bash
python -m src.main input_video.mp4 --config path/to/config.py --checkpoint path/to/checkpoint.pth
```

### Arguments
- `input_video`: Path to the video you want to upscale.
- `--output`: (Optional) Path for the output video. Defaults to `input_upscaled.mp4`.
- `--config`: Path to the model configuration file (e.g., `realbasicvsr_c64b20_1x30x8_lr1e-4_150k_reds.py`).
- `--checkpoint`: Path to the model weights (e.g., `realbasicvsr_c64b20_1x30x8_lr1e-4_150k_reds_20211104-52f77c2c.pth`).
- `--chunk_size`: Number of frames to process at once (default: 10). Increase this if you have plenty of VRAM.
- `--padding`: Temporal padding frames (default: 5).

## Model Setup (RealBasicVSR)

You need to download the config and checkpoint for RealBasicVSR.
You can find them in the [MMagic Model Zoo](https://github.com/open-mmlab/mmagic/tree/main/configs/real_basicvsr).

**Example Config**: `configs/real_basicvsr/realbasicvsr_c64b20_1x30x8_lr1e-4_150k_reds.py`
**Example Checkpoint**: `https://download.openmmlab.com/mmediting/restorers/real_basicvsr/realbasicvsr_c64b20_1x30x8_lr1e-4_150k_reds_20211104-52f77c2c.pth`
