#!/usr/bin/env python3
"""Gates 7.12 texture fix pass: the nine sets Instinct's 7.11 design read flagged.
Regenerates them into the given output dir. Original, offline (numpy + PIL).
Usage: python3 gen_textures_712.py <out_dir> [comma,list,of,sets]"""
import os, sys, math
import numpy as np
from PIL import Image

OUT = sys.argv[1] if len(sys.argv) > 1 else "/tmp/tex712"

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

def tile_slabs(res, u, v, nx, ny, jitter, mortar_w, seed):
    """Periodic Voronoi flagstones: returns (mort, bid, edge) in the same units as tile_bricks."""
    rng = np.random.default_rng(seed)
    px = (np.arange(nx)[None, :] + 0.5 + rng.uniform(-jitter, jitter, (ny, nx))) / nx
    py = (np.arange(ny)[:, None] + 0.5 + rng.uniform(-jitter, jitter, (ny, nx))) / ny
    cu = np.floor(u * nx).astype(np.int32)
    cv = np.floor(v * ny).astype(np.int32)
    d1 = np.full((res, res), 9.0, np.float32)
    d2 = np.full((res, res), 9.0, np.float32)
    sid = np.zeros((res, res), np.float32)
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            wx = cu + dx
            wy = cv + dy
            sx = np.floor_divide(wx, nx)
            sy = np.floor_divide(wy, ny)
            jx = wx - sx * nx
            jy = wy - sy * ny
            X = px[jy, jx] + sx
            Y = py[jy, jx] + sy
            d = np.sqrt((X - u) ** 2 + (Y - v) ** 2).astype(np.float32)
            closer = d < d1
            d2 = np.where(closer, d1, np.minimum(d2, d))
            sid = np.where(closer, (jy * nx + jx).astype(np.float32), sid)
            d1 = np.where(closer, d, d1)
    edge = d2 - d1
    mort = np.clip(1.0 - edge / (2.0 * mortar_w), 0.0, 1.0)
    mort = mort * mort * (3.0 - 2.0 * mort)
    bid = np.mod(sid * 7.13 + 0.37, 1.0)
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
    ond = seg[cj, ci, np.clip(gj + 1, 0, 2), gi] > 0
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
    # irregular flagstone slabs (periodic Voronoi), mortar joints, stains, wear, moss
    mort, bid, edge = tile_slabs(res, u, v, 4, 3, 0.30, 0.011, 17)
    n1 = n01(fbm(res, 11, 7.0, 5, 0.56))
    n2 = n01(fbm(res, 12, 26.0, 4, 0.5))
    n3 = n01(fbm(res, 13, 2.6, 3, 0.5))
    crack = crack_mask(res, 15, 0.016, 2.0) * (1 - mort)
    crack2 = crack_mask(res, 16, 0.008, 4.0) * (1 - mort)
    moss = np.clip((n3 - 0.58) * 3.2, 0, 1) * np.clip(1.0 - edge * 16.0, 0, 1) * 0.55
    wear = np.clip(1.0 - edge * 22.0, 0, 1) * (0.4 + 0.6 * n2) * 0.26
    warmb = np.mod(bid * 3.7, 1.0)
    base = 0.54 + 0.22 * (bid - 0.5) + 0.12 * (n1 - 0.5) + 0.07 * (n2 - 0.5)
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
    mort, bid, edge = tile_slabs(res, u, v, 4, 3, 0.28, 0.010, 217)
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
    mort, bid, edge = tile_slabs(res, u, v, 4, 2, 0.26, 0.010, 317)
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

