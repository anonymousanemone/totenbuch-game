"""Masks for the Dangers animation sheets: a picture to edit by hand, and the game's filled sheets made from it.

The animation sheets (godot/assets/dangers/animation/) are never made again by this tool, and the line in them
never changes. Only `sheet` writes one, and only as a figure PNG (spearers.png carries its own original ink). A figure drawn opaque needs a mask: the part inside its outline that is papyrus, not paper behind.
`figure_mask.gd` works one out while the game runs (and spell 33's bearer ships it as spear33_filled.png). Here the
mask is drawn once, by hand, where the flood fill gets it wrong.

    propose  [--out DIR] [NAME ...]   one picture per used sheet, at the sheet's own size, cell for cell:
                                      BLACK = the line, WHITE = the mask, BLUE = outside it (not part of the figure).
                                      Written to mockups/sheet-masks/ unless --out says otherwise.
                                      The mask is what figure_mask.gd makes of each cell now: edit that.
    build    --out DIR [--from DIR] [NAME ...]   the game's filled sheets from the pictures (--from, default
                                      mockups/sheet-masks): R = ink, G = inside, 2 px of room round every cell,
                                      the format of spear33_filled.png (what figure_mask.gd's create_texture makes).
                                      spearers.png comes out as one <bearer>_filled.png per bearer (FILLED in
                                      lunging_snake.gd), the other sheets as <sheet>_filled.png in the sheet's grid.
    sheet    --out DIR [--from DIR] NAME   the game's ONE-FILE sheet from the picture (spearers): a figure PNG,
                                      the sheet as you would see it (white mask, black line, nothing outside),
                                      with the sheet's own ink inside it (godot/addons/figure_textures reads it),
                                      2 px of room round the whole sheet. The game reads the ink as the sheet and cuts
                                      each pose's mask out of it (lunging_snake.gd bearer_dress): no per-bearer files.
    check                             proposes into a scratch folder, builds from that, and compares with the filled
                                      sheets the game ships (spear33_filled.png): they must match exactly.

How to edit a picture (any paint program; keep the picture's size and the cells where they are):
  * paint WHITE to put pixels in the mask, paint BLUE to take them out (the line is never taken from the picture: its
    ink is always the sheet's own, so it cannot change, and a line pixel is always in the mask, as in the game);
  * anything lighter than the middle of white and blue counts as white, anything darker as blue;
  * the second half of a sheet's columns (the spear drawn alone, `pole`) is shown without a mask and left as it is.

Everything is run only on request and never on `art/` (AGENTS.md). Use the `general` conda environment:
    python .claude/skills/make-artwork/sheet_masks.py propose
    python .claude/skills/make-artwork/sheet_masks.py build --out godot/assets/dangers/animation spear33
"""
import io
import json
import re
import struct
import sys
import tempfile
import zlib
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

ROOT = Path(__file__).resolve().parents[3]
ANIMATION = ROOT / 'godot/assets/dangers/animation'
MOCKUPS = ROOT / 'mockups/sheet-masks'
PAD = 2                       # room round a cell in the filled sheet (figure_mask.gd's padding in Dangers)
BLUE = (120, 170, 220)        # outside the figure
WHITE = (255, 255, 255)       # the mask
BLACK = (0, 0, 0)             # the line
HALF = (BLUE[0] + WHITE[0]) // 2

# The sheets the game loads (godot/scripts/dangers: dangers.gd SHEET_TEX, apep.gd, creeping_snake.gd, sheaf.gd):
# file, cell (w, h) and how many of each row's columns are the figure (the rest is the spear drawn alone).
SHEETS = {
    'spearers': dict(cell=(336, 415), figure=8),
    'spear35_strike': dict(cell=(336, 415), figure=9),
    'snake35_turn_over': dict(cell=(379, 98), figure=9),
    'spear41_lean': dict(cell=(336, 415), figure=8),
    'spear41_lean_steps': dict(cell=(336, 415), figure=9),
    'apep_strike': dict(cell=(200, 53), figure=11),
    'apep_strike_body': dict(cell=(493, 41), figure=1),
}


def plain_png(path):
    """The sheet's own ink picture, as PNG bytes: the file itself or, once it is a figure PNG, the `toOR` chunk."""
    data = Path(path).read_bytes()
    pos = 8
    while pos + 12 <= len(data):
        size, kind = struct.unpack('>I4s', data[pos:pos + 8])
        if kind == b'toOR':
            return data[pos + 8:pos + 8 + size]
        pos += 12 + size
    return data


def ink_of(path):
    """The sheet's ink: alpha as the game reads it (`int(a * 255.0)` of a 32-bit float, as figure_mask.gd does)."""
    a = np.array(Image.open(io.BytesIO(plain_png(path))).convert('RGBA'))[..., 3]
    return np.floor((a.astype(np.float32) / np.float32(255)).astype(np.float64) * 255.0).astype(np.int32)


