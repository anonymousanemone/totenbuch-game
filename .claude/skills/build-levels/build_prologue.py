"""Export the prologue (Guarding the Body, spells 151–154) from art/guardingbody151-154.mdp and write its one
saved scene. The MDP is only read, and checked unchanged at the end.

    python .claude/skills/build-levels/build_prologue.py [--into DIR]
    python .claude/skills/build-levels/build_prologue.py --captions [--into DIR]
    python .claude/skills/build-levels/build_prologue.py --figures ID [ID ...] [--into DIR]
    python .claude/skills/build-levels/build_prologue.py --moveable-vert [--into DIR]
    python .claude/skills/build-levels/build_prologue.py --list

`--list` prints the layers of the .mdp with their ids (for filling in ASSETS). Every run that writes figures also moves
their nodes in the saved scene by the shift of each picture's centre, and takes out those of figures that are gone.
`--figures` writes only the named figures' sprites (ids as in ASSETS, e.g. spell151de_shrine) and updates or adds
their `level.json` entries (source layer and rectangle); nothing else is touched.
`--captions` writes only the seven caption sprites in CAPTIONS and their `level.json` entries.
`--moveable-vert` writes only the `moveable-vert` layer (the row's vertical double lines that slide away, in the
`guidelines` group) as `moveable_vert.png` with its `level.json` entry, and cuts that ink out of the strips and the
frame's rule sprites (`rule<stage>_<side>.png`) that held it (the other files are left alone). Survival does the same (extract_survival.py, MOVEABLE_VERT).
Bottom text, including the repeated 151ab text under 151de, stays in the strips without sprites or registry entries.

The drawing is the visible folder `figures`; each folder in it is one stage, laid out as on the plate: 151ab,
151c and 151de stacked in one column (top to bottom), and 152 and 154 to the left of 151de on its ground. In a stage
folder the caption IDs identify the interactive captions. The strip layers and any folder inside form the
stage's strip. The frame lines are one `guidelines` group over the whole canvas (`horizont`, `vertical`, and the
`moveable-vert` lines that slide away), and the bottom text one `bottomtext` group (BOTTOMTEXT says which stage each
layer belongs to): a stage's strip takes the lines inside its FRAME and its text, and the moveable lines are not in it.

Writes, under godot/ (or DIR/godot with --into, to check the tool without touching the repository):

  assets/prologue/figures/strip<stage>.png    each stage's text and scroll lines, cut with a 30 px margin
  assets/prologue/figures/<id>.png            each figure, cropped to its ink
  assets/prologue/figures/rule<stage>_left.png, _right.png
                                              the ink of each vertical double line (everything drawn there), laid
                                              over the avatar on papyrus so he passes behind the rules
  assets/prologue/level.json                  per stage: the source rectangle, ground, walls, camera rows; figures
  assets/prologue/registry.json               written only when it does not exist
  assets/menu/prologue.png                    the map picture: 151ab from the top of its double rule down past its
                                              ground rule
  scenes/prologue.tscn                        written only when it does not exist (placement edited in Godot survives)

Rectangles are saved-frame pixels (canvas plus CANVAS_SHIFT); scene coordinates are those less ORIGIN. A stage's strip node sits at its source rectangle; level.json
holds each stage's geometry in its strip's own pixels. The avatar is the procession's, drawn facing left.
"""
import hashlib
import json
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
TOOLS = Path(__file__).resolve().parents[3] / 'tools'
sys.path[0:0] = [str(TOOLS), str(TOOLS / 'mdp300')]
from cutlib import canvas_of, save_ink
from build_scene import save_menu_picture
from export_assets import Mdp, export_asset, print_listing

