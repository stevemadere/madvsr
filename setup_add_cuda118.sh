#!/bin/bash
set -e  # Exit on error

echo "=== MAD VSR Setup Script (Add CUDA 11.8) ==="
echo "This script installs CUDA 11.8 toolkit alongside existing CUDA 12.4"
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
apt-get install -y ffmpeg libgl1 libglib2.0-0 wget

# 3. Install CUDA 11.8 toolkit (lightweight, ~3GB)
echo ""
echo "Step 3: Installing CUDA 11.8 toolkit..."
if [ ! -d "/usr/local/cuda-11.8" ]; then
    echo "Downloading CUDA 11.8 toolkit installer..."
    wget -q https://developer.download.nvidia.com/compute/cuda/11.8.0/local_installers/cuda_11.8.0_520.61.05_linux.run
    
    echo "Installing CUDA 11.8 toolkit (no driver, just toolkit)..."
    sh cuda_11.8.0_520.61.05_linux.run --silent --toolkit --no-drm --no-man-page --override
    
    rm cuda_11.8.0_520.61.05_linux.run
    echo "CUDA 11.8 toolkit installed"
else
    echo "CUDA 11.8 already installed"
fi

# 4. Set environment to use CUDA 11.8
echo ""
echo "Step 4: Configuring environment for CUDA 11.8..."
export CUDA_HOME=/usr/local/cuda-11.8
export PATH=/usr/local/cuda-11.8/bin:$PATH
export LD_LIBRARY_PATH=/usr/local/cuda-11.8/lib64:$LD_LIBRARY_PATH

# Verify CUDA 11.8 is accessible
nvcc --version | grep "release 11.8"
if [ $? -eq 0 ]; then
    echo "✓ CUDA 11.8 is active"
else
    echo "✗ Warning: CUDA 11.8 not found in PATH"
fi

# 5. Upgrade pip and setuptools (CRITICAL for Python 3.12)
echo ""
echo "Step 5: Upgrading pip and setuptools..."
pip install -U pip setuptools wheel

# 6. Install PyTorch with CUDA 11.8
echo ""
echo "Step 6: Installing PyTorch with CUDA 11.8..."
pip uninstall -y torch torchvision torchaudio 2>/dev/null || true
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu118

# 7. Install OpenMMLab stack with CUDA 11.8
echo ""
echo "Step 7: Installing OpenMMLab stack..."
pip install -U openmim
mim install mmengine
# This will compile against CUDA 11.8 since CUDA_HOME points to it
CUDA_HOME=/usr/local/cuda-11.8 mim install 'mmcv==2.0.1'

# 8. Install mmagic and dependencies
echo ""
echo "Step 8: Installing mmagic and dependencies..."
pip install 'numpy<2.0'
pip install 'diffusers==0.21.4'
pip install 'transformers==4.27.4'
pip install 'huggingface_hub==0.16.4'
pip install 'mmagic==1.0.0'

# 9. Install other dependencies
echo ""
echo "Step 9: Installing additional dependencies..."
pip install opencv-python tqdm
pip install 'av>=10.0.0' click controlnet-aux einops 'face-alignment<=1.3.4' facexlib lmdb lpips mediapipe pandas Pillow resize_right tensorboard ftfy

# 10. Download model checkpoint
echo ""
echo "Step 10: Downloading RealBasicVSR checkpoint..."
mkdir -p checkpoints

# Copy config from mmagic installation
MMAGIC_PATH=$(python -c "import mmagic; import os; print(os.path.dirname(mmagic.__file__))")
CONFIG_SOURCE="$MMAGIC_PATH/.mim/configs/real_basicvsr/realbasicvsr_c64b20-1x30x8_8xb1-lr5e-5-150k_reds.py"

if [ -f "$CONFIG_SOURCE" ]; then
    cp "$CONFIG_SOURCE" checkpoints/config.py
    echo "Config copied from mmagic installation"
else
    echo "Warning: Config not found at $CONFIG_SOURCE"
fi

# Download checkpoint if not already present
if [ ! -f "checkpoints/model.pth" ]; then
    wget -O checkpoints/model.pth https://download.openmmlab.com/mmediting/restorers/real_basicvsr/realbasicvsr_c64b20_1x30x8_lr5e-5_150k_reds_20211104-52f77c2c.pth
    echo "Checkpoint downloaded"
else
    echo "Checkpoint already exists, skipping download"
fi

# 11. Verify installation
echo ""
echo "Step 11: Verifying installation..."
export CUDA_HOME=/usr/local/cuda-11.8
export PATH=/usr/local/cuda-11.8/bin:$PATH
export LD_LIBRARY_PATH=/usr/local/cuda-11.8/lib64:$LD_LIBRARY_PATH

python -c "import torch; print(f'✓ PyTorch: {torch.__version__}, CUDA: {torch.cuda.is_available()}, CUDA version: {torch.version.cuda}')"
python -c "import mmcv; print(f'✓ mmcv: {mmcv.__version__}')"
python -c "import mmagic; print(f'✓ mmagic: {mmagic.__version__}')"
python -c "from mmcv.ops import ModulatedDeformConv2d; print('✓ mmcv CUDA ops available')"

echo ""
echo "=== Setup Complete! ==="
echo ""
echo "IMPORTANT: Before running the VSR tool, set these environment variables:"
echo "  export CUDA_HOME=/usr/local/cuda-11.8"
echo "  export PATH=/usr/local/cuda-11.8/bin:\$PATH"
echo "  export LD_LIBRARY_PATH=/usr/local/cuda-11.8/lib64:\$LD_LIBRARY_PATH"
echo ""
echo "Or add them to your ~/.bashrc for persistence."
echo ""
echo "To run the VSR tool:"
echo "  python -m src.main <input_video> --config checkpoints/config.py --checkpoint checkpoints/model.pth"
echo ""
echo "Example:"
echo "  python -m src.main fixtures/short/TodayShowCanoeShort240p.mp4 --config checkpoints/config.py --checkpoint checkpoints/model.pth --chunk_size 5 --padding 2"
