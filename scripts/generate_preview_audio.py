"""Deterministic synthetic preview audio, never overwrite imported recordings."""
import math
import random
import wave
from array import array
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RATE = 22050
TAU = 2 * math.pi

def write(path, samples):
    if path.exists():
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), 'wb') as w:
        w.setparams((1, 2, RATE, 0, 'NONE', 'not compressed'))
        w.writeframes(samples.tobytes())

def generate(name, seed, chords):
    rng = random.Random(seed)
    n = RATE * 48
    music = array('f', [0]) * n
    for beat in range(48):
        chord = chords[(beat // 4) % len(chords)]
        note = chord[beat % len(chord)]
        freq = 440 * 2 ** ((note - 69) / 12)
        start = beat * RATE
        for j in range(RATE * 3):
            t = j / RATE
            env = min(t / .035, 1) * math.exp(-t * 1.8) * min(1, (3-t)*4)
            music[(start+j) % n] += .15 * env * (math.sin(TAU*freq*t) + .22*math.sin(TAU*freq*2*t))
    write(ROOT / 'assets/audio/bgm' / (name+'.wav'), array('h', (int(max(-1,min(1,x))*32767) for x in music)))
    ambience = array('h')
    low = 0.0
    paper = 0.0
    for j in range(n):
        t = j / RATE
        low = .97*low + .03*rng.uniform(-1,1)
        if name == 'rice_fields':
            # Modulated insect-like chirps over soft wind.
            gate = max(0, math.sin(TAU*t/3))**3
            x = .10*low + .065*gate*(.5+.5*math.sin(TAU*19*t))*math.sin(TAU*2900*t + 3*math.sin(TAU*7*t))
        elif name == 'summer_festival':
            # Distant crowd-like texture, footstep pulses and occasional soft booms.
            pulse = math.exp(-((t% .75)/.09)**2)
            boom = math.exp(-((t%16)/.45)**2)
            x = .18*low + .12*pulse*low + .13*boom*math.sin(TAU*48*t)
        else:
            # Quiet fan and gentle paper rustle at 8, 23 and 38 seconds.
            noise = rng.uniform(-1, 1)
            paper = .65*paper + .35*noise
            phase = (t-8) % 15
            envelope = math.sin(math.pi*phase/.85)**2 if 0 <= phase < .85 else 0
            x = .065*low + .012*math.sin(TAU*90*t) + .005*math.sin(TAU*180*t)
            x += .085*envelope*paper
        fade = min(1,j/(RATE*.05),(n-1-j)/(RATE*.05))
        ambience.append(int(max(-1,min(1,x*fade))*32767))
    write(ROOT / 'assets/audio/ambient' / (name+'.wav'), ambience)

if __name__ == '__main__':
    generate('rice_fields', 10, [[60,64,67,72],[57,60,64,69],[53,57,60,65],[55,59,62,67]])
    generate('summer_festival', 20, [[62,65,69,74],[58,62,65,70],[60,64,67,72],[57,60,64,69]])
    generate('night_study', 30, [[48,55,60,64],[45,52,57,60],[41,48,53,57],[43,50,55,59]])
