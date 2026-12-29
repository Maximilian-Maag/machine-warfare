# Machine Warfare — Design Notes (XCOM 2 WotC, machine-only roster)

Status: design conversation, no code. Rules below are the settled ones; open
questions are marked OPEN.

## Core premise

- No human soldiers. The squad is entirely machines.
- Scope: soldier roster only. Avenger crew (Bradford, Shen, Tygan, engineers,
  scientists) stays as-is.
- The human-interaction blockers (X4 charges, Blacksite vial, stasis suit)
  must be solvable by machines. See "Manipulator".

## Frame matrix

Slots come with the frame; the Foundry produces the modules that go in them.
Protection and slots trade off.

    frame           slots   shield    stealth   locomotion
    heavy           none    heavy     no        walking
    standard        some    light     no        walking / driving
    light           many    none      no        any
    camo            many    none      yes       any

- Heavy: no slots. Intrinsic full cover everywhere plus maximum armour. Built-in
  special so it is an archetype and not a blank. Cannot carry the Manipulator,
  so it is barred from story-objective interactions (acceptable if the player
  is warned).

  Flanking halves the intrinsic cover: full (+40) becomes half (+20). Half is
  the floor — a flanked heavy never drops to zero cover.

  Flank test is facing-based (rear arc): the heavy carries intrinsic full cover
  against attacks coming from its front arc, and half cover from attacks coming
  from its rear arc. Narrow front: only a rear sector counts as a flank, so
  side-on shots still get full cover. This is the option that preserves
  "+40 in the open"; the terrain-relative test was rejected because it forces
  the heavy down to half whenever it has no real cover to stand behind.

  Rear sector: a cone behind the unit (roughly +-60 degrees off dead aft).
  Everything outside it is front and gets full cover.

  Applied from the start of the campaign; the floor does not shrink, flanking
  enemies just get more accurate and more numerous later on.

Implementation: cover in XCOM 2 is a defence modifier applied at shot time
(full cover = +40, half = +20). The heavy rule is: compute the angle between
the heavy's facing and the direction to the attacker; front arc -> full, rear
arc -> half. Facing is already stored per unit and turned on move/attack, so
the shot-resolution code can query it directly. Terrain cover, if any, still
resolves as vanilla and does not stack with the intrinsic value.

Balance notes: full cover only affects ranged fire. Melee and grenades ignore
cover, so that is the heavy's counter — keep it. Also, XCOM 2's AI targets by
hit chance, so a high-defence unit draws *less* fire; the heavy is a survivor,
not a tank. If it should hold a line it needs a taunt or suppression, or it
simply eats the shots that miss.
- Camo must not strictly dominate light: give it a cost (fewer HP, stealth
  breaks on first hit, or cannot carry the heavier arms).

## Locomotion families

Three families, differentiated by vertical mobility on XCOM 2 maps
(ladders, roofs, multi-storey buildings).

- Walking (MEC, SPARK): climbs ladders and vaults. Generalist.
- Driving (SHIV): no ladders, needs ramps and stairs, slow in rough terrain,
  can crush destructible cover, cheapest frame. Late upgrade turns it into a
  hover frame (removes the terrain limit) — gate it behind the Test Range or
  Foundry so it is an investment, not a level-up.
- Flying (Gremlin, Bit): ignores ladders and terrain. Fragile, cannot enter
  buildings, cannot do objective interactions while airborne.
  Note: vanilla has flying enemies (Archons); a flying *soldier* may need
  extra work.

## Campaign start

The rookie pool is replaced by a random mix of tier-1 machines: drones, MECs,
SPARKs. The starting roster always contains one special Gremlin — a flying
unit with the full manipulator built in, able to do every human-interaction in
the game. It is the only unit that can do them until the workshop can make a
third arm.

Implemented as the `MW_Gremlin` soldier class (`Config/XComClassData.ini`) and
the `MW_GremlinSoldier` character template
(`Src/MachineWarfare/Classes/X2Character_MachineWarfare.uc`). The template is a
playable flying robot built on the vanilla GremlinMk1 pawn and traversal rules,
with the three interact abilities granted directly on the character (the
manipulator built into the frame) plus RobotImmunities. The class uses the
Specialist's protocol layout, since the protocols live on the gremlin weapon.
Loadout `SquaddieMWGremlin` is in `Config/XComGameData.ini`.

The rest of the starting roster is a random draw from the tier-1 pool:
`MW_DroneSoldier` (flying scout, light frame, three slots, no manipulator),
`MW_MECSoldier` (walker standard, two slots, can take cover) and the vanilla
`SparkSoldier`. Everything shares `MW_MachineCharacterGenerator`, which names
machines after their template (`Drone-4821`, `MEC-0197`, `Gremlin-3310`).

The Gremlin's ability is built into the frame, not a module: if it dies before
the player has the third arm researched and built, the capability is gone with
it.

## Manipulator / human interaction

The third arm is the manipulator: the workshop module that grants the
interaction abilities (place X4, pick up vial, pick up stasis suit). It can be
fitted to any frame with a free slot, so the capability is transferable once
built.

Soft-lock risk: the starting Gremlin is the only carrier until the workshop
produces a third arm. If it dies early the campaign has no way to do story
interactions until the arm exists. All three guards are adopted:

1. Workshop buildable from the start, cheap, no research gate — the arm is the
   recovery path, the Gremlin's death costs economy, not the campaign.
2. The manipulator is a physical part: recover it from the Gremlin's wreck
   (a salvage scan on the crash site, or a recover-objective mission) instead
   of losing the capability. The frame dies, the arm survives.
