# Machine Warfare

An XCOM 2: War of the Chosen overhaul in which the
soldier roster is entirely machines: SPARKs, SHIVs, MECs, drones and rebuilt
enemy hardware. No human soldiers.

Status: **early implementation**. The design is settled through discussion;
the first code slice (the Third Arm manipulator item) is in the repo. The rules
live in [DESIGN.md](DESIGN.md).

## What this is

- The rookie pool is replaced by a random mix of tier-1 machines, including
  one special Gremlin that carries the manipulator needed for every
  human-interaction in the campaign (X4 charges, the Blacksite vial, the
  stasis suit).
- Frames come in heavy / standard / light / camo variants that trade
  protection for module slots and stealth, across three locomotion families
  (walking, driving, flying).
- Modules are built at a Mecha Workshop; facilities grant capabilities and
  bonuses.
- Enemies are recycled: kill, autopsy, rebuild at the Proving Ground. Rebuilt
  machines can mount a Trojan disguise that makes them indistinguishable from
  their own kind until they attack — a one-turn race against a scanner that
  verifies them.

## Repository layout

    DESIGN.md     the settled rules and the decisions
    MODULES.md    what the Mecha Workshop produces and what each slot buys
    SALVAGE.md    which enemy becomes which frame
    Src/          UnrealScript sources (package MachineWarfare)
    Config/       mod config (DLC info registration)
    Localization/ item and tech strings
    Makefile      check / package / install
    LICENSE       MIT

## Building

Building needs the Windows SDK for War of the Chosen — Steam app 602410,
"XCOM 2 War of the Chosen Development Tools" (1.6 GB, free under Library >
Tools for owners of the game). That is the SDK `make build` targets; its
DLC_3/TLE packages are what the game loads. The base-game SDK (app 299990,
"XCOM 2 Development Tools") is not needed for this mod. The game runs under
Proton here, so the SDK's script compiler (the UnrealEd `make` commandlet) is
run through the same Proton install.

    make check     sanity-check the mod files and localisation strings
    make build     compile Src/MachineWarfare/Classes into build/MachineWarfare.u
    make package   build dist/MachineWarfare.zip (includes the .u if built)
    make install   unzip into the game's Mods directory
    make clean     drop dist/ and build/

`make build` copies the .uc files into the SDK's `Development/Src/` tree,
registers the package in the SDK's `XComGame/Config/XComEngine.ini`
(`EditPackages=MachineWarfare` — the compiler ignores the `-mods` switch under
Proton), and runs `XComGame.com make -nopause -unattended` as
`STEAM_COMPAT_DATA_PATH=… protondata/299990 proton run ./XComGame.com …`.
Without the SDK the other targets still work.

On this machine the mods directory is the Proton prefix:
`~/.steam/steam/steamapps/compatdata/268500/pfx/drive_c/users/steamuser/Documents/my games/XCOM2 War of the Chosen/XComGame/Mods`
(that is what `ModRootDirs=../../XcomGame/Mods/` resolves to). `make install`
points there. Without a compiled `Script/MachineWarfare.u` the folder shows up
but changes nothing.

## Contributing

Ideas, corrections and counter-arguments are welcome. The design is settled
through discussion, so open an issue before writing code; the open questions at
the bottom of DESIGN.md are the current frontier.

## Legal

XCOM 2 and War of the Chosen are trademarks of 2K Games. This is an unofficial
fan project, not affiliated with or endorsed by Firaxis Games or 2K Games. No
game assets are included in this repository.
