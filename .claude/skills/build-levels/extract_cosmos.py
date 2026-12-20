"""Cut the figures of the night-journey level (Spells 17-21, pl. VII-XI) from the `dissected` folder.

Every layer in art/cosmos17-21.mdp's `dissected` folder (and its sub-folders) is one figure or
group cut out of the plates by hand. Each becomes a PNG of its own, cropped to its ink, and an
entry in figures.json with its ID, place on the canvas and plate. Authored descriptions
live separately in assets/cosmos/registry.json. The .mdp is only read.

The layer names in the .mdp are often wrong (a cow called "Ram shrine", a ba-bird called
"Walking woman", two baboons called "Baboon 1"), so the names here come from looking at each
figure: ASSETS below is keyed by our name and holds the layer's id in the .mdp, which stays put when a layer is
renamed or moved (the layer's own name is in the comment). A layer in `dissected` that is not in ASSETS is
reported and skipped: look at it, then add it.

Usage (the `general` conda environment; `--into DIR` writes to a copy of the level under DIR/godot):
    python .claude/skills/build-levels/extract_cosmos.py [--into DIR] [NAME...]
        (with names, only those figures are cut again and their entries replaced; the rest of
        figures.json is kept)
    python .claude/skills/build-levels/extract_cosmos.py --list
        the layers of the .mdp with their ids

Outputs (ink in INK colour on transparent, world units = .mdp canvas pixels):
    figures/<name>.png, figures.json
"""
import json
import sys
from pathlib import Path

import numpy as np
from scipy import ndimage as ndi

sys.path[0:0] = [str(Path(__file__).resolve().parent)]
from export_assets import Mdp, export_asset, level_paths, parse_args, print_listing  # noqa: E402

SOURCE = "cosmos17-21.mdp"
FOLDER = "dissected"
# The plate layers the figures were cut from (folder `plates`): a figure belongs to the plate
# its ink lies on.
PLATE_LAYERS = {"VII": "61", "VIII": "62", "IX": "63", "X": "64", "XI": "65"}
INK_DROP = 7   # alpha of 7 or less (after taking out the white the figures were lassoed with) is dropped

# Asset name -> its layer (by id; the layer's name in the comment). Authored descriptions live in assets/cosmos/registry.json.
ASSETS = {
    'isis_nephthys_kneeling': dict(layers=['130']),    # isis nepthys
    'nut_over_scarab': dict(layers=['129']),           # nut?
    'osiris_enthroned': dict(layers=['132']),          # Seated deity
    'offering_stand': dict(layers=['133']),            # stand
    'deceased_adoring': dict(layers=['134']),          # Adorant
    'anubis': dict(layers=['135']),                    # Jackal deity
    'chest_bearer': dict(layers=['114']),              # Offering bearer
    'isis_nephthys_standing_1': dict(layers=['115']),  # isis nepthys
    'baboons_praising_1': dict(layers=['117']),        # Baboon 1
    'atum_evening_boat': dict(layers=['119']),         # Solar boat
    'baboons_praising_2': dict(layers=['120']),        # Baboon
    'isis_nephthys_standing_2': dict(layers=['122']),  # isis nepthys
    'baboons_seated_x': dict(layers=['124']),          # baboons
    'khepri_boat': dict(layers=['96']),                # Solar boat
    'deceased_kneeling': dict(layers=['97']),          # Kneeling man
    'two_apes_isis_nephthys': dict(layers=['98']),     # baboons
    'falcon_on_standard': dict(layers=['100']),        # Falcon standard
    'great_cat_and_apep': dict(layers=['101']),        # cat serpent
    'ished_tree': dict(layers=['103']),                # Tree
    'small_seated_god': dict(layers=['104']),          # Recumbent deity
    'twin_souls': dict(layers=['105']),                # seated
    'two_bowls': dict(layers=['107']),                 # Offering symbols
    'horus_khenty_irty': dict(layers=['108']),         # figure2
    'spirit_with_emblem': dict(layers=['109']),        # figure1
    'duamutef': dict(layers=['110']),                  # canopic4
    'imsety': dict(layers=['111']),                    # canopic3
    'chest_with_head_of_ra': dict(layers=['112']),     # canopicchest
    'hapy': dict(layers=['113']),                      # canopic2
    'qebehsenuef': dict(layers=['83']),                # canopic1
    'mehet_weret': dict(layers=['84']),                # Ram shrine
    'offerer_before_cow': dict(layers=['85']),         # Adorant
    'wedjat_shrine': dict(layers=['86']),              # Eye shrine
    'thoth_baboon': dict(layers=['87']),               # Recumbent deity
    'rosetau_gate': dict(layers=['88']),               # Serpent shrine
    'heh_and_wadj_wer': dict(layers=['90']),           # Seated women
    'nephthys_kite': dict(layers=['92']),              # bird
    'mummy_on_bier': dict(layers=['93']),              # Funerary bier
    'isis_kite': dict(layers=['94']),                  # Falcon
    'benu': dict(layers=['95']),                       # Heron
    'lion_tomorrow': dict(layers=['74']),              # Lion left
    'lion_yesterday': dict(layers=['75']),             # Lion right
    'horizon': dict(layers=['73']),                    # Sun
    'sun_boat_with_crew': dict(layers=['76']),         # Solar boat
    'adorer_with_flowers': dict(layers=['77']),        # Offering man
    'adorer_before_boat': dict(layers=['78']),         # Adorant
    'ba': dict(layers=['79']),                         # Walking woman
    'falcon_on_perch': dict(layers=['80']),            # Falcon standard
    'senet_booth': dict(layers=['81']),                # Seated deity shrine
    'deceased_with_staff': dict(layers=['82']),        # standing man
    'inscriptions_vii': dict(layers=['67']),           # Inscriptions and remnants
    'inscriptions_viii': dict(layers=['68']),          # Inscriptions and remnants
    'inscriptions_ix': dict(layers=['69']),            # Inscriptions and remnants
}
FIGURES = {e["layers"][0]: name for name, e in ASSETS.items()}    # layer id -> asset name


