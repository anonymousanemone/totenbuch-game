"""The flame sheet of Survival, spell 63: the drawing's own ink bent along a centre line, never redrawn.

    python .claude/skills/make-artwork/flames.py spell63 <out dir>

Reads the flame layer of art/survival43-63.mdp (Spell 63 / "fire": the flame alone) and the bowl ("fire pot"),
read only, and writes, into <out dir> only:
    - spell63_flame_sheet.png: the frames in a grid (COLS across), ink on transparent, the flame's ink and nothing else
    - spell63_flame_sheet.json: frames, cols, the cell, where the flame's top-left sits in a cell, `drawn`, ms
    - spell63_flame.gif: the drawing beside the loop on its bowl, at 2x, for looking at (not a game asset)
It never writes under godot/assets/: an approved sheet is not made again, and nothing here is part of a build.

The flame is a hairpin of ink: a wall (two lines) rising from its feet on the rim, over the top, and down the
left as a long thin tail. Its centre line runs along the middle of that wall from the right foot to the tail's
tip (SPINE_POINTS, placed by hand on the drawing). Each frame lays the drawing's ink along a new centre line:
a point of ink keeps its distance along the line and its distance to the side of it, so the lines are carried,
not drawn. The feet on the rim (everything below FOOT_Y on the right) are the drawing itself in every frame.

The path is the author's storyboard (mockups/demo-flame.mdp, folder anim): the tail starts hanging on the left,
curls up and over, hooks across the top, breaks into wisps and lands hanging on the right, then comes back.
Here that is one number, CURL (1 as drawn, the tail hanging left; 0 straight up; -1 the mirror, hanging right):
the line's bend at each point is the drawing's own bend times CURL. The tail shortens as it passes the top
(the rest of it is flung off as sparks, short pieces of the tail's own ink) and grows again. CURL_KEYS is the
timeline, with the fakeouts: it starts to go, comes back, goes again, overshoots, settles, goes back across.
A wave runs up the line as well (WOBBLE), so it never sits still. Frame 0 is the drawing, pixel for pixel,
and the loop closes on it. The tail is kept out of the bowl: a frame that touches it loses tail until it clears.
"""
import json
import sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image
from scipy.interpolate import PchipInterpolator, splev, splprep
from scipy.spatial import cKDTree

ROOT = Path(__file__).resolve().parents[3]
sys.path[0:0] = [str(ROOT / 'tools'), str(ROOT / 'tools' / 'mdp300')]
from cutlib import canvas_of  # noqa: E402
from mdp import read_mdp  # noqa: E402

SOURCE = ROOT / 'art' / 'survival43-63.mdp'
FLAME, POT = 1175, 1169     # the layers: "fire" and "fire pot"
INK = (46, 29, 16)
PAPYRUS = (226, 208, 166)

FRAMES = 60
COLS = 10
MS = 50
STEP = 0.5          # px between points of the centre line
FOOT_Y = 200        # the flame's feet: ink at or below this row, right of FOOT_X, is the drawing in every frame
FOOT_X = 50
MARGIN = dict(left=80, right=170, top=110, bottom=30)
TAPER = 10.0        # px over which the cut end of the line fades out
# the centre line on the drawing, from the right foot up the wall, over the top, down the tail to its tip (x, y)
SPINE_POINTS = [(109, 200), (112, 150), (114, 100), (113, 60), (106, 32), (92, 15), (78, 10), (62, 15), (48, 30),
                (39, 55), (37, 90), (35, 130), (32, 170), (28, 205), (21, 240), (12, 275), (3, 312)]
TAIL_EXTRA = 20.0   # px the line goes on past the tip

# CURL over the frames: (frame, curl). 1 = as drawn (tail left), -1 = the mirror (tail right).
CURL_KEYS = [(0, 1.0), (5, 1.0), (9, 1.05),                 # rest; the tail drops, a wind-up
             (14, 0.40), (17, 0.62), (20, 0.90),            # it whips up ... and falls back: a fakeout
             (23, 0.20), (26, -0.30),                       # and goes again, across the top
             (29, -1.10), (33, -0.92), (36, -1.0),          # lands on the right, overshoots, settles
             (40, -0.55), (43, -1.0),                       # starts back, thinks better of it
             (47, -1.0), (50, -0.10), (54, 1.05), (57, 0.96), (60, 1.0)]    # and back across, overshooting
