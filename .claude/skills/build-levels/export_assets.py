"""Shared export of .mdp layers to PNG assets, for Procession, Dangers, Survival, Cosmos and the Prologue.

An asset is one PNG made from one or more layers of an .mdp, named by the level's `extract_<level>.py`
in its ASSETS table:

    ASSETS = {
        'emb_e1': dict(layers=['98']),                  # wepwawet
        't01':    dict(layers=['73'], filled=True),     # t vertical
        'pair':   dict(layers=['12', '13']),            # one PNG from two layers, joined where they overlap
    }

`layers` are layer ids in the .mdp (strings; they stay put when a layer is renamed or moved), and the trailing
comment is the layer's name when the table was written, so the table reads without opening the .mdp. Several
layers become one PNG (a combined figure, such as a man and the canopy he hauls): their ink is the union, and
`filled=True` fills the outline of that union. `filled=False` writes the ink alone on transparent; `filled=True` also
lays a faint papyrus fill inside the outline, so pieces lying on each other read apart (Procession's loose offerings).
Where layers overlap, the union takes the strongest alpha at each pixel (`blend='max'`, the default); `blend='over'`
stacks them as the game draws separate sprites (each over the others), which is what a combined figure must look like
when it replaces the sprites it was made from. In the Procession and Dangers refresh a layer in a combined asset is not also written as a figure of its own.

Each extractor takes the same arguments:

    python .claude/skills/build-levels/extract_<level>.py [--into DIR] [NAME ...]    # only these assets
    python .claude/skills/build-levels/extract_<level>.py --list                      # the layers and their ids

`--into DIR` copies the level's assets and scene into DIR/godot first and writes there: the way to check a tool
without touching the repository. Every run only reads the .mdp and checks that it is unchanged at the end.

This module holds what the extractors share: reading the layers (`Mdp`), turning layers into one PNG
(`export_asset`, `export_assets`), the layer-per-sprite refresh of a level and its saved scene
(`refresh_level`), and the command line (`parse_args`, `level_paths`, `print_listing`).
"""
import hashlib
import io
import json
import re
import shutil
import struct
import sys
import zlib
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

ROOT = Path(__file__).resolve().parents[3]
TOOLS = ROOT / 'tools'
sys.path[0:0] = [str(TOOLS), str(TOOLS / 'mdp300')]
from mdp import decode_layer, read_mdp  # noqa: E402
from cutlib import INK, canvas_of, ink_rgba  # noqa: E402
from level_images import image_path  # noqa: E402

FILL = (231, 214, 174)               # papyrus: inside its outline a filled asset is ...
FILL_ALPHA = 0.5                     # ... this opaque, so pieces lying on each other read apart


def filled_rgba(alpha):
    """Ink over a faint papyrus fill of everything inside the piece's outline."""
    on = alpha > 60
    inside = ndi.binary_fill_holes(ndi.binary_closing(on, iterations=2)) & ~on
    a = alpha.astype(np.float32) / 255
    f = np.where(inside, FILL_ALPHA, 0.0) * (1 - a)
    total = a + f
    out = np.zeros(alpha.shape + (4,), np.float32)
    for c in range(3):
        out[..., c] = np.where(total > 0, (INK[c] * a + FILL[c] * f) / np.maximum(total, 1e-6), 0)
    out[..., 3] = total * 255
    return Image.fromarray(np.round(out).astype(np.uint8), "RGBA")


MASK_PAD = 2                         # the viewable picture's margin all round the ink (figure_mask.gd's padding in Dangers)


