#!/bin/bash
set -e  # Exit on error

echo "=== MAD VSR Setup Script ==="
echo "This script will install all dependencies and set up the VSR environment."
echo ""

# 1. Calculate optimal MAX_JOBS
echo "Step 1: Calculating optimal MAX_JOBS..."
if [ -f "scripts/calculate_max_jobs.sh" ]; then
    chmod +x scripts/calculate_max_jobs.sh
    export MAX_JOBS=$(./scripts/calculate_max_jobs.sh)
    echo "MAX_JOBS set to: $MAX_JOBS"
else
    export MAX_JOBS=8
    echo "Warning: calculate_max_jobs.sh not found. Using MAX_JOBS=8"
fi

# 2. Install system dependencies
echo ""
echo "Step 2: Installing system dependencies..."
apt-get update
apt-get install -y ffmpeg libgl1 libglib2.0-0

# 3. Upgrade pip and setuptools
echo ""
echo "Step 3: Upgrading pip and setuptools..."
pip install -U pip setuptools wheel

# 4. Install PyTorch (if not already installed)
echo ""
echo "Step 4: Installing PyTorch..."
if python -c "import torch" 2>/dev/null; then
    echo "PyTorch already installed: $(python -c 'import torch; print(torch.__version__)')"
else
    echo "Installing PyTorch with CUDA support..."
    pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu124
fi

# 5. Install OpenMMLab dependencies
echo ""
echo "Step 5: Installing OpenMMLab stack..."
pip install -U openmim
mim install mmengine
# Use mmcv 2.2.0 which has pre-built wheels for CUDA 12.4
mim install 'mmcv==2.2.0'

# 6. Install pinned dependencies
echo ""
echo "Step 6: Installing pinned dependencies..."
if [ -f "requirements_pinned.txt" ]; then
    pip install -r requirements_pinned.txt
else
    echo "Error: requirements_pinned.txt not found!"
    exit 1
fi

# 7. Download model checkpoint
echo ""
echo "Step 7: Downloading RealBasicVSR checkpoint..."
mkdir -p checkpoints

# Copy config from mmagic installation
MMAGIC_PATH=$(python -c "import mmagic; import os; print(os.path.dirname(mmagic.__file__))")
CONFIG_SOURCE="$MMAGIC_PATH/.mim/configs/real_basicvsr/realbasicvsr_c64b20-1x30x8_8xb1-lr5e-5-150k_reds.py"

if [ -f "$CONFIG_SOURCE" ]; then
    cp "$CONFIG_SOURCE" checkpoints/config.py
    echo "Config copied from mmagic installation"
else
    echo "Warning: Config not found at $CONFIG_SOURCE"
    echo "You may need to manually copy the config file"
fi

# Download checkpoint if not already present
if [ ! -f "checkpoints/model.pth" ]; then
    wget -O checkpoints/model.pth https://download.openmmlab.com/mmediting/restorers/real_basicvsr/realbasicvsr_c64b20_1x30x8_lr5e-5_150k_reds_20211104-52f77c2c.pth
    echo "Checkpoint downloaded"
else
    echo "Checkpoint already exists, skipping download"
fi

# 8. Verify installation
echo ""
echo "Step 8: Verifying installation..."
python -c "from mmagic.apis import init_model; print('✓ mmagic import successful')"
python -c "import mmcv; print(f'✓ mmcv version: {mmcv.__version__}')"
python -c "import torch; print(f'✓ PyTorch version: {torch.__version__}, CUDA available: {torch.cuda.is_available()}')"

echo ""
echo "=== Setup Complete! ==="
echo ""
echo "To run the VSR tool:"
echo "  python -m src.main <input_video> --config checkpoints/config.py --checkpoint checkpoints/model.pth"
echo ""
echo "Example:"
echo "  python -m src.main fixtures/short/TodayShowCanoeShort240p.mp4 --config checkpoints/config.py --checkpoint checkpoints/model.pth --chunk_size 5 --padding 2"