ROOT = Path(__file__).resolve().parents[3]
SOURCE = 'art/guardingbody151-154.mdp'
DRAWING = 'figures'
SCALE = 1.5
MARGIN = 30
ORIGIN = (391, 509)          # saved-frame pixel at the scene's (0, 0): 30 px up and left of the drawing
# The MDP was re-saved (2026-11-30) with its canvas moved by this much: a layer now at canvas (x, y) sat at
# (x + 391, y + 509) before. Rectangles are written in that saved frame, so level.json and the scene keep their
# numbers; the canvas arrays are sliced with canvas coordinates (saved minus CANVAS_SHIFT).
CANVAS_SHIFT = (391, 509)
STRIP_LAYERS = ('text', 'toptext', 'textlines')
GUIDELINES = 'guidelines'    # the top-level group of the frame lines (2026-12-02 re-save): horizont, vertical, moveable-vert
MOVEABLE_VERT = 'moveable-vert'
BOTTOMTEXT = {'2115': '154', '2109': '152', '2144': '151de'}   # the `bottomtext` group (2026-12-16): the text under each stage; 2144 is the 151ab text repeated under 151de
UNUSED = {'2157', '2151'}    # 151de `hide behind` (was `Layer2158`, 2026-12-16): a flat 31% grey over the shrine lines' band; 154 `sun ray ext` (2026-12-17): nothing uses either
# Each stage's frame, as canvas pixels (x0, y0, x1, y1): the guideline ink inside it is the stage's. Neighbouring
# frames overlap by the double rule they share. 151de's left wall below its ground rule is 152's right wall, drawn in
# 152's strip alone; and the double rule closing 151de's bottom text (canvas row 3184 down) is not one of the vignette's
# rules, so it does not set the height of the frame sprites.
FRAMES = {
    '151ab': (1339, 30, 2053, 1032),
    '151c': (1340, 1012, 2051, 1909),
    '151de': (1340, 1889, 2052, 3204),
    '152': (770, 2201, 1360, 3383),
    '154': (30, 2201, 790, 3383),
}
SHARED_WALL_DRAWN_BY = {('151de', 'left'): '152'}
BOTTOM_TEXT_RULE = {'151de': 3184}
# These strips were cut with their caption's ink drawn in (the caption sprite lies over it); 151c's was cut without.
CAPTION_IN_STRIP = ('151ab', '151de', '152', '154')
# The procession's framing (procession.gd VIEW_TOP and level.json view_height): the rows from 490 above the ground to
# 175 below it. Every stage shows as many, so the avatar and camera are the same size as there.
ABOVE_GROUND = 490
BELOW_GROUND = 175
AVATAR = 'res://assets/procession/figures/avatar.png'
AVATAR_WIDTH = 140
AVATAR_HEIGHT = 296
# Stages in playing order; the column stages are left by walking out past their left wall, the row is one walk.
ORDER = ['151ab', '151c', '151de', '152', '154']
COLUMN = ['151ab', '151c']
# The row's shared double lines (one line is two stages' wall) are drawn by the strips and the moveable lines alone:
# no frame rule sprite, papyrus strip or foreground node is made for them.
ROW_SHARED = [('152', 'left'), ('152', 'right'), ('154', 'right'), ('151de', 'left')]
ROW = ['151de', '152', '154']
# The scene's `source_layer_id` of nodes whose layers were merged in the 2026-12-16 re-save.
SCENE_SOURCES = [('2096+2097', '2096'), ('2106+2107', '2107'),
                 ('2100', '2169'), ('2101', '2170'), ('2104', '2171')]      # and the 2026-12-17 re-save's new ids
