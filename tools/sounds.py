"""Synthesise the short cues used by the lake."""
import math, random, struct, wave
from pathlib import Path
root = Path(__file__).resolve().parents[1]/'assets/audio'
root.mkdir(exist_ok=True)
rate = 22050
rng = random.Random(3)
for name, notes in [('cast',[240]),('splash',[460]),('bite',[784,1046]),('catch',[440,554,659,880]),('lost',[330,220]),('plink',[659]),('coin',[988])]:
    with wave.open(str(root/(name+'.wav')), 'wb') as out:
        out.setparams((1,2,rate,0,'NONE',''))
        frames = bytearray()
        for i in range(int(rate*(len(notes)*.1+.54))):
            total = 0
            for index, hz in enumerate(notes):
                t = i/rate-index*.1
                if t<0: continue
                tone = math.sin(math.tau*hz*t)
                if name == 'cast': tone = math.sin(math.tau*(hz+550*t)*t)*.45
                if name == 'splash': tone = rng.uniform(-.55,.55)+.4*math.sin(math.tau*hz*t/(1+6*t))
                if name in ('plink', 'coin'): tone *= .55*math.exp(-17*t)
                total += tone*min(1,t*120)*math.exp(-9*t)
            frames.extend(struct.pack('<h',int(total*13000)))
        out.writeframes(frames)
