# ACE-Step prompt library for DJ material

Use **Custom** mode. Put the text in **Music Caption**, `[instrumental]` in **Lyrics**,
and start with **Duration 30–60 s** and **Batch size 1**.
Always include BPM and key so results drop straight into a set.

## House / Tech
- `tech house, 126 BPM, A minor, rolling bassline, punchy kick, crisp hi-hats, instrumental, club mix`
- `deep house, 122 BPM, F minor, warm chords, soft kick, shuffled hats, late night, instrumental`
- `afro house, 122 BPM, G minor, tribal percussion, congas, warm pads, hypnotic, instrumental`
- `melodic techno, 124 BPM, D minor, arpeggiated synth, driving kick, dark atmosphere, instrumental`

## Indian / Bollywood
- `Bollywood dance remix, 128 BPM, C# minor, dhol, tabla fills, energetic build-up and drop, instrumental`
- `Punjabi bhangra, 100 BPM, dhol groove, tumbi riff, festive, instrumental`
- `Telugu mass beat, 140 BPM, teenmaar drums, heavy bass, crowd energy, instrumental`
- `Sufi house, 120 BPM, harmonium chords, soft vocal chops, deep kick, instrumental`

## Tools for transitions
- `ambient intro, no drums, 124 BPM, D minor, evolving pads, riser at the end`
- `drum loop only, 128 BPM, four-on-the-floor, open hats, claps, no melody`
- `bass loop only, 126 BPM, A minor, rolling sub bass, no drums`
- `white noise riser and impact, 8 bars, 128 BPM, build-up FX`
- `breakdown, 125 BPM, E minor, piano chords, filtered, no kick`

## Workflow
1. Generate → download the WAV into `incoming/`
2. `python scripts/dj_prep.py` → stems + BPM/key + WAV 24-bit + MP3 320 in `output/`
3. Drag stems into Logic Pro, set project tempo to the detected BPM
4. Bounce: File → Bounce → PCM (WAV 24-bit) + MP3 320 kbps