# Figures: id (spell<stage>_<thing>) -> the stage, its layer (by id in the .mdp; the layer's name is in the comment),
# its name and description for the registry, and whether the picture is filled (a faint papyrus fill inside its outline,
# so pieces lying on each other read apart; `filled=False` is the ink alone on transparent). Written by export_assets.
# `masked=True, mask_pad=0`: the layer is drawn white inside its outline, and that fill is the figure's mask, written as a
# figure PNG (export_assets.masked_png) with no margin, so the carry shader (moveable_object.gd, prologue.gd) lays the
# mask straight over the texture. Its `.import` must name the figure importer (godot/addons/figure_textures).
# An asset of several layers is a combined figure, one picture of them with no registry entry of its own: 151de's Anubis
# and shrine (one layer since the 2026-12-16 re-save) with the shrine's front lines over them (`blend='over'`: stacked
# as the separate sprites were). The scene's `Anubis` and `shrine` nodes (registry ids spell151ab_anubis,
# spell151de_anubis, spell151de_shrine) carry these pictures as their texture.
ASSETS = {
    'spell151ab_mummy_left': dict(stage='151ab', layers=['2094'], masked=True, mask_pad=0,
                             name='Mummiform figure', description='A figure wrapped like a mummy stands upright at the left of the shrine, its face showing.'),   # mummy left
    'spell151ab_mummy_right': dict(stage='151ab', layers=['2095'], masked=True, mask_pad=0,
                              name='Mummiform figure', description='A figure wrapped like a mummy stands upright at the right of the shrine, its face showing.'),   # mummy right
    'spell151ab_anubis_with_shrine': dict(stage='151ab', layers=['2096'],
                                     name='Anubis', description='Anubis, as a jackal, lies on top of a shrine with his tail hanging down.'),   # anubis — with the shrine in the one layer (2026-12-16 re-save)
    'spell151c_nephthys': dict(stage='151c', layers=['2099'],
                          name='Nephthys', description='A goddess kneels at one end of the bier, the sign of her name on her head.'),   # nepthys
    'spell151c_nephthys_head': dict(stage='151c', layers=['2162'], masked=True, mask_pad=0,
                               name='Crown of Nephthys', description='The sign of her name, worn on the head of Nephthys.'),   # nepthys head — cut from `nepthys` (2026-12-02 re-save): a piece to drag back
    'spell151c_nephthys_ball': dict(stage='151c', layers=['2146'], masked=True, mask_pad=0,
                               name='Seal of Nephthys', description='The round seal Nephthys stamps on the ground.'),   # nepthys ball — a piece to drag back, like the crowns
    'spell151c_isis': dict(stage='151c', layers=['2169'],
                      name='Isis', description='A goddess kneels at one end of the bier, the sign of her name on her head.'),   # isis (id 2169 since the 2026-12-17 re-save; was 2100)
    'spell151c_isis_head': dict(stage='151c', layers=['2161'], masked=True, mask_pad=0,
                           name='Crown of Isis', description='The sign of her name, worn on the head of Isis.'),   # isis head
    'spell151c_isis_ball': dict(stage='151c', layers=['2145'], masked=True, mask_pad=0,
                           name='Seal of Isis', description='The round seal Isis stamps on the ground.'),   # isis ball
    'spell151c_mummy': dict(stage='151c', layers=['2170'],
                       name='Mummy', description='The wrapped body lies on its back on the bier.'),   # mummy (id 2170 since the 2026-12-17 re-save; was 2101)
    'spell151c_bier': dict(stage='151c', layers=['2102'],
                      name='Lion bier', description='A bier shaped like a lion, its head at one end and its tail curled up at the other.'),   # bier
    'spell151de_mummy_left': dict(stage='151de', layers=['2171'], masked=True, mask_pad=0,
                             name='Mummiform figure', description='A figure wrapped like a mummy stands upright at the left of the shrine, its face showing.'),   # mummy left (Layer2172 since the 2026-12-17 re-save; was 2104)
    'spell151de_mummy_right': dict(stage='151de', layers=['2105'], masked=True, mask_pad=0,
                              name='Mummiform figure', description='A figure wrapped like a mummy stands upright at the right of the shrine, its face showing.'),   # mummy right
    'spell151de_anubis_with_shrine': dict(stage='151de', layers=['2107', '2156'], blend='over'),   # shrine (anubis and shrine, one layer since the 2026-12-16 re-save) + shrine lines
    'spell151de_anubis_with_shrine_base': dict(stage='151de', layers=['2107'],
                                          name='Shrine', description='A low shrine with a panelled front stands on four legs.'),   # shrine — without the lines, while the balance bar stands in their place
    'spell151de_shrine_lines': dict(stage='151de', layers=['2156'],
                               name='Shrine', description='A low shrine with a panelled front stands on four legs.'),   # shrine lines — the shrine's front lines, cut from `shrine` (2026-12-01 re-save)
    'spell151de_mummy_left_beard': dict(stage='151de', layers=['2147'], masked=True, mask_pad=0,
                                   name='Beard', description=''),   # mummy left beard
    'spell151de_mummy_right_beard': dict(stage='151de', layers=['2148'], masked=True, mask_pad=0,
                                    name='Beard', description=''),   # mummy right beard
    'spell152_water_jar': dict(stage='152', layers=['2110'], masked=True, mask_pad=0,
                          name='Water jar', description=''),   # water — id 2110: the 2026-11-30 re-save replaced the offering with this jar
    'spell152_stream': dict(stage='152', layers=['2150'],
                       name='Stream', description=''),   # stream
    'spell152_bowl': dict(stage='152', layers=['2111'], masked=True, mask_pad=0,
                     name='Bowl', description="A shallow bowl at the kneeling woman's knees."),   # bowl
    'spell152_kneeling_woman': dict(stage='152', layers=['2112'],
                               name='Kneeling woman', description='A woman kneels and reaches up toward the seated man.'),   # kneeling woman
    'spell152_seated_man': dict(stage='152', layers=['2165'],
                           name='Seated man', description='A man sits on a low seat, facing the kneeling woman.'),   # seated man
    'spell152_chair': dict(stage='152', layers=['2113'],
                      name='Seat', description=''),   # chair
    'spell154_sun_disc': dict(stage='154', layers=['2116'],
                         name='Sun disc', description='The sun disc hangs above the body on a short stem.'),   # sun — the same layer (id 2116) was named `sun disk` before the 2026-11-30 re-save
    'spell154_sky': dict(stage='154', layers=['2117'],
                    name='Sky', description='The sign of the sky stretches over the bier.'),   # sky
    'spell154_sun_ray': dict(stage='154', layers=['2149'],
                        name='Sun ray', description=''),   # sun ray
    'spell154_mummy': dict(stage='154', layers=['2118'], masked=True, mask_pad=0,
                      name='Mummy', description='The wrapped body lies on its back on the bier.'),   # mummy
    'spell154_bier': dict(stage='154', layers=['2119'],
                     name='Lion bier', description='A bier shaped like a lion, its head at one end and its tail curled up at the other.'),   # bier
}
COMBINED = {fid: a for fid, a in ASSETS.items() if len(a['layers']) > 1}
BY_LAYER = {(a['stage'], a['layers'][0]): fid for fid, a in ASSETS.items() if fid not in COMBINED}
MERGED = {(a['stage'], lid) for a in COMBINED.values() for lid in a['layers']} - set(BY_LAYER)   # only in a combined figure
# Captions: stage, layer id -> id.
CAPTIONS = {
    ('151ab', '2093'): 'spell151ab_caption',
    ('151c', '2154'): 'spell151c_caption_nephthys',
    ('151c', '2153'): 'spell151c_caption',
    ('151c', '2152'): 'spell151c_caption_isis',
    ('151de', '2103'): 'spell151de_caption',
    ('152', '2108'): 'spell152_caption_title',
    ('154', '2114'): 'spell154_caption_title',
}
# Stages whose camera rows sit higher than the procession's framing (ABOVE_GROUND) puts them, by this many px.
VIEW_RAISE = {'151c': 100}
TITLE = 'Guarding the Body'
INTRO_TITLE = 'Prologue: Guarding the Body'
INTRO_BODY = ('The body is laid out in its burial chamber, and must be guarded before it is carried to the tomb.\n\n'
              'Walk [b]right to left[/b] with [←] [→] or click the papyrus.')


def saved(x0, y0, x1, y1):
    """A canvas rectangle as the saved frame's source_rect."""
    return dict(x=x0 + CANVAS_SHIFT[0], y=y0 + CANVAS_SHIFT[1], w=x1 - x0, h=y1 - y0)


