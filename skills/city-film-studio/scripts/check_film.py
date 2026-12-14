#!/usr/bin/env python3
"""Check an exported film with ffprobe, optionally sample a contact sheet."""
import argparse
from fractions import Fraction
import json
from pathlib import Path
import subprocess
import sys


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("video", type=Path)
    parser.add_argument("--seconds", type=Fraction, required=True)
    parser.add_argument("--size", default="3840x2160")
    parser.add_argument("--fps", type=Fraction, default=Fraction(30))
    parser.add_argument("--sheet", type=Path, help="new JPG or PNG contact sheet")
    args = parser.parse_args()
    if args.seconds <= 0 or args.fps <= 0:
        parser.error("seconds and fps must be positive")
    path = str(args.video.resolve(strict=True))
    cmd = ["ffprobe", "-v", "error", "-count_packets", "-show_streams",
           "-of", "json", path]
    meta = json.loads(subprocess.check_output(cmd))
    streams = meta["streams"]
    video = next((s for s in streams if s["codec_type"] == "video"
                  and not s.get("disposition", {}).get("attached_pic")), None)
    audio = next((s for s in streams if s["codec_type"] == "audio"), None)
    if not video:
        sys.exit("No video stream")
    size = f"{video['width']}x{video['height']}"
    fps = Fraction(video["avg_frame_rate"])
    # This series exports constant-rate H.264 MP4 with one packet per frame.
    frames = int(video.get("nb_frames") or video["nb_read_packets"])
    seconds = Fraction(video["duration"])
    print(f"{size}  {fps} fps  {frames} frames  {float(seconds):.3f}s")
    errors = []
    if size != args.size:
        errors.append(f"expected size {args.size}")
    if fps != args.fps:
        errors.append(f"expected rate {args.fps}")
    if abs(seconds - args.seconds) > Fraction(1, 2) / args.fps:
        errors.append(f"expected duration {args.seconds}s")
    if frames != round(args.seconds * args.fps):
        errors.append(f"expected {round(args.seconds * args.fps)} frames")
    if not audio or int(audio.get("nb_read_packets", 0)) < 1:
        errors.append("missing audio")
    else:
        print(f"{audio['codec_name']}  {audio['sample_rate']} Hz  {audio['channels']} ch")
        if abs(Fraction(audio["duration"]) - seconds) > max(1/args.fps, Fraction(1, 20)):
            errors.append("audio and video durations disagree")
    if errors:
        sys.exit("FAIL: " + ", ".join(errors))
    if args.sheet:
        dest = args.sheet.resolve()
        if dest.exists() or dest.suffix.lower() not in {".png", ".jpg", ".jpeg"}:
            parser.error("sheet must be a new .png or .jpg file")
        dest.parent.mkdir(parents=True, exist_ok=True)
        vf = (f"fps={float(20/seconds):.10f},scale=480:-2,"
              "tile=4x5:padding=4:margin=4:color=0x121618")
        subprocess.run(["ffmpeg", "-v", "error", "-xerror", "-n", "-i", path,
                        "-map", "0:" + str(video["index"]), "-vf", vf,
                        "-frames:v", "1", "-q:v", "2", str(dest)], check=True)
        if not dest.exists() or dest.stat().st_size == 0:
            sys.exit("No preview generated")
        print(dest)
    print("PASS: export metadata")


if __name__ == "__main__":
    try:
        main()
    except (OSError, subprocess.CalledProcessError, KeyError, ValueError,
            ZeroDivisionError) as err:
        sys.exit(f"Check failed: {err}")
