"""Assemble the Marketplace demo GIF from Chrome screenshots.

The frames are produced by scripts/generate-marketplace-preview.ps1. Every frame
file is named frame-<milliseconds>.png, so the GIF timing stays in sync with the
HTML timeline.
"""

from __future__ import annotations

import argparse
import re
from pathlib import Path

from PIL import Image


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser()
    parser.add_argument("--frames", required=True, type=Path)
    parser.add_argument("--out", required=True, type=Path)
    parser.add_argument("--step", type=int, default=80, help="Frame step in milliseconds")
    parser.add_argument("--colors", type=int, default=128)
    return parser.parse_args()


def main() -> None:
    args = parse_args()

    files = sorted(args.frames.glob("frame-*.png"))
    if not files:
        raise SystemExit(f"No frames found in {args.frames}")

    frames: list[Image.Image] = []
    times: list[int] = []
    for path in files:
        match = re.search(r"frame-(\d+)", path.name)
        if not match:
            continue
        frames.append(Image.open(path).convert("RGB"))
        times.append(int(match.group(1)))

    width, height = frames[0].size
    if any(frame.size != (width, height) for frame in frames):
        raise SystemExit("All frames must have the same size")

    # Merge frames that did not change (the held states), keeping the timeline.
    unique: list[Image.Image] = []
    durations: list[int] = []
    for image in frames:
        if unique and image.tobytes() == unique[-1].tobytes():
            durations[-1] += args.step
        else:
            unique.append(image)
            durations.append(args.step)

    # One shared palette avoids flicker and local color tables in the GIF.
    sample_count = 8
    sample_indexes = [
        round(index * (len(frames) - 1) / (sample_count - 1))
        for index in range(sample_count)
    ]
    palette_source = Image.new("RGB", (width, height * sample_count))
    for row, index in enumerate(sample_indexes):
        palette_source.paste(frames[index], (0, row * height))
    palette = palette_source.quantize(colors=args.colors, method=Image.Quantize.MEDIANCUT)

    quantized = [
        image.quantize(palette=palette, dither=Image.Dither.NONE)
        for image in unique
    ]
    args.out.parent.mkdir(parents=True, exist_ok=True)
    quantized[0].save(
        args.out,
        save_all=True,
        append_images=quantized[1:],
        duration=durations,
        loop=0,
        optimize=True,
        disposal=2,
    )

    print(f"source frames: {len(frames)}")
    print(f"unique frames: {len(unique)}")
    print(f"duration: {sum(durations) / 1000:.2f} s")
    print(f"size: {args.out.stat().st_size / 1024 / 1024:.2f} MB")


if __name__ == "__main__":
    main()
