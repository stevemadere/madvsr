# VSR Model Setup Policy & Dependency Guide

## Critical Lessons Learned

This document captures the hard-won knowledge from setting up multiple VSR models to avoid repeating mistakes.

---

## Environment Compatibility Matrix

### System Constraints (Vast.ai Ubuntu 24.04)
- **System CUDA**: 13.0 (cannot be changed)
- **System g++**: 13.3.0 (too new for older CUDA)
- **Python**: 3.8 recommended for maximum compatibility

### Working Combinations

#### ✅ RealBasicVSR Environment
```
Python: 3.8
PyTorch: 1.12.1+cu113
CUDA Toolkit: 11.3 (via conda)
mmcv-full: 1.6.0
g++: System default (13.3.0) - OK for conda CUDA
```
**Status**: WORKING
**Notes**: Uses conda's CUDA toolkit, avoids system CUDA conflicts

#### ✅ ST-AVSR / VSR-Transformer Environment
```
Python: 3.8
PyTorch: 1.13.0+cu117 (pip wheel)
CUDA Toolkit: 11.7 (manually installed to /usr/local/cuda-11.7)
mmcv-full: 1.7.0 (pre-built wheel)
g++: 11.5.0 (installed via apt, set as default)
```
**Status**: WORKING (after extensive fixes)
**Notes**: Requires manual CUDA 11.7 installation + g++ downgrade

---

## Dependency Hell Patterns & Solutions

### Pattern 1: mmcv Compilation Failures

**Problem**: `mmcv` tries to compile against system CUDA (13.0) but PyTorch was built with older CUDA (11.7)

**Solutions**:
1. **Use pre-built wheels** (PREFERRED):
   ```bash
   pip install https://download.openmmlab.com/mmcv/dist/cu117/torch1.13.0/mmcv_full-1.7.0-cp38-cp38-manylinux1_x86_64.whl
   ```

2. **Install matching CUDA toolkit**:
   - Download CUDA 11.7 installer
   - Install with `--silent --toolkit --override`
   - Set `CUDA_HOME=/usr/local/cuda-11.7`

3. **NEVER use `mim install mmcv-full`** without setting CUDA_HOME first

### Pattern 2: g++ Version Incompatibility

**Problem**: CUDA 11.7 requires g++ ≤ 11.5.0, but system has g++ 13.3.0

**Solution**:
```bash
sudo apt-get install g++-11 gcc-11
sudo update-alternatives --install /usr/bin/g++ g++ /usr/bin/g++-11 110
sudo update-alternatives --set g++ /usr/bin/g++-11
```

### Pattern 3: Package Manager Hangs

**Problem**: `conda` hangs for 10+ minutes solving environments

**Solution**: Always use `mamba`:
```bash
# Install mamba if not present
conda install -n base -c conda-forge mamba -y

# Use mamba for environment creation
mamba create -n myenv python=3.8 -y
```

### Pattern 4: Python Package API Changes

**Problem**: `positional-encodings` changed API between versions

**Solution**:
- Check actual import path: `from positional_encodings.positional_encodings import X`
- Pin to specific working version: `positional-encodings==5.0.0`
- Patch model code if needed with `sed -i`

---

## Setup Script Template

