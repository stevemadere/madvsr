#!/bin/bash
set -e

echo "=== RealBasicVSR Setup (Original Repo) ==="
echo "Using the original ckkelvinchan/RealBasicVSR repository"
echo ""

# 1. Clone the original RealBasicVSR repository
echo "Step 1: Cloning RealBasicVSR repository..."
cd /workspace
if [ ! -d "RealBasicVSR" ]; then
    git clone https://github.com/ckkelvinchan/RealBasicVSR.git
fi
cd RealBasicVSR

# 2. Initialize conda and create Python 3.8 environment
echo ""
echo "Step 2: Creating Python 3.8 environment..."

# Source conda initialization
if [ -f "/opt/miniforge3/etc/profile.d/conda.sh" ]; then
    source /opt/miniforge3/etc/profile.d/conda.sh
elif [ -f "$HOME/miniconda3/etc/profile.d/conda.sh" ]; then
    source $HOME/miniconda3/etc/profile.d/conda.sh
elif [ -f "$HOME/anaconda3/etc/profile.d/conda.sh" ]; then
    source $HOME/anaconda3/etc/profile.d/conda.sh
else
    echo "Error: Could not find conda installation"
    exit 1
fi

conda create -n realbasicvsr python=3.8 -y
conda activate realbasicvsr

# 3. Install PyTorch 1.7.1 with CUDA 10.1
echo ""
echo "Step 3: Installing PyTorch 1.7.1..."
conda install pytorch==1.7.1 torchvision==0.8.2 torchaudio==0.7.2 cudatoolkit=10.1 -c pytorch -y

# 4. Install mim and mmcv-full
echo ""
echo "Step 4: Installing mmcv-full..."
pip install openmim
mim install mmcv-full

# 5. Install mmedit
echo ""
echo "Step 5: Installing mmedit..."
pip install mmedit

# 6. Download pre-trained weights
echo ""
echo "Step 6: Downloading pre-trained weights..."
mkdir -p checkpoints
if [ ! -f "checkpoints/RealBasicVSR_x4.pth" ]; then
    wget -O checkpoints/RealBasicVSR_x4.pth "https://www.dropbox.com/s/eufigxmmkv5woop/RealBasicVSR.pth?dl=1"
fi

# 7. Verify installation
echo ""
echo "Step 7: Verifying installation..."
python -c "import torch; print(f'✓ PyTorch: {torch.__version__}')"
python -c "import mmcv; print(f'✓ mmcv: {mmcv.__version__}')"
python -c "import mmedit; print(f'✓ mmedit: {mmedit.__version__}')"

echo ""
echo "=== Setup Complete! ==="
echo ""
echo "To run inference:"
echo "  conda activate realbasicvsr"
echo "  python inference_realbasicvsr.py configs/realbasicvsr_x4.py checkpoints/RealBasicVSR_x4.pth INPUT OUTPUT"
echo ""
echo "Example (video):"
echo "  python inference_realbasicvsr.py configs/realbasicvsr_x4.py checkpoints/RealBasicVSR_x4.pth input.mp4 output.mp4 --fps=30"
