"""Cut the Survival pieces (the layers cut out of the figures in the .mdp) into game sprites,
without re-cutting the rest of the level, and the frame: the strip and the frame lines that can move.

Each piece is saved as godot/assets/survival/figures/<key>.png and listed in level.json under
"pieces". The figures they were cut from are cut again at their saved bounds, so the scene's
sprites keep their positions. Three avatar looks are also made: the 43, 48 and 50 men with their heads.
ASSETS below names every piece by layer id (the layer's name in the comment). Run with the `general` conda
environment; `--into DIR` writes to a copy of the level under DIR/godot instead of the repository:

    python .claude/skills/build-levels/extract_survival.py [--into DIR]            # all pieces
    python .claude/skills/build-levels/extract_survival.py [--into DIR] KEY ...    # only these pieces (and their figures), or figures
    python .claude/skills/build-levels/extract_survival.py [--into DIR] frame      # only the strip, the moveable lines and the columns
    python .claude/skills/build-levels/extract_survival.py [--into DIR] gap_stoppers   # only the gap-stoppers (the double ground line)
    python .claude/skills/build-levels/extract_survival.py --list                  # the layers of the .mdp with their ids

The .mdp is only read.
"""
import hashlib
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

TOOLS = Path(__file__).resolve().parents[3] / 'tools'
sys.path[0:0] = [str(TOOLS), str(TOOLS / 'mdp300'), str(Path(__file__).resolve().parent)]
from cutlib import canvas_of, save_ink as save_figure
from export_assets import Mdp, ROOT, export_asset, export_assets, level_paths, parse_args, print_listing

SOURCE_FILE = 'survival43-63.mdp'
SOURCE = ROOT / 'art' / SOURCE_FILE
OUT = ROOT / 'godot/assets/survival'