def main(argv):
    options, only = parse_args(argv)
    mdp_path, level_dir, _ = level_paths("cosmos", SOURCE, options.get("into"), scene=False)
    mdp = Mdp(mdp_path, drop=INK_DROP)
    if options.get("list"):
        return print_listing(mdp)
    only = set(only)
    known = set(FIGURES.values())
    if only - known:
        sys.exit(f"unknown figures: {sorted(only - known)}")
    out = level_dir / "figures"
    out.mkdir(parents=True, exist_ok=True)

    def path(l):
        p = []
        while l["parentId"] != "-1":
            l = mdp.by_id[l["parentId"]]
            p.append(l["name"])
        return p[::-1]

    plates = {}
    for name, lid in PLATE_LAYERS.items():
        ink = mdp.ink(lid) > 0
        xs = np.nonzero(ink.any(0))[0]
        plates[name] = {"x": int(xs.min()), "w": int(xs.max() + 1 - xs.min()),
                        "ink": ndi.binary_dilation(ink, iterations=2)}

    level_path = level_dir / "figures.json"
    level = json.loads(level_path.read_text()) if only and level_path.exists() else {}
    figures = level.get("figures", {})
    canvases = {}
    for l in mdp.layers:
        p = path(l)
        if FOLDER not in p or l["type"] == "folder":
            continue
        if l["id"] not in FIGURES:
            print(f"not in ASSETS, skipped: id {l['id']} '{l['name']}' in {'/'.join(p)}")
            continue
        name = FIGURES[l["id"]]
        if only and name not in only:
            continue
        r = export_asset(mdp, name, ASSETS[name], out, canvases=canvases)
        x0, y0 = r["x"], r["y"]
        on = canvases.pop(name) > 0
        plate = max(plates, key=lambda n: int((plates[n]["ink"] & on).sum()))
        entry = {"x": x0, "y": y0, "w": r["w"], "h": r["h"], "plate": plate,
                 "layer": l["name"], "group": "/".join(p[p.index(FOLDER) + 1:]),
                 "id": name}
        figures[name] = entry
        print(f"{name:26s} {plate:5s} ({x0}, {y0}, {r['w']}, {r['h']})  <- '{l['name']}'")

    level = {"source": mdp_path.name, "folder": FOLDER, "width": mdp.w, "height": mdp.h,
             "plates": {n: {"x": p["x"], "w": p["w"]} for n, p in plates.items()},
             "figures": dict(sorted(figures.items(), key=lambda kv: kv[1]["x"]))}
    level_path.write_text(json.dumps(level, indent=1, ensure_ascii=False) + "\n")
    mdp.verify()


if __name__ == "__main__":
    main(sys.argv[1:])