def masked_png(crop, box, fill, pad=MASK_PAD):
    """The bytes of a figure PNG that carries the layer's own mask (godot/addons/figure_textures reads it).

    The picture you see is the layer as drawn: grey and alpha, the white fill inside the outline opaque, `pad` px of
    margin round the ink (`box`: x, y, w, h of the ink on the canvas; `fill`: the layer's (grey, alpha) on the canvas,
    from `Mdp.fill`). The plain ink picture the game uses as the texture (`crop`, alpha only) rides along in a private
    `toOR` chunk, so every reader of the texture still sees exactly the ink it saw before."""
    grey, alpha = fill
    height, width = alpha.shape
    x0, y0, w, h = box['x'] - pad, box['y'] - pad, box['w'] + 2 * pad, box['h'] + 2 * pad
    g = np.full((h, w), 255, np.uint8)
    a = np.zeros((h, w), np.uint8)
    sx0, sy0, sx1, sy1 = max(x0, 0), max(y0, 0), min(x0 + w, width), min(y0 + h, height)
    g[sy0 - y0:sy1 - y0, sx0 - x0:sx1 - x0] = grey[sy0:sy1, sx0:sx1]
    a[sy0 - y0:sy1 - y0, sx0 - x0:sx1 - x0] = alpha[sy0:sy1, sx0:sx1]
    ring = np.ones((h, w), bool)
    ring[pad:h - pad, pad:w - pad] = False
    a[ring & (g < 200)] = 0                 # dark ink in the margin is not the figure's (a bit of the frame line)
    viewable = io.BytesIO()
    Image.fromarray(np.dstack([g, a]), 'LA').save(viewable, 'PNG', optimize=True)
    original = io.BytesIO()
    ink_rgba(np.where(crop > 8, crop, 0).astype(np.uint8)).save(original, 'PNG')      # (faint haze is no ink, as in `Mdp`)
    png, body = viewable.getvalue(), original.getvalue()
    cut = png.rindex(b'IEND') - 4
    chunk = struct.pack('>I', len(body)) + b'toOR' + body + struct.pack('>I', zlib.crc32(b'toOR' + body))
    return png[:cut] + chunk + png[cut:]


class Mdp:
    """An .mdp read once: its layers, their ids, and the ink of any of them (or several) on the full canvas."""

    def __init__(self, path, drop=8):
        """`drop`: ink of this alpha or less is faint haze and is taken as none (8, as every level but Cosmos)."""
        self.path = Path(path)
        self.drop = drop
        self.digest = hashlib.sha256(self.path.read_bytes()).hexdigest()
        self.w, self.h, self.layers, self.chunks, _ = read_mdp(self.path)
        self.by_id = {l['id']: l for l in self.layers}

    def find(self, ref):
        """The layer with id `ref`."""
        try:
            return self.by_id[str(ref)]
        except KeyError:
            raise SystemExit(f'{self.path.name}: no layer with id {ref} (python extract_<level>.py --list shows them)')

    def folder(self, layer):
        """The name of the folder a layer is directly in ('' at the top)."""
        return self.by_id.get(layer.get('parentId'), {}).get('name', '')

    def describe(self, layer):
        return f"{layer['id']} '{layer['name']}' ({self.folder(layer) or '-'})"

    def ink(self, ref, raw=False):
        """One layer's ink on the full canvas (uint8 alpha: darkness times opacity; `raw` keeps the layer's own alpha)."""
        return canvas_of(self.find(ref), self.w, self.h, self.chunks, raw, self.drop)

    def fill(self, ref):
        """One layer as drawn, on the full canvas: (grey, alpha), both uint8 (the mask of a figure drawn white inside)."""
        layer = self.find(ref)
        image = decode_layer(self.chunks[layer['bin']], int(layer['width']), int(layer['height']), '32bpp')[..., [2, 1, 0, 3]]
        grey = np.full((self.h, self.w), 255, np.uint8)
        alpha = np.zeros((self.h, self.w), np.uint8)
        ox, oy = int(layer['ofsx']), int(layer['ofsy'])
        x0, y0 = max(0, ox), max(0, oy)
        x1, y1 = min(self.w, ox + image.shape[1]), min(self.h, oy + image.shape[0])
        part = image[y0 - oy:y1 - oy, x0 - ox:x1 - ox]
        grey[y0:y1, x0:x1] = np.rint(part[..., :3].mean(2)).astype(np.uint8)
        alpha[y0:y1, x0:x1] = part[..., 3]
        return grey, alpha

    def composite(self, refs, raw=False, blend='max'):
        """The ink of several layers together: the strongest alpha at each pixel (`blend='max'`), or each layer
        drawn over the others (`blend='over'`)."""
        if blend == 'over':
            clear = np.ones((self.h, self.w), np.float64)
            for ref in refs:
                clear *= 1 - self.ink(ref, raw).astype(np.float64) / 255
            return np.round(255 * (1 - clear)).astype(np.uint8)
        canvas = np.zeros((self.h, self.w), np.uint8)
        for ref in refs:
            np.maximum(canvas, self.ink(ref, raw), out=canvas)
        return canvas

    def verify(self):
        assert hashlib.sha256(self.path.read_bytes()).hexdigest() == self.digest, 'Source MDP changed'