def crop(alpha, y0, y1, x0, x1):
    """alpha[y0:y1, x0:x1], with the rows or columns past the canvas edge left empty (the re-saved canvas is
    shorter than a strip's margin at the bottom of 152 and 154)."""
    out = np.zeros((y1 - y0, x1 - x0), alpha.dtype)
    ys, xs = max(0, y0), max(0, x0)
    ye, xe = min(alpha.shape[0], y1), min(alpha.shape[1], x1)
    if ye > ys and xe > xs:
        out[ys - y0:ye - y0, xs - x0:xe - x0] = alpha[ys:ye, xs:xe]
    return out


def canvas(rect):
    """A saved-frame source_rect back as (x, y) canvas pixels."""
    return rect['x'] - CANVAS_SHIFT[0], rect['y'] - CANVAS_SHIFT[1]


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def runs(indices):
    """Consecutive runs in a sorted index array, as (first, last) pairs."""
    out = []
    for i in indices:
        if out and i == out[-1][1] + 1:
            out[-1][1] = int(i)
        else:
            out.append([int(i), int(i)])
    return out


class Source:
    def __init__(self, path):
        self.mdp = Mdp(path)
        self.w, self.h, self.layers, self.chunks = self.mdp.w, self.mdp.h, self.mdp.layers, self.mdp.chunks
        self.kids = {}
        for layer in self.layers:
            self.kids.setdefault(layer['parentId'], []).append(layer)
        root = next(l for l in self.layers if l['name'] == DRAWING and l['parentId'] == '-1')
        self.stages = {l['name']: l for l in self.kids[root['id']] if l['type'] == 'folder'}
        assert set(self.stages) == set(ORDER), f'stage folders: {sorted(self.stages)}'
        self.guidelines = next(l for l in self.kids['-1'] if l['name'] == GUIDELINES and l['type'] == 'folder')

    def guideline(self, name):
        """A layer of the guidelines group (`horizont`, `vertical` or `moveable-vert`)."""
        found = [l for l in self.kids[self.guidelines['id']] if l['name'] == name]
        assert len(found) == 1, f'{name}: {len(found)} layers in {GUIDELINES}'
        return found[0]

    def moveable_vert(self):
        return self.guideline(MOVEABLE_VERT)

    def ink(self, layer, raw=False):
        return canvas_of(layer, self.w, self.h, self.chunks, raw)

    def visible(self, folder):
        """Every visible pixel layer under `folder`, with whether it sits directly in it."""
        for layer in self.kids.get(folder['id'], []):
            if layer['visible'] == 'false':
                continue
            if layer['type'] == 'folder':
                yield from ((l, False) for l, _ in self.visible(layer))
            else:
                yield layer, True


def bbox(alpha):
    ys, xs = np.nonzero(alpha)
    return int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1


def export(src, out):
    everything = np.zeros((src.h, src.w), np.uint8)
    stages, figures = {}, {}
    horizont, vertical = src.ink(src.guideline('horizont'), True), src.ink(src.guideline('vertical'), True)
    for key in ORDER:
        folder = src.stages[key]
        fx0, fy0, fx1, fy1 = FRAMES[key]
        lines = np.zeros_like(everything)
        lines[fy0:fy1, fx0:fx1] = np.maximum(horizont, vertical)[fy0:fy1, fx0:fx1]
        rules_h = np.zeros_like(everything, bool)
        rules_v = np.zeros_like(everything, bool)
        rules_h[fy0:fy1, fx0:fx1] = horizont[fy0:fy1, fx0:fx1] > 0
        rules_v[fy0:fy1, fx0:fx1] = vertical[fy0:fy1, fx0:fx1] > 0
        for layer, direct in src.visible(folder):
            name = layer['name']
            caption = CAPTIONS.get((key, layer['id']))
            if layer['id'] in UNUSED:
                continue
            if (key, layer['id']) in MERGED:
                everything = np.maximum(everything, src.ink(layer))      # drawn in its combined figure, written below
                continue
            if caption or (direct and name not in STRIP_LAYERS):
                if caption:
                    fid, title, text, entry = caption, f'Spell {key[:3]}', '', dict(layers=[layer['id']])
                else:
                    assert (key, layer['id']) in BY_LAYER, f'{key}: no figure entry for layer {layer["id"]} {name!r}'
                    fid = BY_LAYER[key, layer['id']]
                    entry = ASSETS[fid]
                    title, text = entry['name'], entry['description']
                alpha = src.ink(layer)
                x0, y0, x1, y1 = bbox(alpha)
                export_asset(src.mdp, fid, entry, out)
                figures[fid] = dict(stage=key, name=title, description=text, source_layer_id=layer['id'],
                                    source_rect=saved(x0, y0, x1, y1))
                everything = np.maximum(everything, alpha)
        for fid, entry in COMBINED.items():
            if entry['stage'] == key:
                r = export_asset(src.mdp, fid, entry, out)
                figures[fid] = dict(stage=key, name='', description='', source_layer_id='+'.join(entry['layers']),
                                    source_rect=saved(r['x'], r['y'], r['x'] + r['w'], r['y'] + r['h']))
        rows = [r for r in runs(np.nonzero(rules_h.mean(1) > 0.1)[0]) if r[0] < BOTTOM_TEXT_RULE.get(key, src.h)]
        cols = runs(np.nonzero(rules_v.mean(0) > 0.1)[0])
        assert len(cols) == 4, f'{key}: vertical rules {cols}'
        for (k2, side), owner in SHARED_WALL_DRAWN_BY.items():
            if k2 == key:
                a, b = (cols[0][0], cols[1][1] + 1) if side == 'left' else (cols[2][0], cols[3][1] + 1)
                lines[rows[-1][1] + 1:BOTTOM_TEXT_RULE.get(key, src.h), a:b] = 0
        strip = np.maximum(stage_text(src, key), lines)
        everything = np.maximum(everything, strip)
        x0, y0, x1, y1 = bbox(strip)
        x0, y0, x1, y1 = x0 - MARGIN, y0 - MARGIN, x1 + MARGIN, y1 + MARGIN
        save_ink(crop(strip, y0, y1, x0, x1), out, f'strip{key}')
        # The frame: the vertical double lines (two runs each side), and the double rule each vignette stands on.
        figure_bottom = max(canvas(f['source_rect'])[1] + f['source_rect']['h']
                            for fid, f in figures.items() if f['stage'] == key and fid not in CAPTIONS.values())
        ground = min(r[0] for r in rows if r[0] >= figure_bottom - 12)
        stages[key] = dict(source_rect=saved(x0, y0, x1, y1), width=x1 - x0, height=y1 - y0,
                           ground=ground - y0, top=rows[0][0] - y0, bottom=rows[-1][1] + 1 - y0,
                           outer_left=cols[0][0] - x0, wall_left=cols[1][1] + 1 - x0,
                           wall_right=cols[2][0] - x0, outer_right=cols[3][1] + 1 - x0,
                           view_top=ground - ABOVE_GROUND - y0 - VIEW_RAISE.get(key, 0),
                           view_height=ground + BELOW_GROUND - y0 - VIEW_RAISE.get(key, 0))
        print(f'{key}: strip {x1 - x0}x{y1 - y0} at ({x0}, {y0}); ground row {ground}; '
              f'walls {cols[1][1] + 1}–{cols[2][0]}.')
    # menu picture: 151ab from the top of its double rule to a little past its ground rule, papyrus each side
    s = stages['151ab']
    r = s['source_rect']
    cx, cy = canvas(r)
    pad = 20
    rows = (cy + s['top'], cy + s['ground'] + 22)
    wide = np.pad(everything[:, cx:cx + r['w']], ((0, 0), (pad, pad)))
    (out.parent / 'menu').mkdir(parents=True, exist_ok=True)
    save_menu_picture('prologue', wide, rows, (0, r['w'] + 2 * pad), out.parent / 'menu')
    for key in ORDER:
        s = stages[key]
        cx, cy = canvas(s['source_rect'])
        for side, a, b in (('left', s['outer_left'], s['wall_left']), ('right', s['wall_right'], s['outer_right'])):
            if (key, side) not in ROW_SHARED:
                save_ink(everything[cy + s['top']:cy + s['bottom'], cx + a:cx + b], out, f'rule{key}_{side}')
    return stages, figures


