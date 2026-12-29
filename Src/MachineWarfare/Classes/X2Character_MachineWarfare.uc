class X2Character_MachineWarfare extends X2Character;

// Character templates owned by Machine Warfare.
static function array<X2DataTemplate> CreateTemplates()
{
	local array<X2DataTemplate> Templates;

	Templates.AddItem(CreateGremlinSoldier());

	return Templates;
}

// The special Gremlin: the starting unit that carries the manipulator built
// in. Playable flying drone, no cover, robotic, and the only unit that can do
// the campaign's human interactions until a Third Arm module exists.
static function X2CharacterTemplate CreateGremlinSoldier()
{
	local X2CharacterTemplate CharTemplate;

	`CREATE_X2CHARACTER_TEMPLATE(CharTemplate, 'MW_GremlinSoldier');

	CharTemplate.UnitSize = 1;
	CharTemplate.BehaviorClass = class'XGAIBehavior';

	// Flying-drone traversal, same as the vanilla GremlinMk1 template: it
	// flies, so no ladders, no climbing, no drop-down.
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

	CharTemplate.bIsAlien = false;
	CharTemplate.bIsAdvent = false;
	CharTemplate.bIsCivilian = false;
	CharTemplate.bIsPsionic = false;
	CharTemplate.bIsRobotic = true;
	CharTemplate.bIsSoldier = true;
	CharTemplate.bIsCosmetic = false;

	CharTemplate.bAppearanceDefinesPawn = false;
	CharTemplate.bCanTakeCover = false;
	CharTemplate.bCanBeCriticallyWounded = false;
	CharTemplate.bCanBeRevived = false;
	CharTemplate.bCanBeCarried = false;
	CharTemplate.bCanBeTerrorist = false;
	CharTemplate.bIsAfraidOfFire = false;
	CharTemplate.bUsePoolSoldiers = false;

	// Base stats copied from the vanilla Soldier template so the drone starts
	// on the same scale; the class rank progression does the rest.
	CharTemplate.CharacterBaseStats[eStat_HP] = 5;
	CharTemplate.CharacterBaseStats[eStat_Offense] = 65;
	CharTemplate.CharacterBaseStats[eStat_Defense] = 0;
	CharTemplate.CharacterBaseStats[eStat_Mobility] = 12;
	CharTemplate.CharacterBaseStats[eStat_SightRadius] = 27;
	CharTemplate.CharacterBaseStats[eStat_Will] = 40;
	CharTemplate.CharacterBaseStats[eStat_FlightFuel] = 0;
	CharTemplate.CharacterBaseStats[eStat_UtilityItems] = 1;
	CharTemplate.CharacterBaseStats[eStat_AlertLevel] = 2;
	CharTemplate.CharacterBaseStats[eStat_Hacking] = 5;
	CharTemplate.CharacterBaseStats[eStat_DetectionRadius] = 9;

	CharTemplate.strPawnArchetypes.AddItem("GameUnit_GremlinMk1.ARC_GameUnit_GremlinMk1");

	CharTemplate.DefaultLoadout = 'SquaddieMWGremlin';
	CharTemplate.DefaultSoldierClass = 'MW_Gremlin';

	// Human name generator for now; the SPARK generator lives in DLC_3, which
	// is compiled after this package, so it cannot be referenced from here.
	CharTemplate.CharacterGeneratorClass = class'MW_GremlinCharacterGenerator';

	CharTemplate.Abilities.AddItem('RobotImmunities');

	// The manipulator, built into the frame: these three are what vanilla
	// grants to human soldiers in X2Character_DefaultCharacters.
	CharTemplate.Abilities.AddItem('Interact_PlantBomb');
	CharTemplate.Abilities.AddItem('Interact_TakeVial');
	CharTemplate.Abilities.AddItem('Interact_StasisTube');

	CharTemplate.Abilities.AddItem('Evac');
	CharTemplate.Abilities.AddItem('PlaceEvacZone');

	CharTemplate.strTargetIconImage = class'UIUtilities_Image'.const.TargetIcon_XCom;

	return CharTemplate;
}
