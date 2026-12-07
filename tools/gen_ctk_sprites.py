#!/usr/bin/env python3
"""Name CTK's custom enemy, boss, prop, and HUD weapon sprite blocks in
Data/GraphicMaps/CTK.txt, AnimDefs.CTK.txt, and Textures.CTK.txt from the exact
compiled sprite indices verified in totenkopf/Wolf4SDL.exe."""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# 49-frame Guard-layout soldier (E1-8 stand, A-D walk 8-rot, J1 pain1, K-M die1-3, F1 pain2, N0 dead, G1-I1 shoot1-3)
GUARD = (
    [f"E{r}" for r in range(1, 9)]
    + [f"{l}{r}" for l in "ABCD" for r in range(1, 9)]
    + ["J0", "K0", "L0", "M0", "F0", "N0", "G0", "H0", "I0"]
)

# 41-frame Mech-Trooper (A0 dormant, B1-E8 walk W1-4 8-rot, F0-I0 die1-4, J0 dead, K0-M0 shoot1-3)
MST = (
    ["A0"]
    + [f"{l}{r}" for l in "BCDE" for r in range(1, 9)]
    + ["F0", "G0", "H0", "I0", "J0", "K0", "L0", "M0"]
)


def seq(n):
    return [f"{chr(65 + i)}0" for i in range(n)]


# (prefix, first sprite index in VSWAP.CTK, frame list, is_hud)
BLOCKS = [
    # Stationary Sniper & animated props (288..302)
    ("ASNP", 288, seq(9), False),
    ("AS52", 297, seq(2), False),
    ("AACD", 299, seq(2), False),
    ("AELC", 301, seq(2), False),
    # Panzer Boss (446..457: launch A, W1-4 B-E, shoot1-3 F-H, dead I, die1-3 J-L)
    ("APNZ", 446, seq(12), False),
    # Custom 49-frame soldier variants & stationary MG42 gunners (503..1304)
    ("AGR2", 503, GUARD, False),
    ("ARIF", 552, GUARD, False),
    ("AINF", 601, GUARD, False),
    ("AIN2", 650, GUARD, False),
    ("AOF2", 699, GUARD, False),
    ("AMGG", 748, seq(9), False),
    ("ASSR", 796, GUARD, False),
    ("ASS2", 845, GUARD, False),
    ("ASOF", 894, GUARD, False),
    ("ASO2", 943, GUARD, False),
    ("AMGS", 993, seq(9), False),
    ("ASCI", 1002, GUARD, False),
    ("ASC2", 1051, GUARD, False),
    ("AWAF", 1100, GUARD, False),
    ("AWA2", 1149, GUARD, False),
    ("AWFG", 1198, GUARD, False),
    ("AWFO", 1247, GUARD, False),
    ("AMGW", 1296, seq(9), False),
    # Mech-Trooper (1355..1395)
    ("AMST", 1355, MST, False),
    # All 15 player HUD weapons (_weaponscale @ 0x43f6d0, exact compiled indices)
    ("AKNF", 1513, seq(5), True),   # Knife
    ("APIS", 1518, seq(5), True),   # Pistol
    ("ADPI", 1523, seq(7), True),   # Dual Pistol
    ("AMAU", 1530, seq(5), True),   # Mauser
    ("ADMA", 1535, seq(5), True),   # Dual Mauser
    ("AK98", 1540, seq(12), True),  # Kar98k
    ("ASCP", 1552, seq(12), True),  # Scoped Kar98k
    ("AMP4", 1565, seq(5), True),   # MP40
    ("ADMP", 1570, seq(5), True),   # Dual MP40
    ("ASTG", 1575, seq(5), True),   # STG44
    ("AFLM", 1580, seq(5), True),   # Flamethrower
    ("AM42", 1585, seq(5), True),   # MG42
    ("ACHG", 1590, seq(5), True),   # Chaingun
    ("APZS", 1595, seq(7), True),   # Panzerschreck
    ("AFLK", 1602, seq(5), True),   # Flak Gun
]


def main():
    gm_path = ROOT / "Data" / "GraphicMaps" / "CTK.txt"
    gm = gm_path.read_text()
    a = gm.index("Sprites")
    names = re.findall(r'"([A-Z0-9]{4}[A-Z][0-8])"', gm[a:])
    assert len(names) == 1612, f"expected 1612 CTK sprites, got {len(names)}"
    default = [f"A{i // 26:03d}{chr(65 + i % 26)}0" for i in range(len(names))]
    new = list(default)
    hud_names = set()
    used = {}
    for prefix, start, frames, is_hud in BLOCKS:
        for k, fr in enumerate(frames):
            idx = start + k
            assert idx not in used, f"overlap at sprite {idx}: {used[idx]} vs {prefix}{fr}"
            used[idx] = prefix + fr
            new[idx] = prefix + fr
            if is_hud:
                hud_names.add(prefix + fr)
    assert len(set(new)) == len(new), "duplicate sprite names"

    ren = {names[i]: new[i] for i in range(len(names)) if names[i] != new[i]}
    if ren:
        pat = re.compile(
            r'(?<![A-Z0-9])('
            + "|".join(re.escape(k) for k in sorted(ren, key=len, reverse=True))
            + r')(?![A-Z0-9])'
        )
        gm_path.write_text(gm[:a] + pat.sub(lambda m: ren[m.group(1)], gm[a:]))
        ad_path = ROOT / "AnimDefs.CTK.txt"
        ad_txt = pat.sub(lambda m: ren[m.group(1)], ad_path.read_text())
    else:
        ad_path = ROOT / "AnimDefs.CTK.txt"
        ad_txt = ad_path.read_text()

    out_lines = []
    for line in ad_txt.splitlines():
        m = re.match(r'^canvastexture\s+"([A-Z0-9]{6})"\s+64\s+64\s+translucent\s+offset\s+.*$', line)
        if m and m.group(1) in hud_names:
            out_lines.append(f'canvastexture "{m.group(1)}" 64 64 translucent offset -128 -97')
        else:
            out_lines.append(line)
    ad_path.write_text("\n".join(out_lines) + "\n")

    tex_lines = ["// Textures.CTK: Sprite namespace declarations for all 1612 VSWAP.CTK sprites"]
    for nm in new:
        tex_lines.append(f'Sprite {nm}, 64, 64 {{ }}')
    (ROOT / "Textures.CTK.txt").write_text("\n".join(tex_lines) + "\n")
    print(f"renamed {len(ren)} sprite frames, wrote Textures.CTK.txt ({len(new)} sprites)")


if __name__ == "__main__":
    main()
