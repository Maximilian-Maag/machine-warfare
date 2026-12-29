#!/usr/bin/env python3
"""Build the Machine Warfare room maps in Content/.

A room map is a cooked .upk whose name table is compressed (version 845/120,
PKG_StoreCompressed), so the payload cannot be edited in place. What is safe
is the whole file: the package's own name comes from the file name, not from
the data, so a straight copy under a new name is a valid package holding the
same room geometry, cameras and room actors.

The five rooms reuse vanilla interior geometry (Workshop, Proving Grounds,
Storage, Shadow Chamber, Psi Lab) under MW_ names. The facility templates in
X2StrategyElement_MachineWarfareFacilities.uc point MapName at these files
and keep the vanilla AnimMapName (the ambient staff-animation maps stay the
vanilla ones).

Run:  python3 tools/make_room_maps.py
"""
import os
import shutil

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
COOKED = os.path.expanduser(
    "~/Games/Steam/steamapps/common/XCOM 2/XCom2-WarOfTheChosen/XComGame/CookedPCConsole")
OUT = os.path.join(ROOT, "Content")

ROOMS = {
    "MW_MechaWorkshop_A": "AVG_Workshop_A",
    "MW_RefitBay_A": "AVG_ProvingGrounds_A",
    "MW_SalvageYard_A": "AVG_Storage_A",
    "MW_TestRange_A": "AVG_ShadowChamber_A",
    "MW_ControlRoom_A": "AVG_PsiLab_A",
}


def main():
    os.makedirs(OUT, exist_ok=True)
    for new, old in ROOMS.items():
        src = os.path.join(COOKED, old + ".upk")
        dst = os.path.join(OUT, new + ".upk")
        if not os.path.exists(src):
            raise SystemExit("missing source map " + src)
        shutil.copyfile(src, dst)
        print("%-22s <- %-22s %8d bytes" % (new + ".upk", old + ".upk", os.path.getsize(dst)))


if __name__ == "__main__":
    main()