# piece key -> its layer (by id; the layer's name in the comment), the figure or caption it was cut from, and the
# columns of vertical text under the bottom-text rules, cut as their own layers ("NN-vert"): the minigames that
# open out slide them down whole (widen.gd's WALLS), so the frame and the strip no longer carry them
# (`figure=None`). `clip_right`: ink to the right of this strip column is dropped: a stray speck far from the
# stream would make the piece as wide as the speck's distance.
ASSETS = {
    'spell43_sceptre1': dict(layers=['1156'], figure='spell43_osiris'),                # sceptre1
    'spell43_sceptre2': dict(layers=['1157'], figure='spell43_osiris'),                # scepter2
    'spell43_sceptre3': dict(layers=['1082'], figure='spell43_osiris'),                # sceptre3
    'spell44_door': dict(layers=['1083'], figure='spell44_shrine'),                    # door
    'spell44_head': dict(layers=['1084'], figure='spell44_staff_bearer'),              # head
    'spell43_head': dict(layers=['1177'], figure='spell43_worshipper'),                # head
    'spell50_head': dict(layers=['1176'], figure='spell50_walking_man'),               # head
    'spell45_mummy_body': dict(layers=['1085'], figure='spell45_mummy'),               # mummy
    'spell45_mummy_head': dict(layers=['1086'], figure='spell45_mummy'),               # mummy head
    'spell45_arm': dict(layers=['1167'], figure='spell45_mummy'),                      # arm extension
    'spell45_tm': dict(layers=['1158'], figure='spell45_caption_1033'),                # tm
    'spell47_ba': dict(layers=['1087'], figure='spell47_bird_shrine'),                 # ba
    'spell47_seat': dict(layers=['1159'], figure='spell47_caption_1038'),              # seat
    'spell48_oar': dict(layers=['1088'], figure='spell48_caption_1041'),               # feather
    'spell48_feather': dict(layers=['1089'], figure='spell48_caption_1041'),           # voice
    'spell48_head': dict(layers=['1182'], figure='spell48_walking_man'),               # head
    'spell50_knife': dict(layers=['1166'], figure='spell50_mound'),                    # knife
    'spell50_sign': dict(layers=['1181'], figure='spell50_caption_1046'),              # sign
    'spell51_head': dict(layers=['1090'], figure='spell51_walking_man'),               # head
    'spell52_altar': dict(layers=['1122'], figure='spell52_seated_man'),               # altar
    'spell52_chair': dict(layers=['1091'], figure='spell52_seated_man'),               # chair
    'spell52_arm': dict(layers=['1092'], figure='spell52_seated_man'),                 # arm
    'spell52_forearm': dict(layers=['1126'], figure='spell52_seated_man'),             # forearm
    'spell52_head': dict(layers=['1093'], figure='spell52_seated_man'),                # head
    'spell52_excrement': dict(layers=['1127'], figure='spell52_caption_1049'),         # excrement sign
    'spell53_offering_table': dict(layers=['1123'], figure='spell53_seated_man'),      # offering table
    'spell53_loaf1': dict(layers=['1131'], figure='spell53_seated_man'),               # loaf1
    'spell53_loaf2': dict(layers=['1132'], figure='spell53_seated_man'),               # loaf2
    'spell53_loaf3': dict(layers=['1133'], figure='spell53_seated_man'),               # loaf3
    'spell53_loaf4': dict(layers=['1134'], figure='spell53_seated_man'),               # loaf4
    'spell53_loaf5': dict(layers=['1135'], figure='spell53_seated_man'),               # loaf5
    'spell53_loaf6': dict(layers=['1136'], figure='spell53_seated_man'),               # loaf6
    'spell53_loaf7': dict(layers=['1137'], figure='spell53_seated_man'),               # loaf7
    'spell53_whisp1': dict(layers=['1138'], figure='spell53_seated_man'),              # whisp1
    'spell53_whisp2': dict(layers=['1139'], figure='spell53_seated_man'),              # whisp2
    'spell53_whisp3': dict(layers=['1140'], figure='spell53_seated_man'),              # whisp3
    'spell53_whisp4': dict(layers=['1141'], figure='spell53_seated_man'),              # whisp4
    'spell53_whisp5': dict(layers=['1094'], figure='spell53_seated_man'),              # whisp5
    'spell53_chair': dict(layers=['1101'], figure='spell53_seated_man'),               # chair
    'spell53_arm': dict(layers=['1130'], figure='spell53_seated_man'),                 # arm
    'spell53_forearm': dict(layers=['1102'], figure='spell53_seated_man'),             # forearm
    'spell53_hand': dict(layers=['1142'], figure='spell53_seated_man'),                # hand
    'spell53_head': dict(layers=['1103'], figure='spell53_seated_man'),                # head
    'spell59_seated_man': dict(layers=['1124'], figure='spell59_tree'),                # seated man
    'spell59_stream': dict(layers=['1104'], figure='spell59_tree'),                    # stream
    'spell59_chair': dict(layers=['1105'], figure='spell59_tree'),                     # chair
    'spell59_mw1': dict(layers=['1111'], figure='spell59_caption_1071'),               # mw 1
    'spell59_mw2': dict(layers=['1110'], figure='spell59_caption_1071'),               # mw 2
    'spell59_mw3': dict(layers=['1109'], figure='spell59_caption_1071'),               # mw 3
    'spell59_mw4': dict(layers=['1108'], figure='spell59_caption_1071'),               # mw 4
    'spell59_mw5': dict(layers=['1107'], figure='spell59_caption_1071'),               # mw 5
    'spell59_mw6': dict(layers=['1106'], figure='spell59_caption_1071'),               # mw 6
    'spell57_stream': dict(layers=['1147'], figure='spell57_tree'),                    # stream
    'spell57_man': dict(layers=['1125'], figure='spell57_tree'),                       # lower body
    'spell57_tray': dict(layers=['1114'], figure='spell57_tree'),                      # tray
    'spell62_sail': dict(layers=['1115'], figure='spell62_breath'),                    # sail
    'spell61_sail': dict(layers=['1116'], figure='spell61_breath'),                    # sail
    'spell60_sail': dict(layers=['1117'], figure='spell60_breath'),                    # sail
    'spell56_sail': dict(layers=['1118'], figure='spell56_ankh'),                      # sail
    'spell55_sail': dict(layers=['1119'], figure='spell55_breath'),                    # sail
    'spell54_sail': dict(layers=['1120'], figure='spell54_breath'),                    # sail
    'spell58_sail': dict(layers=['1121'], figure='spell58_drinking'),                  # sail
    'spell58_nw': dict(layers=['1155'], figure='spell58_drinking'),                    # nw
    'spell52_vert': dict(layers=['1183'], figure=None),                                # 52-vert
    'spell54_vert': dict(layers=['1184'], figure=None),                                # 54-vert
    'spell57_vert': dict(layers=['1185'], figure=None),                                # 57-vert
    'spell58_vert': dict(layers=['1186'], figure=None),                                # 58-vert
    'spell63_caption': dict(layers=['1168'], figure='spell63_water'),                  # caption
    'spell63_fire': dict(layers=['1169'], figure='spell63_water'),                     # fire pot
    'spell63_flame': dict(layers=['1175'], figure='spell63_water'),                    # fire
    'spell63_pot2': dict(layers=['1170'], figure='spell63_water'),                     # pot2
    'spell63_pot1': dict(layers=['1171'], figure='spell63_water'),                     # pot1
    'spell63_stream2': dict(layers=['1172'], figure='spell63_water', clip_right=430),  # stream2
    'spell63_stream1': dict(layers=['1173'], figure='spell63_water'),                  # stream1
}
PIECES = {int(e['layers'][0]): (key, e['figure']) for key, e in ASSETS.items()}    # by layer id, as build_scene.py reads them
# One layer holding several separate marks, cut into one piece per mark (left to right, split where
# there is a gap in the ink of more than SPLIT_GAP px): layer id -> key prefix. These lie over drawing
# that stays (the four breath signs where a sail can be found are also drawn in their texts).
SPLITS = {1162: 'breath_loc'}
SPLIT_GAP = 20
# Figures that were part of another layer and now have their own: layer id -> (key, spell). Cut to
# their ink and added to level.json when missing (the scene needs a sprite for them).
NEW_FIGURES = {1129: ('spell53_caption_1129', 53)}
# The frame's vertical double lines that can move away (the "moveable-vert" layer), drawn over the strip
# as a sprite of their own, so a vignette that opens out can take a line whole.
MOVEABLE_VERT = 1180
# The double ground line drawn across each stretch the sliding columns leave (the "gap-stoppers" layer): it stays where it
# is while a column slides down and stops the gap in the line (widen.gd). Saved as one picture, with the x range of each
# stretch, and kept out of the strip.
GAP_STOPPERS = 1187
# Layers the strip leaves out besides the figures, captions, pieces and splits (the scan's clipping layers
# are left out as well).
NOT_FRAME = {GAP_STOPPERS}
# The Survival ending's water (spell 63): the Field's strip, read only, cut to one band of its water lines
# (the rules above and below it and the wavy lines between), saved to godot/assets/survival/ending/.
FIELD_STRIP = ROOT / 'godot/assets/field/figures/strip.png'
ENDING_BAND = (2938, 160, 5338, 340)    # x0, y0, x1, y1 on that strip: inside the Field's long water register,
                                        # and wider than any window shows the scroll (2150 px at 3440 wide)