WOBBLE = 0.30       # rad of side-to-side wave on the line at its strongest
SPARKS = 3.0        # sparks per frame at the most violent point


def term_env(f):
    """0 at the loop's ends, up to 1 in between, so that frame 0 is the drawing."""
    return float(np.sin(np.pi * f / FRAMES) ** 0.7)


def smooth(x):
    x = np.clip(x, 0.0, 1.0)
    return x * x * (3 - 2 * x)


class Source:
    """The drawing, its centre line, and every point of ink's place along and beside it."""

    def __init__(self, ink):
        self.ink = ink
        h, w = ink.shape
        tck, _ = splprep(np.array(SPINE_POINTS, float).T, s=30)
        x, y = splev(np.linspace(0, 1, 6000), tck)
        cum = np.r_[0, np.cumsum(np.hypot(np.diff(x), np.diff(y)))]
        ts = np.arange(0, cum[-1], STEP)
        x, y = np.interp(ts, cum, x), np.interp(ts, cum, y)
        tan = np.c_[np.gradient(x), np.gradient(y)]
        tan /= np.hypot(*tan.T)[:, None]
        n_extra = int(TAIL_EXTRA / STEP)
        ex = (np.arange(1, n_extra + 1) * STEP)[:, None] * tan[-1] + np.array([x[-1], y[-1]])
        self.C = np.r_[np.c_[x, y], ex]
        self.T = np.r_[tan, np.repeat(tan[-1:], n_extra, 0)]
        self.N = np.c_[-self.T[:, 1], self.T[:, 0]]
        self.theta = np.unwrap(np.arctan2(self.T[:, 1], self.T[:, 0]))
        self.n = len(self.C)
        self.length = (self.n - 1) * STEP
        self.apex = int(np.argmin(self.C[:, 1]))               # the top of the loop
        # the feet: the drawing itself
        yy, xx = np.mgrid[0:h, 0:w]
        self.foot = (ink > 8) & (yy >= FOOT_Y) & (xx >= FOOT_X)
        self.ribbon_ink = np.where(self.foot, 0, ink).astype(np.float32)
        ys, xs = np.nonzero(self.ribbon_ink > 8)
        pts = np.c_[xs, ys].astype(float)
        d, j = cKDTree(self.C).query(pts)
        self.ink_j = np.zeros((h, w), int) - 1
        self.ink_j[ys, xs] = j
        self.ink_v = np.zeros((h, w), np.float32)
        self.ink_v[ys, xs] = ((pts - self.C[j]) * self.N[j]).sum(1)
        self.vmax = float(np.abs(self.ink_v[ys, xs]).max()) + 2


def frame_line(src, curl, wob_amp, wob_phase):
    """The centre line this frame: the drawing's own bend times `curl`, with the wave on it."""
    th0 = src.theta[0]
    th = th0 + curl * (src.theta - th0)
    t = np.arange(src.n) * STEP
    th = th + wob_amp * smooth(t / 90.0) * np.sin(2 * np.pi * (t / 170.0) - wob_phase)
    th = th + 0.5 * wob_amp * smooth(t / 120.0) * np.sin(2 * np.pi * (t / 80.0) + 1.6 * wob_phase)
    steps = np.c_[np.cos(th), np.sin(th)] * STEP
    C = src.C[0] + np.r_[[[0.0, 0.0]], np.cumsum(steps[1:], 0)]
    T = np.c_[np.cos(th), np.sin(th)]
    N = np.c_[-T[:, 1], T[:, 0]]
    return C, T, N, th


def visible_samples(src, curl):
    """How much of the line shows: all of it when the tail hangs, less as it passes the top."""
    keep = src.apex + 60 / STEP
    frac = np.clip(abs(curl) ** 2.4, 0, 1)
    return int(keep + (src.n - keep) * frac)


