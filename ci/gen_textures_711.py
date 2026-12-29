#!/usr/bin/env python3
"""Gates 7.11 texture pass 2 generator.

Richer, higher-detail seamless tiling sets (albedo RGBA where A = roughness, normal RGB,
optional emissive RGB), plus second variants and new character sets. All original, offline.
"""
import os, sys, math
import numpy as np
from PIL import Image

OUT = sys.argv[1] if len(sys.argv) > 1 else "/tmp/tex711"

def save(name, arr):
    a = np.clip(arr, 0.0, 1.0)
    a = (a * 255.0 + 0.5).astype(np.uint8)
    im = Image.fromarray(a, "RGBA" if a.shape[2] == 4 else "RGB")
    p = os.path.join(OUT, name)
    im.save(p, optimize=True)
    return os.path.getsize(p)

def periodic(res, seed, freq, falloff=2.0):
    rng = np.random.default_rng(seed)
    n = rng.standard_normal((res, res)).astype(np.float32)
    F = np.fft.rfft2(n)
    ky = (np.fft.fftfreq(res) * res)[:, None]
    kx = (np.fft.rfftfreq(res) * res)[None, :]
    k = np.sqrt(kx * kx + ky * ky)
    f = 1.0 / np.power(1.0 + (k / max(freq, 0.01)) ** falloff, 2.0)
    f[0, 0] = 0.0
    out = np.fft.irfft2(F * f, s=(res, res)).astype(np.float32)
    out -= out.mean()
    out /= (out.std() + 1e-6)
    return out

def fbm(res, seed, base_freq=4.0, octaves=5, gain=0.52, falloff=2.0):
    out = np.zeros((res, res), np.float32)
    amp = 1.0
    tot = 0.0
    for i in range(octaves):
        out += amp * periodic(res, seed + i * 101, base_freq * (2.0 ** i), falloff)
        tot += amp
        amp *= gain
    out /= tot
    out -= out.mean()
    out /= (out.std() + 1e-6)
    return out

def n01(x):
    return np.clip(0.5 + x * 0.26, 0.0, 1.0)

def grid(res):
    y, x = np.mgrid[0:res, 0:res].astype(np.float32)
    return x / res, y / res

def normal_map(height, strength=6.0):
    gx = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) * 0.5 * strength
    gy = (np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)) * 0.5 * strength
    nx = -gx
    ny = gy
    nz = np.ones_like(height)
    ln = np.sqrt(nx * nx + ny * ny + nz * nz) + 1e-6
    n = np.stack([nx / ln, ny / ln, nz / ln], axis=2)
    return n * 0.5 + 0.5

def col3(r, g, b, shape):
    return np.stack([np.broadcast_to(np.asarray(r, np.float32), shape),
                     np.broadcast_to(np.asarray(g, np.float32), shape),
                     np.broadcast_to(np.asarray(b, np.float32), shape)], axis=2)

def mix(a, b, m):
    return a * (1.0 - m) + b * m

def tint(r, g, b, col, m):
    return (mix(r, np.asarray(col[0], np.float32), m),
            mix(g, np.asarray(col[1], np.float32), m),
            mix(b, np.asarray(col[2], np.float32), m))

def tile_bricks(res, u, v, rows, cols, mortar_w, offset_rows=True):
    yy = v * rows
    row = np.floor(yy)
    fy = yy - row
    xx = u * cols + (np.where(np.mod(row, 2) == 1, 0.5, 0.0) if offset_rows else 0.0)
    brick = np.floor(xx)
    fx = xx - brick
    ex = np.minimum(fx, 1.0 - fx) / cols
    ey = np.minimum(fy, 1.0 - fy) / rows
    edge = np.minimum(ex, ey)
    mortar = (edge < mortar_w * 0.5).astype(np.float32)
    mort = np.clip(1.0 - (edge / max(mortar_w * 0.5, 1e-4)), 0.0, 1.0)
    mort = mort * mort * (3.0 - 2.0 * mort)
    bid = np.mod(brick * 7.13 + row * 13.71, 1.0)
    return mort, bid, edge

def crack_mask(res, seed, width=0.004, freq=3.0):
    n = fbm(res, seed, freq, 4, 0.55)
    m = np.abs(n)
    return np.clip(1.0 - m / width, 0.0, 1.0) ** 1.5

def glyph_mask(res, seed, cells=4, stroke=0.075):
    """Stepped rune-like glyphs carved on a periodic cell grid (original symbols)."""
    rng = np.random.default_rng(seed)
    pad = 0.18
    seg = np.zeros((cells, cells, 3, 3), np.uint8)
    for i in range(cells):
        for j in range(cells):
            g = rng.integers(0, 2, size=(3, 3))
            g[0, 0] = 0; g[0, 2] = 0
            g[2, 0] = 0; g[2, 2] = 0
            if g.sum() < 2:
                g[1, 1] = 1
            seg[i, j] = g
    u, v = grid(res)
    cu = u * cells
    cv = v * cells
    ci = np.floor(cu).astype(int) % cells
    cj = np.floor(cv).astype(int) % cells
    fu = cu - np.floor(cu)
    fv = cv - np.floor(cv)
    # local position inside cell 0..1 mapped to padded glyph box
    gu = (fu - pad) / (1.0 - 2 * pad)
    gv = (fv - pad) / (1.0 - 2 * pad)
    inside = (gu >= 0) & (gu <= 1) & (gv >= 0) & (gv <= 1)
    # 3x3 node lattice, strokes along edges between lit nodes
    gi = np.clip(np.floor(gu * 3.0), 0, 2).astype(int)
    gj = np.clip(np.floor(gv * 3.0), 0, 2).astype(int)
    lu = gu * 3.0 - np.floor(gu * 3.0)
    lv = gv * 3.0 - np.floor(gv * 3.0)
    # node ON -> dot
    on = seg[cj, ci, gj, gi] > 0
    dot = on & (np.abs(lu - 0.5) < stroke) & (np.abs(lv - 0.5) < stroke)
    # horizontal stroke from lit node to neighbour right
    onr = seg[cj, ci, gj, np.clip(gi + 1, 0, 2)] > 0
    hs = on & onr & (gi < 2) & (np.abs(lv - 0.5) < stroke * 0.85) & (lu > 0.5) & (lu <= 1.5)
    ond = seg[cj, np.clip(ci + 1, 0, cells - 1), np.clip(gj + 1, 0, 2), gi] > 0 if False else (seg[cj, ci, np.clip(gj + 1, 0, 2), gi] > 0)
    vs = on & ond & (gj < 2) & (np.abs(lu - 0.5) < stroke * 0.85) & (lv > 0.5) & (lv <= 1.5)
    m = (dot | hs | vs) & inside
    return m.astype(np.float32)

def _down(arr, rr):
    im = Image.fromarray((np.clip(arr, 0, 1) * 255 + 0.5).astype(np.uint8))
    im = im.resize((rr, rr), Image.LANCZOS)
    return np.asarray(im, np.float32) / 255.0

def build(name, res, fn, normal_strength=6.0, out_res=None, emis=False):
    u, v = grid(res)
    out = fn(res, u, v)
    if len(out) == 4:
        alb, height, rough, em = out
    else:
        alb, height, rough = out
        em = None
    nm = normal_map(height, normal_strength)
    rough = np.clip(rough, 0, 1)
    if rough.ndim == 3:
        rough = rough[..., 0]
    base_rgba = np.concatenate([alb[..., :3], rough[..., None]], axis=2)
    base_nm = nm[..., :3]
    base_em = np.clip(em[..., :3], 0, 1) if em is not None else None
    total = 0
    for rr in (out_res or [res]):
        rgba = base_rgba if rr == res else _down(base_rgba, rr)
        nm_r = base_nm if rr == res else _down(base_nm, rr)
        total += save(f"{name}_{rr}_albedo.png", rgba)
        total += save(f"{name}_{rr}_normal.png", nm_r)
        if emis and base_em is not None:
            em_r = base_em if rr == res else _down(base_em, rr)
            total += save(f"{name}_{rr}_emissive.png", em_r)
    print(f"{name}: {total/1e6:.2f} MB @ {sorted(set(out_res or [res]))}")

# ================= palette helpers =================

