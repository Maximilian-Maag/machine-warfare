# Modules (Mecha Workshop / Foundry)

Modules are built at the Mecha Workshop once the prerequisite is met. Each
module occupies slots on a frame. Slots come from the frame:

    heavy    0 slots   intrinsic full cover (front arc), max armour
    standard 2 slots
    light    3 slots
    camo     3 slots   stealth; no shield

Numbers are a first pass, to be tuned in playtesting.

## Slot costs

    module                slots   cost                        build   notes
    Third Arm (Mk I)       1      Alloy 5, Supplies 25        short   interactions
    Third Arm (Mk II)      1*     Alloy 5, Elerium 5          short   *upgrade of Mk I
    Third Arm (Mk III)     1*     Alloy 5, Elerium 10         medium  *upgrade of Mk II
    Plating                1      Alloy 4                     short   +1 armour
    Jump Jets              1      Alloy 3, Elerium 3          medium  vertical mobility
    Hover Conversion       1      Alloy 5, Elerium 5          medium  driving -> hover
    Sensor Array           1      Alloy 3                     short   +vision, reads pod composition
    Signal Jammer          1      Alloy 3, Elerium 5          medium  one scan delay per mission
    Shield Projector       1      Alloy 6, Elerium 8          long    cover for adjacent bots
    Targeting Module       1      Alloy 3                     short   +aim
    Pile Bunker            1      Alloy 6                     medium  melee arm, shred
    Repair Rig             1      Alloy 4                     short   repairs adjacent machines
    Overdrive Core         2      Elerium 10                  long    extra action, costs power
    Trojan Suite           1      Alloy 4, Elerium 4          long    requires analysed+rebuilt matching enemy

Costs are a first pass. Weapons and frames cost less than the modules that go
on them: a module is a bench project, a frame is salvage.

## Plating

Plating grants +1 armour, not hit points. Armour is the heavy frame's identity
and the reason a light frame feels fragile; an HP pool would make Plating the
obvious pick on every frame and flatten the slot trade-off. Two Platings is
legal, still only +2 armour.

## Removing modules

Modules can be removed and refitted at the Workshop, out of combat, at no
cost. They cannot be swapped in the field. Permanence would make the early
choices feel like traps; free refits keep the choice live without turning the
menu into micromanagement.

## Module tiers

Only the Third Arm has Mk II and Mk III. Everything else is single tier:
modules are situational choices, not a second progression track.

## The Third Arm

The manipulator. Grants every human-interaction ability: place X4, pick up the
Blacksite vial, pick up the stasis suit.

- Mk I: interact on your normal action, as a human would.
- Mk II: interact as a free action once per turn.
- Mk III: ranged grab, up to two tiles, and can lift heavy objects.

The starting Gremlin carries the equivalent built in and loses it with the
frame; the Workshop is the recovery path. See DESIGN.md, "Manipulator".

## Mobility modules

- Jump Jets: lets a frame reach high ground without a ladder (short hop /
  vault). Walking frames ignore it, they already climb. Flying frames never
  need it.
- Hover Conversion: the SHIV's classic late-game upgrade. A driving frame
  becomes a hover frame: no ladder/ramp restriction, no rough-terrain penalty,
  becomes a (slow) flyer. Cost it as a one-way frame conversion, not a slot
  module.

## Utility modules

- Sensor Array: +vision, and reveals the composition of a pod at longer range
  than bare sight. Pairs with the Trojan: the infiltrator scouts, the player
  decides whether to walk past or shoot.
- Signal Jammer: once per mission, a scanner's verification takes one extra
  turn. The answer to the scan race when the squad cannot reach the scanner in
  time.
- Repair Rig: adjacent machines regain armour/HP; clears acid and burn. The
  non-specialist answer to the lost human medic.
- Targeting Module: flat aim bonus. A filler, kept cheap so module choice is
  not always "the interesting one".
- Shield Projector: emits cover for adjacent machines (half cover, full at
  Mk II). Turns a light frame into a support platform. Distinct from the
  heavy's intrinsic cover, which is personal only. Costs one slot, not two —
  the occupied-frame problem it caused at two slots outweighed the cost of
  making it cheap.

## Weapons modules

- Pile Bunker: melee arm, not a gun. Heavy damage, shred, pushes the frame
  forward — a commitment, like the EW Kinetic Strike.
- Overdrive Core: extra action per turn while powered, drains the frame's
  power. The running cost is the balance lever.

## Status

No open items. The costs above are placeholder numbers meant to be tuned once
the items exist in game.

## Implementation (first slice, in the repo)

`Src/MachineWarfare/Classes/MachineWarfare_Items.uc` defines `MW_ThirdArm` as
an `X2EquipmentTemplate` in `eInvSlot_Utility` that grants
`Interact_PlantBomb`, `Interact_TakeVial` and `Interact_StasisTube` — the three
abilities vanilla adds in `X2Character_DefaultCharacters`, which is what makes
human soldiers able to interact at all. Because the abilities come from the
item instead of the character template, any frame with a utility slot can
carry the manipulator.

Unlocked by the `MW_ThirdArm` tech (a Proving Ground project) in
`X2StrategyElement_MachineWarfareTechs.uc`: 5 AlienAlloy, one staffer-week.
The item itself costs 5 AlienAlloy and 25 Supplies.

Three more modules are implemented the same way, each with a passive ability
in `MachineWarfare_AbilitySet.uc` built on `X2Effect_PersistentStatChange`
(the pattern vanilla uses for the Nanoscale and Plated vests):

    MW_Plating           +1 armour (ArmorMitigation 1, ArmorChance 100)   4 Alloy
    MW_TargetingModule   +8 aim (Offense)                                 3 Alloy
    MW_SensorArray       +2 sight radius (SightRadius)                    3 Alloy

Each has its own Proving Ground tech (3 Alloy). Icon paths are vanilla asset
names; if any are wrong in WotC they will show as missing icons, not break the
templates.

Not yet implemented: Jump Jets, Hover Conversion, Signal Jammer, Shield
Projector, Pile Bunker, Repair Rig, Overdrive Core, Trojan Suite. These need
new gameplay code (movement/cover/AI hooks) rather than stat effects.