```bash
#!/bin/bash
set -e

# 1. Check README for exact requirements FIRST
#    - PyTorch version
#    - CUDA version
#    - mmcv version

# 2. Initialize mamba (not conda)
source /opt/miniforge3/etc/profile.d/conda.sh
if ! command -v mamba &> /dev/null; then
    conda install -n base -c conda-forge mamba -y
fi

# 3. Create environment with mamba
mamba create -n mymodel python=3.8 -y
conda activate mymodel

# 4. Install PyTorch from pip (faster than conda)
pip install torch==1.13.0+cu117 torchvision==0.14.0+cu117 \
    --extra-index-url https://download.pytorch.org/whl/cu117

# 5. Install mmcv-full from pre-built wheel
pip install https://download.openmmlab.com/mmcv/dist/cu117/torch1.13.0/mmcv_full-1.7.0-cp38-cp38-manylinux1_x86_64.whl

# 6. Install CUDA toolkit if needed (for compilation)
if [ ! -d "/usr/local/cuda-11.7" ]; then
    cd /tmp
    wget https://developer.download.nvidia.com/compute/cuda/11.7.1/local_installers/cuda_11.7.1_515.65.01_linux.run
    sudo sh cuda_11.7.1_515.65.01_linux.run --silent --toolkit --override
    
    # Set environment
    export CUDA_HOME=/usr/local/cuda-11.7
    export PATH=$CUDA_HOME/bin:$PATH
    export LD_LIBRARY_PATH=$CUDA_HOME/lib64:$LD_LIBRARY_PATH
fi

# 7. Install compatible g++ if needed
if ! g++ --version | grep -q "11\."; then
    sudo apt-get update
    sudo apt-get install -y g++-11 gcc-11
    sudo update-alternatives --install /usr/bin/g++ g++ /usr/bin/g++-11 110
    sudo update-alternatives --set g++ /usr/bin/g++-11
fi

# 8. Install model-specific dependencies
pip install -r requirements.txt

# 9. Compile model (if needed)
python setup.py develop
```

---

## Model-Specific Notes

### RealBasicVSR
- **Quality**: Acceptable but dated
- **Scaling**: 4x only
- **Setup Difficulty**: Easy (conda handles everything)
- **Inference**: Simple wrapper script

### ST-AVSR
- **Quality**: Poor - adds artifacts to clean footage
- **Scaling**: Arbitrary (2x, 4x, etc.)
- **Setup Difficulty**: Hard (CUDA/g++ issues)
- **Inference**: Direct Python script
- **Verdict**: NOT RECOMMENDED for photorealistic content

### VSR-Transformer
- **Quality**: Unknown (couldn't test)
- **Scaling**: 4x only
- **Setup Difficulty**: Very Hard (all issues above + config complexity)
- **Inference**: Config-based, complex
- **Verdict**: Too complex for practical use

### BasicVSR++ (Recommended Next Try)
- **Quality**: State-of-the-art on real-world datasets
- **Scaling**: 4x
- **Setup Difficulty**: Medium (similar to RealBasicVSR)
- **Inference**: Has `restoration_video_demo.py` script
- **Datasets**: REDS, Vimeo-90K (photorealistic)

---

## Pre-Flight Checklist

Before attempting to set up ANY new VSR model:

1. ✅ Read the model's README completely
2. ✅ Check PyTorch/CUDA/mmcv version requirements
3. ✅ Verify if pre-built mmcv wheels exist for that combination
4. ✅ Check if model has simple inference script (not just config-based)
5. ✅ Verify model was trained on photorealistic data (not anime)
6. ✅ Check GitHub issues for common setup problems
7. ✅ Prepare to install CUDA toolkit + g++ downgrade if needed

---

## Red Flags (Abort Setup)

- ❌ Model requires PyTorch < 1.8 (too old for RTX 4090)
- ❌ Model only has config-based inference (no simple script)
- ❌ Model trained on anime/cartoon datasets
- ❌ Model requires TensorFlow (mixing frameworks)
- ❌ Model hasn't been updated in 2+ years
- ❌ Model has 50+ open issues about setup problems

---

## Success Criteria

A model setup is SUCCESSFUL when:
1. ✅ Model imports without errors
2. ✅ Can process a single frame without crashing
3. ✅ Output resolution is correct (e.g., 320x240 → 1280x960 for 4x)
4. ✅ Output quality is BETTER than bicubic upscaling
5. ✅ No obvious artifacts on sharp edges/text
6. ✅ Processing speed is reasonable (< 1 min per frame on RTX 4090)

---

## File Locations

- **Setup scripts**: `/Volumes/case_sensitive_fs/madvsr/setup_*.sh`
- **Model weights**: `/Volumes/case_sensitive_fs/madvsr/model_weights/`
- **Test videos**: `/Volumes/case_sensitive_fs/madvsr/fixtures/short/`
- **Conda envs**: `/venv/{envname}/`
- **CUDA toolkits**: `/usr/local/cuda-{version}/`
