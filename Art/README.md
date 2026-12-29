# Machine Warfare art

Generated with OpenRouter (`openai/gpt-5.4-image-2`), 1024x1024 PNG, orange
`#FF9C00` on near-black `#0d1418` to match the XCOM 2 strategy UI.

These are the 2D icons the mod currently borrows from vanilla. They are not
wired in yet: XCOM 2 loads UI images from UE3 packages (`img:///Package.Texture`),
not from loose PNGs, so they have to be imported into a `.upk` first.

## Import (one-off, SDK editor)

1. Open the XCOM 2 War of the Chosen SDK editor (`XComGame.exe` in
   `Binaries/Win64`, the Development Tools launch).
2. New package `MachineWarfare_Art` (Group: none), save as
   `MachineWarfare_Art.upk` in the mod's `Content/` folder.
3. Import each PNG as a Texture2D, keep the file name as the texture name
   (e.g. `facility_mecha_workshop`), no mip generation needed for UI icons.
4. Save the package, then point the templates at it, e.g.
   `Template.strImage = "img:///MachineWarfare_Art.facility_mecha_workshop";`

## Files and where they go

| file | used by | property |
|---|---|---|
| facility_mecha_workshop | Mecha Workshop facility | `X2FacilityTemplate.strImage` |
| facility_refit_bay | Refit Bay facility | `X2FacilityTemplate.strImage` |
| facility_salvage_yard | Salvage Yard facility | `X2FacilityTemplate.strImage` |
| facility_test_range | Test Range facility | `X2FacilityTemplate.strImage` |
| facility_uplink_control | Uplink / Control Room facility | `X2FacilityTemplate.strImage` |
| class_gremlin | `MW_Gremlin` | class icon (`X2SoldierClassTemplate.IconImage`) |
| class_drone | `MW_Drone` | class icon |
| class_mec | `MW_MEC` | class icon |
| class_heavy | `MW_Heavy` | class icon |
| class_camo | `MW_Camo` | class icon |
| class_shiv | `MW_Shiv` | class icon |
| module_third_arm | `MW_ThirdArm` | `X2EquipmentTemplate.strImage` |
| module_plating | `MW_Plating` | item image |
| module_targeting_module | `MW_TargetingModule` | item image |
| module_sensor_array | `MW_SensorArray` | item image |
| module_jump_jets | `MW_JumpJets` | item image |
| module_hover_conversion | `MW_HoverConversion` | item image |
| module_signal_jammer | `MW_SignalJammer` | item image |
| module_shield_projector | `MW_ShieldProjector` | item image |
| module_pile_bunker | `MW_PileBunker` | item image |
| module_repair_rig | `MW_RepairRig` | item image |
| module_overdrive_core | `MW_OverdriveCore` | item image |
| module_trojan_suite | `MW_TrojanSuite` | item image |
| relic_rifle | `MW_RelicRifle` | `X2WeaponTemplate.strImage` |

## Not covered

Facility rooms (`AVG_*_A` maps) are UE3 level packages with geometry, materials
and lighting. An image model cannot produce them; they need modelling and a
level build in the SDK editor, or a reused vanilla room.