def rect(a, x=0, y=0):
    """The box (x, y, w, h) round the ink (alpha > 0) of `a`, offset by (x, y); None if there is none."""
    yy, xx = np.nonzero(a > 0)
    if not len(xx):
        return None
    return dict(x=int(xx.min()) + x, y=int(yy.min()) + y,
                w=int(xx.max() - xx.min() + 1), h=int(yy.max() - yy.min() + 1))


def union(a, b):
    x, y = min(a['x'], b['x']), min(a['y'], b['y'])
    return dict(x=x, y=y, w=max(a['x'] + a['w'], b['x'] + b['w']) - x,
                h=max(a['y'] + a['h'], b['y'] + b['h']) - y)


def stamp(dst, a, r):
    dst[r['y']:r['y'] + r['h'], r['x']:r['x'] + r['w']] = np.maximum(
        dst[r['y']:r['y'] + r['h'], r['x']:r['x'] + r['w']], a)


def write_sprite(out, name, a, r, old=None, filled=False, fill=None, pad=MASK_PAD):
    """Write `a` (the alpha of the ink, whose box on the canvas is `r`) as <out>/figures/<name>.png, cropped to its ink
    and, where `old` (the rect it had) is given, padded out to the union of the two, so a figure never shrinks under
    the scene's placement of it. `fill`, the layer's (grey, alpha) from `Mdp.fill`, writes it as a figure PNG that carries
    the layer's own mask (`masked_png`, with `pad` px of margin). Returns the rect of the picture."""
    tight = rect(a)
    if tight is None:
        raise ValueError(f'Empty sprite: {name}')
    a = a[tight['y']:tight['y'] + tight['h'], tight['x']:tight['x'] + tight['w']]
    r = dict(x=r['x'] + tight['x'], y=r['y'] + tight['y'], w=tight['w'], h=tight['h'])
    box = union(r, old) if old else r.copy()
    crop = np.zeros((box['h'], box['w']), np.uint8)
    x, y = r['x'] - box['x'], r['y'] - box['y']
    crop[y:y + r['h'], x:x + r['w']] = a
    if fill is not None:
        image_path(out, name).write_bytes(masked_png(crop, box, fill, pad))
    else:
        (filled_rgba(crop) if filled else ink_rgba(crop)).save(image_path(out, name))
    return box


def export_asset(mdp, name, entry, out, old=None, box=None, strict=False, canvases=None):
    """Write asset `name` (an ASSETS entry) as one PNG: its layers' ink together, cropped to the ink, filled or
    not as the entry says. `old` pads the picture out to a rect it had; `box` (x, y, w, h) crops to exactly that box
    instead (with `strict`, the ink must lie inside it); `canvases`, if given, keeps the whole-canvas ink by name.
    Returns the rect of the picture."""
    a = mdp.composite(entry['layers'], blend=entry.get('blend', 'max'))
    if 'clip_right' in entry:
        a[:, entry['clip_right']:] = 0           # ink to the right of this canvas column is a stray speck
    if canvases is not None:
        canvases[name] = a
    if box:
        x, y, w, h = (box[k] for k in 'xywh') if isinstance(box, dict) else box
        if strict:
            outside = a.copy()
            outside[y:y + h, x:x + w] = 0
            assert not outside.any(), f'{name} has ink outside its saved bounds'
        crop = a[y:y + h, x:x + w]
        (filled_rgba(crop) if entry.get('filled') else ink_rgba(crop)).save(image_path(out, name))
        return dict(x=x, y=y, w=w, h=h)
    r = rect(a)
    if r is None:
        raise ValueError(f'Empty sprite: {name}')
    fill = None
    if entry.get('masked'):         # drawn white inside in its own layer: the figure keeps that as its mask (`mask_pad`: its margin, MASK_PAD by default; 0 where the game lays the mask over the texture itself, as the carry shader does)
        assert len(entry['layers']) == 1, f'{name}: a masked asset is one layer'
        fill = mdp.fill(entry['layers'][0])
    return write_sprite(out, name, a[r['y']:r['y'] + r['h'], r['x']:r['x'] + r['w']], r, old, entry.get('filled', False), fill,
                        entry.get('mask_pad', MASK_PAD))


