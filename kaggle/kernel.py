# Kaggle GPU job for Sith Fireplace TV: Real-ESRGAN x4plus upscale of the loop.
# Pushed and run by kaggle/run.sh; reads the private dataset made from
# work/upscale_input.mkv and leaves sith_upscaled.mp4 in /kaggle/working.
import glob, os, shutil, subprocess, sys, urllib.request

if not shutil.which("ffprobe"):
    subprocess.run("apt-get -qq update && apt-get -qq install -y ffmpeg", shell=True, check=True)
import torch
assert torch.cuda.is_available(), "No GPU attached: push with --accelerator NvidiaTeslaT4"
print("GPU:", torch.cuda.get_device_name(0))

src = glob.glob("/kaggle/input/**/upscale_input.mkv", recursive=True)
assert src, "upscale_input.mkv not found under /kaggle/input"
base = "https://raw.githubusercontent.com/crash101g/sith-fireplace-tv/main/colab/upscale.py"
urllib.request.urlretrieve(base, "upscale.py")
urllib.request.urlretrieve(
    "https://github.com/xinntao/Real-ESRGAN/releases/download/v0.1.0/RealESRGAN_x4plus.pth",
    "/tmp/RealESRGAN_x4plus.pth")

subprocess.run([sys.executable, "upscale.py", src[0], "/tmp/out",
                "--weights", "/tmp/RealESRGAN_x4plus.pth"], check=True)
shutil.move("/tmp/out/sith_upscaled.mp4", "/kaggle/working/sith_upscaled.mp4")
os.remove("upscale.py")
print("Output:", os.path.getsize("/kaggle/working/sith_upscaled.mp4") // 10**6, "MB")
