"""Renders every placeholder sound to ../../assets/audio. Needs numpy, and ffmpeg for the music. Name some to make only those."""
import numpy as np, wave, os, subprocess, sys
R = 32000; OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/audio'); rng = np.random.default_rng(4)
def tone(kind, f0, f1, dur, v=.2, at=0.):
    n = int(dur * R); t = np.arange(n) / R; f = f0 * (max(20, f1) / f0) ** (t / dur); ph = np.cumsum(f) / R
    w = {'sine': np.sin(2*np.pi*ph), 'square': np.sign(np.sin(2*np.pi*ph)) * .8, 'triangle': 2*np.abs(2*(ph % 1) - 1) - 1, 'sawtooth': 2*(ph % 1) - 1}[kind]
    return at, w * v * (.001 / v) ** (t / dur) * np.minimum(1, t * 400)
def noise(f, dur, v=.2, kind='bandpass', at=0., f1=None):
    n = int(dur * R); t = np.arange(n) / R; x = rng.uniform(-1, 1, n); f1 = f1 or f; lo = bp = 0.; y = np.zeros(n)
    for i in range(n):  # state-variable filter
        g = 2 * np.sin(np.pi * min(f * (f1 / f) ** (t[i] / dur), R / 6.5) / R); hi = x[i] - lo - .9 * bp; bp += g * hi; lo += g * bp; y[i] = {'lowpass': lo, 'highpass': hi, 'bandpass': bp}[kind]
    return at, y * v * (.001 / v) ** (t / dur)
def arp(ns, step, kind='square', v=.09, at=0.): return [tone(kind, n, n, step * 2.2, v, at + i * step) for i, n in enumerate(ns)]
S = {
 'swing': [noise(900,.14,.3,f1=2600)], 'heavy': [noise(500,.24,.45,f1=1800)], 'hit': [noise(700,.09,.4,'lowpass'), tone('square',210,90,.09,.13)], 'crit': [noise(1200,.12,.4), tone('square',420,110,.14,.16), tone('triangle',1300,900,.1,.12)],
 'hurt': [tone('sawtooth',220,80,.2,.18), noise(400,.12,.25,'lowpass')], 'die': arp([330,277,220,165],.16,'triangle',.2), 'jump': [tone('triangle',260,520,.13,.14)], 'land': [noise(260,.07,.3,'lowpass')], 'roll': [noise(500,.2,.25,f1=250)],
 'arrow': [noise(2200,.1,.2,f1=900), tone('triangle',320,160,.09,.16)], 'bolt': [tone('triangle',500,900,.16,.16)], 'spark': [tone('sine',900,1500,.1,.13)], 'bullet': [noise(1400,.16,.5,'lowpass',f1=200), tone('square',160,50,.1,.16)],
 'boom': [noise(500,.45,.7,'lowpass',f1=60), tone('sine',120,35,.4,.35)], 'frost': [noise(4800,.4,.14,'highpass'), *arp([1568,1319,1047],.05,'sine',.1)], 'step': [noise(3000,.25,.16,f1=400)],
 'dungeon': [tone('sawtooth',98,49,1.3,.16), tone('sine',55,41,1.6,.4), noise(180,1.2,.3,'lowpass'), *arp([220,208,165],.3,'triangle',.12,.15)], 'roar': [tone('sawtooth',150,60,.7,.3), noise(420,.7,.6,'lowpass',f1=120), tone('square',95,48,.6,.1)], 'creak': [tone('sawtooth',150+i*17,120+i*13,.09,.10,i*.13) for i in range(6)], 'timber': [noise(260,.5,.75,'lowpass',f1=70), tone('sine',95,36,.4,.4), noise(3200,.55,.2,'highpass')], 'growl': [tone('sawtooth',92,70,.42,.3), tone('sawtooth',118,84,.36,.2,.03), noise(260,.42,.45,'lowpass',f1=140)], 'guard': [tone('square',900,620,.08,.1), noise(3200,.06,.3), tone('triangle',420,300,.1,.15)],
 'coin': [tone('square',1319,1319,.05,.05), tone('square',1760,1760,.12,.05,.05)], 'pickup': [tone('triangle',620,930,.09,.13)], 'chop': [noise(420,.09,.5,'lowpass'), tone('triangle',190,110,.07,.2)], 'mine': [tone('square',1500,1200,.06,.07), noise(2600,.05,.25)],
 'splash': [noise(900,.25,.28,f1=300)], 'pick': [noise(2400,.08,.22)], 'dig': [noise(600,.16,.4,f1=1500), noise(300,.12,.4,'lowpass',.05)], 'thud': [tone('sine',150,60,.18,.35), noise(320,.1,.3,'lowpass')], 'gather': arp([523,784],.07,'triangle',.14), 'click': [tone('square',700,620,.03,.05)],
 'equip': [noise(1800,.07,.2), tone('triangle',400,500,.08,.12)], 'deny': [tone('square',170,130,.12,.09)], 'drink': [tone('sine',300+i*90,460+i*90,.08,.16,i*.09) for i in range(3)],
 'upgrade': [q for d in (0,.16,.32) for q in (tone('square',1150,900,.07,.1,d), noise(3000,.05,.25,at=d))] + arp([523,659,784,1047],.07,at=.46), 'level': arp([392,523,659,784,1047],.09,'square',.1), 'rank': arp([659,784,988,1319],.08,'triangle',.18),
 'rare': arp([523,659,784,1047,1319,1568],.1,'square',.1), 'chest': [noise(300,.2,.3,'lowpass'), *arp([440,554,659,880],.09,'triangle',.17)], 'discover': arp([294,440,587,740],.18,'triangle',.18),
 'portal': [noise(300,1.0,.3,f1=2400), *arp([196,294,392,587,784],.12,'sine',.18), tone('triangle',98,392,1.1,.2)],
}
# Coins: a few tones that don't belong together, ringing briefly, the way small metal does.
dice = np.random.default_rng(11)
def ting(at=0., v=.2, pitch=1.): return [tone('sine', f * pitch, f * pitch * .997, d, v * k, at) for f, d, k in [(3150,.16,.5), (4720,.12,.4), (6890,.07,.3), (2210,.05,.25)]] + [(at, dice.uniform(-1, 1, 90) * np.linspace(v * .5, 0, 90))]
S['clink'] = ting()
S['pour'] = [q for i in range(26) for q in ting(.02 + .6 * (i / 26) ** .85 + dice.uniform(0, .02), .05 + .07 * np.sin(np.pi * i / 26), dice.uniform(.8, 1.3))] + [(0., noise(5200,.6,.07,'highpass')[1])]
def mix(parts, length=0):
    n = max([int(a * R) + len(w) for a, w in parts] + [length]); o = np.zeros(n)
    for a, w in parts: i = int(a * R); o[i:i+len(w)] += w
    return o