def export_assets(mdp, assets, out, names=None, olds=None, canvases=None, log=print):
    """Write every asset of `assets` (or only `names`) from `mdp` into `out`; {name: rect}. `olds`: {name: rect it had}."""
    names = list(assets) if not names else names
    unknown = [n for n in names if n not in assets]
    if unknown:
        raise SystemExit(f"not an asset of this level: {', '.join(unknown)}")
    rects = {}
    for name in names:
        entry = assets[name]
        rects[name] = export_asset(mdp, name, entry, out, (olds or {}).get(name), canvases=canvases)
        log(f"{name}: {', '.join(mdp.describe(mdp.find(r)) for r in entry['layers'])}"
            + (' (filled)' if entry.get('filled') else ''))
    return rects


# --- the command line the extractors share -------------------------------------------------------------------

def parse_args(argv, modes=()):
    """(options, names): `--into DIR`, `--list`, and any of `modes` (flags such as `--water`) are options; the rest are names."""
    options, names, it = {}, [], iter(argv)
    for arg in it:
        if arg == '--into':
            options['into'] = next(it, None) or sys.exit('--into needs a directory')
        elif arg == '--list' or arg in modes:
            options[arg.lstrip('-')] = True
        elif arg.startswith('--'):
            sys.exit(f'unknown option {arg}')
        else:
            names.append(arg)
    return options, names


def level_paths(level, source, into=None, scene=True):
    """(the .mdp, the level's assets folder, its scene): in the repository, or with `into`, in a copy of the level
    made under DIR/godot (copied once; an existing copy is kept)."""
    base = Path(into) / 'godot' if into else ROOT / 'godot'
    out, scene_path = base / 'assets' / level, base / 'scenes' / f'{level}.tscn'
    if into:
        if not out.exists():
            shutil.copytree(ROOT / 'godot/assets' / level, out)
        if scene and not scene_path.exists():
            scene_path.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy(ROOT / 'godot/scenes' / f'{level}.tscn', scene_path)
    return ROOT / 'art' / source, out, scene_path


def print_listing(mdp):
    """Every pixel layer: id, name, folder, size and whether it is shown (for filling in an ASSETS table)."""
    for l in mdp.layers:
        if l['type'] == 'folder':
            continue
        print(f"{l['id']:>6}  {l['name']:<32} {mdp.folder(l) or '-':<24} {l['width']}x{l['height']} at ({l['ofsx']}, {l['ofsy']})"
              f"  {'shown' if l.get('visible') == 'true' else 'hidden'}")


# --- the refresh of a level cut layer by layer (Procession, Dangers) -----------------------------------------

def new_asset(layer_name, lid, taken):
    """The asset of a layer the saved level has not seen: its name as a file name (the layer id too, if that is taken)."""
    stem = re.sub(r'[^a-z0-9]+', '_', layer_name.lower()).strip('_') or 'layer'
    asset = f'figures/{stem}.png'
    return asset if asset not in taken else f'figures/{stem}_{lid}.png'


def property_set(block, name, value):
    pattern = rf'^{re.escape(name)} = .*?$'
    line = f'{name} = {value}'
    if re.search(pattern, block, re.M):
        return re.sub(pattern, lambda _: line, block, flags=re.M)
    return block.rstrip() + '\n' + line + '\n\n'


