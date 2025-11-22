#!/bin/bash
set -e

echo "=== ST-AVSR Setup Script ==="
echo "Setting up environment for ST-AVSR (ECCV 2024)"
echo ""

# 1. Initialize conda
echo "Step 1: Initializing conda..."
if [ -f "/opt/miniforge3/etc/profile.d/conda.sh" ]; then
    source /opt/miniforge3/etc/profile.d/conda.sh
elif [ -f "$HOME/miniconda3/etc/profile.d/conda.sh" ]; then
    source $HOME/miniconda3/etc/profile.d/conda.sh
elif [ -f "$HOME/anaconda3/etc/profile.d/conda.sh" ]; then
    source $HOME/anaconda3/etc/profile.d/conda.sh
fi

# 2. Create Python 3.8 environment
echo ""
echo "Step 2: Creating Python 3.8 environment..."
conda create -n stavsr python=3.8 -y
conda activate stavsr

# 3. Install PyTorch 1.13.0 with CUDA 11.7
echo ""
echo "Step 3: Installing PyTorch 1.13.0..."
# ST-AVSR requires PyTorch 1.13.0 and CUDA 11.7
conda install pytorch==1.13.0 torchvision==0.14.0 torchaudio==0.13.0 pytorch-cuda=11.7 -c pytorch -c nvidia -y

# 4. Install mmcv-full 1.6.2
echo ""
echo "Step 4: Installing mmcv-full..."
pip install -U openmim
mim install mmcv-full==1.6.2

# 5. Install other requirements
echo ""
echo "Step 5: Installing dependencies..."
pip install opencv-python numpy matplotlib imageio scikit-image thop tqdm cupy-cuda11x

# 6. Clone ST-AVSR if not present
echo ""
echo "Step 6: Setting up ST-AVSR repo..."
cd /workspace
if [ ! -d "ST-AVSR" ]; then
    git clone https://github.com/shangwei5/ST-AVSR.git
fi

# 7. Download Pre-trained Model
echo ""
echo "Step 7: Downloading Pre-trained Model..."
cd ST-AVSR
# Note: The README provides Baidu/Google Drive links which are hard to wget.
# We'll need to manually upload the model or find a direct link.
# For now, we'll check if it exists.
if [ ! -f "refsrrnn_cuf_siren_adists_only_future_t2.pth" ]; then
    echo "WARNING: Pre-trained model not found!"
    echo "Please download 'refsrrnn_cuf_siren_adists_only_future_t2.pth' and place it in /workspace/ST-AVSR/"
else
    echo "Pre-trained model found."
fi

# 8. Verify installation
echo ""
echo "Step 8: Verifying installation..."
python -c "import torch; print(f'✓ PyTorch: {torch.__version__}, CUDA: {torch.version.cuda}')"
python -c "import mmcv; print(f'✓ mmcv: {mmcv.__version__}')"
python -c "import cupy; print(f'✓ cupy installed')"

echo ""
echo "=== Setup Complete! ==="
echo "To run ST-AVSR:"
echo "  conda activate stavsr"
echo "  cd /workspace/ST-AVSR"
echo "  # Run inference command..."