def weapon_steel(res, u, v):
    # dark oiled steel: one tight diagonal sheen band, fine brushed grain, subtle fuller grooves
    n1 = n01(fbm(res, 62, 5.0, 4, 0.5))
    n2 = n01(fbm(res, 63, 30.0, 3, 0.5))
    grain = np.sin((u + v * 0.18) * 2.0 * math.pi * 52.0 + fbm(res, 61, 6.0, 3) * 1.6) * 0.5 + 0.5
    ph = np.mod(u + v * 0.6, 1.0)
    sheen = np.exp(-((ph - 0.5) ** 2) / 0.0012)          # tight directional highlight
    sheen2 = np.exp(-((ph - 0.5) ** 2) / 0.010) * 0.30   # faint halo around it
    fuller = np.exp(-((np.mod(u, 0.5) - 0.25) ** 2) / 0.0012) * 0.6
    scr = np.clip(crack_mask(res, 64, 0.003, 14.0) * 0.85, 0, 1)
    base = 0.40 + 0.03 * (grain - 0.5) + 0.09 * (n1 - 0.5) + 0.025 * (n2 - 0.5)
    r = base * 0.94; g = base * 0.99; b = base * 1.06
    r -= fuller * 0.13; g -= fuller * 0.13; b -= fuller * 0.11
    lit = (sheen + sheen2) * (0.72 + 0.28 * n1)
    r += lit * 0.34; g += lit * 0.35; b += lit * 0.37
    r += scr * 0.09; g += scr * 0.09; b += scr * 0.10
    r, g, b = stain_layers(res, 800, r, g, b, 0.22, 0.30, 0.16)
    height = 0.5 - fuller * 0.35 + 0.06 * (grain - 0.5) + 0.05 * scr
    rough = np.clip(0.30 + 0.14 * (n1 - 0.5) + 0.16 * fuller - 0.16 * (sheen + sheen2) + 0.18 * scr, 0.04, 1.0)
    alb = col3(np.clip(r * 1.12, 0, 1), np.clip(g * 1.12, 0, 1), np.clip(b * 1.12, 0, 1), (res, res))
    return alb, height, rough

def weapon_steel_v2(res, u, v):
    # folded damascus steel: soft flowing bands on a dark base, low noise, no red bands
    n1 = n01(fbm(res, 811, 4.0, 4, 0.5))
    dam = np.sin((u * 5.0 + fbm(res, 813, 3.5, 3, 0.5) * 1.6) * 2.0 * math.pi) * 0.5 + 0.5
    dam2 = np.sin((v * 2.0 + fbm(res, 814, 4.0, 3, 0.5) * 1.2) * 2.0 * math.pi) * 0.5 + 0.5
    patt = 0.6 * dam + 0.4 * dam2
    scr = np.clip(crack_mask(res, 815, 0.0025, 11.0) * 0.7, 0, 1)
    base = 0.40 + 0.10 * (patt - 0.5) + 0.06 * (n1 - 0.5)
    r = base * 1.0; g = base * 0.96; b = base * 1.06
    r += scr * 0.10; g += scr * 0.10; b += scr * 0.11
    r, g, b = stain_layers(res, 820, r, g, b, 0.20, 0.28, 0.16)
    height = 0.5 + 0.14 * (patt - 0.5) + 0.05 * scr
    rough = np.clip(0.28 + 0.14 * (patt - 0.5) + 0.16 * scr, 0.04, 1.0)
    alb = col3(np.clip(r * 1.18, 0, 1), np.clip(g * 1.18, 0, 1), np.clip(b * 1.18, 0, 1), (res, res))
    return alb, height, rough

def leather(res, u, v):
    rid = np.abs(fbm(res, 81, 18.0, 3, 0.5))
    cell = np.clip(1.0 - rid * 3.4, 0, 1)
    crease = crack_mask(res, 82, 0.011, 2.2)
    n1 = n01(fbm(res, 83, 4.0, 4, 0.5))
    n2 = n01(fbm(res, 84, 26.0, 3, 0.5))
    base = 0.50 + 0.14 * (cell - 0.5) + 0.11 * (n1 - 0.5) + 0.05 * (n2 - 0.5)
    r = base * 1.18; g = base * 0.94; b = base * 0.78
    r, g, b = stain_layers(res, 1000, r, g, b, 0.55, 0.35, 0.3)
    r *= 1 - crease * 0.55; g *= 1 - crease * 0.55; b *= 1 - crease * 0.55
    height = 0.5 + 0.44 * (cell - 0.5) - crease * 0.35 + 0.1 * (n2 - 0.5)
    rough = np.clip(0.58 + 0.26 * (cell - 0.5) + 0.1 * n1, 0.05, 1.0)
    alb = col3(np.clip(r * 1.24, 0, 1), np.clip(g * 1.24, 0, 1), np.clip(b * 1.24, 0, 1), (res, res))
    return alb, height, rough

