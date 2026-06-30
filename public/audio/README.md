# OST

The web tracks live here as mp3s, generated from the source WAVs in `/music`:

- `atmos.mp3` — continuous ambient bed (low, constant)
- `mc1.mp3`, `oleole.mp3`, `taratata.mp3` — melodic layer, played in sequence
  and looped forever

Regenerate after changing the source WAVs:

```bash
ffmpeg -y -i "music/atmos.wav"            -b:a 160k public/audio/atmos.mp3
ffmpeg -y -i "music/mc1 2.wav"            -b:a 160k public/audio/mc1.mp3
ffmpeg -y -i "music/oleoleole seconda.wav" -b:a 160k public/audio/oleole.mp3
ffmpeg -y -i "music/taratatata.wav"       -b:a 160k public/audio/taratata.mp3
```

Both the WAVs and the generated mp3s are git-ignored so audio never bloats the
repo. The game is fully playable without them — it just stays silent.