def stain_layers(res, base_seed, r, g, b, warm=0.34, cool=0.32, depth=0.26):
    """Warm/cool stains and colour depth blotches."""
    s1 = np.clip((fbm(res, base_seed + 1, 2.2, 4, 0.55) - 0.15) * 1.5, 0, 1)
    s2 = np.clip((fbm(res, base_seed + 2, 3.1, 4, 0.55) - 0.2) * 1.5, 0, 1)
    s3 = np.clip((fbm(res, base_seed + 3, 1.4, 3, 0.5) - 0.1) * 1.2, 0, 1)
    r, g, b = tint(r, g, b, (0.40, 0.26, 0.14), s1 * warm * 0.5)   # warm ochre stain
    r, g, b = tint(r, g, b, (0.10, 0.22, 0.28), s2 * cool * 0.5)   # cool teal damp
    r *= 1.0 - s3 * depth * 0.5
    g *= 1.0 - s3 * depth * 0.5
    b *= 1.0 - s3 * depth * 0.45
    return r, g, b

# ================= sets =================

def stone_floor(res, u, v):
    mort, bid, edge = tile_bricks(res, u, v, 6, 3, 0.085)
    n1 = n01(fbm(res, 11, 7.0, 5, 0.56))
    n2 = n01(fbm(res, 12, 26.0, 4, 0.5))
    n3 = n01(fbm(res, 13, 2.6, 3, 0.5))
    crack = crack_mask(res, 15, 0.016, 2.0) * (1 - mort)
    crack2 = crack_mask(res, 16, 0.008, 4.0) * (1 - mort)
    moss = np.clip((n3 - 0.52) * 3.2, 0, 1) * np.clip(1.0 - edge * 16.0, 0, 1) * 0.85
    wear = np.clip(1.0 - edge * 24.0, 0, 1) * (0.4 + 0.6 * n2) * 0.30
    # per-brick hue variation: some warm, some cool
    warmb = np.mod(bid * 3.7, 1.0)
    base = 0.56 + 0.20 * (bid - 0.5) + 0.12 * (n1 - 0.5) + 0.07 * (n2 - 0.5)
    r = base * (0.92 + 0.14 * warmb)
    g = base * 0.98
    b = base * (1.12 - 0.10 * warmb)
    r, g, b = stain_layers(res, 100, r, g, b, 0.55, 0.5, 0.30)
    r += wear * 1.0; g += wear * 0.96; b += wear * 0.88
    r *= 1 - crack * 0.85; g *= 1 - crack * 0.85; b *= 1 - crack * 0.82
    r *= 1 - crack2 * 0.55; g *= 1 - crack2 * 0.55; b *= 1 - crack2 * 0.5
    r, g, b = tint(r, g, b, (0.20, 0.42, 0.18), moss * 0.75)
    r = mix(r, 0.10, mort * 0.92); g = mix(g, 0.11, mort * 0.92); b = mix(b, 0.14, mort * 0.92)
    height = (1 - mort) * (0.55 + 0.28 * (n1 - 0.5) + 0.16 * (n2 - 0.5)) - crack * 0.5 - crack2 * 0.2 + wear * 0.4
    rough = np.clip(0.52 + 0.3 * n2 - 0.22 * wear + 0.28 * mort + 0.25 * moss, 0.05, 1.0)
    alb = col3(np.clip(r * 1.16, 0, 1), np.clip(g * 1.16, 0, 1), np.clip(b * 1.16, 0, 1), (res, res))
    return alb, height, rough

def stone_floor_v2(res, u, v):
    # basalt flags with inlaid gold veins glowing faintly
    mort, bid, edge = tile_bricks(res, u, v, 5, 3, 0.075)
    n1 = n01(fbm(res, 211, 6.0, 5, 0.55))
    n2 = n01(fbm(res, 212, 28.0, 4, 0.5))
    crack = crack_mask(res, 213, 0.014, 2.2)
    vein = crack_mask(res, 214, 0.010, 1.7) * (1 - mort)
    gold = np.clip(vein * 1.2, 0, 1)
    wear = np.clip(1.0 - edge * 26.0, 0, 1) * 0.26
    base = 0.30 + 0.16 * (bid - 0.5) + 0.10 * (n1 - 0.5) + 0.06 * (n2 - 0.5)
    r = base * 1.0; g = base * 0.96; b = base * 1.08
    r, g, b = stain_layers(res, 220, r, g, b, 0.45, 0.5, 0.32)
    r, g, b = tint(r, g, b, (0.86, 0.64, 0.22), gold * 0.85)
    r += wear; g += wear * 0.96; b += wear * 0.9
    r *= 1 - crack * 0.8; g *= 1 - crack * 0.8; b *= 1 - crack * 0.78
    r = mix(r, 0.06, mort); g = mix(g, 0.07, mort); b = mix(b, 0.09, mort)
    height = (1 - mort) * (0.5 + 0.3 * (n1 - 0.5) + 0.15 * (n2 - 0.5)) - crack * 0.45 - gold * 0.15
    rough = np.clip(0.44 + 0.28 * n2 + 0.3 * mort - 0.2 * gold, 0.05, 1.0)
    alb = col3(np.clip(r * 1.28, 0, 1), np.clip(g * 1.28, 0, 1), np.clip(b * 1.28, 0, 1), (res, res))
    em = col3(gold * 0.55, gold * 0.36, gold * 0.12, (res, res))
    return alb, height, rough, em

def stone_floor_runes(res, u, v):
    mort, bid, edge = tile_bricks(res, u, v, 4, 2, 0.07)
    n1 = n01(fbm(res, 311, 6.0, 5, 0.55))
    n2 = n01(fbm(res, 312, 24.0, 4, 0.5))
    crack = crack_mask(res, 313, 0.013, 2.2)
    gly = glyph_mask(res, 314, 4, 0.09)
    # runes only inside slabs, not in mortar; a ring around the centre of each cell
    rune = np.clip(gly * (1 - mort) * 1.0, 0, 1)
    base = 0.28 + 0.14 * (bid - 0.5) + 0.10 * (n1 - 0.5) + 0.06 * (n2 - 0.5)
    r = base * 0.94; g = base * 1.0; b = base * 1.12
    r, g, b = stain_layers(res, 320, r, g, b, 0.4, 0.55, 0.3)
    r, g, b = tint(r, g, b, (0.35, 0.95, 1.0), rune * 0.9)
    r = mix(r, 0.05, mort * 0.95); g = mix(g, 0.06, mort * 0.95); b = mix(b, 0.09, mort * 0.95)
    r *= 1 - crack * 0.6; g *= 1 - crack * 0.6; b *= 1 - crack * 0.6
    height = (1 - mort) * (0.5 + 0.3 * (n1 - 0.5)) - crack * 0.35 - rune * 0.35
    rough = np.clip(0.46 + 0.28 * n2 + 0.3 * mort, 0.05, 1.0)
    alb = col3(np.clip(r * 1.2, 0, 1), np.clip(g * 1.2, 0, 1), np.clip(b * 1.2, 0, 1), (res, res))
    em = col3(rune * 0.25, rune * 0.9, rune * 1.0, (res, res))
    return alb, height, rough, em

def stone_wall(res, u, v):
    mort, bid, edge = tile_bricks(res, u, v, 6, 3, 0.10)
    n1 = n01(fbm(res, 21, 6.0, 5, 0.55))
    n2 = n01(fbm(res, 22, 22.0, 4, 0.5))
    n3 = n01(fbm(res, 23, 2.0, 4, 0.5))
    moss = np.clip((n3 - 0.48) * 3.4, 0, 1) * (0.35 + 0.65 * mort)
    moss2 = np.clip((n3 - 0.55) * 3.0, 0, 1) * 0.8
    crack = crack_mask(res, 24, 0.015, 1.9) * (1 - mort)
    crack2 = crack_mask(res, 25, 0.007, 4.5) * (1 - mort)
    pock = np.clip((n2 - 0.70) * 5.0, 0, 1)
    # painted-worn band: peeling ochre paint patches on the upper blocks
    paint = np.clip((fbm(res, 26, 4.5, 4, 0.5) * 1.0 + 0.15), 0, 1)
    paint = np.clip(paint * (1 - mort) * 1.4, 0, 1)
    base = 0.50 + 0.18 * (bid - 0.5) + 0.14 * (n1 - 0.5) + 0.06 * (n2 - 0.5)
    r = base * 0.93; g = base * 0.97; b = base * 1.06
    r, g, b = stain_layers(res, 200, r, g, b, 0.5, 0.45, 0.30)
    r, g, b = tint(r, g, b, (0.66, 0.36, 0.16), paint * 0.35 * (0.5 + 0.5 * n1))
    r += pock * 0.07; g += pock * 0.07; b += pock * 0.08
    r, g, b = tint(r, g, b, (0.16, 0.40, 0.14), moss * 0.8 + moss2 * 0.25)
    r *= 1 - crack * 0.9; g *= 1 - crack * 0.9; b *= 1 - crack * 0.86
    r *= 1 - crack2 * 0.45; g *= 1 - crack2 * 0.45; b *= 1 - crack2 * 0.42
    r = mix(r, 0.07, mort * 0.95); g = mix(g, 0.08, mort * 0.95); b = mix(b, 0.10, mort * 0.95)
    height = (1 - mort) * (0.5 + 0.32 * (n1 - 0.5) + 0.15 * (n2 - 0.5)) - crack * 0.55 - pock * 0.25 + moss * 0.12
    rough = np.clip(0.66 + 0.25 * n2 + 0.2 * mort + 0.1 * moss - 0.1 * paint, 0.05, 1.0)
    alb = col3(np.clip(r * 1.18, 0, 1), np.clip(g * 1.18, 0, 1), np.clip(b * 1.18, 0, 1), (res, res))
    return alb, height, rough