def leather_v2(res, u, v):
    # dark worn brown leather with strap bands and sparse steel studs (no dash rows)
    rid = np.abs(fbm(res, 1011, 20.0, 3, 0.5))
    cell = np.clip(1.0 - rid * 3.3, 0, 1)
    crease = crack_mask(res, 1012, 0.012, 2.4)
    n1 = n01(fbm(res, 1013, 4.5, 4, 0.5))
    n2 = n01(fbm(res, 1014, 24.0, 3, 0.5))
    band = np.clip(1.0 - np.abs(np.mod(v * 3.0, 1.0) - 0.5) * 14.0, 0, 1)
    stud = np.zeros_like(u)
    for k in range(4):
        uc = (k + 0.5) / 4.0
        for vv in (1.0 / 6.0, 0.5, 5.0 / 6.0):
            du = u - uc; dv2 = v - vv
            d = np.sqrt(du * du + dv2 * dv2)
            stud = np.maximum(stud, np.clip(1.0 - d / 0.016, 0, 1))
    stud = stud * stud
    base = 0.30 + 0.12 * (cell - 0.5) + 0.09 * (n1 - 0.5) + 0.04 * (n2 - 0.5) + 0.07 * band
    r = base * 1.32; g = base * 0.98; b = base * 0.74
    r, g, b = stain_layers(res, 1100, r, g, b, 0.45, 0.30, 0.30)
    r *= 1 - crease * 0.55; g *= 1 - crease * 0.55; b *= 1 - crease * 0.55
    r, g, b = tint(r, g, b, (0.58, 0.58, 0.64), stud * 0.85)
    height = 0.5 + 0.4 * (cell - 0.5) - crease * 0.3 + 0.10 * band + 0.35 * stud
    rough = np.clip(0.56 + 0.24 * (cell - 0.5) + 0.06 * n1 - 0.25 * stud, 0.05, 1.0)
    alb = col3(np.clip(r * 1.20, 0, 1), np.clip(g * 1.20, 0, 1), np.clip(b * 1.20, 0, 1), (res, res))
    return alb, height, rough

def boss_armor(res, u, v):
    # dark lacquered boss plates: overlapping lames, dark seams with a bronze lip, rivets, ember cracks
    n1 = n01(fbm(res, 101, 5.0, 4, 0.5))
    n2 = n01(fbm(res, 102, 22.0, 3, 0.5))
    yv = np.mod(v, 0.5)
    dy = np.minimum(yv, 0.5 - yv)
    seam = np.clip(1.0 - dy / 0.020, 0, 1)                 # narrow groove at v = 0 / 0.5
    bevel = np.clip(1.0 - np.abs(yv - 0.030) / 0.022, 0, 1)  # thin lip above the seam
    riv = np.zeros_like(u)
    for k in range(6):
        uc = (k + 0.5) / 6.0
        for vv in (0.075, 0.575):
            du = u - uc; dv2 = v - vv
            d = np.sqrt(du * du + dv2 * dv2)
            riv = np.maximum(riv, np.clip(1.0 - d / 0.014, 0, 1))
    riv = riv * riv
    cracks = crack_mask(res, 103, 0.012, 3.0)
    ember = cracks * np.clip((n1 - 0.3) * 2.0, 0, 1)
    base = 0.16 + 0.08 * (n1 - 0.5) + 0.05 * (n2 - 0.5) + 0.04 * bevel
    r = base * 0.88; g = base * 0.94; b = base * 1.22
    r, g, b = stain_layers(res, 1200, r, g, b, 0.4, 0.55, 0.3)
    r *= 1 - seam * 0.75; g *= 1 - seam * 0.75; b *= 1 - seam * 0.75
    r, g, b = tint(r, g, b, (0.70, 0.52, 0.22), bevel * 0.35)
    r, g, b = tint(r, g, b, (0.62, 0.64, 0.72), riv * 0.85)
    r, g, b = tint(r, g, b, (1.0, 0.38, 0.12), ember)
    height = 0.5 - 0.5 * seam + 0.22 * bevel + 0.30 * riv - 0.5 * cracks + 0.06 * (n2 - 0.5) + 0.08 * (n1 - 0.5)
    rough = np.clip(0.26 + 0.2 * (n1 - 0.5) + 0.3 * seam + 0.2 * cracks - 0.2 * bevel, 0.05, 1.0)
    alb = col3(np.clip(r * 1.2, 0, 1), np.clip(g * 1.2, 0, 1), np.clip(b * 1.2, 0, 1), (res, res))
    em = col3(ember * 1.0, ember * 0.4, ember * 0.12, (res, res))
    return alb, height, rough, em