# The seated men's arms, turned about their joints in the game: (upper arm, forearm, hand or None).
# Each joint is where the two pieces overlap; the shoulder is the far end of the upper arm, and with no
# hand the tip is the far end of the forearm. Strip px, in level.json "rigs".
RIGS = {'spell52': ('spell52_arm', 'spell52_forearm', None),
        'spell53': ('spell53_arm', 'spell53_forearm', 'spell53_hand')}
# Whole looks for the walking avatar: a figure with the head cut from it put back on.
AVATARS = {'avatar_43': ('spell43_worshipper', 'spell43_head'),
           'avatar_48': ('spell48_walking_man', 'spell48_head'),
           'avatar_50': ('spell50_walking_man', 'spell50_head')}


def ink(layer, chunks):
    """The layer's ink as alpha (darkness times opacity), as the scene builder measures it."""
    return canvas_of(layer, SIZE[0], SIZE[1], chunks, False)


def save_ink(alpha, name):
    save_figure(alpha, OUT, name)


def bbox(alpha):
    box = Image.fromarray(alpha).getbbox()
    assert box
    return box


def joint(a, b):
    """The middle of where the ink of `a` and `b` (whole-strip alphas) meet."""
    def grow(x, r=2):
        m = np.pad(x > 8, r)
        out = np.zeros(x.shape, bool)
        for dy in range(2 * r + 1):
            for dx in range(2 * r + 1):
                out |= m[dy:dy + x.shape[0], dx:dx + x.shape[1]]
        return out
    ys, xs = np.nonzero(grow(a) & grow(b))
    assert len(xs), 'the two pieces do not meet'
    return [round(float(xs.mean()), 1), round(float(ys.mean()), 1)]


