#!/bin/bash
set -e

echo "=== ST-AVSR Setup (No mmcv) ==="

# Source conda
source /opt/miniforge3/etc/profile.d/conda.sh

# Activate stavsr environment (already created)
conda activate stavsr

echo "Installing PyTorch 1.13.0 + CUDA 11.7..."
pip install torch==1.13.0+cu117 torchvision==0.14.0+cu117 torchaudio==0.13.0 --extra-index-url https://download.pytorch.org/whl/cu117

echo "Installing dependencies..."
pip install opencv-python numpy matplotlib imageio scikit-image thop tqdm cupy-cuda11x

# Clone repo
cd /workspace
if [ ! -d "ST-AVSR" ]; then
    git clone https://github.com/shangwei5/ST-AVSR.git
fi

echo "Verifying installation..."
python -c "import torch; print(f'PyTorch: {torch.__version__}, CUDA available: {torch.cuda.is_available()}')"
python -c "import cv2, numpy, imageio; print('✓ All dependencies installed')"

echo "Setup Complete!"
