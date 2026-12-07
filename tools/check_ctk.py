#!/usr/bin/env python3
"""Parity verifier comparing Castle Totenkopf SDL (CTK) custom enemies, weapons,
ammo caps, armor/regeneration, and tile codes against totenkopf/TotenkopfSDLSourceCode.zip."""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# Exact 4-skill HP, base sprite, attack sound, death sound, and drop from wl_act2.cpp / wl_state.cpp
ENEMIES = {
    "CtkGuard": (None, [25, 35, 50, 75], "ctk/atkpistol", "ctk/grddeath", "CtkPistolDrop"),
    "CtkRifleman": ("ARIF", [25, 35, 50, 75], "ctk/atkkar98", "ctk/grddeath", "CtkKar98kDrop"),
    "CtkInfantry": ("AINF", [25, 35, 50, 75], "ctk/atkmp40", "ctk/grddeath", "CtkMP40Drop"),
    "CtkOfficer": (None, [25, 35, 50, 75], "ctk/atkpistol", "ctk/grddeath", "CtkPistolDrop"),
    "CtkOfficer2": ("AOF2", [25, 35, 50, 75], "ctk/atkmp40", "ctk/grddeath", "CtkMP40Drop"),
    "CtkSS": (None, [75, 100, 125, 150], "ctk/atkmp40", "ctk/grddeath", "CtkMP40Drop"),
    "CtkSSRifleman": ("ASSR", [75, 100, 125, 150], "ctk/atkkar98", "ctk/grddeath", "CtkKar98kDrop"),
    "CtkSSOfficer": ("ASOF", [75, 100, 125, 150], "ctk/atkmp40", "ctk/grddeath", "CtkMP40Drop"),
    "CtkSSOfficer2": ("ASO2", [75, 100, 125, 150], "ctk/atkpistol", "ctk/grddeath", "CtkPistol"),
    "CtkWaffenSS": ("AWAF", [150, 175, 200, 250], "ctk/atkstg44", "ctk/grddeath", "CtkSTG44Drop"),
    "CtkWaffenGas": ("AWFG", None, None, None, None),
    "CtkWaffenOfficer": ("AWFO", None, None, None, None),
    "CtkScientist": ("ASCI", [15, 25, 40, 55], "ctk/atkpistol", "ctk/grddeath", "CtkPistolDrop"),
    "CtkSniper": ("ASNP", [75, 100, 125, 150], "ctk/atkkar98", "ctk/heavydeath", "CtkSniperRifle"),
    "CtkMG42Guard": ("AMGG", [25, 35, 50, 75], "ctk/atkmg42", "ctk/grddeath", "CtkMountedMG42Pickup"),
    "CtkMG42SS": ("AMGS", [75, 100, 125, 150], None, None, None),
    "CtkMG42Waffen": ("AMGW", [150, 175, 200, 250], None, None, None),
    "CtkMechTrooper": ("AMST", [200, 300, 400, 500], "ctk/atkmg42", "ctk/mechdeath", "CtkMG42Drop"),
    "CtkPanzer": ("APNZ", [2000, 3000, 4000, 5000], "ctk/atkchaingun", "ctk/boss4death", "BlueKey"),
    "CtkDog": (None, [1, 1, 1, 1], "ctk/dogattack", "ctk/dogdeath", None),
    "CtkMutant": (None, [100, 125, 150, 175], "ctk/mutantfire", "ctk/mutantdeath", "CtkMP40"),
    "CtkHans": (None, [850, 950, 1050, 1200], "ctk/atkchaingun", "ctk/boss1death", "YellowKey"),
    "CtkSchabbs": (None, [850, 950, 1550, 2400], "ctk/mutantfire", "ctk/boss2death", "YellowKey"),
    "CtkFake": (None, [200, 300, 400, 500], "ctk/flamethrower", "ctk/heavydeath", "CtkFlamethrowerDrop"),
    "CtkGretel": (None, [200, 300, 400, 500], "ctk/atkchaingun", "ctk/heavydeath", "CtkChaingunDrop"),
    "CtkGift": (None, [200, 300, 400, 500], "ctk/missilefire", "ctk/heavydeath", "CtkPanzerschreckDrop"),
    "CtkFat": (None, [1450, 1550, 1650, 2000], "ctk/atkchaingun", "ctk/boss3death", "CtkBronzeKey"),
    "CtkHitlerMech": (None, [850, 950, 1050, 1200], "ctk/atkchaingun", "ctk/roar2", None),
    "CtkHitler": (None, [850, 950, 1050, 1200], "ctk/atkchaingun", "ctk/roar2", None),
}

