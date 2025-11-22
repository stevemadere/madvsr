import os
import torch
import cv2
import numpy as np
import glob
from tqdm import tqdm
import math

try:
    from mmagic.apis import init_model
    from mmagic.utils import tensor2img
except ImportError:
    print("Warning: mmagic not installed. Inference will fail.")
    init_model = None
    tensor2img = None

class VSRInference:
    def __init__(self, config_path, checkpoint_path, device='cuda'):
        self.device = device
        if init_model is None:
            raise ImportError("mmagic is not installed. Please install it to run inference.")
        
        print(f"Loading model from {config_path}...")
        self.model = init_model(config_path, checkpoint_path, device=device)
        self.model.eval()

    def process_frames(self, input_dir, output_dir, chunk_size=20, padding=5):
        """
        Process frames in chunks to save memory.
        
        Args:
            input_dir (str): Directory containing input frames.
            output_dir (str): Directory to save output frames.
            chunk_size (int): Number of frames to process at once (excluding padding).
            padding (int): Number of frames to pad on each side for temporal consistency.
        """
        if not os.path.exists(output_dir):
            os.makedirs(output_dir)

        frame_paths = sorted(glob.glob(os.path.join(input_dir, "*.png")))
        if not frame_paths:
            raise ValueError(f"No frames found in {input_dir}")

        num_frames = len(frame_paths)
        print(f"Found {num_frames} frames. Processing in chunks of {chunk_size}...")

        # Calculate chunks
        # We want to process frames [i : i+chunk_size]
        # But we need context: [i-padding : i+chunk_size+padding]
        
        for i in tqdm(range(0, num_frames, chunk_size)):
            # Define the core range we want to output
            start_idx = i
            end_idx = min(i + chunk_size, num_frames)
            current_chunk_len = end_idx - start_idx
            
            # Define the padded range for input
            pad_start = max(0, start_idx - padding)
            pad_end = min(num_frames, end_idx + padding)
            
            # Load frames for the padded range
            input_tensor = self._load_frames(frame_paths[pad_start:pad_end])
            
            # Run inference
            with torch.no_grad():
                output_tensor = self.model(input_tensor, mode='tensor')
                # Output shape: (1, T, C, H, W)
            
            # Extract the valid part (remove padding)
            # We need to map the output indices back to the core range
            # The output tensor corresponds to frames [pad_start : pad_end]
            # We want frames [start_idx : end_idx]
            
            # Calculate relative indices in the output tensor
            rel_start = start_idx - pad_start
            rel_end = rel_start + current_chunk_len
            
            valid_output = output_tensor[:, rel_start:rel_end, ...]
            
            # Save frames
            self._save_frames(valid_output, output_dir, start_idx)
            
            # Cleanup to save memory
            del input_tensor
            del output_tensor
            del valid_output
            torch.cuda.empty_cache()

    def _load_frames(self, paths):
        frames = []
        for p in paths:
            img = cv2.imread(p)
            # Convert BGR to RGB
            img = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
            # Normalize to [0, 1]
            img = img.astype(np.float32) / 255.0
            frames.append(img)
        
        # Stack: (T, H, W, C)
        frames = np.stack(frames, axis=0)
        # Transpose to (1, T, C, H, W)
        frames = torch.from_numpy(frames).permute(0, 3, 1, 2).unsqueeze(0)
        return frames.to(self.device)

    def _save_frames(self, tensor, output_dir, start_idx):
        # tensor: (1, T, C, H, W)
        tensor = tensor.squeeze(0) # (T, C, H, W)
        for t in range(tensor.size(0)):
            frame_tensor = tensor[t] # (C, H, W)
            # tensor2img converts to BGR and uint8
            img = tensor2img(frame_tensor)
            
            # Save
            frame_idx = start_idx + t
            save_path = os.path.join(output_dir, f"{frame_idx:06d}.png")
            cv2.imwrite(save_path, img)