def stone_wall_v2(res, u, v):
    # rough granite with carved glowing runes and mossy edges
    n1 = n01(fbm(res, 411, 6.0, 6, 0.56))
    n2 = n01(fbm(res, 412, 24.0, 4, 0.5))
    n3 = n01(fbm(res, 413, 2.0, 4, 0.5))
    crack = crack_mask(res, 414, 0.013, 2.4)
    gly = glyph_mask(res, 415, 2, 0.085)
    rune = np.clip(gly * 1.0, 0, 1)
    moss = np.clip((n3 - 0.5) * 3.0, 0, 1) * np.clip((n2 - 0.35) * 2.0, 0, 1) * 0.7
    base = 0.46 + 0.16 * (n1 - 0.5) + 0.10 * (n2 - 0.5)
    r = base * 1.0; g = base * 0.95; b = base * 0.92
    r, g, b = stain_layers(res, 420, r, g, b, 0.55, 0.5, 0.32)
    r, g, b = tint(r, g, b, (0.16, 0.42, 0.16), moss * 0.7)
    r, g, b = tint(r, g, b, (0.30, 0.95, 1.0), rune * 0.85)
    r *= 1 - crack * 0.8; g *= 1 - crack * 0.8; b *= 1 - crack * 0.78
    height = 0.5 + 0.34 * (n1 - 0.5) + 0.2 * (n2 - 0.5) - crack * 0.5 - rune * 0.3
    rough = np.clip(0.68 + 0.22 * n2, 0.05, 1.0)
    alb = col3(np.clip(r * 1.24, 0, 1), np.clip(g * 1.24, 0, 1), np.clip(b * 1.24, 0, 1), (res, res))
    em = col3(rune * 0.25, rune * 0.85, rune * 1.0, (res, res))
    return alb, height, rough, em

def dungeon_rock(res, u, v):
    n1 = n01(fbm(res, 31, 5.0, 6, 0.58))
    n2 = n01(fbm(res, 32, 18.0, 4, 0.52))
    n3 = n01(fbm(res, 33, 2.2, 4, 0.5))
    ridge = np.abs(fbm(res, 34, 7.0, 4, 0.55))
    facet = np.clip(ridge * 5.5, 0, 1)
    crack = crack_mask(res, 35, 0.016, 2.4)
    crack2 = crack_mask(res, 36, 0.008, 5.0)
    lichen = np.clip((n3 - 0.58) * 4.0, 0, 1) * np.clip((n2 - 0.4) * 2.0, 0, 1)
    base = 0.46 + 0.24 * (n1 - 0.5) + 0.16 * (facet - 0.5) + 0.09 * (n2 - 0.5)
    r = base * 1.0; g = base * 0.95; b = base * 0.92
    r, g, b = stain_layers(res, 500, r, g, b, 0.5, 0.5, 0.34)
    r, g, b = tint(r, g, b, (0.42, 0.46, 0.22), lichen * 0.55)
    r *= 1 - crack * 0.85; g *= 1 - crack * 0.85; b *= 1 - crack * 0.82
    r *= 1 - crack2 * 0.45; g *= 1 - crack2 * 0.45; b *= 1 - crack2 * 0.42
    height = 0.5 + 0.4 * (n1 - 0.5) + 0.36 * (facet - 0.5) - crack * 0.55 - crack2 * 0.2
    rough = np.clip(0.68 + 0.26 * n2, 0.05, 1.0)
    alb = col3(np.clip(r * 1.28, 0, 1), np.clip(g * 1.28, 0, 1), np.clip(b * 1.28, 0, 1), (res, res))
    return alb, height, rough

def dungeon_rock_v2(res, u, v):
    # warm brown rock with mineral veins (copper/gold glints) and dark pits
    n1 = n01(fbm(res, 511, 5.0, 6, 0.58))
    n2 = n01(fbm(res, 512, 20.0, 4, 0.52))
    n3 = n01(fbm(res, 513, 2.4, 4, 0.5))
    facet = np.clip(np.abs(fbm(res, 514, 8.0, 4, 0.55)) * 5.5, 0, 1)
    crack = crack_mask(res, 515, 0.014, 2.6)
    vein = crack_mask(res, 516, 0.009, 2.0)
    base = 0.40 + 0.22 * (n1 - 0.5) + 0.14 * (facet - 0.5) + 0.08 * (n2 - 0.5)
    r = base * 1.14; g = base * 0.96; b = base * 0.78
    r, g, b = stain_layers(res, 520, r, g, b, 0.55, 0.35, 0.30)
    r, g, b = tint(r, g, b, (0.86, 0.62, 0.26), vein * 0.55)
    r *= 1 - crack * 0.8; g *= 1 - crack * 0.8; b *= 1 - crack * 0.8
    height = 0.5 + 0.38 * (n1 - 0.5) + 0.34 * (facet - 0.5) - crack * 0.5 + vein * 0.2
    rough = np.clip(0.66 + 0.26 * n2 - 0.2 * vein, 0.05, 1.0)
    alb = col3(np.clip(r * 1.24, 0, 1), np.clip(g * 1.24, 0, 1), np.clip(b * 1.24, 0, 1), (res, res))
    return alb, height, rough

def dirt_ground(res, u, v):
    n1 = n01(fbm(res, 41, 5.0, 5, 0.55))
    n2 = n01(fbm(res, 42, 24.0, 4, 0.5))
    n3 = n01(fbm(res, 43, 2.0, 3, 0.5))
    peb = np.clip((n1 - 0.63) * 5.5, 0, 1)
    crack = crack_mask(res, 44, 0.012, 1.6)
    damp = np.clip((n3 - 0.50) * 3.2, 0, 1)
    base = 0.50 + 0.18 * (n1 - 0.5) + 0.12 * (n2 - 0.5)
    r = base * 1.12; g = base * 1.0; b = base * 0.82
    r, g, b = stain_layers(res, 600, r, g, b, 0.45, 0.55, 0.34)
    r *= 1 - damp * 0.34; g *= 1 - damp * 0.34; b *= 1 - damp * 0.28
    r += peb * 0.16; g += peb * 0.15; b += peb * 0.12
    r *= 1 - crack * 0.6; g *= 1 - crack * 0.6; b *= 1 - crack * 0.6
    height = 0.5 + 0.28 * (n1 - 0.5) + 0.3 * peb + 0.14 * (n2 - 0.5) - crack * 0.35
    rough = np.clip(0.74 + 0.2 * n2, 0.05, 1.0)
    alb = col3(np.clip(r * 1.24, 0, 1), np.clip(g * 1.24, 0, 1), np.clip(b * 1.24, 0, 1), (res, res))
    return alb, height, rough

