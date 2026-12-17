# Used by make_demo.mjs: python -I to_webp.py <folder of frames> <output name without .webp>
import json, os, pathlib, sys
from PIL import Image, ImageChops

folder, out = pathlib.Path(sys.argv[1]), sys.argv[2]
plan = json.loads((folder / "times.json").read_text())
times = plan["times"]
frames, lasts = [], []
for path, ms in zip(sorted(folder.glob("*.png")), times):
    im = Image.open(path).convert("RGB")
    if frames and not ImageChops.difference(frames[-1], im).getbbox():
        sys.exit(f"{path.name} is the same as the one before it: taken too early, or a state that changes nothing")
    frames.append(im)
    lasts.append(ms)
# Lossless suits flat colour and text: sharper than lossy, and only what changed is stored.
frames[0].save(out + ".webp", save_all=True, append_images=frames[1:], duration=lasts, loop=0, lossless=True, quality=90, method=6, minimize_size=True)
# The still is the state that scene.html marks with still().
Image.open(sorted(folder.glob("*.png"))[plan["still"]]).convert("RGB").save(out + "-still.webp", lossless=True, quality=100, method=6)
print(len(frames), "frames,", round(sum(lasts) / 1000, 1), "s,", frames[0].size, os.path.getsize(out + ".webp") // 1024, "KB")
