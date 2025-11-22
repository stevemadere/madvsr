#!/bin/bash
set -e

echo "=== ST-AVSR Setup (Explicit Mamba) ==="

# Explicitly define mamba path
MAMBA_CMD="/opt/miniforge3/bin/mamba"

if [ ! -x "$MAMBA_CMD" ]; then
    echo "Error: Mamba not found at $MAMBA_CMD"
    exit 1
fi

echo "Using package manager: $MAMBA_CMD"

# Initialize shell for mamba
source /opt/miniforge3/etc/profile.d/conda.sh
source /opt/miniforge3/etc/profile.d/mamba.sh

# Create environment if it doesn't exist
if ! conda env list | grep -q "stavsr"; then
    echo "Creating environment 'stavsr'..."
    $MAMBA_CMD create -n stavsr python=3.8 -y
fi

conda activate stavsr

echo "Installing PyTorch and MKL..."
# Use mamba for faster solving
$MAMBA_CMD install -y mkl mkl-service

echo "Installing PyTorch via pip (faster than conda solve)..."
pip install torch==1.13.0+cu117 torchvision==0.14.0+cu117 torchaudio==0.13.0 --extra-index-url https://download.pytorch.org/whl/cu117

echo "Installing mmcv-full (forcing CUDA 11.7)..."
# Set CUDA_HOME to CUDA 11.7 if it exists
if [ -d "/usr/local/cuda-11.7" ]; then
    export CUDA_HOME=/usr/local/cuda-11.7
    export PATH=$CUDA_HOME/bin:$PATH
    export LD_LIBRARY_PATH=$CUDA_HOME/lib64:$LD_LIBRARY_PATH
fi
pip install -U openmim
mim install mmcv-full==1.6.2

echo "Installing dependencies..."
pip install opencv-python numpy matplotlib imageio scikit-image thop tqdm cupy-cuda11x

# Clone repo
cd /workspace
if [ ! -d "ST-AVSR" ]; then
    git clone https://github.com/shangwei5/ST-AVSR.git
fi

echo "Setup Complete!"
