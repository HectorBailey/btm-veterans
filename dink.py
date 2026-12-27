"""Makes the sounds of a new rank, mod/veterans/dink1.wav to dink3.wav: a small bell, higher for each rank. Run by build.sh."""
import math, struct, wave
from pathlib import Path

RATE, LONG = 22050, 0.55
out = Path("mod/veterans")
out.mkdir(exist_ok=True)
for rank, note in enumerate((1568, 1976, 2637), 1):
    parts = ((1, 1.0, 9), (2.76, 0.45, 16), (5.4, 0.2, 30))  # a struck bar's tones: how high, how loud, how soon gone
    parts = [p for p in parts if note * p[0] < RATE / 2]
    wave_ = [sum(a * math.sin(2 * math.pi * note * h * i / RATE) * math.exp(-d * i / RATE) for h, a, d in parts) * min(1, i / 30) * min(1, (LONG * RATE - i) / 400) for i in range(int(LONG * RATE))]
    top = max(map(abs, wave_))
    with wave.open(str(out / f"dink{rank}.wav"), "wb") as w:
        w.setnchannels(1), w.setsampwidth(2), w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", round(26000 * v / top)) for v in wave_))
