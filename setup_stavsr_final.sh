#!/bin/bash
set -e

echo "=== ST-AVSR Environment Setup (Exact Replica) ==="

# Source conda
source /opt/miniforge3/etc/profile.d/conda.sh

# Activate stavsr environment
conda activate stavsr

echo "Installing PyTorch 1.13.0 + CUDA 11.7..."
pip install torch==1.13.0+cu117 torchvision==0.14.0+cu117 torchaudio==0.13.0 --extra-index-url https://download.pytorch.org/whl/cu117

echo "Installing mmcv-full 1.7.0 (pre-built wheel for cu117/torch1.13)..."
# Use the available 1.7.0 version instead of 1.6.2
pip install https://download.openmmlab.com/mmcv/dist/cu117/torch1.13.0/mmcv_full-1.7.0-cp38-cp38-manylinux1_x86_64.whl

echo "Installing other dependencies..."
pip install opencv-python numpy matplotlib imageio scikit-image thop tqdm cupy-cuda11x

echo "Verifying installation..."
python -c "import torch; print(f'PyTorch: {torch.__version__}, CUDA: {torch.cuda.is_available()}')"
python -c "import mmcv; print(f'mmcv: {mmcv.__version__}')"
python -c "from mmcv.ops import ModulatedDeformConv2d; print('✓ mmcv ops available')"

echo "Setup Complete!"
