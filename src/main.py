import argparse
import os
import shutil
import sys
from .config import OUTPUT_DIR, TEMP_DIR
from .ffmpeg_utils import extract_frames, assemble_video, get_video_info
from .inference import VSRInference

def main():
    parser = argparse.ArgumentParser(description="Video Super-Resolution CLI")
    parser.add_argument("input_video", help="Path to input video")
    parser.add_argument("--output", help="Path to output video", default=None)
    parser.add_argument("--config", help="Path to model config file", default=None)
    parser.add_argument("--checkpoint", help="Path to model checkpoint", default=None)
    parser.add_argument("--chunk_size", type=int, default=10, help="Number of frames to process at once")
    parser.add_argument("--padding", type=int, default=5, help="Padding frames for temporal consistency")
    parser.add_argument("--keep_frames", action="store_true", help="Keep temporary frames after processing")
    
    args = parser.parse_args()
    
    input_path = os.path.abspath(args.input_video)
    if not os.path.exists(input_path):
        print(f"Error: Input file {input_path} not found.")
        sys.exit(1)
        
    if args.output:
        output_path = os.path.abspath(args.output)
    else:
        base, ext = os.path.splitext(input_path)
        output_path = f"{base}_upscaled{ext}"
    
    # Setup temp dirs
    video_name = os.path.splitext(os.path.basename(input_path))[0]
    frames_in_dir = os.path.join(TEMP_DIR, video_name, "input_frames")
    frames_out_dir = os.path.join(TEMP_DIR, video_name, "output_frames")
    
    # 1. Extract Frames
    print("\n=== Step 1: Extracting Frames ===")
    extract_frames(input_path, frames_in_dir)
    
    # 2. Inference
    print("\n=== Step 2: Running Inference ===")
    if not args.config or not args.checkpoint:
        print("Error: --config and --checkpoint are currently required.")
        # In a future version, we could support model names or auto-download
        sys.exit(1)
        
    try:
        inferencer = VSRInference(args.config, args.checkpoint)
        inferencer.process_frames(frames_in_dir, frames_out_dir, chunk_size=args.chunk_size, padding=args.padding)
    except Exception as e:
        print(f"Error during inference: {e}")
        sys.exit(1)
        
    # 3. Assemble
    print("\n=== Step 3: Assembling Video ===")
    fps = get_video_info(input_path)
    print(f"Detected FPS: {fps}")
    assemble_video(frames_out_dir, input_path, output_path, fps=fps)
    
    # Cleanup
    if not args.keep_frames:
        print("\nCleaning up temporary files...")
        shutil.rmtree(os.path.join(TEMP_DIR, video_name))
    
    print(f"\nDone! Output saved to {output_path}")

if __name__ == "__main__":
    main()