def refresh_scene(scene, level, entries, changes, scene_hook=None, boxed=False, statics=True):
    """Bring the saved scene in step with a refresh: sprites whose picture grew keep their place (offset moved by the
    growth); `scene_hook(text, changes)` does what is the level's own; then, unless `statics` is off, the static
    layers' group (Figures) is written afresh. `boxed`: a scene with hand-edited Hitboxes keeps its nodes as they
    are (only the pictures change)."""
    text = scene.read_text()
    resources = dict(re.findall(r'\[ext_resource[^\n]*path="res://assets/' + level + r'/figures/([^"/]+)\.png"[^\n]*id="([^"]+)"', text))
    # Keep existing scene transforms and pivots; compensate only for expanded crops.
    for name, (old, new) in changes.items():
        if all(old[k] == new[k] for k in ('x', 'y', 'w', 'h')) or name not in resources:
            continue
        resource = resources[name]

        def adjust(match):
            block = match.group()
            if f'texture = ExtResource("{resource}")' not in block:
                return block
            centered = 'centered = false' not in block
            found = re.search(r'^offset = Vector2\(([^,]+), ([^)]+)\)', block, re.M)
            x, y = map(float, found.groups()) if found else (0.0, 0.0)
            x += new['x'] - old['x'] + ((new['w'] - old['w']) / 2 if centered else 0)
            y += new['y'] - old['y'] + ((new['h'] - old['h']) / 2 if centered else 0)
            return property_set(block, 'offset', f'Vector2({x:g}, {y:g})')
        text = re.sub(r'\[node [^\n]*\]\n.*?(?=\[node |\Z)', adjust, text, flags=re.S)
    if scene_hook:
        text = scene_hook(text, changes)
    if not statics:
        scene.write_text(text)
        return
    inspection_ids = {}
    for block in re.findall(r'\[node [^\n]*\]\n.*?(?=\[node |\Z)', text, re.S):
        source = re.search(r'metadata/source_layer_id = "([^"]+)"', block)
        registry = re.search(r'metadata/registry_id = "([^"]+)"', block)
        if source and registry:
            inspection_ids[source[1]] = registry[1]
    # Replace only this exporter's static layer group, making repeated exports safe.
    if boxed and '[node name="Hitboxes"' in text:
        # The hand-edited boxes (under Hitboxes) were drawn for these sprites; update their images without rebuilding nodes.
        scene.write_text(text)
        return
    text = re.sub(r'\[ext_resource[^\n]*id="layer_[^"]+"\]\n', '', text)
    text = re.sub(r'\[node name="Figures"[^\n]*\]\n.*?(?=\[node [^\n]*parent="\."|\Z)', '', text, flags=re.S)
    ext, nodes = [], ['[node name="Figures" type="Node2D" parent="."]\n']
    for e in entries:
        if not e['static']:
            continue
        rid, r = f"layer_{e['layer_id']}", e['rect']
        ext.append(f'[ext_resource type="Texture2D" path="res://assets/{level}/{e["asset"]}" id="{rid}"]\n')
        # the node is named by its registry ID; a layer without one by its layer name (no layer number)
        name = inspection_ids.get(e['layer_id']) or re.sub(r'[^A-Za-z0-9_]+', '_', e['name']).strip('_')
        nodes.append(f'[node name="{name}" type="Sprite2D" parent="Figures"]\n'
                     f'position = Vector2({r["x"]}, {r["y"]})\ntexture = ExtResource("{rid}")\n'
                     f'centered = false\nmetadata/source_layer_id = "{e["layer_id"]}"\n' + (f'metadata/registry_id = "{inspection_ids[e["layer_id"]]}"\n' if e["layer_id"] in inspection_ids else ""))
    index = text.index('[sub_resource')
    text = text[:index] + ''.join(ext) + '\n' + text[index:]
    index = text.index('[node name="Pieces"')
    text = text[:index] + '\n'.join(nodes) + '\n' + text[index:]
    scene.write_text(text)