3. Mission-start guard: the deployment screen already warns about missing
   required items. Add "+ no unit carries a manipulator" to that check, so the
   player never walks into an unwinnable story mission blind.

A zero-slot heavy still cannot interact — fine if stated.

## Rebuild chain (recycled enemies, LW1/LW2 lineage)

Kill -> autopsy research -> build at the Proving Ground. Three stages, and the
cost must be real: salvage + alloys + build time, and the autopsy competes with
other research.

Only machines are rebuildable. LW1 mechanical roster: Seekers, Drones,
Cyberdiscs, Mechtoids, Sectopods (mostly Enemy Within's, with LW's heavier
variant tiers). LW2's real export is systems (infiltration, pod composition,
fatigue), not unit list. The salvage pool supplies the frame families:
Cyberdisc -> flying artillery, Sectopod -> zero-slot heavy, ADVENT MEC ->
walker, Drone/Seeker -> scout.

## Unique weapons

Recruitment scans become derelict sites: one frame + one weapon that cannot be
built. Weapon exists once in the campaign.

- Permadeath risk: either the weapon is recoverable from the wreck, or weapons
  mount on any frame so losing the bot costs the frame, not the relic.
- Obsolescence risk: unique and unupgradeable dies by month eight. Either
  upgrade at the Test Range, or make uniqueness a special effect rather than a
  damage number.
- Fallback: Proving Ground can always build a plain SPARK, so a wiped roster is
  never unwinnable.

## Facilities

Headline of each room is a capability; percentages are the second line.

- Mecha Workshop — builds modules. Engineer bonus: shorter module build time.
- Refit Bay — turns scan-site salvage into fieldable machines. Faster field
  repair.
- Salvage Yard — breaks down dead bots and captured ADVENT hardware into
  alloys. Better yield from wrecks.
- Test Range — upgrades relic weapons through tiers.
- Uplink / Control Room — squad network bonuses; replaces the Psi Lab (robots
  cannot use psionics), which frees the room slot.

Vanilla note: the Foundry is a project list inside the Proving Ground, not its
own room; "the Foundry produces modules" is either repurposing that tab or
adding a room.

## Trojan disguise (infiltrator bot)

A module unlocked by having analysed and rebuilt the matching enemy.

    Disguise holds on a pod if at least one living member of that pod
    carries the same template as the disguised bot.
    Re-checked whenever a pod gains or loses members.

- Per-pod, never a mission-start snapshot.
- Enemy never targets, flanks, or reacts to the bot.
- A disguised bot can approach and read pod composition (range-limited) before
  committing — the intended scouting loop.

### Awareness

    A pod becomes aware when:
      (a) it has line of sight to the bot at the moment the bot attacks, or
      (b) one of its members is attacked by the bot, whether or not
          that member had LOS.
    Noise, seeing a squadmate die at range, and the rest of the player's
    squad fighting do NOT reveal the bot.

### Re-disguise

Re-disguise applies to that one bot only. When a pod that had become aware is
fully destroyed, the bot re-establishes the disguise against the pods that
were never aware. Squad going loud does not burn the disguise.

### Scanner counter

- ~1/3 of pods contain a scanner (ADVENT Officer / Shieldbearer class of unit).
- A scanner pod marks the bot on sighting it. The scan resolves at the end of
  the scanner's next turn.
- The scan fails if the scanner is denied its action in that window: killed,
  stunned, panicked, disoriented, mind-controlled, or otherwise prevented from
  acting.
- Marks do not persist on failure. A scanner whose scan was interrupted
  believes for the rest of the mission that it found nothing and never retries.
- Each scanner checks independently.

### Balance intent

- The gamble is an informed one: extend the Shadow Chamber to reveal pod
  composition at a cost, so risk is purchased, not rolled.
- The spy frame carries a weak weapon, so the scan race forces squad support:
  the infiltrator spots, the squad kills the scanner in one turn.
- Failure is survivable: disguise gone for the mission, one emergency
  disengage (free move or jamming burst out of LOS), squad has to reach it.
  Dead bot costs the salvage; surviving bot costs tempo.

### Implementation notes

- Per-pod state maps onto the existing pod activation structures.
- Sighting is a standard LOS check; attack event flips awareness per pod.
- "Ignored by AI until it acts" is close to the existing concealment
  targeting exclusion — the disguise is a conditional concealment state, not a
  new AI system.
- Pod composition recompute must fire on pod merge and on reinforcement.

## DECIDED

- Scanner retry: settled as no retry. The scanner believes it found nothing and
  never scans again that mission. It still reverts to plain sight rules: if the
  bot visibly attacks that pod later, the normal LOS break applies, and the
  scanner's verdict only kills its scanning.
- Rear sector width: +-60 degrees off dead aft, confirmed; exact cone to be
  verified when coded.
- Modules are per-bot slots, and slots come with the frame. Global roster
  upgrades were rejected.
- Scanner frequency by difficulty: Veteran 1/5 of pods, Commander 1/3, Legend
  1/2. Scanner presence is visible at short range once the pod is spotted.

## Ability trees

Every machine class carries a Long War sized tree: seven ranks (squaddie to
colonel) with four ability slots each, so twenty-eight abilities per class.
The first two slots of a rank are the free choice the promotion screen offers;
the other two are bought with Ability Points in the Training Centre, whose
ability-tree screen draws four branches per rank.

The tables live in `tools/make_class_data.py`; `make classes` regenerates
`Config/XComClassData.ini`. Frames keep their role: the Gremlin and Drone lean
on the Specialist protocol list, the MEC and Shiv on the SPARK weapon list,
the Heavy on armour and suppression, the Camo frame on stealth.
