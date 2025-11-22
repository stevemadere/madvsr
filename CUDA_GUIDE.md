# CUDA 11.8 Deployment Guide

After hours of fighting CUDA 12.4 compatibility issues, we've created a setup script for **Ubuntu 22.04 + CUDA 11.8**, which has much better pre-built wheel support.

## Recommended Setup

### Option 1: Fresh Ubuntu 22.04 Instance (Recommended)

1. **Launch vast.ai instance** with [Ubuntu 22.04 template](https://cloud.vast.ai/template/readme/d24247558c10c277bd04b3d37b872bcb)

2. **Clone and setup:**
   ```bash
   cd /workspace
   git clone <repo-url> madvsr
   cd madvsr
   chmod +x setup_cuda118.sh
   ./setup_cuda118.sh
   ```

3. **Test:**
   ```bash
   python -m src.main fixtures/short/TodayShowCanoeShort240p.mp4 \
     --config checkpoints/config.py \
     --checkpoint checkpoints/model.pth \
     --chunk_size 5 --padding 2
   ```

### Option 2: CUDA Base Image (Advanced)

If using the CUDA base image with CUDA 12.4, you'll need to:
- Manually patch `mmagic` version checks
- Deal with ongoing dependency conflicts
- **Not recommended** unless you have specific requirements

## Why CUDA 11.8?

- `mmcv==2.0.1` has official pre-built wheels for CUDA 11.8
- `mmagic==1.0.0` is fully compatible with `mmcv 2.0.1`
- No compilation required - everything installs from wheels
- Proven stable combination

## What We Learned

The CUDA 12.4 issues we encountered:
1. `mmcv 2.0.1` doesn't have pre-built wheels for CUDA 12.4
2. `mmcv 2.2.0` has CUDA 12.4 wheels but `mmagic 1.0.0` rejects it
3. `mmagic 1.2.0` requires `diffusers>=0.23.0` which needs `transformers>=4.34.0`
4. Upgrading `transformers` causes `mmcv` to be reinstalled without CUDA ops
5. **Circular dependency hell with no clean solution**

## Files

- `setup_cuda118.sh` - Setup script for Ubuntu 22.04 + CUDA 11.8
- `setup.sh` - Original script (CUDA 12.4, has issues)
- `requirements_pinned.txt` - Dependency versions (for reference)
