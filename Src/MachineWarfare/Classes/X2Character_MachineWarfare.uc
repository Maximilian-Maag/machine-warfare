class X2Character_MachineWarfare extends X2Character;

// Character templates owned by Machine Warfare.
static function array<X2DataTemplate> CreateTemplates()
{
	local array<X2DataTemplate> Templates;

	Templates.AddItem(CreateGremlinSoldier());
	Templates.AddItem(CreateDroneSoldier());
	Templates.AddItem(CreateMECSoldier());
	Templates.AddItem(CreateHeavySoldier());
	Templates.AddItem(CreateCamoSoldier());
	Templates.AddItem(CreateShivSoldier());

	return Templates;
}

// What every machine frame shares: a robotic soldier, no critical wounds, no
// carrying, no character pool, and the machine name generator. Frames differ
// in traversal, cover and stats; that is set by the caller.
static function X2CharacterTemplate CreateMachineTemplate(name TemplateName)
{
	local X2CharacterTemplate CharTemplate;

	`CREATE_X2CHARACTER_TEMPLATE(CharTemplate, TemplateName);

	CharTemplate.UnitSize = 1;
	CharTemplate.BehaviorClass = class'XGAIBehavior';

	CharTemplate.bIsAlien = false;
	CharTemplate.bIsAdvent = false;
	CharTemplate.bIsCivilian = false;
	CharTemplate.bIsPsionic = false;
	CharTemplate.bIsRobotic = true;
	CharTemplate.bIsSoldier = true;
	CharTemplate.bIsCosmetic = false;

	CharTemplate.bAppearanceDefinesPawn = false;
	CharTemplate.bCanBeCriticallyWounded = false;
	CharTemplate.bCanBeRevived = false;
	CharTemplate.bCanBeCarried = false;
	CharTemplate.bCanBeTerrorist = false;
	CharTemplate.bIsAfraidOfFire = false;
	CharTemplate.bUsePoolSoldiers = false;

	CharTemplate.Abilities.AddItem('RobotImmunities');
	CharTemplate.Abilities.AddItem('Evac');
	CharTemplate.Abilities.AddItem('PlaceEvacZone');

	CharTemplate.CharacterGeneratorClass = class'MW_MachineCharacterGenerator';

	CharTemplate.strTargetIconImage = class'UIUtilities_Image'.const.TargetIcon_XCom;

	return CharTemplate;
}

// Flying frame: no ladders, no climbing, no drop-down. Same traversal as the
// vanilla GremlinMk1.
static function SetFlyingTraversal(X2CharacterTemplate CharTemplate)
{
	CharTemplate.bCanUse_eTraversal_Normal = true;
	CharTemplate.bCanUse_eTraversal_ClimbOver = false;
	CharTemplate.bCanUse_eTraversal_ClimbOnto = false;
	CharTemplate.bCanUse_eTraversal_ClimbLadder = false;
	CharTemplate.bCanUse_eTraversal_DropDown = false;
	CharTemplate.bCanUse_eTraversal_Grapple = false;
	CharTemplate.bCanUse_eTraversal_Landing = true;
	CharTemplate.bCanUse_eTraversal_BreakWindow = true;
	CharTemplate.bCanUse_eTraversal_KickDoor = true;
	CharTemplate.bCanUse_eTraversal_JumpUp = false;
	CharTemplate.bCanUse_eTraversal_WallClimb = false;
	CharTemplate.bCanUse_eTraversal_BreakWall = false;
	CharTemplate.bCanUse_eTraversal_Launch = true;
	CharTemplate.bCanUse_eTraversal_Flying = true;
	CharTemplate.bCanUse_eTraversal_Land = true;
}

// Walking frame: climbs, vaults and drops like a SPARK (no ladders on the
// SPARK either, it uses ClimbOver/JumpUp instead).
static function SetWalkerTraversal(X2CharacterTemplate CharTemplate)
{
	CharTemplate.bCanUse_eTraversal_Normal = true;
	CharTemplate.bCanUse_eTraversal_ClimbOver = true;
	CharTemplate.bCanUse_eTraversal_ClimbOnto = true;
	CharTemplate.bCanUse_eTraversal_ClimbLadder = false;
	CharTemplate.bCanUse_eTraversal_DropDown = true;
	CharTemplate.bCanUse_eTraversal_Grapple = false;
	CharTemplate.bCanUse_eTraversal_Landing = true;
	CharTemplate.bCanUse_eTraversal_BreakWindow = true;
	CharTemplate.bCanUse_eTraversal_KickDoor = true;
	CharTemplate.bCanUse_eTraversal_JumpUp = true;
	CharTemplate.bCanUse_eTraversal_WallClimb = false;
	CharTemplate.bCanUse_eTraversal_BreakWall = false;
	CharTemplate.bCanUse_eTraversal_Flying = false;
}

// The special Gremlin: the starting unit that carries the manipulator built
// in. Playable flying drone, no cover, robotic, and the only unit that can do
// the campaign's human interactions until a Third Arm module exists.
static function X2CharacterTemplate CreateGremlinSoldier()
{
	local X2CharacterTemplate CharTemplate;

	CharTemplate = CreateMachineTemplate('MW_GremlinSoldier');

	SetFlyingTraversal(CharTemplate);
	CharTemplate.bCanTakeCover = false;

	// Base stats on the vanilla Soldier scale; the class rank progression
	// does the rest. Light frame: three module slots.
	CharTemplate.CharacterBaseStats[eStat_HP] = 5;
	CharTemplate.CharacterBaseStats[eStat_Offense] = 65;
	CharTemplate.CharacterBaseStats[eStat_Defense] = 0;
	CharTemplate.CharacterBaseStats[eStat_Mobility] = 12;
	CharTemplate.CharacterBaseStats[eStat_SightRadius] = 27;
	CharTemplate.CharacterBaseStats[eStat_Will] = 40;
	CharTemplate.CharacterBaseStats[eStat_FlightFuel] = 0;
	CharTemplate.CharacterBaseStats[eStat_UtilityItems] = 3;
	CharTemplate.CharacterBaseStats[eStat_AlertLevel] = 2;
	CharTemplate.CharacterBaseStats[eStat_Hacking] = 5;
	CharTemplate.CharacterBaseStats[eStat_DetectionRadius] = 9;

	CharTemplate.strPawnArchetypes.AddItem("GameUnit_GremlinMk1.ARC_GameUnit_GremlinMk1");

	CharTemplate.DefaultLoadout = 'SquaddieMWGremlin';
	CharTemplate.DefaultSoldierClass = 'MW_Gremlin';

	// The manipulator, built into the frame: these three are what vanilla
	// grants to human soldiers in X2Character_DefaultCharacters.
	CharTemplate.Abilities.AddItem('Interact_PlantBomb');
	CharTemplate.Abilities.AddItem('Interact_TakeVial');
	CharTemplate.Abilities.AddItem('Interact_StasisTube');

	return CharTemplate;
}

// Tier-1 drone: a plain flying scout. Light frame, three slots, no
// manipulator (that is the Gremlin's special thing) and one less point of HP.
static function X2CharacterTemplate CreateDroneSoldier()
{
	local X2CharacterTemplate CharTemplate;

	CharTemplate = CreateMachineTemplate('MW_DroneSoldier');

	SetFlyingTraversal(CharTemplate);
	CharTemplate.bCanTakeCover = false;

	CharTemplate.CharacterBaseStats[eStat_HP] = 4;
	CharTemplate.CharacterBaseStats[eStat_Offense] = 65;
	CharTemplate.CharacterBaseStats[eStat_Defense] = 0;
	CharTemplate.CharacterBaseStats[eStat_Mobility] = 12;
	CharTemplate.CharacterBaseStats[eStat_SightRadius] = 27;
	CharTemplate.CharacterBaseStats[eStat_Will] = 35;
	CharTemplate.CharacterBaseStats[eStat_FlightFuel] = 0;
	CharTemplate.CharacterBaseStats[eStat_UtilityItems] = 3;
	CharTemplate.CharacterBaseStats[eStat_AlertLevel] = 2;
	CharTemplate.CharacterBaseStats[eStat_Hacking] = 5;
	CharTemplate.CharacterBaseStats[eStat_DetectionRadius] = 10;

	CharTemplate.strPawnArchetypes.AddItem("GameUnit_GremlinMk1.ARC_GameUnit_GremlinMk1");

	CharTemplate.DefaultLoadout = 'SquaddieMWDrone';
	CharTemplate.DefaultSoldierClass = 'MW_Drone';

	return CharTemplate;
}

// Tier-1 MEC: the walker standard frame, two slots, can use cover. Uses the
// ADVENT MEC walker pawn; the class layout matches the SPARK's.
static function X2CharacterTemplate CreateMECSoldier()
{
	local X2CharacterTemplate CharTemplate;

	CharTemplate = CreateMachineTemplate('MW_MECSoldier');

	SetWalkerTraversal(CharTemplate);
	CharTemplate.bCanTakeCover = true;

	CharTemplate.CharacterBaseStats[eStat_HP] = 7;
	CharTemplate.CharacterBaseStats[eStat_Offense] = 70;
	CharTemplate.CharacterBaseStats[eStat_Defense] = 0;
	CharTemplate.CharacterBaseStats[eStat_Mobility] = 10;
	CharTemplate.CharacterBaseStats[eStat_SightRadius] = 24;
	CharTemplate.CharacterBaseStats[eStat_Will] = 40;
	CharTemplate.CharacterBaseStats[eStat_FlightFuel] = 0;
	CharTemplate.CharacterBaseStats[eStat_UtilityItems] = 2;
	CharTemplate.CharacterBaseStats[eStat_AlertLevel] = 2;
	CharTemplate.CharacterBaseStats[eStat_Hacking] = 10;
	CharTemplate.CharacterBaseStats[eStat_DetectionRadius] = 9;

	CharTemplate.strPawnArchetypes.AddItem("GameUnit_AdvMEC_M2.ARC_GameUnit_AdvMEC_M2");

	CharTemplate.DefaultLoadout = 'SquaddieMWMEC';
	CharTemplate.DefaultSoldierClass = 'MW_MEC';

	return CharTemplate;
}

// Heavy frame: no module slots, maximum armour and intrinsic cover from the
// built-in MW_HeavyFrameBonus ability (defence +40, armour +2). Walking, and
// it can still use terrain cover on top. Not part of the tier-1 starting
// pool: heavy frames come from salvage.
static function X2CharacterTemplate CreateHeavySoldier()
{
	local X2CharacterTemplate CharTemplate;

	CharTemplate = CreateMachineTemplate('MW_HeavySoldier');

	SetWalkerTraversal(CharTemplate);
	CharTemplate.bCanTakeCover = true;

	CharTemplate.CharacterBaseStats[eStat_HP] = 10;
	CharTemplate.CharacterBaseStats[eStat_Offense] = 65;
	CharTemplate.CharacterBaseStats[eStat_Defense] = 0;
	CharTemplate.CharacterBaseStats[eStat_Mobility] = 8;
	CharTemplate.CharacterBaseStats[eStat_SightRadius] = 24;
	CharTemplate.CharacterBaseStats[eStat_Will] = 45;
	CharTemplate.CharacterBaseStats[eStat_FlightFuel] = 0;
	CharTemplate.CharacterBaseStats[eStat_UtilityItems] = 0;
	CharTemplate.CharacterBaseStats[eStat_AlertLevel] = 2;
	CharTemplate.CharacterBaseStats[eStat_Hacking] = 5;
	CharTemplate.CharacterBaseStats[eStat_DetectionRadius] = 9;

	CharTemplate.strPawnArchetypes.AddItem("GameUnit_AdvMEC_M3.ARC_GameUnit_AdvMEC_M3");

	CharTemplate.DefaultLoadout = 'SquaddieMWHeavy';
	CharTemplate.DefaultSoldierClass = 'MW_Heavy';

	CharTemplate.Abilities.AddItem('MW_HeavyFrameBonus');

	return CharTemplate;
}

// Camo frame: light protection, three slots, and a built-in stealth effect
// (MW_CamoStealthBonus). Walking, can use cover. Not in the tier-1 starting
// pool.
static function X2CharacterTemplate CreateCamoSoldier()
{
	local X2CharacterTemplate CharTemplate;

	CharTemplate = CreateMachineTemplate('MW_CamoSoldier');

	SetWalkerTraversal(CharTemplate);
	CharTemplate.bCanTakeCover = true;

	CharTemplate.CharacterBaseStats[eStat_HP] = 4;
	CharTemplate.CharacterBaseStats[eStat_Offense] = 65;
	CharTemplate.CharacterBaseStats[eStat_Defense] = 0;
	CharTemplate.CharacterBaseStats[eStat_Mobility] = 12;
	CharTemplate.CharacterBaseStats[eStat_SightRadius] = 27;
	CharTemplate.CharacterBaseStats[eStat_Will] = 40;
	CharTemplate.CharacterBaseStats[eStat_FlightFuel] = 0;
	CharTemplate.CharacterBaseStats[eStat_UtilityItems] = 3;
	CharTemplate.CharacterBaseStats[eStat_AlertLevel] = 2;
	CharTemplate.CharacterBaseStats[eStat_Hacking] = 5;
	CharTemplate.CharacterBaseStats[eStat_DetectionRadius] = 9;

	CharTemplate.strPawnArchetypes.AddItem("GameUnit_AdvMEC_M2.ARC_GameUnit_AdvMEC_M2");

	CharTemplate.DefaultLoadout = 'SquaddieMWCamo';
	CharTemplate.DefaultSoldierClass = 'MW_Camo';

	CharTemplate.Abilities.AddItem('MW_CamoStealthBonus');

	return CharTemplate;
}

// Driving frame (SHIV): the cheapest chassis. No ladders, no climbing, no
// drop-down - it needs ramps and stairs and is slow in rough terrain. Two
// slots. This is the frame the Hover Conversion module is meant to convert.
static function X2CharacterTemplate CreateShivSoldier()
{
	local X2CharacterTemplate CharTemplate;

	CharTemplate = CreateMachineTemplate('MW_ShivSoldier');

	CharTemplate.bCanUse_eTraversal_Normal = true;
	CharTemplate.bCanUse_eTraversal_ClimbOver = false;
	CharTemplate.bCanUse_eTraversal_ClimbOnto = false;
	CharTemplate.bCanUse_eTraversal_ClimbLadder = false;
	CharTemplate.bCanUse_eTraversal_DropDown = false;
	CharTemplate.bCanUse_eTraversal_Grapple = false;
	CharTemplate.bCanUse_eTraversal_Landing = true;
	CharTemplate.bCanUse_eTraversal_BreakWindow = false;
	CharTemplate.bCanUse_eTraversal_KickDoor = true;
	CharTemplate.bCanUse_eTraversal_JumpUp = false;
	CharTemplate.bCanUse_eTraversal_WallClimb = false;
	CharTemplate.bCanUse_eTraversal_BreakWall = false;
	CharTemplate.bCanUse_eTraversal_Flying = false;
	CharTemplate.bCanTakeCover = true;

	CharTemplate.CharacterBaseStats[eStat_HP] = 6;
	CharTemplate.CharacterBaseStats[eStat_Offense] = 65;
	CharTemplate.CharacterBaseStats[eStat_Defense] = 0;
	CharTemplate.CharacterBaseStats[eStat_Mobility] = 10;
	CharTemplate.CharacterBaseStats[eStat_SightRadius] = 24;
	CharTemplate.CharacterBaseStats[eStat_Will] = 35;
	CharTemplate.CharacterBaseStats[eStat_FlightFuel] = 0;
	CharTemplate.CharacterBaseStats[eStat_UtilityItems] = 2;
	CharTemplate.CharacterBaseStats[eStat_AlertLevel] = 2;
	CharTemplate.CharacterBaseStats[eStat_Hacking] = 5;
	CharTemplate.CharacterBaseStats[eStat_DetectionRadius] = 9;

	CharTemplate.strPawnArchetypes.AddItem("GameUnit_AdvMEC_M2.ARC_GameUnit_AdvMEC_M2");

	CharTemplate.DefaultLoadout = 'SquaddieMWShiv';
	CharTemplate.DefaultSoldierClass = 'MW_Shiv';

	return CharTemplate;
}
