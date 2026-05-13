"""将文件夹内 JPG 按文件名顺序合并为单个 PDF；每页统一为固定版式（A4，内容等比缩放居中）。"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path


# A4 竖版，像素尺寸由 DPI 推算（每页物理尺寸一致，便于扫描件对齐）
PAGE_DPI = 200
PAGE_W = int(round(210 / 25.4 * PAGE_DPI))
PAGE_H = int(round(297 / 25.4 * PAGE_DPI))
PAGE_SIZE = (PAGE_W, PAGE_H)


def _load_page(path: Path):
    from PIL import Image, ImageOps

    with Image.open(path) as im:
        rgb = im.convert("RGB")
        fitted = ImageOps.contain(rgb, PAGE_SIZE, method=Image.Resampling.LANCZOS)
    canvas = Image.new("RGB", PAGE_SIZE, (255, 255, 255))
    x = (PAGE_W - fitted.width) // 2
    y = (PAGE_H - fitted.height) // 2
    canvas.paste(fitted, (x, y))
    return canvas


def main() -> None:
    try:
        import PIL  # noqa: F401
    except ImportError:
        print("请先在该环境中安装: pip install Pillow", file=sys.stderr)
        sys.exit(1)

    parser = argparse.ArgumentParser(description="Merge JPGs into one uniform A4 PDF.")
    parser.add_argument("--input-dir", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()

    input_dir = args.input_dir.resolve()
    if not input_dir.is_dir():
        print(f"不是有效文件夹: {input_dir}", file=sys.stderr)
        sys.exit(1)

    exts = {".jpg", ".jpeg"}
    paths = sorted(
        (p for p in input_dir.iterdir() if p.is_file() and p.suffix.lower() in exts),
        key=lambda p: p.name.lower(),
    )
    if not paths:
        print("未找到 JPG/JPEG 文件", file=sys.stderr)
        sys.exit(1)

    pages = [_load_page(p) for p in paths]
    first, *rest = pages

    args.output.parent.mkdir(parents=True, exist_ok=True)
    out = args.output.resolve()
    first.save(
        out,
        "PDF",
        save_all=True,
        append_images=rest,
        resolution=PAGE_DPI,
    )


if __name__ == "__main__":
    main()
