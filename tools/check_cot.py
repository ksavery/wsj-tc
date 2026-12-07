#!/usr/bin/env python3
"""Parity verifier comparing Coming Of The Storm v2.pk3:decorate against Scripts/Custom/CotActors.zs.

Usage:
    python3 -I tools/check_cot.py [--source /path/to/coming-of-the-storm-lzwolf.zip]
"""

import argparse
import io
import re
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

ENEMY_PAIRS = [
    ("SSOfficer", "CotSSOfficer"),
    ("EliteSS", "CotEliteSS"),
    ("Wehrmacht", "CotWehrmacht"),
    ("EliteWehrmacht", "CotEliteWehrmacht"),
    ("Scientist2", "CotScientist"),
    ("Doctor", "CotDoctor"),
    ("MeleeMutant", "CotMeleeMutant"),
    ("SuperMutant", "CotSuperMutant"),
    ("Sniper", "CotSniper"),
    ("Enforcer", "CotEnforcer"),
    ("Ubermutant2", "CotUbermutant"),
    ("Colonel", "CotColonel"),
    ("OneEyed", "CotOneEyed"),
    ("Archpriest", "CotArchpriest"),
    ("Priest", "CotPriest"),
    ("HitscanPriest", "CotHitscanPriest"),
    ("Spectre2", "CotSpectre"),
    ("TotMutArmd", "CotTotMutArmd"),
    ("TotenMutant", "CotTotenMutant"),
    ("Devil", "CotDevil"),
]

DROP_MAP = {
    "NewClip": "WolfClip",
    "NewClipBox": "CotClipBox",
    "NewMachineGun": "CotMachineGun",
    "NewSTG": "CotSTG",
    "NewRifle": "CotRifle",
    "GoldKey": "YellowKey",
    "SilverKey": "BlueKey",
}

ACTION_NORM = {
    "a_look": "look",
    "a_chase": "chase",
    "a_nazichase": "chase",
    "a_facetarget": "face",
    "a_wolfattack": "shoot",
    "a_nazishoot": "shoot",
    "a_custommissile": "missile",
    "a_spawnprojectile": "missile",
    "a_meleeattack": "melee",
    "a_custommeleeattack": "melee",
    "a_fall": "fall",
    "a_noblocking": "fall",
    "a_scream": "scream",
    "a_spawnitemex": "spawn",
    "a_spawnitem": "spawn",
    "a_playsound": "sound",
    "a_startsound": "sound",
    "a_jump": "jump",
    "a_jumpifcloser": "jumpcloser",
    "a_explode": "explode",
    "a_alertmonsters": "alert",
    "a_dormant": "stop",
    "a_stop": "stop",
}


def parse_blocks(text, kw):
    out = {}
    pat = re.compile(rf'(?i)^\s*{kw}\s+(\w+)[^{{]*\{{', re.M)
    for m in pat.finditer(text):
        name = m.group(1)
        depth, i = 1, m.end()
        while i < len(text) and depth > 0:
            if text[i] == '{':
                depth += 1
            elif text[i] == '}':
                depth -= 1
            i += 1
        out[name] = text[m.end() : i - 1]
    return out


def extract_actions(body):
    m = re.search(r'(?i)states\s*\{(.*)\}', body, re.S)
    if not m:
        return []
    seq = []
    for raw in m.group(1).splitlines():
        l = re.sub(r'//.*', '', raw).strip()
        for fn in re.findall(r'\b(A_\w+)\b', l):
            norm = ACTION_NORM.get(fn.lower())
            if norm:
                # Collapse consecutive chase ticks (NOP A_Chase expanded to 1-tic frames)
                if norm == "chase" and seq and seq[-1] == "chase":
                    continue
                seq.append(norm)
    return seq


def parse_deco_props(body):
    hdr = re.split(r'(?i)\bstates\b', body, maxsplit=1)[0]
    p = {"flags": set()}
    for raw in hdr.splitlines():
        l = re.sub(r'//.*', '', raw).strip()
        if not l:
            continue
        if l.startswith(('+', '-')):
            fl = l.upper()
            if fl in ('+AMBUSH', '+DONTRIP', '-SOLID', '-COUNTKILL'):
                p["flags"].add(fl)
            continue
        m = re.match(r'^([\w.]+)\s+(.+)$', l)
        if m:
            p[m.group(1).lower()] = m.group(2).strip()
    return p