AMMO = {
    "CtkRifleAmmo": (5, 100),
    "CtkFlameAmmo": (40, 200),
    "CtkChaingunAmmo": (80, 400),
    "CtkRocketAmmo": (1, 20),
    "CtkFlakAmmo": (20, 200),
}

WEAPONS = {
    "CtkPistol": ("WolfClip", 8, 2),
    "CtkDualPistol": ("WolfClip", 8, 2),
    "CtkMauser": ("WolfClip", 20, 3),
    "CtkDualMauser": ("WolfClip", 20, 3),
    "CtkKar98k": ("CtkRifleAmmo", 5, 4),
    "CtkSniperRifle": ("CtkRifleAmmo", 5, 4),
    "CtkMP40": ("WolfClip", 32, 5),
    "CtkDualMP40": ("WolfClip", 32, 5),
    "CtkSTG44": ("CtkRifleAmmo", 30, 6),
    "CtkFlamethrower": ("CtkFlameAmmo", 80, 7),
    "CtkMG42": ("CtkChaingunAmmo", 80, 8),
    "CtkChaingun": ("CtkChaingunAmmo", 80, 8),
    "CtkPanzerschreck": ("CtkRocketAmmo", 2, 9),
    "CtkFlakGun": ("CtkFlakAmmo", 100, 0),
}

KEY_TILES = {
    50: "CtkMP40",
    51: "CtkMauser",
    72: "CtkSniperRifle",
    73: "CtkSTG44",
    80: "CtkBronzeKey",
    81: "CtkElevatorKey",
    88: "CtkPistol",
    125: "CtkDeadSniper",
    224: "CtkSniper",
    225: "CtkAcidPool",
    226: "CtkLabMachine",
    227: "CtkElectrode",
    228: "CtkMG42Guard",
    229: "CtkMG42SS",
    230: "CtkMG42Waffen",
    250: "CtkPanzer",
    324: "CtkSSOfficerRandom",
    329: "CtkWaffenSSRandom",
    334: "CtkWaffenOfficer",
    339: "CtkScientistRandom",
    344: "CtkDeadDog",
    351: "CtkDeadWaffenOfc",
    354: "CtkWaffenGas",
    359: "CtkMechTrooper",
    360: "CtkFlakPart1",
    361: "CtkFlakPart2",
    362: "CtkFlakPart2",
    363: "CtkFlakAmmo",
    364: "CtkPowerArmor",
    365: "CtkHealingOrb",
    601: "CtkAmbHall",
    611: "CtkAmbExec2",
}


def parse_class(txt, cls):
    m = re.search(rf"class\s+{cls}\s*:\s*(\w+)\s*\{{(.*?)\n\}}", txt, re.S)
    return (m.group(1), m.group(2)) if m else (None, None)


def prop(body, name):
    m = re.search(rf"{name}\s+([^;]+);", body)
    return m.group(1).strip().strip('"') if m else None