def dirt_ground_v2(res, u, v):
    # dark ash-rich soil with pale bone/gravel flecks and ember sparks seams
    n1 = n01(fbm(res, 611, 5.5, 5, 0.55))
    n2 = n01(fbm(res, 612, 26.0, 4, 0.5))
    n3 = n01(fbm(res, 613, 2.2, 3, 0.5))
    peb = np.clip((n2 - 0.66) * 6.0, 0, 1)
    crack = crack_mask(res, 614, 0.011, 1.8)
    base = 0.32 + 0.16 * (n1 - 0.5) + 0.10 * (n2 - 0.5)
    r = base * 1.06; g = base * 1.0; b = base * 0.94
    r, g, b = stain_layers(res, 620, r, g, b, 0.4, 0.5, 0.3)
    r, g, b = tint(r, g, b, (0.80, 0.74, 0.62), peb * 0.5)
    ember = crack * np.clip((n3 - 0.35) * 2.0, 0, 1)
    r, g, b = tint(r, g, b, (1.0, 0.45, 0.15), ember * 0.8)
    height = 0.5 + 0.26 * (n1 - 0.5) + 0.26 * peb + 0.12 * (n2 - 0.5) - crack * 0.3
    rough = np.clip(0.8 + 0.16 * n2, 0.05, 1.0)
    alb = col3(np.clip(r * 1.24, 0, 1), np.clip(g * 1.24, 0, 1), np.clip(b * 1.24, 0, 1), (res, res))
    em = col3(ember * 0.9, ember * 0.35, ember * 0.1, (res, res))
    return alb, height, rough, em

def metal_armor(res, u, v):
    n1 = n01(fbm(res, 51, 6.0, 4, 0.5))
    n2 = n01(fbm(res, 52, 32.0, 3, 0.5))
    grain = np.sin(v * 2.0 * math.pi * 64.0 + fbm(res, 53, 8.0, 3) * 1.3) * 0.5 + 0.5
    seam_x = np.minimum(np.mod(u * 2.0, 1.0), 1.0 - np.mod(u * 2.0, 1.0))
    offs = np.where(np.mod(np.floor(u * 2.0), 2) == 1, 0.5, 0.0)
    seam_y = np.minimum(np.mod(v * 2.0 + offs, 1.0), 1.0 - np.mod(v * 2.0 + offs, 1.0))
    seam = np.clip(1.0 - np.minimum(seam_x, seam_y) * 24.0, 0, 1)
    riv = np.zeros((res, res), np.float32)
    rr = 0.095 / 2.0
    for gx in range(2):
        for gy in range(2):
            for ox in (0.13, 0.87):
                cx = (gx + ox) / 2.0
                cy = (gy + 0.13 + (0.5 if gx % 2 == 1 else 0.0)) / 2.0
                dx = np.minimum(np.abs(u - cx), 1.0 - np.abs(u - cx)) * 2.0
                dy = np.minimum(np.abs(v - cy), 1.0 - np.abs(v - cy)) * 2.0
                d = np.sqrt(dx * dx + dy * dy)
                riv = np.maximum(riv, np.clip(1.0 - d / rr, 0, 1))
    scr = np.clip(crack_mask(res, 54, 0.0032, 9.0) * 1.7, 0, 1)
    rust = np.clip((fbm(res, 56, 3.5, 4, 0.55) - 0.25) * 1.6, 0, 1) * (0.4 + 0.6 * seam)
    base = 0.60 + 0.035 * (grain - 0.5) + 0.14 * (n1 - 0.5) + 0.06 * (n2 - 0.5)
    r = base * 0.90; g = base * 0.96; b = base * 1.08
    sheen = np.clip(np.sin(v * 2.0 * math.pi * 2.0 + 0.6) * 0.5 + 0.5, 0, 1) * 0.08
    r += sheen * 0.5; g += sheen * 0.72; b += sheen
    r, g, b = stain_layers(res, 700, r, g, b, 0.35, 0.45, 0.26)
    r, g, b = tint(r, g, b, (0.48, 0.24, 0.10), rust * 0.7)
    r *= 1 - seam * 0.7; g *= 1 - seam * 0.7; b *= 1 - seam * 0.66
    r = mix(r, 0.88, riv * 0.45); g = mix(g, 0.92, riv * 0.45); b = mix(b, 1.0, riv * 0.45)
    r += scr * 0.26; g += scr * 0.26; b += scr * 0.28
    height = 0.55 + 0.55 * riv - 0.55 * seam + 0.1 * (n2 - 0.5) + 0.06 * (grain - 0.5) - rust * 0.15
    rough = np.clip(0.30 + 0.24 * (n1 - 0.5) + 0.28 * seam - 0.14 * riv + 0.22 * scr + 0.4 * rust, 0.05, 1.0)
    alb = col3(np.clip(r * 1.2, 0, 1), np.clip(g * 1.2, 0, 1), np.clip(b * 1.2, 0, 1), (res, res))
    return alb, height, rough

def metal_armor_v2(res, u, v):
    # blackened iron plates with gold inlay bands and ember seams
    n1 = n01(fbm(res, 711, 6.0, 4, 0.5))
    n2 = n01(fbm(res, 712, 28.0, 3, 0.5))
    seam_x = np.minimum(np.mod(u * 2.0, 1.0), 1.0 - np.mod(u * 2.0, 1.0))
    seam_y = np.minimum(np.mod(v * 2.0, 1.0), 1.0 - np.mod(v * 2.0, 1.0))
    seam = np.clip(1.0 - np.minimum(seam_x, seam_y) * 30.0, 0, 1)
    inlay = np.clip(1.0 - np.abs(np.mod(u * 2.0, 1.0) - 0.5) * 40.0, 0, 1) * (1 - seam)
    scr = np.clip(crack_mask(res, 713, 0.0034, 8.0) * 1.6, 0, 1)
    cracks = crack_mask(res, 714, 0.010, 3.2)
    ember = cracks * np.clip((n1 - 0.3) * 2.0, 0, 1) * (1 - seam)
    base = 0.26 + 0.12 * (n1 - 0.5) + 0.05 * (n2 - 0.5)
    r = base * 0.98; g = base * 0.94; b = base * 1.02
    r, g, b = tint(r, g, b, (0.82, 0.60, 0.22), inlay * 0.85)
    r, g, b = tint(r, g, b, (1.0, 0.42, 0.14), ember * 0.9)
    r *= 1 - seam * 0.8; g *= 1 - seam * 0.8; b *= 1 - seam * 0.8
    r += scr * 0.2; g += scr * 0.2; b += scr * 0.2
    height = 0.5 + 0.35 * inlay - 0.5 * seam - 0.3 * cracks + 0.08 * (n2 - 0.5)
    rough = np.clip(0.28 + 0.2 * (n1 - 0.5) + 0.3 * seam + 0.2 * scr, 0.05, 1.0)
    alb = col3(np.clip(r * 1.3, 0, 1), np.clip(g * 1.3, 0, 1), np.clip(b * 1.3, 0, 1), (res, res))
    em = col3(ember * 0.95, ember * 0.42, ember * 0.14, (res, res))
    return alb, height, rough, em

def weapon_steel(res, u, v):
    grain = np.sin((u + v * 0.35) * 2.0 * math.pi * 44.0 + fbm(res, 61, 6.0, 3) * 5.3) * 0.5 + 0.5
    n1 = n01(fbm(res, 62, 5.0, 4, 0.5))
    n2 = n01(fbm(res, 63, 28.0, 3, 0.5))
    fuller = np.exp(-((np.mod(u, 0.5) - 0.25) ** 2) / 0.0016) * 0.85
    edge = np.clip(1.0 - np.abs(np.mod(v, 0.5) - 0.0) * 30.0, 0, 1) + np.clip(1.0 - np.abs(np.mod(v, 0.5) - 0.5) * 30.0, 0, 1)
    scr = np.clip(crack_mask(res, 64, 0.003, 10.0) * 1.5, 0, 1)
    base = 0.66 + 0.055 * (grain - 0.5) + 0.1 * (n1 - 0.5) + 0.04 * (n2 - 0.5)
    r = base * 0.93; g = base * 0.99; b = base * 1.08
    r -= fuller * 0.24; g -= fuller * 0.24; b -= fuller * 0.2
    r += edge * 0.16; g += edge * 0.16; b += edge * 0.18
    r += scr * 0.22; g += scr * 0.22; b += scr * 0.24
    r, g, b = stain_layers(res, 800, r, g, b, 0.25, 0.35, 0.2)
    height = 0.5 - fuller * 0.45 + 0.12 * (grain - 0.5) + 0.1 * scr
    rough = np.clip(0.18 + 0.16 * (n1 - 0.5) + 0.2 * fuller + 0.22 * scr, 0.04, 1.0)
    alb = col3(np.clip(r * 1.16, 0, 1), np.clip(g * 1.16, 0, 1), np.clip(b * 1.16, 0, 1), (res, res))
    return alb, height, rough

