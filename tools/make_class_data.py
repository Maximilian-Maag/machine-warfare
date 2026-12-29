#!/usr/bin/env python3
"""Generate Config/XComClassData.ini: the machine soldier classes and their
Long War-style ability trees.

Each class gets four ability slots per rank (seven ranks, squaddie to colonel).
The first two slots are the free pick the promotion screen offers; the two
extra slots are bought with Ability Points in the Training Centre, which is
the WotC ability-tree screen that draws up to four branches per rank.

Run from the repo root:  python3 tools/make_class_data.py
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "Config" / "XComClassData.ini"
SDK_CLASS_DATA = Path.home() / (
    "Games/Steam/steamapps/common/XCOM 2 War of the Chosen SDK/"
    "XComGame/Config/XComClassData.ini"
)

RANKS = ["squaddie", "corporal", "sergeant", "lieutenant", "captain", "major", "colonel"]

# Four abilities per rank: the first two are the promotion choice, the other
# two are Ability Point purchases (see the header comment).
TREES = {
    "MW_Gremlin": [
        ["AidProtocol", "IntrusionProtocol", "CombatProtocol", "MedicalProtocol"],
        ["RevivalProtocol", "HaywireProtocol", "ScanningProtocol", "CoveringFire"],
        ["FieldMedic", "ThreatAssessment", "EverVigilant", "Sentinel"],
        ["RestorativeMist", "CapacitorDischarge", "Suppression", "HoloTargeting"],
        ["Bombard", "Repair", "Fuse", "Shredder"],
        ["AbsorptionField", "HunterProtocol", "Rainmaker", "Salvo"],
        ["Nova", "Sacrifice", "Bulwark", "Overdrive"],
    ],
    "MW_Drone": [
        ["CombatProtocol", "IntrusionProtocol", "ScanningProtocol", "CoveringFire"],
        ["Phantom", "Shadowstep", "LightningReflexes", "Stealth"],
        ["Shadowstrike", "Implacable", "RunAndGun", "DeepCover"],
        ["LongWatch", "Squadsight", "Deadeye", "KillZone"],
        ["ChainShot", "HailOfBullets", "DeathFromAbove", "Suppression"],
        ["ReturnFire", "Untouchable", "RapidFire", "BulletShred"],
        ["Reaper", "ActiveCamo", "HunterProtocol", "AbsorptionField"],
    ],
    "MW_MEC": [
        ["Shredder", "Bulwark", "Arsenal", "Overdrive"],
        ["AdaptiveAim", "Strike", "Intimidate", "WreckingBall"],
        ["Rainmaker", "Bombard", "HeavyOrdnance", "BlastPadding"],
        ["Shrapnel", "VolatileMix", "Suppression", "Demolition"],
        ["HailOfBullets", "SaturationFire", "Salvo", "ChainShot"],
        ["AbsorptionField", "HunterProtocol", "Repair", "BulletShred"],
        ["Nova", "Sacrifice", "KillZone", "RapidFire"],
    ],
    "MW_Heavy": [
        ["RobotImmunities", "Bulwark", "Overdrive", "Arsenal"],
        ["Strike", "Intimidate", "WreckingBall", "AdaptiveAim"],
        ["BlastPadding", "Rainmaker", "Bombard", "Shredder"],
        ["HeavyOrdnance", "Shrapnel", "Suppression", "VolatileMix"],
        ["Salvo", "HailOfBullets", "Demolition", "ChainShot"],
        ["AbsorptionField", "HunterProtocol", "Repair", "Sentinel"],
        ["Sacrifice", "Nova", "EverVigilant", "CoveringFire"],
    ],
    "MW_Camo": [
        ["Shadowstep", "Phantom", "Stealth", "Shadowstrike"],
        ["Deadeye", "LightningReflexes", "Implacable", "DeepCover"],
        ["RunAndGun", "Squadsight", "LongWatch", "KillZone"],
        ["Untouchable", "DeathFromAbove", "SteadyHands", "ReturnFire"],
        ["RapidFire", "BulletShred", "ChainShot", "HailOfBullets"],
        ["ActiveCamo", "Reaper", "HunterProtocol", "AbsorptionField"],
        ["Nova", "Sacrifice", "Suppression", "Shredder"],
    ],
    "MW_Shiv": [
        ["Overdrive", "Shredder", "Arsenal", "RobotImmunities"],
        ["Bulwark", "AdaptiveAim", "Strike", "Intimidate"],
        ["WreckingBall", "Rainmaker", "Bombard", "Repair"],
        ["HeavyOrdnance", "BlastPadding", "Salvo", "Suppression"],
        ["HailOfBullets", "SaturationFire", "Demolition", "Shrapnel"],
        ["AbsorptionField", "HunterProtocol", "Sentinel", "CoveringFire"],
        ["Nova", "Sacrifice", "RapidFire", "KillZone"],
    ],
}


def slot_map() -> dict[str, str]:
    """Vanilla ApplyToWeaponSlot per ability, so weapon skills keep their slot."""
    text = SDK_CLASS_DATA.read_text(errors="ignore")
    out: dict[str, str] = {}
    for name, rest in re.findall(r'AbilityName="([A-Za-z0-9_]+)"([^)]*)\)', text):
        m = re.search(r"eInvSlot_[A-Za-z]+", rest)
        if m and name not in out:
            out[name] = m.group(0)
    return out


def parse_current(path: Path):
    """First block per class: header lines and the per-rank stat progressions."""
    text = path.read_bytes().decode("utf-8").replace("\r\n", "\n")
    blocks: dict[str, str] = {}
    for part in re.split(r"(?m)^(?=\[)", text)[1:]:
        m = re.match(r"\[(\S+) X2SoldierClassTemplate\]", part)
        if m and m.group(1) not in blocks:
            blocks[m.group(1)] = part
    out = {}
    for cls, part in blocks.items():
        cut = re.search(r"(?m)^\+?SoldierRanks=", part)
        header = (part[: cut.start()] if cut else part).rstrip("\n").split("\n")
        stats = re.findall(r"aStatProgression=(\(\(.*?\)\))", part, re.S)
        out[cls] = (header, stats)
    return out


def build() -> int:
    slots = slot_map()
    current = parse_current(OUT)
    lines: list[str] = [
        "; Machine Warfare: soldier class definitions (generated by",
        "; tools/make_class_data.py - edit the tables there, not this file).",
        ";",
        "; Every class carries four ability slots per rank. The first two are the",
        "; promotion choice; the last two are bought with Ability Points in the",
        "; Training Centre, whose ability-tree screen shows four branches per rank.",
        "",
    ]
    problems = 0
    for cls, ranks in TREES.items():
        header, stats = current[cls]
        if len(ranks) != len(RANKS) or len(stats) != len(RANKS):
            print(f"{cls}: expected {len(RANKS)} ranks, got {len(ranks)}/{len(stats)}")
            problems += 1
            continue
        flat = [a for row in ranks for a in row]
        if len(set(flat)) != len(flat):
            print(f"{cls}: duplicate ability in tree")
            problems += 1
        body = [h for h in header if not h.startswith("BaseAbilityPointsPerPromotion")
                and not h.startswith("AbilityPointsIncrementPerPromotion")]
        while body and (body[-1].startswith(";") or not body[-1].strip()):
            body.pop()
        # push the colon into the block before the rank lines
        idx = next(i for i, h in enumerate(body) if h.startswith("RequiredCharacterClass")
                   or h.startswith("bHasClassMovie"))
        body[idx:idx] = [
            "BaseAbilityPointsPerPromotion=5",
            "AbilityPointsIncrementPerPromotion=1",
        ]
        lines.extend(body)
        lines.append("")
        for rank, row, stat in zip(RANKS, ranks, stats):
            lines.append(f"; {rank}")
            lines.append("+SoldierRanks=(AbilitySlots=(" + "\\")
            for k, ability in enumerate(row):
                tail = "), \\" if k < len(row) - 1 else "), \\"
                slot = slots.get(ability)
                if slot:
                    lines.append(f'\t\t\t\t\t\t\t (AbilityType=(AbilityName="{ability}", ApplyToWeaponSlot={slot}){tail}')
                else:
                    lines.append(f'\t\t\t\t\t\t\t (AbilityType=(AbilityName="{ability}"){tail}')
            lines.append(f"\t\t\t   aStatProgression={stat}))")
            lines.append("")
        lines.append("")
        print(f"{cls}: 7 ranks x 4 abilities = {len(flat)} abilities")
    OUT.write_bytes(("\r\n".join(lines) + "\r\n").encode("utf-8"))
    return problems


if __name__ == "__main__":
    sys.exit(1 if build() else 0)