def parse_zs_props(body):
    m = re.search(r'(?i)default\s*\{(.*?)\}', body, re.S)
    hdr = m.group(1) if m else ""
    p = {"flags": set()}
    for raw in hdr.splitlines():
        l = re.sub(r'//.*', '', raw).strip().rstrip(';')
        if not l:
            continue
        if l.startswith(('+', '-')):
            fl = l.upper()
            if fl in ('+AMBUSH', '+DONTRIP', '-SOLID', '-COUNTKILL'):
                p["flags"].add(fl)
            continue
        mm = re.match(r'^([\w.]+)\s+(.+)$', l)
        if mm:
            p[mm.group(1).lower()] = mm.group(2).strip()
    return p


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--source", required=True, help="Coming of the Storm's release zip (coming-of-the-storm-lzwolf.zip)")
    args = ap.parse_args()

    with zipfile.ZipFile(args.source) as outer:
        pk3_bytes = outer.read("Coming Of The Storm v2.pk3")
    with zipfile.ZipFile(io.BytesIO(pk3_bytes)) as zf:
        deco_txt = zf.read("decorate").decode("latin1", "replace")

    zs_txt = (ROOT / "Scripts/Custom/CotActors.zs").read_text()

    deco_actors = parse_blocks(deco_txt, "actor")
    zs_classes = parse_blocks(zs_txt, "class")

    problems = []
    for dname, zname in ENEMY_PAIRS:
        if dname not in deco_actors:
            problems.append(f"{dname}: missing from decorate")
            continue
        if zname not in zs_classes:
            problems.append(f"{zname}: missing from CotActors.zs")
            continue
        dp = parse_deco_props(deco_actors[dname])
        zp = parse_zs_props(zs_classes[zname])

        # Health
        if "health" in dp:
            dh = [int(x.strip()) for x in dp["health"].split(",")]
            if len(dh) == 1:
                dh = dh * 4
            zh = [int(x.strip()) for x in zp.get("classicbase.skillhealth", "0,0,0,0").split(",")]
            if dh != zh:
                problems.append(f"{zname}: health {zh} != {dh}")

        # Speed (chase speed)
        if "speed" in dp:
            ds = float(dp["speed"].split(",")[-1].strip())
            zs = float(zp.get("speed", -1))
            if abs(ds - zs) > 0.01:
                problems.append(f"{zname}: speed {zs} != {ds}")

        # Points
        if "points" in dp and zp.get("classicbase.scoreamount") != dp["points"]:
            problems.append(f"{zname}: points {zp.get('classicbase.scoreamount')} != {dp['points']}")

        # Flags
        if dp["flags"] != zp["flags"]:
            problems.append(f"{zname}: flags {sorted(zp['flags'])} != {sorted(dp['flags'])}")

        # DropItem
        if "dropitem" in dp:
            dd = DROP_MAP.get(dp["dropitem"].split(",")[0].strip().strip('"'), dp["dropitem"].split(",")[0].strip().strip('"'))
            zd = zp.get("dropitem", "").strip('"')
            if dd != zd:
                problems.append(f"{zname}: dropitem {zd!r} != {dd!r}")

        # Sound presence
        for sk in ("seesound", "attacksound", "deathsound"):
            if sk in dp and sk not in zp:
                problems.append(f"{zname}: missing {sk} (decorate has {dp[sk]})")

        # Action sequence (skip inherited Enforcer/Colonel which inherit Wolf3D-TC HansGrosse/Giftmacher states)
        if dname not in ("Enforcer", "Colonel"):
            da = extract_actions(deco_actors[dname])
            za = extract_actions(zs_classes[zname])
            if da != za:
                problems.append(f"{zname}: actions {za} != {da}")

    if problems:
        for pr in problems:
            print("MISMATCH:", pr)
        print(f"{len(problems)} mismatch(es)")
        return 1
    print(f"check_cot: all {len(ENEMY_PAIRS)} COT enemies/bosses match decorate (0 mismatches)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