def write(name, x):
    with wave.open(name, 'wb') as f: f.setnchannels(1); f.setsampwidth(2); f.setframerate(R); f.writeframes((np.clip(x, -1, 1) * 32000).astype('<i2').tobytes())
os.makedirs(OUT, exist_ok=True)
for k, p in S.items():
    if len(sys.argv) < 2 or k in sys.argv: write(f'{OUT}/{k}.wav', mix(p))
if len(sys.argv) > 1: sys.exit()
# Wind for sandstorms: filtered noise with slow gusts, crossfaded so it loops.
n = R * 6; x = rng.uniform(-1, 1, n + R); t = np.arange(n + R) / R; lo = bp = 0.; y = np.zeros(n + R)
for i in range(n + R):
    g = 2 * np.sin(np.pi * (420 + 260 * np.sin(2*np.pi*t[i]/3) + 120 * np.sin(2*np.pi*t[i]*1.0)) / R); hi = x[i] - lo - .35 * bp; bp += g * hi; lo += g * bp; y[i] = bp * .5 + lo * .5
f = np.linspace(0, 1, R); y[:R] = y[:R] * f + y[n:] * (1 - f); write(f'{OUT}/wind.wav', y[:n] / np.abs(y[:n]).max() * .7)
# Music: a slow four-chord wander with a rambling melody, looped.
m = lambda n: 440 * 2 ** ((n - 69) / 12); CH = [[50,57,62,66],[47,54,59,62],[43,50,55,59],[45,52,57,61]]; SC = [74,76,78,81,83,86]; st = .33; parts = []; mel = 2; N = 32 * 6
for b in range(N):
    c = CH[b // 8 % 4]; s = b % 8; t = b * st; n = c[[0,2,1,3,2,1,3,2][s]] + 12
    if s == 0: parts.append(tone('triangle', m(c[0]-12), m(c[0]-12), 2.2, .3, t))
    parts.append(tone('triangle', m(n), m(n), .6, .09, t))
    if b // 32 % 3 != 2 and (s == 0 or (s % 2 == 0 and rng.random() < .55)): mel = int(np.clip(mel + rng.choice([-1,1,-2,2,1]), 0, 5)); parts.append(tone('square', m(SC[mel]), m(SC[mel]), .7, .045, t))
x = mix(parts); L = int(N * st * R); x[:len(x)-L] += x[L:]; write('/tmp/music.wav', x[:L] * 1.5)
subprocess.run(['ffmpeg','-y','-loglevel','error','-i','/tmp/music.wav','-c:a','libvorbis','-q:a','4',f'{OUT}/music.ogg'], check=True)