def render_ribbon(src, C, T, N, nvis, cell_shape):
    """The drawing's ink laid along the line C[:nvis], in cell px (inverse map: each cell px asks the drawing)."""
    ch, cw = cell_shape
    gy, gx = np.mgrid[0:ch, 0:cw]
    q = np.c_[gx.ravel() - MARGIN['left'], gy.ravel() - MARGIN['top']].astype(float)
    d, j = cKDTree(C[:nvis]).query(q, distance_upper_bound=src.vmax + 1)
    ok = np.isfinite(d)
    j = np.where(ok, j, 0)
    rel = q - C[j]
    proj = (rel * T[j]).sum(1)
    v = (rel * N[j]).sum(1)
    ok &= ~((j == 0) & (proj < 0)) & ~((j == nvis - 1) & (proj > 0)) & (np.abs(v) <= src.vmax)
    sp = src.C[j] + v[:, None] * src.N[j]
    mx = np.where(ok, sp[:, 0], -1e4).astype(np.float32).reshape(ch, cw)
    my = np.where(ok, sp[:, 1], -1e4).astype(np.float32).reshape(ch, cw)
    out = cv2.remap(src.ribbon_ink, mx, my, cv2.INTER_LINEAR, borderMode=cv2.BORDER_CONSTANT, borderValue=0)
    taper = np.clip((nvis - 1 - j) * STEP / TAPER, 0, 1).reshape(ch, cw)
    return out * taper


def spark(src, j0, length, cell_shape, pos, ang, fade):
    """A short piece of the tail's own ink (about sample j0), carried whole to `pos`, turned to `ang`."""
    h, w = src.ink.shape
    half = int(length / STEP / 2)
    sel = (src.ink_j >= j0 - half) & (src.ink_j <= j0 + half) & (np.abs(src.ink_v) < 14)
    taper = np.clip(1.0 - np.abs(src.ink_j - j0) / max(half, 1), 0, 1) ** 0.6     # the piece fades out at both ends
    piece = np.where(sel, src.ribbon_ink * taper, 0).astype(np.float32)
    c = src.C[j0]
    rot = ang - src.theta[j0]
    cs, sn = np.cos(rot), np.sin(rot)
    M = np.array([[cs, -sn, pos[0] + MARGIN['left'] - (cs * c[0] - sn * c[1])],
                  [sn, cs, pos[1] + MARGIN['top'] - (sn * c[0] + cs * c[1])]], np.float32)
    ch, cw = cell_shape
    return cv2.warpAffine(piece, M, (cw, ch), flags=cv2.INTER_LINEAR) * fade


def curl_at(f):
    ks = np.array(CURL_KEYS, float)
    return float(PchipInterpolator(ks[:, 0], ks[:, 1])(f))


def build(ink, pot_mask_cell, cell_shape):
    src = Source(ink)
    rng = np.random.default_rng(63)
    ch, cw = cell_shape
    h, w = ink.shape
    foot_cell = np.zeros(cell_shape, np.float32)
    foot_cell[MARGIN['top']:MARGIN['top'] + h, MARGIN['left']:MARGIN['left'] + w] = np.where(src.foot, ink, 0)
    drawn = np.zeros(cell_shape, np.float32)
    drawn[MARGIN['top']:MARGIN['top'] + h, MARGIN['left']:MARGIN['left'] + w] = ink
    tail_lo = src.apex + int(110 / STEP)                         # sparks come from the thin double line below the top
    sparks = []                                                  # [j0, length, pos, vel, ang, spin, life, age]
    frames = []
    prev = curl_at(0)
    for f in range(FRAMES):
        curl = curl_at(f)
        activity = min(1.0, abs(curl - prev) / 0.18)
        prev = curl
        env = term_env(f)
        amp = WOBBLE * env * (0.55 + 0.45 * activity)
        C, T, N, th = frame_line(src, curl, amp, 2 * np.pi * f / 9.0)
        nvis = visible_samples(src, curl)
        if f == 0:
            img = drawn.copy()
        else:
            while True:
                ribbon = render_ribbon(src, C, T, N, nvis, cell_shape)
                if (((ribbon > 60) & pot_mask_cell).sum() <= 6) or nvis < src.apex + 30:
                    break
                nvis -= int(10 / STEP)
            img = np.maximum(ribbon, foot_cell)
        tip = C[nvis - 1]
        tip_dir = T[nvis - 1]
        # sparks off the end of the line, thrown on by how fast it moves
        if f > 0:
            for _ in range(int(rng.poisson(0.35 + (SPARKS - 0.35) * activity ** 1.3 * env))):
                sparks.append([int(rng.integers(tail_lo, src.n - 30)), float(rng.uniform(5, 14)),
                               tip + rng.normal(0, 4, 2), tip_dir * rng.uniform(2.5, 8) + rng.normal(0, 1.6, 2),
                               float(rng.uniform(-np.pi, np.pi)), float(rng.normal(0, 0.45)),
                               int(rng.integers(5, 12)), 0])
        alive = []
        for s in sparks:
            j0, length, pos, vel, ang, spin, life, age = s
            fade = float(np.clip(1.0 - max(0, age - 0.5 * life) / (0.5 * life), 0, 1))
            if fade > 0 and age < life:
                img = np.maximum(img, spark(src, j0, length, cell_shape, pos, ang, fade))
                s[2] = pos + vel
                s[3] = vel * 0.9 + np.array([0.0, -0.35])        # embers rise
                s[4] = ang + spin
                s[7] = age + 1
                alive.append(s)
        sparks = alive
        frames.append(img)
    return frames