def weapon_steel_v2(res, u, v):
    # folded damascus steel with a crimson edge band
    n1 = n01(fbm(res, 811, 5.0, 4, 0.5))
    n2 = n01(fbm(res, 812, 30.0, 3, 0.5))
    dam = np.sin((u * 7.0 + fbm(res, 813, 4.0, 4, 0.55) * 3.2) * 2.0 * math.pi) * 0.5 + 0.5
    dam2 = np.sin((v * 3.0 - fbm(res, 814, 5.0, 3, 0.5) * 2.4) * 2.0 * math.pi) * 0.5 + 0.5
    patt = np.clip(0.55 * dam + 0.45 * dam2, 0, 1)
    edge = np.clip(1.0 - np.abs(np.mod(v, 0.5)) * 26.0, 0, 1) + np.clip(1.0 - np.abs(np.mod(v, 0.5) - 0.5) * 26.0, 0, 1)
    scr = np.clip(crack_mask(res, 815, 0.003, 9.0) * 1.5, 0, 1)
    base = 0.42 + 0.18 * (patt - 0.5) + 0.08 * (n1 - 0.5)
    r = base * 1.0; g = base * 0.96; b = base * 1.04
    r, g, b = tint(r, g, b, (0.62, 0.12, 0.12), edge * 0.75)
    r += scr * 0.28; g += scr * 0.28; b += scr * 0.28
    height = 0.5 + 0.2 * (patt - 0.5) + 0.08 * scr
    rough = np.clip(0.22 + 0.2 * (patt - 0.5) + 0.2 * scr, 0.04, 1.0)
    alb = col3(np.clip(r * 1.26, 0, 1), np.clip(g * 1.26, 0, 1), np.clip(b * 1.26, 0, 1), (res, res))
    return alb, height, rough

def cloth(res, u, v):
    tw = np.sin((u + v) * 2.0 * math.pi * 48.0) * 0.5 + 0.5
    tw2 = np.sin((u - v) * 2.0 * math.pi * 48.0) * 0.5 + 0.5
    weave = tw * 0.55 + tw2 * 0.45
    n1 = n01(fbm(res, 71, 5.0, 4, 0.5))
    n2 = n01(fbm(res, 72, 22.0, 3, 0.5))
    folds = n01(fbm(res, 73, 2.4, 3, 0.5))
    base = 0.52 + 0.16 * (weave - 0.5) + 0.10 * (n1 - 0.5) + 0.12 * (folds - 0.5)
    r = base * 1.04; g = base * 0.92; b = base * 0.86
    r, g, b = stain_layers(res, 900, r, g, b, 0.55, 0.45, 0.34)
    spec = np.clip((n2 - 0.68) * 5.0, 0, 1)
    r += spec * 0.12; g += spec * 0.12; b += spec * 0.12
    dark = np.clip((n1 - 0.6) * 3.0, 0, 1)
    r *= 1 - dark * 0.26; g *= 1 - dark * 0.26; b *= 1 - dark * 0.26
    # woven gold-thread border stripes
    border = np.clip(1.0 - np.abs(np.mod(v * 4.0, 1.0) - 0.5) * 40.0, 0, 1)
    trim = border * (np.mod(u * 40.0, 1.0) < 0.55).astype(np.float32)
    r, g, b = tint(r, g, b, (0.85, 0.66, 0.26), trim * 0.8)
    height = 0.5 + 0.4 * (weave - 0.5) + 0.18 * (folds - 0.5) + 0.08 * (n2 - 0.5) + 0.15 * trim
    rough = np.clip(0.84 + 0.1 * (weave - 0.5) - 0.25 * trim, 0.05, 1.0)
    alb = col3(np.clip(r * 1.3, 0, 1), np.clip(g * 1.3, 0, 1), np.clip(b * 1.3, 0, 1), (res, res))
    return alb, height, rough

def cloth_v2(res, u, v):
    # deep navy herringbone fabric with frayed edges and stains
    n1 = n01(fbm(res, 911, 5.0, 4, 0.5))
    n2 = n01(fbm(res, 912, 24.0, 3, 0.5))
    herr = np.where(np.mod(np.floor(u * 8.0), 2) == 0,
                    np.sin((u + v) * 2.0 * math.pi * 36.0), np.sin((u - v) * 2.0 * math.pi * 36.0)) * 0.5 + 0.5
    folds = n01(fbm(res, 913, 2.2, 3, 0.5))
    base = 0.36 + 0.14 * (herr - 0.5) + 0.1 * (n1 - 0.5) + 0.12 * (folds - 0.5)
    r = base * 0.82; g = base * 0.9; b = base * 1.18
    r, g, b = stain_layers(res, 920, r, g, b, 0.4, 0.55, 0.32)
    height = 0.5 + 0.34 * (herr - 0.5) + 0.18 * (folds - 0.5) + 0.08 * (n2 - 0.5)
    rough = np.clip(0.86 + 0.1 * (herr - 0.5), 0.05, 1.0)
    alb = col3(np.clip(r * 1.34, 0, 1), np.clip(g * 1.34, 0, 1), np.clip(b * 1.34, 0, 1), (res, res))
    return alb, height, rough

def leather(res, u, v):
    rid = np.abs(fbm(res, 81, 18.0, 3, 0.5))
    cell = np.clip(1.0 - rid * 3.4, 0, 1)
    crease = crack_mask(res, 82, 0.011, 2.2)
    n1 = n01(fbm(res, 83, 4.0, 4, 0.5))
    n2 = n01(fbm(res, 84, 26.0, 3, 0.5))
    su = np.minimum(np.abs(u - 0.5), 1.0 - np.abs(u - 0.5))
    stitch = (np.mod(v * 40.0, 1.0) < 0.4) & (su < 0.012)
    base = 0.50 + 0.14 * (cell - 0.5) + 0.11 * (n1 - 0.5) + 0.05 * (n2 - 0.5)
    r = base * 1.18; g = base * 0.94; b = base * 0.78
    r, g, b = stain_layers(res, 1000, r, g, b, 0.55, 0.35, 0.3)
    r *= 1 - crease * 0.55; g *= 1 - crease * 0.55; b *= 1 - crease * 0.55
    r = np.where(stitch, 0.86, r); g = np.where(stitch, 0.76, g); b = np.where(stitch, 0.52, b)
    height = 0.5 + 0.44 * (cell - 0.5) - crease * 0.35 + 0.1 * (n2 - 0.5) + stitch * 0.25
    rough = np.clip(0.58 + 0.26 * (cell - 0.5) + 0.1 * n1, 0.05, 1.0)
    alb = col3(np.clip(r * 1.24, 0, 1), np.clip(g * 1.24, 0, 1), np.clip(b * 1.24, 0, 1), (res, res))
    return alb, height, rough

def leather_v2(res, u, v):
    # black leather with stitched strap bands and steel studs
    rid = np.abs(fbm(res, 1011, 22.0, 3, 0.5))
    cell = np.clip(1.0 - rid * 3.6, 0, 1)
    crease = crack_mask(res, 1012, 0.012, 2.4)
    n1 = n01(fbm(res, 1013, 4.5, 4, 0.5))
    band = np.clip(1.0 - np.abs(np.mod(v * 3.0, 1.0) - 0.5) * 16.0, 0, 1)
    stud = ((np.mod(u * 16.0, 1.0) - 0.5) ** 2 + (np.mod(v * 3.0, 1.0) - 0.5) ** 2 < 0.006).astype(np.float32)
    base = 0.24 + 0.12 * (cell - 0.5) + 0.08 * (n1 - 0.5) + 0.1 * band
    r = base * 1.0; g = base * 0.96; b = base * 1.02
    r *= 1 - crease * 0.6; g *= 1 - crease * 0.6; b *= 1 - crease * 0.6
    r, g, b = tint(r, g, b, (0.76, 0.76, 0.82), stud * 0.9)
    height = 0.5 + 0.4 * (cell - 0.5) - crease * 0.3 + 0.2 * band + 0.4 * stud
    rough = np.clip(0.52 + 0.26 * (cell - 0.5) - 0.25 * stud, 0.05, 1.0)
    alb = col3(np.clip(r * 1.36, 0, 1), np.clip(g * 1.36, 0, 1), np.clip(b * 1.36, 0, 1), (res, res))
    return alb, height, rough