def gold_trim(res, u, v):
    # dark antique bronze trim: two narrow raised rails per tile with a thin highlight, sparse studs
    n1 = n01(fbm(res, 111, 6.0, 4, 0.5))
    n2 = n01(fbm(res, 112, 26.0, 3, 0.5))
    dv = np.mod(v, 0.5)
    dv = np.minimum(dv, 0.5 - dv)                       # 0 on the rail centre, 0.25 mid-panel
    rail = np.clip(1.0 - dv / 0.085, 0, 1)
    rail = rail * rail * (3.0 - 2.0 * rail)
    spec = np.clip(1.0 - dv / 0.018, 0, 1) ** 2.2       # narrow specular ridge only
    stud = np.zeros_like(u)
    for k in range(5):
        uc = (k + 0.5) / 5.0
        for vv in (0.0, 0.5):
            du = (u - uc + 0.5) % 1.0 - 0.5
            dv2 = (v - vv + 0.5) % 1.0 - 0.5
            d = np.sqrt(du * du + dv2 * dv2)
            stud = np.maximum(stud, np.clip(1.0 - d / 0.020, 0, 1))
    stud = stud * stud
    scr = np.clip(crack_mask(res, 113, 0.004, 8.0) * 1.1, 0, 1)
    base = 0.26 + 0.10 * rail + 0.05 * (n1 - 0.5) + 0.03 * (n2 - 0.5)
    r = base * 1.30; g = base * 0.94; b = base * 0.34
    r, g, b = stain_layers(res, 1300, r, g, b, 0.28, 0.30, 0.28)
    hi = spec * (0.75 + 0.25 * n1)
    r += hi * 0.42; g += hi * 0.34; b += hi * 0.14
    r += scr * 0.07; g += scr * 0.06; b += scr * 0.04
    r, g, b = tint(r, g, b, (0.88, 0.70, 0.34), stud * 0.85)
    height = 0.5 + 0.42 * rail + 0.30 * stud - 0.12 * scr
    rough = np.clip(0.34 + 0.20 * (n1 - 0.5) + 0.30 * (1.0 - rail) + 0.15 * scr - 0.18 * spec, 0.05, 1.0)
    alb = col3(np.clip(r * 1.10, 0, 1), np.clip(g * 1.10, 0, 1), np.clip(b * 1.10, 0, 1), (res, res))
    return alb, height, rough


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    # name, fn, normal strength, sizes, emissive?
    specs = [
        ("stone_floor", stone_floor, 8.0, [512, 1024, 2048], False),
        ("stone_floor_v2", stone_floor_v2, 8.0, [512, 1024], True),
        ("stone_floor_runes", stone_floor_runes, 8.0, [512, 1024], True),
        ("weapon_steel", weapon_steel, 5.0, [512, 1024], False),
        ("weapon_steel_v2", weapon_steel_v2, 5.0, [512, 1024], False),
        ("leather", leather, 5.5, [512, 1024], False),
        ("leather_v2", leather_v2, 5.5, [512, 1024], False),
        ("boss_armor", boss_armor, 8.0, [512, 1024, 2048], True),
        ("gold_trim", gold_trim, 5.0, [512, 1024], False),
    ]
    only = sys.argv[2].split(",") if len(sys.argv) > 2 else None
    for name, fn, ns, sizes, em in specs:
        if only and name not in only:
            continue
        build(name, 1024, fn, ns, sizes, em)
    tot = sum(os.path.getsize(os.path.join(OUT, f)) for f in os.listdir(OUT))
    print(f"total {tot/1e6:.1f} MB in {OUT}")