def far_end(a, p):
    """The ink pixel of `a` farthest from `p`."""
    ys, xs = np.nonzero(a > 8)
    i = int(np.argmax((xs - p[0]) ** 2 + (ys - p[1]) ** 2))
    return [float(xs[i]), float(ys[i])]


def frame(layers, chunks, level):
    """The strip is every layer that is not a figure, a caption, a piece or a split (nor in NOT_FRAME), less
    the moveable lines, which are saved as their own picture. Each column is cut from the two together,
    as the whole frame was drawn, so the avatar passes behind the lines too."""
    left_out = {v['source_layer'] for v in level['figures'].values()} | set(PIECES) | set(SPLITS) | NOT_FRAME
    strip = np.zeros(SIZE[::-1], np.uint8)
    lines = None
    for layer in layers:
        lid = int(layer['id'])
        if layer['type'] != '32bpp' or lid == 0 or lid in left_out or layer['clipping'] == 'true':
            continue
        raw = layer['parentId'] == '1001'     # the scan's backing is discarded, the scene supplies papyrus
        if raw and layer['visible'] == 'false':
            continue
        canvas = canvas_of(layer, SIZE[0], SIZE[1], chunks, raw)
        if lid == MOVEABLE_VERT:
            lines = canvas
        else:
            strip = np.maximum(strip, canvas)
    whole = np.maximum(strip, lines)
    for i, c in enumerate(level['columns']):
        save_ink(whole[c['y']:c['y'] + c['h'], c['x']:c['x'] + c['w']], f'column_{i}')
    save_ink(strip, 'strip')
    x0, y0, x1, y1 = bbox(lines)
    save_ink(lines[y0:y1, x0:x1], 'moveable_vert')
    level['moveable_vert'] = dict(x=x0, y=y0, w=x1 - x0, h=y1 - y0, source_layer=MOVEABLE_VERT)


def gap_stoppers(layer, chunks, level):
    """The gap-stoppers layer saved as one picture (`gap_stoppers.png`), listed in level.json with the x range of each
    separate stretch (strip x, as the SPLITS cut marks apart)."""
    alpha = canvas_of(layer, SIZE[0], SIZE[1], chunks, True)     # in the guides' folder: as the frame's other lines, at their own opacity
    x0, y0, x1, y1 = bbox(alpha)
    cols = np.nonzero((alpha > 8).any(0))[0]
    runs, start = [], cols[0]
    for a, b in zip(cols, cols[1:]):
        if b - a > SPLIT_GAP:
            runs.append([int(start), int(a) + 1])
            start = b
    runs.append([int(start), int(cols[-1]) + 1])
    save_ink(alpha[y0:y1, x0:x1], 'gap_stoppers')
    level['gap_stoppers'] = dict(x=x0, y=y0, w=x1 - x0, h=y1 - y0, runs=runs, source_layer=GAP_STOPPERS)


