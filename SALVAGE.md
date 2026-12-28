# Salvage Table

Every machine enemy is a potential frame. Kill -> autopsy (research) ->
build at the Proving Ground.

Three gates, in order:

1. Kill it. The corpse contributes salvage parts.
2. Autopsy research. Competes with other research; unlocks the frame
   template and, for weapons, the weapon template.
3. Build at the Proving Ground. Costs the salvage parts + alloys + build time.

Only machines are rebuildable. Organic enemies (Muton, Viper, Berserker,
Chryssalid, Faceless, Gatekeeper, Sectoid, Archon) give research and parts but
no frame. LW1/LW2 enemy variants of the units below are the "elite" tier of the
same frame: more armour or a better default weapon, same slot count.

## Frames from enemies

    enemy            source     frame received           weapon
    Drone            EW/LW1     flying scout, 2 slots    micro-missile / stunner
    Seeker           EW/LW1     flying camo, 3 slots     stealth cloak, light gun
    Cyberdisc        EW/LW1     flying artillery, 2      heavy plasma cannon
    Mechtoid         EW/LW1     walker standard, 2       dual plasma
    Sectopod         EW/LW1     walker heavy, 0          heavy beam cannon
    ADVENT MEC       WotC       walker standard, 2       micromissile battery
    ADVENT Turret    WotC       turret frame, 1          sentry cannon
    Andromedon       WotC       walker heavy, 0          acid cannon (suit only; 
                                                        the pilot is organic)

## Parts, not frames

Some enemies yield modules or module prerequisites rather than a chassis:

    enemy                  part                    unlocks
    Archon (jet harness)   thruster harness        Jump Jets
    ADVENT Engineer        spare servo            Plating
    ADVENT Officer         command module         Targeting Module
    ADVENT Shieldbearer    shield projector       Shield Projector
    Gatekeeper             alien core             Overdrive Core (autopsy only;
                                                  the shell is not a frame)
    Andromedon pilot       nothing                organic, research only

Turret frame: the ADVENT Turret is the one immobile chassis — zero movement,
deploys where it is placed, cheap to rebuild, and the only frame that cannot
be extracted (lost with the mission). A turret is a gamble: strong firepower,
one mission's loan.

## Rebuilt weapon vs relic weapon

- Rebuilt weapon: the weapon that comes with the enemy template. Buildable for
  every frame you rebuild — costs salvage each time. Upgrades at the Test
  Range.
- Relic weapon: from a derelict scan site. One in the campaign, cannot be
  built, carries a unique effect (see DESIGN.md, "Unique weapons").

## Trojan prerequisite

The Trojan Suite module requires the matching enemy to have been analysed and
its frame successfully rebuilt. A bot only disguises as what you have already
made: analyse the ADVENT MEC, build one, and the MEC-profile bot gets the
Trojan option. No analysis, no disguise.

## Decided

- Slot count comes from the frame class, not the source enemy. A Sectopod
  frame is a heavy frame (0 slots) because it is a heavy frame, not because it
  was a Sectopod. A rebuilt ADVENT MEC and a rebuilt Mechtoid are both
  standard walkers.
- Live capture is future work, not v1. Autopsies read corpses only; the
  capture mission and its skip-cost are noted here for later.
- Elite variants are upgrades, not rebuilds: a rebuilt frame can be taken to
  the Test Range and upgraded to the elite tier of its source enemy, spending
  elite salvage. You do not have to kill and rebuild the elite separately.