def wood(res, u, v):
    plank_f = np.mod(u * 4.0, 1.0)
    seam = np.clip(1.0 - np.minimum(plank_f, 1.0 - plank_f) * 20.0, 0, 1)
    pid = np.mod(np.floor(u * 4.0) * 3.7, 1.0)
    warp = fbm(res, 91, 3.0, 3)
    grain = np.sin((u * 60.0 + warp * 2.5 + pid * 3.0) * 2.0 * math.pi) * 0.5 + 0.5
    fine = np.sin((u * 210.0 + warp * 5.0) * 2.0 * math.pi) * 0.5 + 0.5
    n1 = n01(fbm(res, 92, 5.0, 4, 0.5))
    ku = np.minimum(np.abs(u - 0.62), 1.0 - np.abs(u - 0.62))
    kv = np.minimum(np.abs(v - 0.36), 1.0 - np.abs(v - 0.36))
    knot = np.clip(1.0 - np.sqrt(ku * ku + kv * kv) / 0.055, 0, 1)
    crack = crack_mask(res, 93, 0.006, 6.0) * 0.7
    base = 0.44 + 0.07 * (grain - 0.5) + 0.04 * (fine - 0.5) + 0.10 * (pid - 0.5) + 0.08 * (n1 - 0.5)
    r = base * 1.2; g = base * 0.94; b = base * 0.68
    r, g, b = stain_layers(res, 1100, r, g, b, 0.45, 0.4, 0.3)
    r *= 1 - seam * 0.65; g *= 1 - seam * 0.65; b *= 1 - seam * 0.65
    r, g, b = tint(r, g, b, (0.22, 0.15, 0.08), knot * 0.6)
    r *= 1 - crack * 0.6; g *= 1 - crack * 0.6; b *= 1 - crack * 0.6
    height = 0.5 + 0.18 * (grain - 0.5) + 0.1 * (fine - 0.5) - 0.5 * seam + 0.22 * knot - crack * 0.25
    rough = np.clip(0.68 + 0.2 * (grain - 0.5) + 0.15 * seam, 0.05, 1.0)
    alb = col3(np.clip(r * 1.32, 0, 1), np.clip(g * 1.32, 0, 1), np.clip(b * 1.32, 0, 1), (res, res))
    return alb, height, rough

def wood_v2(res, u, v):
    # dark timber with carved rune channels glowing dim amber
    plank_f = np.mod(u * 4.0, 1.0)
    seam = np.clip(1.0 - np.minimum(plank_f, 1.0 - plank_f) * 20.0, 0, 1)
    warp = fbm(res, 1111, 3.0, 3)
    grain = np.sin((u * 54.0 + warp * 2.8) * 2.0 * math.pi) * 0.5 + 0.5
    n1 = n01(fbm(res, 1112, 5.0, 4, 0.5))
    gly = glyph_mask(res, 1113, 3, 0.075)
    rune = gly * (1 - seam)
    base = 0.26 + 0.06 * (grain - 0.5) + 0.08 * (n1 - 0.5)
    r = base * 1.1; g = base * 0.9; b = base * 0.72
    r, g, b = tint(r, g, b, (1.0, 0.62, 0.24), rune * 0.85)
    r *= 1 - seam * 0.7; g *= 1 - seam * 0.7; b *= 1 - seam * 0.7
    height = 0.5 + 0.16 * (grain - 0.5) - 0.45 * seam - rune * 0.35
    rough = np.clip(0.72 + 0.16 * (grain - 0.5), 0.05, 1.0)
    alb = col3(np.clip(r * 1.3, 0, 1), np.clip(g * 1.3, 0, 1), np.clip(b * 1.3, 0, 1), (res, res))
    em = col3(rune * 0.9, rune * 0.5, rune * 0.16, (res, res))
    return alb, height, rough, em

def boss_armor(res, u, v):
    n1 = n01(fbm(res, 101, 5.0, 4, 0.5))
    n2 = n01(fbm(res, 102, 22.0, 3, 0.5))
    cu = np.minimum(np.mod(u + v * 0.5, 0.5), 0.5 - np.mod(u + v * 0.5, 0.5))
    seam = np.clip(1.0 - cu * 26.0, 0, 1)
    cut2 = np.minimum(np.mod(u - v * 0.5, 0.5), 0.5 - np.mod(u - v * 0.5, 0.5))
    seam2 = np.clip(1.0 - cut2 * 30.0, 0, 1) * 0.6
    cracks = crack_mask(res, 103, 0.012, 3.0)
    ember = cracks * np.clip((n1 - 0.3) * 2.0, 0, 1)
    base = 0.14 + 0.07 * (n1 - 0.5) + 0.05 * (n2 - 0.5)
    r = base * 0.90; g = base * 0.94; b = base * 1.2
    r, g, b = stain_layers(res, 1200, r, g, b, 0.4, 0.55, 0.3)
    gold = np.clip(seam + seam2, 0, 1)
    r, g, b = tint(r, g, b, (0.78, 0.58, 0.20), gold * 0.9)
    r, g, b = tint(r, g, b, (1.0, 0.38, 0.12), ember)
    height = 0.5 + 0.34 * gold - 0.55 * cracks + 0.08 * (n2 - 0.5) + 0.1 * (n1 - 0.5)
    rough = np.clip(0.24 + 0.2 * (n1 - 0.5) + 0.3 * (1 - gold) + 0.2 * cracks, 0.05, 1.0)
    alb = col3(np.clip(r * 1.2, 0, 1), np.clip(g * 1.2, 0, 1), np.clip(b * 1.2, 0, 1), (res, res))
    em = col3(ember * 1.0, ember * 0.4, ember * 0.12, (res, res))
    return alb, height, rough, em

def boss_armor_v2(res, u, v):
    # violet-black plates with silver veins and violet glowing cracks
    n1 = n01(fbm(res, 1211, 5.0, 4, 0.5))
    n2 = n01(fbm(res, 1212, 24.0, 3, 0.5))
    cu = np.minimum(np.mod(u + v * 0.5, 0.5), 0.5 - np.mod(u + v * 0.5, 0.5))
    seam = np.clip(1.0 - cu * 26.0, 0, 1)
    cracks = crack_mask(res, 1213, 0.011, 3.2)
    vein = crack_mask(res, 1214, 0.006, 6.0)
    glowc = cracks * np.clip((n1 - 0.28) * 2.0, 0, 1) + vein * 0.35
    base = 0.13 + 0.07 * (n1 - 0.5) + 0.05 * (n2 - 0.5)
    r = base * 1.0; g = base * 0.86; b = base * 1.24
    r, g, b = stain_layers(res, 1220, r, g, b, 0.3, 0.5, 0.3)
    r, g, b = tint(r, g, b, (0.80, 0.82, 0.92), seam * 0.65)
    r, g, b = tint(r, g, b, (0.72, 0.38, 1.0), glowc)
    height = 0.5 + 0.3 * seam - 0.5 * cracks + 0.08 * (n2 - 0.5)
    rough = np.clip(0.22 + 0.22 * (n1 - 0.5) + 0.3 * (1 - seam) + 0.2 * cracks, 0.05, 1.0)
    alb = col3(np.clip(r * 1.26, 0, 1), np.clip(g * 1.26, 0, 1), np.clip(b * 1.26, 0, 1), (res, res))
    em = col3(glowc * 0.66, glowc * 0.32, glowc * 1.0, (res, res))
    return alb, height, rough, em

def gold_trim(res, u, v):
    n1 = n01(fbm(res, 111, 6.0, 4, 0.5))
    n2 = n01(fbm(res, 112, 26.0, 3, 0.5))
    band = np.clip(1.0 - np.abs(np.mod(v * 4.0, 1.0) - 0.5) * 12.0, 0, 1)
    dots = (np.mod(u * 32.0, 1.0) < 0.45) & (np.abs(np.mod(v * 4.0, 1.0) - 0.5) < 0.12)
    scr = np.clip(crack_mask(res, 113, 0.003, 10.0) * 1.4, 0, 1)
    base = 0.66 + 0.10 * (n1 - 0.5) + 0.06 * (n2 - 0.5)
    r = base * 1.12; g = base * 0.86; b = base * 0.32
    r, g, b = stain_layers(res, 1300, r, g, b, 0.4, 0.35, 0.25)
    r *= 1 - band * 0.45; g *= 1 - band * 0.45; b *= 1 - band * 0.4
    r = np.where(dots, 1.0, r); g = np.where(dots, 0.86, g); b = np.where(dots, 0.5, b)
    r += scr * 0.15; g += scr * 0.15; b += scr * 0.12
    height = 0.5 - 0.4 * band + 0.34 * dots + 0.08 * (n2 - 0.5)
    rough = np.clip(0.26 + 0.2 * (n1 - 0.5) + 0.28 * band, 0.05, 1.0)
    alb = col3(np.clip(r * 1.2, 0, 1), np.clip(g * 1.2, 0, 1), np.clip(b * 1.2, 0, 1), (res, res))
    return alb, height, rough