def inside_of(ink, pad=PAD):
    """Where a cell's ink encloses a figure (figure_mask.gd create_texture, step for step): `ink` is the cell's
    alpha (h, w); the result is the same size, True where G is 1."""
    h, w = ink.shape
    r = max(2, round(h / 120))
    padded = np.zeros((h + 2 * pad, w + 2 * pad), np.int32)
    padded[pad:pad + h, pad:pad + w] = ink
    outline = ndi.binary_dilation(padded > 64, structure=np.ones((2 * r + 1, 2 * r + 1)), border_value=0)
    labels, _ = ndi.label(~outline)
    edge = set(labels[0]) | set(labels[-1]) | set(labels[:, 0]) | set(labels[:, -1])
    edge.discard(0)
    interior = ~np.isin(labels, list(edge))
    interior = ndi.binary_erosion(interior, structure=np.ones((2 * r + 1, 2 * r + 1)), border_value=1)
    return (interior | (padded > 64))[pad:pad + h, pad:pad + w]


def cells(name, size):
    """(column, row, x, y) of every cell of sheet `name`."""
    cw, ch = SHEETS[name]['cell']
    assert size[0] % cw == 0 and size[1] % ch == 0, f'{name}: {size} is not a grid of {cw}x{ch} cells'
    return [(c, r, c * cw, r * ch) for r in range(size[1] // ch) for c in range(size[0] // cw)]


def masked(name, c):
    return c < SHEETS[name]['figure']


def picture(name):
    """The picture to edit for sheet `name`: line black, mask white, outside blue."""
    ink = ink_of(ANIMATION / f'{name}.png')
    h, w = ink.shape
    cw, ch = SHEETS[name]['cell']
    mask = np.zeros((h, w), bool)
    for c, _, x, y in cells(name, (w, h)):
        if masked(name, c):
            mask[y:y + ch, x:x + cw] = inside_of(ink[y:y + ch, x:x + cw])
    out = np.zeros((h, w, 3), np.float64)
    out[:] = BLUE
    out[mask] = WHITE
    a = (ink / 255.0)[..., None]
    out = out * (1 - a) + np.array(BLACK) * a
    return Image.fromarray(np.rint(out).astype(np.uint8))


def read_mask(name, path):
    """The mask drawn in picture `path` of sheet `name` (True = in the mask), and how many pixels are dark where the
    sheet has no ink (a line drawn into the picture: it is not taken)."""
    ink = ink_of(ANIMATION / f'{name}.png')
    drawn = np.array(Image.open(path).convert('RGB')).astype(np.int32)
    if drawn.shape[:2] != ink.shape:
        raise SystemExit(f'{path.name}: it is {drawn.shape[1]}x{drawn.shape[0]}, the sheet is {ink.shape[1]}x{ink.shape[0]}: keep the size')
    mask = (drawn[..., 0] > HALF) | (ink > 64)
    stray = int(((drawn.sum(-1) < 150) & (ink <= 64)).sum())
    return mask, stray


def filled_cell(ink, mask):
    """One padded cell of the filled sheet: R = ink, G = inside (figure_mask.gd's texture), as an (h+2p, w+2p, 4) array."""
    h, w = ink.shape
    out = np.zeros((h + 2 * PAD, w + 2 * PAD, 4), np.uint8)
    out[PAD:PAD + h, PAD:PAD + w, 0] = ink
    out[PAD:PAD + h, PAD:PAD + w, 1] = np.where(mask, 255, 0)
    out[..., 3] = 255
    return out


def build(name, source, out, only=()):
    """Write the filled sheets of `name` from the picture `source` into `out`; the files written."""
    ink = ink_of(ANIMATION / f'{name}.png')
    mask, stray = read_mask(name, source)
    if stray:
        print(f'{name}: {stray} dark pixels in the picture where the sheet has no line; the line comes from the sheet, they are ignored')
    cw, ch = SHEETS[name]['cell']
    figure = SHEETS[name]['figure']
    rows = ink.shape[0] // ch
    names = {}
    if name == 'spearers':
        sheet = json.loads((ANIMATION / 'spearers.json').read_text())
        names = {b['row']: f'{bearer}_filled' for bearer, b in sheet['bearers'].items()}
    written = []
    for r in range(rows):
        stem = names.get(r, f'{name}_filled')
        if name == 'spearers' and only and stem.removesuffix('_filled') not in only:
            continue
        # a sheet of several bearers is one file each; any other sheet is one file, its rows stacked
        row_set = [r] if name == 'spearers' else range(rows)
        if name != 'spearers' and r > 0:
            break
        image = np.zeros((len(row_set) * (ch + 2 * PAD), figure * (cw + 2 * PAD), 4), np.uint8)
        for k, rr in enumerate(row_set):
            for c in range(figure):
                x, y = c * cw, rr * ch
                image[k * (ch + 2 * PAD):(k + 1) * (ch + 2 * PAD), c * (cw + 2 * PAD):(c + 1) * (cw + 2 * PAD)] = \
                    filled_cell(ink[y:y + ch, x:x + cw], mask[y:y + ch, x:x + cw])
        target = Path(out) / f'{stem}.png'
        Image.fromarray(image).save(target)
        written.append(target)
    return written


def figure_sheet(name, source, out):
    """Write sheet `name` as a figure PNG into `out` (the file the game loads) from the picture `source`.

    What you see: grey and alpha, the mask white and opaque, the line black, nothing outside, 2 px of room round the
    whole sheet. What the importer reads back: R = ink, G = inside (the mask), and the sheet's own ink, byte for byte,
    from the toOR chunk (the file as it was before, which is also what this tool finds there next time)."""
    original = plain_png(ANIMATION / f'{name}.png')
    ink = ink_of(ANIMATION / f'{name}.png')
    mask, stray = read_mask(name, source)
    if stray:
        print(f'{name}: {stray} dark pixels in the picture where the sheet has no line; the line comes from the sheet, they are ignored')
    h, w = ink.shape
    ink_p = np.zeros((h + 2 * PAD, w + 2 * PAD), np.int32)
    mask_p = np.zeros((h + 2 * PAD, w + 2 * PAD), bool)
    ink_p[PAD:-PAD, PAD:-PAD] = ink
    mask_p[PAD:-PAD, PAD:-PAD] = mask
    grey = np.where(mask_p, 255 - ink_p, 0).astype(np.uint8)       # the importer: R = (255 - grey) * alpha / 255
    alpha = np.where(mask_p, 255, ink_p).astype(np.uint8)          #               G = 255 where alpha is 255
    buf = io.BytesIO()
    Image.fromarray(np.dstack([grey, alpha]), 'LA').save(buf, 'PNG', optimize=True)
    png = buf.getvalue()
    cut = png.rindex(b'IEND') - 4
    chunk = struct.pack('>I', len(original)) + b'toOR' + original + struct.pack('>I', zlib.crc32(b'toOR' + original))
    target = Path(out) / f'{name}.png'
    target.write_bytes(png[:cut] + chunk + png[cut:])
    return target


def propose(out, only):
    Path(out).mkdir(parents=True, exist_ok=True)
    for name in only or SHEETS:
        picture(name).save(Path(out) / f'{name}.png')
        print(f'{name}: {Path(out) / (name + ".png")}')


def check():
    """The proposals, built back, are what figure_mask.gd makes: the shipped filled sheets must come out the same."""
    with tempfile.TemporaryDirectory() as scratch:
        pics, out = Path(scratch) / 'pictures', Path(scratch) / 'filled'
        out.mkdir()
        propose(pics, ['spearers'])
        files = build('spearers', pics / 'spearers.png', out)
        bad = 0
        for f in files:
            shipped = ANIMATION / f.name
            if not shipped.exists():
                continue
            a, b = np.array(Image.open(f).convert('RGBA')), np.array(Image.open(shipped).convert('RGBA'))
            same = a.shape == b.shape and (a[..., :2] == b[..., :2]).all()
            print(f'{f.name}: {"matches the shipped sheet" if same else "DIFFERS from the shipped sheet"}')
            bad += not same
        if bad:
            raise SystemExit(1)


def main(argv):
    if not argv or argv[0] not in ('propose', 'build', 'check', 'sheet'):
        raise SystemExit(__doc__)
    command, args = argv[0], argv[1:]
    options, names = {}, []
    it = iter(args)
    for a in it:
        if a in ('--out', '--from'):
            options[a] = next(it, None) or sys.exit(f'{a} needs a folder')
        else:
            names.append(a)
    if command == 'check':
        return check()
    if command == 'sheet':
        if '--out' not in options or names != ['spearers']:
            raise SystemExit('sheet needs --out DIR and the sheet name (spearers)')
        print('wrote', figure_sheet('spearers', Path(options.get('--from', MOCKUPS)) / 'spearers.png', options['--out']))
        return
    if command == 'propose':
        unknown = [n for n in names if n not in SHEETS]
        if unknown:
            raise SystemExit(f'not a sheet: {", ".join(unknown)} (one of {", ".join(SHEETS)})')
        return propose(options.get('--out', MOCKUPS), names)
    if '--out' not in options:
        raise SystemExit('build needs --out DIR (godot/assets/dangers/animation to put them in the game)')
    source = Path(options.get('--from', MOCKUPS))
    sheets = [n for n in SHEETS if (source / f'{n}.png').exists()]
    bearers = [x for x in names if re.fullmatch(r'spear\d\d', x)]      # a bearer's name picks spearers.png
    chosen = [n for n in sheets if not names or n in names or (n == 'spearers' and bearers)]
    for n in chosen:
        for f in build(n, source / f'{n}.png', options['--out'], bearers):
            print('wrote', f)


if __name__ == '__main__':
    main(sys.argv[1:])