def main(keys, mdp_path=SOURCE, out=OUT):
    global SIZE, OUT
    OUT = out
    digest = hashlib.sha256(mdp_path.read_bytes()).hexdigest()
    mdp = Mdp(mdp_path)
    w, h, layers, chunks = mdp.w, mdp.h, mdp.layers, mdp.chunks
    SIZE = (w, h)
    level = json.loads((OUT / 'level.json').read_text())
    by_id = {int(l['id']): l for l in layers}
    figure_ids = {key: item['source_layer'] for key, item in level['figures'].items()}
    wanted = {key: e for key, e in ASSETS.items() if not keys or key in keys}
    pieces = level.setdefault('pieces', {})
    canvases = {}
    for key, rect in export_assets(mdp, wanted, OUT, canvases=canvases, log=lambda *_: None).items():
        pieces[key] = dict(**rect, figure=wanted[key]['figure'], source_layer=int(wanted[key]['layers'][0]))
    for lid, prefix in SPLITS.items():
        if keys and not any(k.startswith(prefix) for k in keys):
            continue
        alpha = ink(by_id[lid], chunks)
        cols = np.nonzero((alpha > 8).any(0))[0]
        runs, start = [], cols[0]
        for a, b in zip(cols, cols[1:]):
            if b - a > SPLIT_GAP:
                runs.append((start, a + 1))
                start = b
        runs.append((start, cols[-1] + 1))
        for n, (c0, c1) in enumerate(runs, 1):
            part = np.zeros_like(alpha)
            part[:, c0:c1] = alpha[:, c0:c1]
            x0, y0, x1, y1 = bbox(part)
            key = f'{prefix}{n}'
            save_ink(part[y0:y1, x0:x1], key)
            pieces[key] = dict(x=x0, y=y0, w=x1 - x0, h=y1 - y0, figure=None, source_layer=lid)
    for lid, (key, spell) in NEW_FIGURES.items():
        if keys and key not in keys:
            continue
        rect = export_asset(mdp, key, dict(layers=[str(lid)]), OUT)
        level['figures'][key] = dict(**rect, spell=spell, source_layer=lid)
    for name, parts in RIGS.items():
        if all(p is None or p in canvases for p in parts):
            arm, fore, hand = (None if p is None else canvases[p] for p in parts)
            elbow = joint(arm, fore)
            rig = dict(shoulder=far_end(arm, elbow), elbow=elbow)
            if hand is None:
                rig['tip'] = far_end(fore, elbow)
            else:
                rig['wrist'] = joint(fore, hand)
            level.setdefault('rigs', {})[name] = rig
    # the figures, cut again at the bounds the scene has them at
    # the figures the pieces were cut from, and any figure named itself
    named = {k for k in keys if k in level['figures']}
    for figure in sorted({e['figure'] for e in wanted.values() if e['figure']} | named):
        export_asset(mdp, figure, dict(layers=[str(figure_ids[figure])]), OUT, box=level['figures'][figure], strict=True)
    for name, (figure, head) in AVATARS.items():
        if figure in {e['figure'] for e in wanted.values()}:
            item = level['figures'][figure]
            # the figure's own bounds: he stands where he did
            export_asset(mdp, name, dict(layers=[str(figure_ids[figure]), ASSETS[head]['layers'][0]]), OUT, box=item)
            level.setdefault('avatars', {})[name] = dict(x=item['x'], y=item['y'], w=item['w'], h=item['h'])
    if not keys or 'ending_water_band' in keys:
        (OUT / 'ending').mkdir(exist_ok=True)
        Image.open(FIELD_STRIP).crop(ENDING_BAND).save(OUT / 'ending/water_band.png')
    if not keys or 'frame' in keys:
        frame(layers, chunks, level)
    if not keys or 'gap_stoppers' in keys:
        gap_stoppers(by_id[GAP_STOPPERS], chunks, level)
    level['sha256'] = digest
    (OUT / 'level.json').write_text(json.dumps(level, indent=1) + '\n')
    assert hashlib.sha256(mdp_path.read_bytes()).hexdigest() == digest
    print(f'Survival pieces: {len(wanted)} cut; MDP unchanged.')


if __name__ == '__main__':
    options, names = parse_args(sys.argv[1:])
    mdp_path, out, _ = level_paths('survival', SOURCE_FILE, options.get('into'), scene=False)
    if options.get('list'):
        print_listing(Mdp(mdp_path))
    else:
        main(set(names), mdp_path, out)