def gold_trim_v2(res, u, v):
    # antique gold with dark recessed scrollwork
    n1 = n01(fbm(res, 1311, 6.0, 4, 0.5))
    n2 = n01(fbm(res, 1312, 28.0, 3, 0.5))
    sc = np.sin((u * 4.0 + np.sin(v * 2.0 * math.pi * 2.0) * 0.35) * 2.0 * math.pi) * 0.5 + 0.5
    band = np.clip(1.0 - np.abs(np.mod(v * 3.0, 1.0) - 0.5) * 10.0, 0, 1)
    scroll = np.clip(1.0 - np.abs(sc - 0.5) * 7.0, 0, 1)
    base = 0.52 + 0.1 * (n1 - 0.5) + 0.06 * (n2 - 0.5)
    r = base * 1.14; g = base * 0.84; b = base * 0.30
    r, g, b = stain_layers(res, 1320, r, g, b, 0.45, 0.4, 0.3)
    r, g, b = tint(r, g, b, (0.16, 0.10, 0.04), (1 - scroll) * 0.55)
    r *= 1 - band * 0.3; g *= 1 - band * 0.3; b *= 1 - band * 0.3
    height = 0.5 - 0.32 * band + 0.3 * scroll + 0.06 * (n2 - 0.5)
    rough = np.clip(0.3 + 0.2 * (n1 - 0.5) + 0.3 * (1 - scroll), 0.05, 1.0)
    alb = col3(np.clip(r * 1.24, 0, 1), np.clip(g * 1.24, 0, 1), np.clip(b * 1.24, 0, 1), (res, res))
    return alb, height, rough

def rune_stone(res, u, v):
    # dark slate slab with big glowing cyan runes and a gold inlay frame
    n1 = n01(fbm(res, 1401, 6.0, 5, 0.56))
    n2 = n01(fbm(res, 1402, 26.0, 4, 0.5))
    crack = crack_mask(res, 1403, 0.013, 2.4)
    gly = glyph_mask(res, 1404, 3, 0.1)
    frame = np.clip(1.0 - np.abs(np.mod(u, 1.0) - 0.5) * 0.0 - np.minimum(np.abs(u - 0.5), np.abs(v - 0.5)) * 0.0, 0, 1)
    edge_frame = np.clip(1.0 - np.abs(u - 0.5) * 0.0 - np.minimum(np.abs(u - 0.5), np.abs(v - 0.5)) * 30.0, 0, 1)
    rune = np.clip(gly * 1.0 + edge_frame * 0.0, 0, 1)
    base = 0.24 + 0.12 * (n1 - 0.5) + 0.08 * (n2 - 0.5)
    r = base * 0.9; g = base * 0.98; b = base * 1.14
    r, g, b = stain_layers(res, 1410, r, g, b, 0.35, 0.55, 0.32)
    r, g, b = tint(r, g, b, (0.3, 0.96, 1.0), rune * 0.92)
    r, g, b = tint(r, g, b, (0.86, 0.66, 0.26), edge_frame * 0.85)
    r *= 1 - crack * 0.7; g *= 1 - crack * 0.7; b *= 1 - crack * 0.7
    height = 0.5 + 0.28 * (n1 - 0.5) + 0.14 * (n2 - 0.5) - rune * 0.4 - crack * 0.4 + edge_frame * 0.2
    rough = np.clip(0.44 + 0.26 * n2, 0.05, 1.0)
    alb = col3(np.clip(r * 1.26, 0, 1), np.clip(g * 1.26, 0, 1), np.clip(b * 1.26, 0, 1), (res, res))
    em = col3(rune * 0.28, rune * 0.92, rune * 1.0, (res, res))
    return alb, height, rough, em

def crimson_plate(res, u, v):
    # blood-red lacquered plates, black seams, gold edging, glowing red cracks (Igris)
    n1 = n01(fbm(res, 1501, 5.0, 4, 0.5))
    n2 = n01(fbm(res, 1502, 24.0, 3, 0.5))
    seam_x = np.minimum(np.mod(u * 2.0, 1.0), 1.0 - np.mod(u * 2.0, 1.0))
    offs = np.where(np.mod(np.floor(u * 2.0), 2) == 1, 0.5, 0.0)
    seam_y = np.minimum(np.mod(v * 2.0 + offs, 1.0), 1.0 - np.mod(v * 2.0 + offs, 1.0))
    seam = np.clip(1.0 - np.minimum(seam_x, seam_y) * 24.0, 0, 1)
    gold_edge = np.clip(1.0 - np.abs(np.minimum(seam_x, seam_y) - 0.08) * 34.0, 0, 1)
    cracks = crack_mask(res, 1503, 0.011, 3.0)
    glowc = cracks * np.clip((n1 - 0.32) * 2.0, 0, 1)
    scr = np.clip(crack_mask(res, 1504, 0.0034, 9.0) * 1.4, 0, 1)
    base = 0.42 + 0.14 * (n1 - 0.5) + 0.07 * (n2 - 0.5)
    r = base * 1.5; g = base * 0.34; b = base * 0.32
    r, g, b = stain_layers(res, 1510, r, g, b, 0.4, 0.4, 0.3)
    r, g, b = tint(r, g, b, (0.86, 0.66, 0.24), gold_edge * 0.9)
    r, g, b = tint(r, g, b, (1.0, 0.42, 0.30), glowc)
    r *= 1 - seam * 0.82; g *= 1 - seam * 0.82; b *= 1 - seam * 0.82
    r += scr * 0.22; g += scr * 0.18; b += scr * 0.18
    height = 0.5 + 0.34 * gold_edge - 0.5 * seam - 0.4 * cracks + 0.08 * (n2 - 0.5)
    rough = np.clip(0.26 + 0.2 * (n1 - 0.5) + 0.26 * seam + 0.2 * scr, 0.05, 1.0)
    alb = col3(np.clip(r * 1.08, 0, 1), np.clip(g * 1.3, 0, 1), np.clip(b * 1.3, 0, 1), (res, res))
    em = col3(glowc * 1.0, glowc * 0.3, glowc * 0.2, (res, res))
    return alb, height, rough, em

def shadow_silk(res, u, v):
    # deep indigo-black cloth with violet sheen, smoke pattern and faint cyan thread runes
    n1 = n01(fbm(res, 1601, 5.0, 4, 0.5))
    n2 = n01(fbm(res, 1602, 26.0, 3, 0.5))
    folds = n01(fbm(res, 1603, 2.6, 3, 0.5))
    smoke = n01(fbm(res, 1604, 4.0, 4, 0.55))
    weave = np.sin((u + v) * 2.0 * math.pi * 50.0) * 0.5 + 0.5
    base = 0.16 + 0.06 * (n1 - 0.5) + 0.1 * (folds - 0.5) + 0.05 * (weave - 0.5)
    r = base * 0.9; g = base * 0.78; b = base * 1.34
    r, g, b = stain_layers(res, 1610, r, g, b, 0.25, 0.5, 0.3)
    r, g, b = tint(r, g, b, (0.34, 0.30, 0.62), np.clip((smoke - 0.5) * 2.0, 0, 1) * 0.5)
    gly = glyph_mask(res, 1611, 2, 0.05)
    r, g, b = tint(r, g, b, (0.35, 0.85, 1.0), gly * 0.45)
    height = 0.5 + 0.3 * (weave - 0.5) + 0.2 * (folds - 0.5) + 0.08 * (n2 - 0.5)
    rough = np.clip(0.82 + 0.12 * (weave - 0.5), 0.05, 1.0)
    alb = col3(np.clip(r * 1.36, 0, 1), np.clip(g * 1.36, 0, 1), np.clip(b * 1.36, 0, 1), (res, res))
    em = col3(gly * 0.14, gly * 0.42, gly * 0.5, (res, res))
    return alb, height, rough, em

