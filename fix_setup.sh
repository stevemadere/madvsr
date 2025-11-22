#!/bin/bash
set -e

echo "=== ST-AVSR Setup Fix Script ==="

# Source conda
if [ -f "/opt/miniforge3/etc/profile.d/conda.sh" ]; then
    source /opt/miniforge3/etc/profile.d/conda.sh
elif [ -f "$HOME/miniconda3/etc/profile.d/conda.sh" ]; then
    source $HOME/miniconda3/etc/profile.d/conda.sh
elif [ -f "$HOME/anaconda3/etc/profile.d/conda.sh" ]; then
    source $HOME/anaconda3/etc/profile.d/conda.sh
fi

conda activate stavsr

echo "Fixing PyTorch installation..."
# Force reinstall of MKL and PyTorch to resolve symbol error
conda install -y mkl=2024.0.0 mkl-service=2.4.0
pip install torch==1.13.0+cu117 torchvision==0.14.0+cu117 torchaudio==0.13.0 --extra-index-url https://download.pytorch.org/whl/cu117

echo "Retrying mmcv-full installation..."
pip install -U openmim
mim install mmcv-full==1.6.2

echo "Installing remaining dependencies..."
pip install opencv-python numpy matplotlib imageio scikit-image thop tqdm cupy-cuda11x

# Clone repo if missing (it failed before)
cd /workspace
if [ ! -d "ST-AVSR" ]; then
    git clone https://github.com/shangwei5/ST-AVSR.git
fi

echo "Setup Fix Complete!"
