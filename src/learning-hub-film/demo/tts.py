"""
Synthesise the keynote narration with Azure AI Speech.

Auth: Microsoft Entra ID only. The Foundry account has `disableLocalAuth: true`, so API keys
do not exist for it — which is the better position anyway: no secret is ever written to disk.
The Speech REST endpoint takes the composite header `Bearer aad#{resourceId}#{aadToken}`.

Environment (set by the caller, never committed):
  SPEECH_TOKEN        Entra ID access token for https://cognitiveservices.azure.com
  SPEECH_RESOURCE_ID  ARM resource id of the AIServices account
  SPEECH_REGION       e.g. italynorth
"""
import json
import os
import pathlib
import subprocess
import sys
import urllib.request

HERE = pathlib.Path(__file__).parent
AUDIO = HERE / "audio"
AUDIO.mkdir(exist_ok=True)

TOKEN = os.environ["SPEECH_TOKEN"]
RESOURCE_ID = os.environ["SPEECH_RESOURCE_ID"]
REGION = os.environ.get("SPEECH_REGION", "italynorth")
ENDPOINT = f"https://{REGION}.tts.speech.microsoft.com/cognitiveservices/v1"

spec = json.loads((HERE / "narration.json").read_text(encoding="utf-8"))
voice = spec["voice"]
default_rate = spec["rate"]


def synth(ssml_body: str, out_path: pathlib.Path, rate: str) -> None:
    ssml = (
        "<speak version='1.0' xmlns='http://www.w3.org/2001/10/synthesis' "
        "xmlns:mstts='https://www.w3.org/2001/mstts' xml:lang='en-US'>"
        f"<voice name='{voice}'><prosody rate='{rate}'>{ssml_body}</prosody></voice></speak>"
    )
    req = urllib.request.Request(
        ENDPOINT,
        data=ssml.encode("utf-8"),
        headers={
            "Authorization": f"Bearer aad#{RESOURCE_ID}#{TOKEN}",
            "Content-Type": "application/ssml+xml",
            "X-Microsoft-OutputFormat": "riff-48khz-16bit-mono-pcm",
            "User-Agent": "learning-hub-demo",
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=90) as r:
        out_path.write_bytes(r.read())


def wav_seconds(path: pathlib.Path) -> float:
    import wave

    with wave.open(str(path), "rb") as w:
        return w.getnframes() / float(w.getframerate())


rows = []
for b in spec["beats"]:
    out = AUDIO / f"{b['id']}.wav"
    rate = b.get("rate", default_rate)
    synth(b["ssml"], out, rate)
    dur = wav_seconds(out)
    slot = b["to"] - b["from"]
    flag = "OK " if dur <= slot - 0.35 else ("TIGHT" if dur <= slot else "OVER")
    rows.append((b["id"], b["from"], slot, round(dur, 2), flag))
    print(f"{b['id']:14s} rate={rate:>5s}  slot={slot:5.1f}s  speech={dur:5.2f}s  {flag}")

over = [r for r in rows if r[4] == "OVER"]
print(f"\n{len(rows)} beats synthesised; {len(over)} over slot")
if over:
    print("OVER:", ", ".join(r[0] for r in over))
    sys.exit(2)
