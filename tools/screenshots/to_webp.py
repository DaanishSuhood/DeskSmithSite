# python -I to_webp.py <out folder> <tools/demo/img>: raw captures to .webp, without the window's shadow and black outline.
import pathlib, sys
from PIL import Image
out, img = map(pathlib.Path, sys.argv[1:3])
img.mkdir(parents=True, exist_ok=True)
for line in (out / "sizes.txt").read_text().splitlines():
    name, *n = line.split()
    w, h, x, y, fw, fh = map(int, n)
    im = Image.frombytes("RGB", (w, h), (out / (name + ".raw")).read_bytes(), "raw", "BGRX").crop((x + 1, y + 1, x + fw - 1, y + fh - 1))
    # A window caught before it finished drawing has a large area of one flat colour at the bottom.
    if len(im.crop((8, im.height * 3 // 5, im.width - 8, im.height - 8)).getcolors(1 << 24)) < 12:
        sys.exit(name + " came out blank; take the pictures again")
    im.save(img / (name + ".webp"), lossless=True, method=6)
print(len(list(img.glob("*.webp"))), "pictures, last", im.size)
