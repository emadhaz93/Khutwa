"""Produce a seekable original episode and sample-accurate bilingual cues."""
import hashlib
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parent
out = Path('episode')
out.mkdir(exist_ok=True)
source = (ROOT / 'key.psv').read_bytes()
lines, chapters = [], []
for row in source.decode().splitlines():
    if row.startswith('@'):
        title, ar, prompt, answer = row[1:].split('|')
        chapters.append(dict(title=title, ar=ar, prompt=prompt, answer=answer, first=len(lines)))
    else:
        de, ar = row.split('|')
        assert de.strip() and ar.strip() and chapters
        lines.append(dict(de=de, ar=ar, chapter=len(chapters)-1))
assert len(chapters)==10 and len(lines)==119
print(len(lines), 'bilingual passages', sum(len(x['de'].split()) for x in lines), 'words', flush=True)
if '--check' in sys.argv:
    sys.exit(0)

from piper import PiperVoice, SynthesisConfig
voice = PiperVoice.load('de_DE-thorsten-medium.onnx')
config = SynthesisConfig(length_scale=1.34, noise_scale=.46, noise_w_scale=.31, volume=.88)
hz = voice.config.sample_rate
with open('episode.pcm', 'wb') as raw:
    def pause(ms):
        raw.write(bytes(round(hz * ms / 1000)*2))
    def now():
        return round(raw.tell()*500/hz)
    pause(220)
    for i,line in enumerate(lines):
        line['start'] = now()
        assert line['start'] >= (lines[i-1]['end'] if i else 0)
        if chapters[line['chapter']]['first']==i:
            print('Chapter',line['chapter']+1, line['start'],flush=True)
        for chunk in voice.synthesize(line['de'], syn_config=config):
            raw.write(chunk.audio_int16_bytes)
            pause(280)
        line['end'] = now()
        assert 2000 < line['end']-line['start'] < 39000, line
        pause(1800 if i+1==len(lines) or lines[i+1]["chapter"]!=line["chapter"] else (2000 if line["chapter"]>=8 and "?" in line["de"] else 670))
    duration = now()
assert duration>17*60*1000, duration
mp3=out/'key.mp3'
subprocess.run(['ffmpeg','-loglevel','error','-y','-f','s16le','-ar',str(hz),'-ac','1','-i','episode.pcm',
                '-codec:a','libmp3lame','-b:a','64k','-metadata','title=Der Schlüssel mit der Nummer siebzehn',
                '-metadata','artist=Khutwa · Schritt für Schritt','-metadata','comment=Original German learner story. Synthetic voice: Piper, Thorsten medium.',str(mp3)],check=True)
metadata = dict(duration=duration, chapters=chapters, lines=lines, source=hashlib.sha256(source).hexdigest(),
                sha256=hashlib.sha256(mp3.read_bytes()).hexdigest(), voice='Piper · de_DE-thorsten-medium')
(out/'key.json').write_text(json.dumps(metadata,ensure_ascii=False), encoding='utf-8')
print('Duration (ms)',duration,'bytes',mp3.stat().st_size,metadata['sha256'])
