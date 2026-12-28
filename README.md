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

Building the mod requires the Windows XCOM 2 SDK (ModBuddy) to compile the
UnrealScript sources into `Script/MachineWarfare.u`. That toolchain does not
exist on Linux, so the repo itself only provides:

    make check     sanity-check the mod files and localisation strings
    make package   build dist/MachineWarfare.zip
    make install   unzip into the game's Mods directory (MODS_DIR overridable)

Compile `Src/MachineWarfare` with the SDK, drop the resulting `.u` into
`Script/`, then package.

## Contributing

Ideas, corrections and counter-arguments are welcome. The design is settled
through discussion, so open an issue before writing code; the open questions at
the bottom of DESIGN.md are the current frontier.

## Legal

XCOM 2 and War of the Chosen are trademarks of 2K Games. This is an unofficial
fan project, not affiliated with or endorsed by Firaxis Games or 2K Games. No
game assets are included in this repository.