def export_captions(src, out):
    """Only the caption sprites, and their figure entries added to the existing level.json."""
    level_path = out / 'level.json'
    level = json.loads(level_path.read_text())
    done = set()
    for key in ORDER:
        for layer, _ in src.visible(src.stages[key]):
            cid = CAPTIONS.get((key, layer['id']))
            if cid is None:
                continue
            r = export_asset(src.mdp, cid, dict(layers=[layer['id']]), out)
            x0, y0, x1, y1 = r['x'], r['y'], r['x'] + r['w'], r['y'] + r['h']
            level['figures'][cid] = dict(stage=key, source_layer_id=layer['id'], source_rect=saved(x0, y0, x1, y1))
            done.add(cid)
            print(f'{cid}: {x1 - x0}x{y1 - y0} at saved ({x0 + CANVAS_SHIFT[0]}, {y0 + CANVAS_SHIFT[1]})')
    assert done == set(CAPTIONS.values()), f'no visible layer for {sorted(set(CAPTIONS.values()) - done)}'
    level_path.write_text(json.dumps(level, indent=1, ensure_ascii=False) + '\n')


def export_figures(src, out, ids):
    """Only the named figures' sprites, and their entries in the existing level.json (added if new)."""
    level_path = out / 'level.json'
    level = json.loads(level_path.read_text())
    done = set()
    for key in ORDER:
        for layer, direct in src.visible(src.stages[key]):
            fid = CAPTIONS.get((key, layer['id']))
            entry = dict(layers=[layer['id']])
            if fid is None and direct and (key, layer['id']) in BY_LAYER:
                fid = BY_LAYER[key, layer['id']]
                entry = ASSETS[fid]
            if fid is None or fid not in ids:
                continue
            r = export_asset(src.mdp, fid, entry, out)
            x0, y0, x1, y1 = r['x'], r['y'], r['x'] + r['w'], r['y'] + r['h']
            level['figures'][fid] = dict(stage=key, source_layer_id=layer['id'], source_rect=saved(x0, y0, x1, y1))
            done.add(fid)
            print(f'{fid}: {x1 - x0}x{y1 - y0} at saved ({x0 + CANVAS_SHIFT[0]}, {y0 + CANVAS_SHIFT[1]})')
    for fid in ids:
        if fid in COMBINED:
            entry = COMBINED[fid]
            r = export_asset(src.mdp, fid, entry, out)
            level['figures'][fid] = dict(stage=entry['stage'], source_layer_id='+'.join(entry['layers']),
                                         source_rect=saved(r['x'], r['y'], r['x'] + r['w'], r['y'] + r['h']))
            done.add(fid)
            print(f'{fid}: {r["w"]}x{r["h"]} at saved ({r["x"] + CANVAS_SHIFT[0]}, {r["y"] + CANVAS_SHIFT[1]})')
    assert done == set(ids), f'no visible layer for {sorted(set(ids) - done)}'
    level_path.write_text(json.dumps(level, indent=1, ensure_ascii=False) + '\n')