def main():
    actors_zs = (ROOT / "Scripts" / "Custom" / "CtkActors.zs").read_text()
    weapons_zs = (ROOT / "Scripts" / "Custom" / "CtkWeapons.zs").read_text()
    custom_zs = (ROOT / "Scripts" / "Custom" / "WsjCustom.zs").read_text()
    tiles_txt = (ROOT / "Data" / "TileCodes" / "CTK.txt").read_text()
    problems = []

    for cls, (spr, hp, atk, dth, drp) in ENEMIES.items():
        _, body = parse_class(actors_zs, cls)
        if not body:
            problems.append(f"{cls}: missing in CtkActors.zs")
            continue
        if spr is not None and prop(body, r"ClassicBase\.BaseSprite") != spr:
            problems.append(f"{cls}: BaseSprite {prop(body, r'ClassicBase\.BaseSprite')!r} != {spr!r}")
        if hp is not None:
            got_hp = [int(x) for x in (prop(body, r"ClassicBase\.SkillHealth") or "0,0,0,0").split(",")]
            if got_hp != hp:
                problems.append(f"{cls}: SkillHealth {got_hp} != {hp}")
        if atk is not None and prop(body, "AttackSound") != atk:
            problems.append(f"{cls}: AttackSound {prop(body, 'AttackSound')!r} != {atk!r}")
        if dth is not None and prop(body, "DeathSound") != dth:
            problems.append(f"{cls}: DeathSound {prop(body, 'DeathSound')!r} != {dth!r}")
        if drp is not None and prop(body, "DropItem") != drp:
            problems.append(f"{cls}: DropItem {prop(body, 'DropItem')!r} != {drp!r}")

    if 'A_SpawnItemEx("CtkHitler")' not in actors_zs:
        problems.append("CtkHitlerMech: must spawn CtkHitler in Death state")

    for cls, (amt, cap) in AMMO.items():
        _, body = parse_class(weapons_zs, cls)
        if not body:
            problems.append(f"{cls}: missing in CtkWeapons.zs")
            continue
        if int(prop(body, r"Inventory\.Amount") or -1) != amt or int(prop(body, r"Inventory\.MaxAmount") or -1) != cap:
            problems.append(f"{cls}: Amount/MaxAmount mismatch")

    for cls, (atype, give, slot) in WEAPONS.items():
        _, body = parse_class(weapons_zs, cls)
        if not body:
            problems.append(f"{cls}: missing in CtkWeapons.zs")
            continue
        if prop(body, r"Weapon\.AmmoType") != atype:
            problems.append(f"{cls}: AmmoType mismatch")
        if int(prop(body, r"Weapon\.AmmoGive") or -1) != give:
            problems.append(f"{cls}: AmmoGive mismatch")
        if int(prop(body, r"Weapon\.SlotNumber") or -1) != slot:
            problems.append(f"{cls}: SlotNumber mismatch")

    if "ammo.MaxAmount = 200" not in custom_zs:
        problems.append("WsjCustomRules: missing CTK WolfClip MaxAmount = 200")
    if "(100 + arm) / 50" not in weapons_zs:
        problems.append("CtkArmorHandler: missing CTK TakeSpecialDamage armor formula")
    if "SetFade" in custom_zs:
        problems.append("WsjCustomRules: invented CTK fog must stay removed")

    m1 = re.search(r"\b1\s*\{(.*?)\}", tiles_txt, re.S)
    tile_map = {int(k): v for k, v in re.findall(r'(\d+)\s*=\s*"([^"]+)"', m1.group(1))} if m1 else {}
    for num, want in KEY_TILES.items():
        if tile_map.get(num) != want:
            problems.append(f"TileCodes/CTK.txt: tile {num} is {tile_map.get(num)!r}, expected {want!r}")

    # Check WSJ 5-tile runs 324..343 & 354..358 have exact N/E/S/W + Patrol-E args
    for base in (324, 329, 334, 339, 354):
        for off, ang, pat in [(0, 90, 0), (1, 0, 0), (2, 270, 0), (3, 180, 0), (4, 0, 1)]:
            if not re.search(rf"\b{base + off}\s*=\s*\"[^\"]+\",\s*1,\s*{ang},\s*{pat};", m1.group(1)):
                problems.append(f"TileCodes/CTK.txt: tile {base + off} missing exact (1, {ang}, {pat}) args")

    for p in problems:
        print("MISMATCH:", p)
    print(f"check_ctk: {len(ENEMIES)} enemies, {len(WEAPONS)} weapons, {len(AMMO)} ammo, {len(KEY_TILES)} key tiles -> {len(problems)} mismatch(es)")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
