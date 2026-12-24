"""Kılıcın ve ayağın düz kayaya değme sesleri: eldeki taş kırılma seslerinin yalnız ilk darbesi, dökülmesi olmadan.
Çalıştırma: python tools/cut_rock_sounds.py   (assets/audio/smash/kaya_1..3.wav yazar)"""
import array
import wave

FOLDER = "assets/audio/smash/"
CUTS = [("tas_1", 0.13, 1.0), ("tas_2", 0.12, 1.0), ("tas_2", 0.12, 1.22)]   # kaynak, süre (sn), perde
FADE = 0.6                                                                    # sürenin son bu payında söner

for number, (name, length, pitch) in enumerate(CUTS, 1):
    with wave.open(FOLDER + name + ".wav") as source:
        rate = source.getframerate()
        samples = array.array("h", source.readframes(source.getnframes()))[::source.getnchannels()]
    count = int(length * rate)
    out = array.array("h")
    for i in range(int(count / pitch)):
        at = i * pitch
        whole = int(at)
        value = samples[whole] + (samples[whole + 1] - samples[whole]) * (at - whole)
        left = min(1.0, (1.0 - i * pitch / count) / FADE)
        out.append(int(value * left * left))
    with wave.open(FOLDER + "kaya_%d.wav" % number, "w") as target:
        target.setparams((1, 2, rate, 0, "NONE", ""))
        target.writeframes(out.tobytes())