def stage_text(src, key):
    """The ink of the stage's text layers on the canvas: what its strip holds besides the frame lines (its bottom
    text too, and its caption where the strip was cut with it drawn in)."""
    text = np.zeros((src.h, src.w), np.uint8)
    for layer, direct in src.visible(src.stages[key]):
        caption = CAPTIONS.get((key, layer['id']))
        if caption and key not in CAPTION_IN_STRIP:
            continue
        if direct and not caption and layer['name'] not in STRIP_LAYERS:
            continue                       # a figure
        text = np.maximum(text, src.ink(layer))
    for lid, stage in BOTTOMTEXT.items():
        if stage == key:
            text = np.maximum(text, src.ink(src.mdp.find(lid)))
    return text


def export_moveable_vert(src, out, base):
    """The moveable lines as a sprite of their own, and the strips that held their ink without it. A strip pixel under
    the lines becomes the stage's text ink there (usually none): the lines were drawn with the rest of the frame, so
    nothing else changes."""
    layer = src.moveable_vert()
    alpha = src.ink(layer, True)
    x0, y0, x1, y1 = bbox(alpha)
    save_ink(alpha[y0:y1, x0:x1], out, 'moveable_vert')
    level_path = out / 'level.json'
    level = json.loads(level_path.read_text())
    level['moveable_vert'] = dict(source_layer_id=layer['id'], source_rect=saved(x0, y0, x1, y1))
    print(f'moveable_vert: {x1 - x0}x{y1 - y0} at saved ({x0 + CANVAS_SHIFT[0]}, {y0 + CANVAS_SHIFT[1]})')
    for key in ORDER:
        s = level['stages'][key]
        cx, cy = canvas(s['source_rect'])
        under = crop(alpha, cy, cy + s['height'], cx, cx + s['width']) > 0
        if not under.any():
            continue
        was = np.array(Image.open(ROOT / f'godot/assets/prologue/figures/strip{key}.png'))[..., 3]
        text = crop(stage_text(src, key), cy, cy + s['height'], cx, cx + s['width'])
        now = np.where(under, text, was)
        save_ink(now, out, f'strip{key}')
        print(f'strip{key}: {int(under.sum())} px of line ink taken out ({int((was > 0).sum())} -> {int((now > 0).sum())})')
    # The frame's rule sprites (the vertical double lines drawn over the avatar) held the same ink: the shared lines'
    # moving part comes out of them too, or the old line stays where the sprite has slid away.
    for key in ORDER:
        s = level['stages'][key]
        cx, cy = canvas(s['source_rect'])
        for side, a in (('left', s['outer_left']), ('right', s['wall_right'])):
            if (key, side) in ROW_SHARED:
                continue
            was = np.array(Image.open(ROOT / f'godot/assets/prologue/figures/rule{key}_{side}.png'))[..., 3]
            x0, y0 = cx + a, cy + s['top']
            under = crop(alpha, y0, y0 + was.shape[0], x0, x0 + was.shape[1]) > 0
            if under.any():
                save_ink(np.where(under, 0, was), out, f'rule{key}_{side}')
                print(f'rule{key}_{side}: {int(under.sum())} px of the moving line taken out')
    level_path.write_text(json.dumps(level, indent=1, ensure_ascii=False) + '\n')


def moveable_entry(src, out):
    """The moveable lines' sprite (written), and its `level.json` entry."""
    layer = src.moveable_vert()
    alpha = src.ink(layer, True)
    x0, y0, x1, y1 = bbox(alpha)
    save_ink(alpha[y0:y1, x0:x1], out, 'moveable_vert')
    return dict(source_layer_id=layer['id'], source_rect=saved(x0, y0, x1, y1))


def scene_xy(rect):
    return rect['x'] - ORIGIN[0], rect['y'] - ORIGIN[1]


def update_scene(scene, old, new, gone=()):
    """Bring the saved scene in step with new pictures (`old` and `new`: the level's figures before and after).
    Placement edited in Godot survives: a figure whose picture's centre moved has its nodes moved by as much, and the
    nodes of `gone` figures (and their textures) are taken out."""
    if not scene.exists():
        return
    text = scene.read_text()
    resources = dict((i, n) for n, i in re.findall(
        r'\[ext_resource type="Texture2D"[^\n]*?path="res://assets/prologue/figures/([^"/]+)\.png"[^\n]*? id="([^"]+)"\]', text))
    ids = {n: i for i, n in resources.items()}
    moved = {}
    for fid, f in new.items():
        o = old.get(fid)
        if o and fid in ids and o['source_rect'] != f['source_rect']:
            a, b = o['source_rect'], f['source_rect']
            moved[ids[fid]] = ((b['x'] + b['w'] / 2) - (a['x'] + a['w'] / 2), (b['y'] + b['h'] / 2) - (a['y'] + a['h'] / 2))
    drop = {ids[fid] for fid in gone if fid in ids}
    blocks = text.split('\n\n')
    kept = []
    for block in blocks:
        texture = re.search(r'^texture = ExtResource\("([^"]+)"\)', block, re.M)
        if block.startswith('[node ') and texture and texture[1] in drop:
            continue
        if texture and texture[1] in moved and block.startswith('[node '):
            dx, dy = moved[texture[1]]
            def shift(m):
                return f'position = Vector2({float(m[1]) + dx:g}, {float(m[2]) + dy:g})'
            block = re.sub(r'^position = Vector2\(([^,]+), ([^)]+)\)', shift, block, count=1, flags=re.M)
        kept.append(block)
    text = '\n\n'.join(kept)
    text = '\n'.join(l for l in text.split('\n') if not any(f'id="{i}"]' in l and l.startswith('[ext_resource') for i in drop))
    for was, now in SCENE_SOURCES:
        text = text.replace(f'metadata/source_layer_id = "{was}"', f'metadata/source_layer_id = "{now}"')
    scene.write_text(text)


