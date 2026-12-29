#!/usr/bin/env python3
"""Gates 7.12 patch: bump 7.11 -> 7.12 / vc73 -> vc74, new menu line, CHANGELOG entry. Idempotent."""
import os

def sub(path, pairs):
    if not os.path.exists(path):
        print("MISSING FILE", path)
        return
    s = open(path, encoding="utf-8").read()
    orig = s
    for a, b in pairs:
        if a not in s:
            print("WARN not found in %s: %r" % (path, a[:70]))
        s = s.replace(a, b)
    if s != orig:
        open(path, "w", encoding="utf-8").write(s)
        print("patched", path)
    else:
        print("unchanged", path)

NEW_KEY = "GATES v7.12 - texture legibility pass: flagstone floors, dark bronze trim, dark steel, brown leather, plated boss armour."
OLD_KEY = "GATES v7.11 - richer textures with glowing runes and flare, distinct hunter, shadow and boss looks, full canon hunter roster."
OLD_AR = "GATES v7.11 - خامات أغنى مع رونات متوهجة وتفاصيل، ومظهر مميز لكل صياد وظل وزعيم، وقائمة صيادين كاملة من المانهوا."
NEW_AR = "GATES v7.12 - تحسين وضوح الخامات: أرضيات حجرية، حواف برونزية داكنة، فولاذ داكن، جلد بني، ودروع زعماء مصفّحة."

sub("project.godot", [('config/version="7.11"', 'config/version="7.12"')])
sub("export_presets.cfg", [
    ('version/name="7.11"', 'version/name="7.12"'),
    ('version/code=73', 'version/code=74'),
    ('application/file_version="7.11"', 'application/file_version="7.12"'),
    ('application/product_version="7.11"', 'application/product_version="7.12"'),
    ('file_description="Gates 7.11 desktop"', 'file_description="Gates 7.12 desktop"'),
])
sub("scripts/SaveData.gd", [('const VERSION := "7.11"', 'const VERSION := "7.12"')])
sub("scripts/UI.gd", [('"v7.11"', '"v7.12"'), (OLD_KEY, NEW_KEY)])
sub("scripts/Lang.gd", [('"%s": "%s",' % (OLD_KEY, OLD_AR), '"%s": "%s",' % (NEW_KEY, NEW_AR))])

CH = "CHANGELOG.md"
if os.path.exists(CH):
    s = open(CH, encoding="utf-8").read()
    if "## 7.12 (vc74)" not in s:
        entry = """## 7.12 (vc74) - TEXTURE LEGIBILITY PASS (Instinct's design read on 7.11) - 2026-12-29
- What changed (Instinct looked at all 28 512 albedos plus 2x2 tiling tests, 29 Dec 22:20 Cairo: tiling holds up, but several sets read as the wrong material at a glance; every point applied; original art, generated offline with Python/PIL):
  - gold_trim: read as mustard ribbon / hazard tape (highest chroma of the set, mean 131.6, dashed row on every band). Now dark antique bronze: two narrow raised rails per tile, a thin specular ridge only, sparse studs (5 per rail) - chroma 67.1, high-frequency energy 9.8 -> 1.3, mean luminance 145 -> 65.
  - weapon_steel: read as water / denim (mean luminance 174). Now dark oiled steel (113): base 0.40, one tight diagonal sheen band plus a faint halo, fine brushed grain, subtle fuller grooves.
  - weapon_steel_v2: the two crimson horizontal bands were a bug (an edge mask at v mod 0.5 drew two full-width stripes) - removed. Static cut: soft damascus plaits and a lighter scratch mask - high-frequency energy 10.0 -> 1.9.
  - leather_v2: had lost its colour (chroma 4.2; white dash rows read as a barcode). Now dark warm brown leather (chroma 41.1, beside leather v1's 49.6) with strap bands and 12 sparse individual steel studs, no dash rows. HF 11.3 -> 5.3.
  - leather (v1): the single yellow stitch column at u = 0.5 (repeated as a stripe) removed; grain and creases kept.
  - boss_armor: the crossed u +/- 0.5v seams made a gold diamond lattice (parquet). Replaced with overlapping horizontal plates: narrow dark seams, thin bronze lip, 12 rivets per tile, ember cracks and the emissive map kept. Chroma 26.7 -> 14.6.
  - stone_floor: brick coursing -> periodic Voronoi flagstones (irregular slabs 4x3, mortar joints, per-slab tint, cracks, wear, patchy moss). stone_floor_v2 and stone_floor_runes use the same slab base so the floor family matches.
  - Quality ladder checked in Models.gd apply_quality_tier: VERY LOW = no textures loaded (res 0), LOW = 512, MEDIUM = 1024, HIGH = 2048 - the 2048 maps are never loaded on the low tiers; package size (~126 MB) is a packaging matter, the ladder is runtime.
- Files touched: textures/ (9 sets reworked; 512/1024, plus 2048 on stone_floor and boss_armor), tools/gen_textures_712.py, tools/patch712.py, project.godot, export_presets.cfg, scripts/SaveData.gd, scripts/UI.gd, scripts/Lang.gd, CHANGELOG.md
- Build: PENDING

"""
        marker = "# Gates CHANGELOG\n\n"
        if s.startswith(marker):
            s = marker + entry + s[len(marker):]
        else:
            s = entry + s
        open(CH, "w", encoding="utf-8").write(s)
        print("changelog 7.12 inserted")
    else:
        print("changelog already has 7.12")