def arcane_cloth(res, u, v):
    # royal purple robe fabric with gold thread runes and glowing hem
    n1 = n01(fbm(res, 1701, 5.0, 4, 0.5))
    n2 = n01(fbm(res, 1702, 24.0, 3, 0.5))
    folds = n01(fbm(res, 1703, 2.4, 3, 0.5))
    weave = np.sin((u - v) * 2.0 * math.pi * 46.0) * 0.5 + 0.5
    base = 0.34 + 0.1 * (weave - 0.5) + 0.1 * (n1 - 0.5) + 0.12 * (folds - 0.5)
    r = base * 1.22; g = base * 0.72; b = base * 1.32
    r, g, b = stain_layers(res, 1710, r, g, b, 0.4, 0.4, 0.3)
    gly = glyph_mask(res, 1711, 3, 0.055)
    r, g, b = tint(r, g, b, (0.92, 0.74, 0.32), gly * 0.75)
    height = 0.5 + 0.32 * (weave - 0.5) + 0.2 * (folds - 0.5) + 0.1 * gly
    rough = np.clip(0.84 + 0.1 * (weave - 0.5) - 0.2 * gly, 0.05, 1.0)
    alb = col3(np.clip(r * 1.28, 0, 1), np.clip(g * 1.28, 0, 1), np.clip(b * 1.28, 0, 1), (res, res))
    em = col3(gly * 0.55, gly * 0.4, gly * 0.12, (res, res))
    return alb, height, rough, em

def hide(res, u, v):
    # rough green-brown goblin / beast hide with warts, scars, darker spots
    n1 = n01(fbm(res, 1801, 5.0, 5, 0.55))
    n2 = n01(fbm(res, 1802, 24.0, 4, 0.5))
    n3 = n01(fbm(res, 1803, 2.4, 3, 0.5))
    rid = np.abs(fbm(res, 1804, 14.0, 3, 0.5))
    cell = np.clip(1.0 - rid * 3.0, 0, 1)
    wart = np.clip((n2 - 0.76) * 8.0, 0, 1)
    scar = crack_mask(res, 1805, 0.007, 3.5) * 0.8
    spot = np.clip((n3 - 0.55) * 3.0, 0, 1)
    base = 0.34 + 0.14 * (cell - 0.5) + 0.12 * (n1 - 0.5) + 0.06 * (n2 - 0.5)
    r = base * 0.92; g = base * 1.16; b = base * 0.72
    r, g, b = stain_layers(res, 1810, r, g, b, 0.55, 0.35, 0.35)
    r, g, b = tint(r, g, b, (0.20, 0.30, 0.10), spot * 0.45)
    r, g, b = tint(r, g, b, (0.70, 0.42, 0.36), scar * 0.7)
    r *= 1 - wart * 0.12; g *= 1 - wart * 0.12; b *= 1 - wart * 0.1
    height = 0.5 + 0.36 * (cell - 0.5) + 0.2 * wart - scar * 0.35 + 0.1 * (n2 - 0.5)
    rough = np.clip(0.74 + 0.2 * (cell - 0.5), 0.05, 1.0)
    alb = col3(np.clip(r * 1.32, 0, 1), np.clip(g * 1.32, 0, 1), np.clip(b * 1.32, 0, 1), (res, res))
    return alb, height, rough

def portal_disc(res=1024):
    u, v = grid(res)
    x = u - 0.5
    y = v - 0.5
    r = np.sqrt(x * x + y * y) * 2.0
    ang = np.arctan2(y, x)
    swirl = np.sin(ang * 5.0 + r * 14.0) * 0.5 + 0.5
    swirl2 = np.sin(ang * 9.0 - r * 22.0 + 1.3) * 0.5 + 0.5
    n = n01(fbm(res, 121, 6.0, 4, 0.5))
    n2 = n01(fbm(res, 122, 18.0, 3, 0.5))
    core = np.clip(1.0 - r * 1.05, 0, 1) ** 1.4
    arm = swirl ** 2.0 * 0.6 + swirl2 * 0.4
    ring = np.clip(1.0 - np.abs(r - 0.78) * 16.0, 0, 1)
    spikes = np.clip(1.0 - np.abs(np.mod(ang * 12.0 / math.pi, 2.0) - 1.0) * 4.0, 0, 1) * ring * 0.5
    rr = 0.24 + 0.48 * arm * core + 0.36 * core + 0.1 * (n - 0.5) + 0.35 * ring
    gg = 0.08 + 0.22 * arm * core + 0.18 * core + 0.06 * (n2 - 0.5) + 0.5 * ring
    bb = 0.55 + 0.42 * arm * core + 0.3 * core + 0.1 * (n - 0.5) + 0.5 * ring
    spk = np.clip((n2 - 0.76) * 6.0, 0, 1) * core
    rr = rr * (1 - spk) + 0.55 * spk
    gg = gg * (1 - spk) + 0.95 * spk
    bb = bb * (1 - spk) + 1.0 * spk
    rr = rr * (1 - spikes) + 0.4 * spikes
    gg = gg * (1 - spikes) + 0.95 * spikes
    bb = bb * (1 - spikes) + 1.0 * spikes
    a = np.clip((1.0 - r) * 4.0, 0, 1) * (0.55 + 0.45 * arm + 0.4 * core)
    rgba = np.stack([np.clip(rr, 0, 1), np.clip(gg, 0, 1), np.clip(bb, 0, 1), np.clip(a, 0, 1)], axis=2)
    return save("portal_disc.png", rgba)

def shadow_blob(res=256):
    u, v = grid(res)
    x = (u - 0.5) * 2.0
    y = (v - 0.5) * 2.0
    d = np.sqrt(x * x + y * y)
    a = np.clip(1.0 - d, 0, 1) ** 1.8
    rgba = np.stack([np.zeros_like(a), np.zeros_like(a), np.zeros_like(a), a], axis=2)
    return save("shadow_blob.png", rgba)

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    # name, fn, normal strength, sizes, emissive?
    specs = [
        ("stone_floor", stone_floor, 8.0, [512, 1024, 2048], False),
        ("stone_floor_v2", stone_floor_v2, 8.0, [512, 1024], True),
        ("stone_floor_runes", stone_floor_runes, 8.0, [512, 1024], True),
        ("stone_wall", stone_wall, 8.0, [512, 1024, 2048], False),
        ("stone_wall_v2", stone_wall_v2, 8.0, [512, 1024], True),
        ("dungeon_rock", dungeon_rock, 8.0, [512, 1024], False),
        ("dungeon_rock_v2", dungeon_rock_v2, 8.0, [512, 1024], False),
        ("dirt_ground", dirt_ground, 7.0, [512, 1024], False),
        ("dirt_ground_v2", dirt_ground_v2, 7.0, [512, 1024], True),
        ("metal_armor", metal_armor, 7.0, [512, 1024, 2048], False),
        ("metal_armor_v2", metal_armor_v2, 7.0, [512, 1024], True),
        ("weapon_steel", weapon_steel, 5.0, [512, 1024], False),
        ("weapon_steel_v2", weapon_steel_v2, 5.0, [512, 1024], False),
        ("cloth", cloth, 5.0, [512, 1024], False),
        ("cloth_v2", cloth_v2, 5.0, [512, 1024], False),
        ("leather", leather, 5.5, [512, 1024], False),
        ("leather_v2", leather_v2, 5.5, [512, 1024], False),
        ("wood", wood, 6.0, [512, 1024], False),
        ("wood_v2", wood_v2, 6.0, [512, 1024], True),
        ("boss_armor", boss_armor, 8.0, [512, 1024, 2048], True),
        ("boss_armor_v2", boss_armor_v2, 8.0, [512, 1024], True),
        ("gold_trim", gold_trim, 5.0, [512, 1024], False),
        ("gold_trim_v2", gold_trim_v2, 5.0, [512, 1024], False),
        ("rune_stone", rune_stone, 8.0, [512, 1024, 2048], True),
        ("crimson_plate", crimson_plate, 8.0, [512, 1024, 2048], True),
        ("shadow_silk", shadow_silk, 5.0, [512, 1024], True),
        ("arcane_cloth", arcane_cloth, 5.0, [512, 1024], True),
        ("hide", hide, 6.0, [512, 1024], False),
    ]
    only = sys.argv[2].split(",") if len(sys.argv) > 2 else None
    for name, fn, ns, sizes, em in specs:
        if only and name not in only:
            continue
        build(name, 1024, fn, ns, sizes, em)
    if not only:
        portal_disc()
        shadow_blob()
    tot = sum(os.path.getsize(os.path.join(OUT, f)) for f in os.listdir(OUT))
    print(f"total {tot/1e6:.1f} MB in {OUT}")
