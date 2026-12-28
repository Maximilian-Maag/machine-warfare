# Modules (Mecha Workshop / Foundry)

Modules are built at the Mecha Workshop once the prerequisite is met. Each
module occupies slots on a frame. Slots come from the frame:

    heavy    0 slots   intrinsic full cover (front arc), max armour
    standard 2 slots
    light    3 slots
    camo     3 slots   stealth; no shield

Numbers are a first pass, to be tuned in playtesting.

## Slot costs

    module                slots   cost                    build   notes
    Third Arm (Mk I)       1      alloys                 short   interactions
    Third Arm (Mk II)      1*     alloys, elerium         short   *upgrade of Mk I
    Plating                1      alloys                  short   +armour / +HP
    Jump Jets              1      alloys, elerium         medium  vertical mobility
    Hover Conversion       1      alloys, elerium         medium  driving -> hover
    Sensor Array           1      alloys                  short   +vision, reads pod composition
    Signal Jammer          1      alloys, elerium         medium  one scan delay per mission
    Shield Projector       2      alloys, elerium         long    cover for adjacent bots
    Targeting Module       1      alloys                  short   +aim
    Pile Bunker            1      alloys                  medium  melee arm, shred
    Repair Rig             1      alloys                  short   repairs adjacent machines
    Overdrive Core         2      elerium                 long    extra action, costs power
    Trojan Suite           1      requires analysed+rebuilt matching enemy; see DESIGN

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
- Shield Projector: two slots — the expensive module. Emits cover for adjacent
  machines (half cover, or full at Mk II). Turns a light frame into a support
  platform. Distinct from the heavy's intrinsic cover, which is personal only.

## Weapons modules

- Pile Bunker: melee arm, not a gun. Heavy damage, shred, pushes the frame
  forward — a commitment, like the EW Kinetic Strike.
- Overdrive Core: extra action per turn while powered, drains the frame's
  power. The running cost is the balance lever.

## Open items

- Exact alloy/elerium costs and build times.
- Whether Plating is armour (flat damage reduction) or HP pool. Armour is the
  heavy's identity; keep Plating modest.
- Whether modules are removable or permanent once mounted. Permanent makes
  the choice heavier; removable makes refits a micromanagement chore.
- Module tiers: does every module have Mk II/III, or only the Third Arm?
