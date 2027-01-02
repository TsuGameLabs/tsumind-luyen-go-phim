#!/usr/bin/env python3
"""Sinh ảnh bộ cài Inno Setup từ logo gốc: nền phẳng, chỉ có logo. Chạy lại khi đổi logo (cần Pillow)."""
from pathlib import Path

from PIL import Image

GOC = Path(__file__).resolve().parents[2]
RA = Path(__file__).resolve().parent / "anh"
LON = [(164, 314), (269, 515)]
NHO = [58, 97, 124]


def main() -> None:
    logo = Image.open(GOC / "brand/nguon/logo-goc.png").convert("RGBA")
    RA.mkdir(exist_ok=True)
    nen = logo.getpixel((logo.width // 2, logo.height // 20))[:3]  # màu nền sẵn có của logo
    for r, c in LON:
        anh = Image.new("RGB", (r, c), nen)
        canh = round(r * 0.72)
        nho = logo.resize((canh, canh), Image.LANCZOS)
        anh.paste(nho, ((r - canh) // 2, (c - canh) // 2), nho)
        anh.save(RA / f"lon-{r}x{c}.bmp")
    for n in NHO:
        anh = Image.new("RGB", (n, n), "white")
        nho = logo.resize((n, n), Image.LANCZOS)
        anh.paste(nho, (0, 0), nho)
        anh.save(RA / f"nho-{n}x{n}.bmp")


if __name__ == "__main__":
    main()
