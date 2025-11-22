import subprocess
import os
import shutil
from .config import FFMPEG_BIN

def extract_frames(video_path, output_dir):
    """
    Extracts frames from a video file to a directory.
    
    Args:
        video_path (str): Path to the input video.
        output_dir (str): Directory to save extracted frames.
    """
    if not os.path.exists(output_dir):
        os.makedirs(output_dir)
    
    # Clear directory if it exists and has content? 
    # For now, let's assume we want a clean start or the caller handles it.
    
    # ffmpeg -i input.mp4 -vsync 0 output_dir/%06d.png
    cmd = [
        FFMPEG_BIN,
        "-i", video_path,
        "-vsync", "0",
        os.path.join(output_dir, "%06d.png")
    ]
    
    print(f"Extracting frames from {video_path} to {output_dir}...")
    subprocess.run(cmd, check=True)
    print("Extraction complete.")

def assemble_video(frames_dir, audio_source_path, output_path, fps=30):
    """
    Assembles frames from a directory into a video file, copying audio from source.
    
    Args:
        frames_dir (str): Directory containing frames (%06d.png).
        audio_source_path (str): Path to the original video to extract audio from.
        output_path (str): Path to save the output video.
        fps (float): Frame rate of the output video.
    """
    # ffmpeg -r fps -i frames_dir/%06d.png -i audio_source_path -c:v libx264 -crf 18 -c:a copy -map 0:v:0 -map 1:a:0 output_path
    # Note: We need to be careful with FPS. Ideally we read it from input.
    
    cmd = [
        FFMPEG_BIN,
        "-r", str(fps),
        "-i", os.path.join(frames_dir, "%06d.png"),
        "-i", audio_source_path,
        "-c:v", "libx264",
        "-pix_fmt", "yuv420p", # Ensure compatibility
        "-crf", "18",          # High quality
        "-c:a", "copy",        # Copy audio stream
        "-map", "0:v:0",
        "-map", "1:a:0",
        "-y",                  # Overwrite output
        output_path
    ]
    
    print(f"Assembling video to {output_path}...")
    subprocess.run(cmd, check=True)
    print("Assembly complete.")

def get_video_info(video_path):
    """
    Returns metadata about the video, specifically FPS.
    Uses ffprobe.
    """
    # This is a placeholder. For a robust CLI, we'd want to parse this.
    # For now, we might pass FPS manually or assume a default, 
    # but getting it from source is better.
    
    # Simple approach using ffprobe to get average frame rate
    cmd = [
        "ffprobe", 
        "-v", "error", 
        "-select_streams", "v:0", 
        "-show_entries", "stream=r_frame_rate", 
        "-of", "default=noprint_wrappers=1:nokey=1", 
        video_path
    ]
    
    result = subprocess.run(cmd, capture_output=True, text=True, check=True)
    fps_str = result.stdout.strip()
    
    if '/' in fps_str:
        num, den = map(int, fps_str.split('/'))
        return num / den
    return float(fps_str)