def refresh_level(level, source, assets, mdp_path, out, scene, names=None, skip=(), scene_hook=None,
                  after=None, boxed=False, illustration=False):
    """Refresh a level from its current MDP layers: every non-background, non-clipping artwork layer is exported.

    `assets` names the layers the game uses; any other artwork layer becomes a static scene sprite named from its
    layer name. `skip`: layer ids not exported (the scene has its own cuts of them, or draws them live). An asset
    of several layers is a combined figure: its layers are written only as that one picture. Existing gameplay images keep their
    canvas rectangles (a sprite is padded out to the union of the old and new rect, so hand-placed pivots and puzzle
    geometry survive), the manifest `layers.json` records the layer ids and rects, and the scene's sprites move
    with their pictures. With `names`, only those assets are written again (their pictures, rects and scene
    offsets); the strip, the static layers and the rest of the manifest are left as they are. No MDP writes."""
    mdp = Mdp(mdp_path)
    data = json.loads((out / 'level.json').read_text())
    layers_path = out / 'layers.json'
    manifest = json.loads(layers_path.read_text())
    figure_assets = {e['layer_id']: e['asset'] for e in manifest['layers']}
    taken = set(figure_assets.values())     # asset names in use; a layer new to the drawing gets a free one
    old_sprites = {k: v.copy() for k, v in data['sprites'].items()}
    by_layer = {e['layers'][0]: n for n, e in assets.items() if len(e['layers']) == 1}
    combined = {n: e for n, e in assets.items() if len(e['layers']) > 1}
    merged = {lid for e in combined.values() for lid in e['layers']}    # written only inside their combined figure
    only = set(names or ())
    unknown = only - set(assets)
    if unknown:
        raise SystemExit(f"not an asset of this level: {', '.join(sorted(unknown))}")
    background = np.zeros((mdp.h, mdp.w), np.uint8)
    artwork = np.zeros_like(background)
    entries, changes = [], {}
    (out / 'figures').mkdir(exist_ok=True)
    for layer in mdp.layers:
        if layer['type'] != '32bpp' or layer['bin'] not in mdp.chunks:
            continue
        parent = mdp.folder(layer)
        if layer['name'] == 'bg' or layer.get('clipping') == 'true':
            continue
        lid = layer['id']
        if lid in skip or lid in merged:
            continue
        name = by_layer.get(lid)
        if only and name not in only:
            continue
        is_guide = parent == 'guidelines'
        # The clipping layers recolor the guides black in the drawing: a guide's ink is its own alpha.
        alpha = mdp.ink(lid, raw=is_guide)
        r = rect(alpha)
        if not r:
            continue
        a = alpha[r['y']:r['y'] + r['h'], r['x']:r['x'] + r['w']].copy()
        del alpha
        is_background = parent in ('guidelines', 'text_below', 'captions') or layer['name'] in ('toptext', 'croctexts')
        if is_background:
            if layer.get('visible') == 'true' and not only:
                stamp(background, a, r)
            continue
        asset = f'figures/{name}.png' if name else figure_assets.get(lid) or new_asset(layer['name'], lid, taken)
        taken.add(asset)
        static = name is None
        if name:
            old = old_sprites.get(name) or data.get('table', {}).get('pieces', {}).get(name)
            # Sheet bearers are exported too; their hand-edited animation sheets are left as they are.
            box = write_sprite(out, name, a, r, old, filled=assets[name].get('filled', False))
            if name in old_sprites:
                data['sprites'][name] = box
            if old:
                changes[name] = (old, box)
        else:
            box = write_sprite(out / 'figures', Path(asset).stem, a, r)
        entries.append(dict(layer_id=lid, name=layer['name'], folder=parent, asset=asset, rect=box, static=static))
        if static:
            stamp(artwork, a, r)
    for name, entry in combined.items():
        if only and name not in only:
            continue
        old = old_sprites.get(name) or data.get('table', {}).get('pieces', {}).get(name)
        canvases = {}
        box = export_asset(mdp, name, entry, out, old, canvases=canvases)
        if not only:
            np.maximum(artwork, canvases[name], out=artwork)    # its layers were static figures: the flat reference keeps them
        if name in old_sprites:
            data['sprites'][name] = box
        if old:
            changes[name] = (old, box)
        entries.append(dict(layer_id='+'.join(entry['layers']), name=name, folder=mdp.folder(mdp.find(entry['layers'][0])),
                            asset=f'figures/{name}.png', rect=box, static=False))
    if only:
        by_id = {e['layer_id']: e for e in entries}
        gone = set(skip) | {lid for n, e in combined.items() if n in only for lid in e['layers']}
        manifest['layers'] = [e for e in manifest['layers'] if e['layer_id'] not in gone]
        for e in manifest['layers']:
            if e['layer_id'] in by_id:
                e['rect'] = by_id[e['layer_id']]['rect']
        have = {e['layer_id'] for e in manifest['layers']}
        manifest['layers'] += [e for lid, e in by_id.items() if lid not in have]
        layers_path.write_text(json.dumps(manifest, indent=1) + '\n')
        (out / 'level.json').write_text(json.dumps(data, indent=1) + '\n')
        if after:
            after(data, out)
        refresh_scene(scene, level, manifest['layers'], changes, scene_hook, boxed, statics=False)
        mdp.verify()
        print(f'{level}: exported {len(entries)} layers', flush=True)
        return
    if illustration:
        # Journal/region glows still use a flat reference of the static figures.
        ink_rgba(np.maximum(background, artwork)).save(image_path(out, 'illustration'))
    # bundle41 (the union of spell 41's hand-separated bands and stalks) was made once and is left as it is.
    ink_rgba(background).save(image_path(out, 'strip'))
    layers_path.write_text(json.dumps(dict(source=f'art/{source}', sha256=mdp.digest,
        width=mdp.w, height=mdp.h, layers=entries), indent=1) + '\n')
    (out / 'level.json').write_text(json.dumps(data, indent=1) + '\n')
    if after:
        after(data, out)
    refresh_scene(scene, level, entries, changes, scene_hook, boxed)
    mdp.verify()
    print(f'{level}: exported {len(entries)} layers, {sum(e["static"] for e in entries)} new static scene sprites', flush=True)
