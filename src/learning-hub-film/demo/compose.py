"""
Compose the recorded tour with the keynote narration.

Video: the Playwright recording, trimmed by the measured setup offset so frame 0 of the film is
the first frame of beat 1. Audio: each beat's WAV placed at its exact slot offset via adelay,
then amix with normalize=0 so no beat is attenuated by the mix.

ffmpeg comes from Remotion's bundled build (npx remotion ffmpeg), so there is no separate
ffmpeg install to manage.
"""
import json
import pathlib
import subprocess
import sys

HERE = pathlib.Path(__file__).parent
PROJECT = HERE.parent
OUT = PROJECT / "out"
OUT.mkdir(exist_ok=True)

spec = json.loads((HERE / "narration.json").read_text(encoding="utf-8"))
beats = spec["beats"]
total = max(b["to"] for b in beats)

video = sorted((HERE / "video").glob("*.webm"))[0]
trim = float((HERE / "video" / "trim_offset.txt").read_text(encoding="utf-8").strip())
target = OUT / "learning-hub-demo.v1.mp4"

args = ["npx", "remotion", "ffmpeg", "-y"]
# The seek MUST be an input option on the video only. As an output option it also shifts the
# assembled narration, which is built at absolute offsets by adelay — that silently slides the
# whole voice track earlier by the trim amount.
args += ["-ss", str(trim), "-i", str(video)]
for b in beats:
    args += ["-i", str(HERE / "audio" / f"{b['id']}.wav")]

chains = []
for i, b in enumerate(beats):
    chains.append(f"[{i + 1}:a]adelay={int(b['from'] * 1000)}[b{i}]")
mixed = "".join(f"[b{i}]" for i in range(len(beats)))
chains.append(f"{mixed}amix=inputs={len(beats)}:normalize=0:dropout_transition=0[aout]")

args += [
    "-filter_complex", ";".join(chains),
    "-map", "0:v", "-map", "[aout]",
    "-t", str(total),
    "-c:v", "libx264", "-crf", "19", "-preset", "medium", "-pix_fmt", "yuv420p",
    "-r", "30", "-movflags", "+faststart",
    "-c:a", "aac", "-b:a", "192k", "-ar", "48000",
    str(target),
]

print(f"video : {video.name}")
print(f"trim  : {trim}s   duration: {total}s")
r = subprocess.run(args, shell=True, capture_output=True, text=True)
tail = (r.stderr or "").strip().splitlines()[-6:]
print("\n".join(tail))
if r.returncode != 0:
    sys.exit(r.returncode)


def ts(s: float) -> str:
    h, m = int(s // 3600), int((s % 3600) // 60)
    return f"{h:02d}:{m:02d}:{int(s % 60):02d},{int(round((s - int(s)) * 1000)):03d}"


srt = []
for i, b in enumerate(beats, 1):
    srt.append(f"{i}\n{ts(b['from'])} --> {ts(b['to'])}\n{b['caption']}\n")
(OUT / "learning-hub-demo.v1.srt").write_text("\n".join(srt), encoding="utf-8")

print(f"\nwrote {target.name}  ({target.stat().st_size / 1024 / 1024:.1f} MB)")
print(f"wrote learning-hub-demo.v1.srt  ({len(beats)} cues)")