def write_scene(base, level):
    scene = base / 'godot/scenes/prologue.tscn'
    if scene.exists():
        print('scenes/prologue.tscn exists and is kept; delete it to write it afresh.')
        return
    stages, figures = level['stages'], level['figures']
    first = stages[ORDER[0]]
    fx, fy = scene_xy(first['source_rect'])
    body = INTRO_BODY.replace('\n', '\\n')
    parts = ['[gd_scene format=3]\n',
             '[ext_resource type="Script" path="res://scripts/prologue/prologue.gd" id="level"]',
             '[ext_resource type="Script" path="res://scripts/avatar.gd" id="avatar"]',
             '[ext_resource type="Script" path="res://scripts/hud.gd" id="hud"]',
             '[ext_resource type="Shader" path="res://scripts/papyrus.gdshader" id="papyrus"]',
             f'[ext_resource type="Texture2D" path="{AVATAR}" id="avatar_texture"]']
    for k in ORDER:
        parts.append(f'[ext_resource type="Texture2D" path="res://assets/prologue/figures/strip{k}.png" id="strip{k}"]')
        for side in ('left', 'right'):
            if (k, side) in ROW_SHARED:
                continue
            parts.append(f'[ext_resource type="Texture2D" path="res://assets/prologue/figures/rule{k}_{side}.png" '
                         f'id="rule{k}_{side}"]')
    for fid in figures:
        parts.append(f'[ext_resource type="Texture2D" path="res://assets/prologue/figures/{fid}.png" id="{fid}"]')
    parts.append('\n[sub_resource type="RectangleShape2D" id="box"]\nsize = Vector2(1, 1)\n')
    parts.append('[sub_resource type="ShaderMaterial" id="paper"]\nshader = ExtResource("papyrus")\n')
    nodes = [f'''[node name="Prologue" type="Node2D"]
script = ExtResource("level")
level_key = "prologue"
title = "{TITLE}"
intro_title = "{INTRO_TITLE}"
intro_body = "{body}"''',
             f'''[node name="Papyrus" type="ColorRect" parent="."]
material = SubResource("paper")
offset_left = -1500.0
offset_top = -1000.0
offset_right = {level["width"] + 1500}.0
offset_bottom = {level["height"] + 1000}.0
mouse_filter = 2
metadata/_edit_lock_ = true''',
             '[node name="Strip" type="Node2D" parent="."]']
    for k in ORDER:
        x, y = scene_xy(stages[k]['source_rect'])
        nodes.append(f'''[node name="Strip{k}" type="Sprite2D" parent="Strip"]
position = Vector2({x}, {y})
texture = ExtResource("strip{k}")
centered = false
metadata/stage = "{k}"''')
    nodes.append('[node name="Figures" type="Node2D" parent="."]')
    for k in ORDER:
        nodes.append(f'[node name="Spell{k}" type="Node2D" parent="Figures"]\nmetadata/stage = "{k}"')
    for fid, f in figures.items():
        r = f['source_rect']
        x, y = scene_xy(r)
        nodes.append(f'''[node name="{fid}" type="Sprite2D" parent="Figures/Spell{f["stage"]}"]
position = Vector2({x + r["w"] / 2:g}, {y + r["h"] / 2:g})
texture = ExtResource("{fid}")
metadata/registry_id = "{fid}"
metadata/source_layer_id = "{f["source_layer_id"]}"''')
    start_x = fx + first['wall_right'] - 130
    nodes.append(f'''[node name="Avatar" type="Node2D" parent="."]
position = Vector2({start_x}, {fy + first["ground"]})
script = ExtResource("avatar")''')
    nodes.append(f'''[node name="Sprite" type="Sprite2D" parent="Avatar"]
texture = ExtResource("avatar_texture")
offset = Vector2(0, {-AVATAR_HEIGHT / 2:g})''')
    nodes.append('[node name="Foreground" type="Node2D" parent="."]\nz_index = 6')
    for k in ORDER:
        s = stages[k]
        if (k, 'left') in ROW_SHARED and (k, 'right') in ROW_SHARED:
            continue      # both of its lines are shared: nothing of it stands in the foreground
        x, y = scene_xy(s['source_rect'])
        nodes.append(f'[node name="Frame{k}" type="Node2D" parent="Foreground"]\nposition = Vector2({x}, {y + s["top"]})\n'
                     f'metadata/stage = "{k}"')
        for side, a, b in (('Left', s['outer_left'], s['wall_left']), ('Right', s['wall_right'], s['outer_right'])):
            if (k, side.lower()) in ROW_SHARED:
                continue
            node = f'Foreground/Frame{k}/{side}'
            # a column stage is left past its left wall: the papyrus there runs an avatar's width further out,
            # so he goes out of sight behind the frame as he leaves
            extra = AVATAR_WIDTH + 10 if side == 'Left' and k in COLUMN else 0
            nodes.append(f'[node name="{side}" type="Node2D" parent="Foreground/Frame{k}"]\nposition = Vector2({a}, 0)')
            nodes.append(f'[node name="Papyrus" type="ColorRect" parent="{node}"]\nmaterial = SubResource("paper")\n'
                         f'offset_left = {-extra}.0\noffset_right = {b - a}.0\n'
                         f'offset_bottom = {s["bottom"] - s["top"]}.0\nmouse_filter = 2')
            nodes.append(f'[node name="Ink" type="Sprite2D" parent="{node}"]\n'
                         f'texture = ExtResource("rule{k}_{side.lower()}")\ncentered = false')
    nodes.append(f'[node name="Camera" type="Camera2D" parent="."]\n'
                 f'position = Vector2({fx + first["width"] / 2:g}, {fy + first["ground"] - 108})')
    nodes.append('[node name="HUD" type="CanvasLayer" parent="."]\nscript = ExtResource("hud")')
    nodes.append('[node name="Hitboxes" type="Node2D" parent="."]')
    scene.parent.mkdir(parents=True, exist_ok=True)
    scene.write_text('\n'.join(parts) + '\n' + '\n\n'.join(nodes) + '\n')


