# Alternative Approach: Real-ESRGAN (Portable)

After spending hours fighting `mmagic`/`mmcv` dependency hell, here's a **much simpler alternative** using Real-ESRGAN portable executables.

## Why Real-ESRGAN?

- ✅ **No Python dependencies** - uses NCNN framework
- ✅ **Portable executables** - download and run
- ✅ **No CUDA version conflicts** - self-contained
- ✅ **Works immediately** - no compilation needed
- ✅ **Good quality** - comparable to RealBasicVSR for many use cases

## Quick Start

### 1. Download Real-ESRGAN

```bash
cd /workspace
wget https://github.com/xinntao/Real-ESRGAN/releases/download/v0.2.5.0/realesrgan-ncnn-vulkan-20220424-ubuntu.zip
unzip realesrgan-ncnn-vulkan-20220424-ubuntu.zip
cd realesrgan-ncnn-vulkan-20220424-ubuntu
```

### 2. Test on an Image

```bash
./realesrgan-ncnn-vulkan -i input.jpg -o output.jpg -s 4
```

### 3. Process Video (Frame by Frame)

```bash
# Extract frames
ffmpeg -i input.mp4 frames/%06d.png

# Upscale all frames
for f in frames/*.png; do
    ./realesrgan-ncnn-vulkan -i "$f" -o "upscaled_$(basename $f)" -s 4
done

# Reassemble video
ffmpeg -framerate 30 -i upscaled_%06d.png -i input.mp4 -c:v libx264 -c:a copy output.mp4
```

## Comparison: Real-ESRGAN vs RealBasicVSR

| Feature | Real-ESRGAN | RealBasicVSR (mmagic) |
|---------|-------------|----------------------|
| **Installation** | Download executable | Hours of dependency hell |
| **Dependencies** | None (NCNN) | Python, PyTorch, CUDA, mmcv, mmagic |
| **CUDA Issues** | None | Version conflicts everywhere |
| **Temporal Consistency** | Frame-by-frame | Multi-frame (better) |
| **Quality** | Excellent for images | Better for video |
| **Setup Time** | 2 minutes | 6+ hours (and counting) |

## When to Use Each

**Use Real-ESRGAN if:**
- You want something that works NOW
- You're upscaling short clips
- You don't need perfect temporal consistency
- You value simplicity over perfection

**Use RealBasicVSR if:**
- You need the absolute best temporal consistency
- You're processing long videos
- You have a working Docker image or environment
- You have time to fight dependencies

## Recommendation

Given the dependency hell we've encountered, I recommend:

1. **Start with Real-ESRGAN** to get working results immediately
2. **Test on your actual use case** to see if quality is acceptable
3. **Only pursue RealBasicVSR** if Real-ESRGAN's quality isn't sufficient

## Alternative: Video2X

Video2X is a wrapper that supports multiple upscalers including Real-ESRGAN:

```bash
pip install video2x
video2x -i input.mp4 -o output.mp4 -p realesrgan
```

This gives you a simple CLI while still using Real-ESRGAN's engine.