def spell63(out_dir):
    out = Path(out_dir)
    out.mkdir(parents=True, exist_ok=True)
    w, h, layers, chunks, _ = read_mdp(SOURCE)
    by_id = {int(l['id']): l for l in layers}
    flame_all = canvas_of(by_id[FLAME], w, h, chunks, False)
    pot_all = canvas_of(by_id[POT], w, h, chunks, False)
    x0, y0, x1, y1 = Image.fromarray(flame_all).getbbox()
    ink = flame_all[y0:y1, x0:x1]
    fh, fw = ink.shape
    cell_h, cell_w = fh + MARGIN['top'] + MARGIN['bottom'], fw + MARGIN['left'] + MARGIN['right']
    cell_shape = (cell_h, cell_w)
    pb = Image.fromarray(pot_all).getbbox()
    pot = np.zeros(cell_shape, np.uint8)
    ox, oy = pb[0] - x0 + MARGIN['left'], pb[1] - y0 + MARGIN['top']
    pot[oy:oy + pb[3] - pb[1], ox:ox + pb[2] - pb[0]] = pot_all[pb[1]:pb[3], pb[0]:pb[2]]
    # the bowl's ink below its rim line, to keep the tail out of
    pot_keep = pot > 60
    pot_keep[:oy + 6] = False
    frames = build(ink.astype(np.float32), pot_keep, cell_shape)
    first = frames[0][MARGIN['top']:MARGIN['top'] + fh, MARGIN['left']:MARGIN['left'] + fw]
    assert np.abs(first - ink).max() < 1e-3, 'frame 0 is not the drawing'
    rows = (FRAMES + COLS - 1) // COLS
    sheet = np.zeros((rows * cell_h, COLS * cell_w, 4), np.uint8)
    sheet[..., :3] = INK
    for i, f in enumerate(frames):
        r, c = divmod(i, COLS)
        sheet[r * cell_h:(r + 1) * cell_h, c * cell_w:(c + 1) * cell_w, 3] = np.clip(np.rint(f), 0, 255)
    Image.fromarray(sheet).save(out / 'spell63_flame_sheet.png')
    (out / 'spell63_flame_sheet.json').write_text(json.dumps(
        dict(frames=FRAMES, cols=COLS, w=cell_w, h=cell_h, drawn=0, drawn_at=[MARGIN['left'], MARGIN['top']], ms=MS),
        indent=1) + '\n')

    def render(a):
        al = (np.maximum(a, pot).astype(np.float32) / 255.0)[..., None]
        return Image.fromarray((np.array(INK) * al + np.array(PAPYRUS) * (1 - al)).astype(np.uint8))
    still = render(frames[0])
    images = []
    for f in frames:
        img = Image.new('RGB', (cell_w * 2 + 20, cell_h), PAPYRUS)
        img.paste(still, (0, 0))
        img.paste(render(f), (cell_w + 20, 0))
        images.append(img.resize((img.width * 2, img.height * 2), Image.Resampling.NEAREST))
    images[0].save(out / 'spell63_flame.gif', save_all=True, append_images=images[1:], duration=MS, loop=0)
    print(f'{FRAMES} frames of {cell_w}x{cell_h}, drawn frame 0; written to {out}')


if __name__ == '__main__':
    if len(sys.argv) == 3 and sys.argv[1] == 'spell63':
        spell63(sys.argv[2])
    else:
        print(__doc__)