def prepare(base, out):
    """With `--into DIR`, the level's saved data and scene are copied there first; returns the scene's path."""
    if base != ROOT:
        out.mkdir(parents=True, exist_ok=True)
        (out / 'level.json').write_text((ROOT / 'godot/assets/prologue/level.json').read_text())
        scene = base / 'godot/scenes/prologue.tscn'
        scene.parent.mkdir(parents=True, exist_ok=True)
        scene.write_text((ROOT / 'godot/scenes/prologue.tscn').read_text())
    return base / 'godot/scenes/prologue.tscn'


def main(argv):
    base = ROOT
    if '--into' in argv:
        base = Path(argv[argv.index('--into') + 1]).resolve()
    source = ROOT / SOURCE
    digest = sha(source)
    src = Source(source)
    if '--list' in argv:
        return print_listing(src.mdp)
    out = base / 'godot/assets/prologue'
    scene = prepare(base, out)
    saved_level = out / 'level.json'
    old = json.loads(saved_level.read_text())['figures'] if saved_level.exists() else {}
    if '--moveable-vert' in argv:
        export_moveable_vert(src, out, base)
    elif '--figures' in argv:
        ids = [a for a in argv[argv.index('--figures') + 1:] if not a.startswith('--') and a != str(base)]
        export_figures(src, out, ids)
        update_scene(scene, old, json.loads(saved_level.read_text())['figures'])
    elif '--captions' in argv:
        export_captions(src, out)
        update_scene(scene, old, json.loads(saved_level.read_text())['figures'])
    else:
        stages, figures = export(src, out)
        row = [stages[k] for k in ROW]
        left = min(s['source_rect']['x'] + s['outer_left'] for s in row) - ORIGIN[0]
        right = max(s['source_rect']['x'] + s['outer_right'] for s in row) - ORIGIN[0]
        ground = stages[ROW[0]]['source_rect']['y'] + stages[ROW[0]]['ground'] - ORIGIN[1]
        level = dict(source=SOURCE, sha256=digest, origin=list(ORIGIN),
                     width=max(s['source_rect']['x'] + s['width'] for s in stages.values()) - ORIGIN[0],
                     height=max(s['source_rect']['y'] + s['height'] for s in stages.values()) - ORIGIN[1],
                     ground=ground, view_top=ground - ABOVE_GROUND, view_height=ground + BELOW_GROUND,
                     view_left=left, view_right=right, scale=SCALE, avatar='procession/avatar',
                     order=ORDER, column=COLUMN, row=ROW, stages=stages,
                     figures={fid: dict(stage=f['stage'], source_layer_id=f['source_layer_id'], source_rect=f['source_rect'])
                              for fid, f in figures.items()},
                     moveable_vert=moveable_entry(src, out),
                     columns={})
        before = json.loads(saved_level.read_text()) if saved_level.exists() else {}
        for key, entry in stages.items():
            was = before.get('stages', {}).get(key)
            if was and was['source_rect'] != entry['source_rect']:
                print(f'WARNING: stage {key} moved from {was["source_rect"]} to {entry["source_rect"]}: '
                      f'its strip, frame and figures in the scene need moving by hand.')
        saved_level.write_text(json.dumps({**before, **level}, indent=1, ensure_ascii=False) + '\n')
        registry = out / 'registry.json'
        if not registry.exists() or not json.loads(registry.read_text()).get('entries'):
            entries = {fid: dict(name=f['name'], descriptions=dict(default=f['description']),
                                 reference='as drawn') for fid, f in figures.items()}
            prior = json.loads(registry.read_text()) if registry.exists() else {}
            registry.write_text(json.dumps(dict(references=prior.get('references', {}), entries=entries),
                                           indent=1, ensure_ascii=False) + '\n')
        write_scene(base, level)
        update_scene(scene, old, level['figures'], gone=set(old) - set(level['figures']))
    assert sha(source) == digest
    print('MDP unchanged.')


if __name__ == '__main__':
    main(sys.argv[1:])
