class X2DownloadableContentInfo_MachineWarfare extends X2DownloadableContentInfo;

// Entry point for patching vanilla templates after they have all loaded.
// Kept deliberately small for now: the item and tech templates register
// themselves through their own CreateTemplates(), this hook is for changes
// that have to be applied to existing character/ability templates.
static event OnPostTemplatesCreated()
{
	local X2ItemTemplateManager ItemManager;

	ItemManager = class'X2ItemTemplateManager'.static.GetItemTemplateManager();

	if (ItemManager.FindItemTemplate('MW_ThirdArm') == none)
	{
		`LOG("Machine Warfare: MW_ThirdArm item template did not register");
	}
	else
	{
		`LOG("Machine Warfare: templates loaded");
	}

	class'X2StrategyElement_MachineWarfareFacilities'.static.ApplyVanillaPatches();

	// Probe: the character template and soldier class are what the first
	// mission's roster swap depends on.
	`LOG("Machine Warfare: gremlin char template " $ (class'X2CharacterTemplateManager'.static.GetCharacterTemplateManager().FindCharacterTemplate('MW_GremlinSoldier') != none)
		$ ", gremlin class template " $ (class'X2SoldierClassTemplateManager'.static.GetSoldierClassTemplateManager().FindSoldierClassTemplate('MW_Gremlin') != none));
}

// The squad-manipulator guard registers an event listener; the event
// manager can be reset around mission transitions, so re-assert it from
// every strategy-layer entry point.
static event OnLoadedSavedGame()
{
	class'MW_ManipulatorGuard'.static.EnsureRegistered();
	class'MW_TrojanWatcher'.static.EnsureRegistered();
	class'MW_FacilityBonuses'.static.EnsureRegistered();
}

static event OnLoadedSavedGameToStrategy()
{
	class'MW_ManipulatorGuard'.static.EnsureRegistered();
	class'MW_TrojanWatcher'.static.EnsureRegistered();
	class'MW_FacilityBonuses'.static.EnsureRegistered();
}

static event OnPostMission()
{
	class'MW_ManipulatorGuard'.static.EnsureRegistered();
	class'MW_TrojanWatcher'.static.EnsureRegistered();
	class'MW_FacilityBonuses'.static.EnsureRegistered();
}

static event OnExitPostMissionSequence()
{
	class'MW_ManipulatorGuard'.static.EnsureRegistered();
	class'MW_TrojanWatcher'.static.EnsureRegistered();
	class'MW_FacilityBonuses'.static.EnsureRegistered();
}

// New campaign: the vanilla start hands us four human rookies. Replace the
// whole crew with machines. One Gremlin (the frame with the manipulator
// built in) goes into the starting squad every time; the rest of the slots
// are drawn from the tier-1 pool. Drone and MEC templates are not in yet,
// so SPARKs fill the pool until they are.
static event InstallNewCampaign(XComGameState StartState)
{
	local XComGameState_HeadquartersXCom XComHQ;
	local StateObjectReference UnitRef;
	local XComGameState_Unit UnitState;
	local int i, NumStarting;

	`LOG("Machine Warfare: InstallNewCampaign enter");

	foreach StartState.IterateByClassType(class'XComGameState_HeadquartersXCom', XComHQ)
	{
		break;
	}

	if (XComHQ == none)
	{
		`LOG("Machine Warfare: no XComHQ in the start state");
		return;
	}

	`LOG("Machine Warfare: crew before = " $ XComHQ.Crew.Length);

	// Drop the human starting soldiers. Crew also holds non-soldiers, so
	// only remove units that are soldiers. Crew is privatewrite, so go
	// through RemoveFromCrew; Squad is a plain array.
	for (i = XComHQ.Crew.Length - 1; i >= 0; --i)
	{
		UnitRef = XComHQ.Crew[i];
		UnitState = XComGameState_Unit(StartState.GetGameStateForObjectID(UnitRef.ObjectID));
		if (UnitState != none && UnitState.IsSoldier())
		{
			StartState.RemoveStateObject(UnitRef.ObjectID);
			XComHQ.RemoveFromCrew(UnitRef);
		}
	}
	XComHQ.Squad.Length = 0;

	NumStarting = class'XGTacticalGameCore'.default.NUM_STARTING_SOLDIERS;

	// The Gremlin always starts; it is the manipulator carrier.
	CreateMachineSoldier(StartState, XComHQ, 'MW_GremlinSoldier');

	// Tier-1 pool: drones, MECs and SPARKs, drawn at random per slot.
	for (i = 1; i < NumStarting; ++i)
	{
		switch (Rand(3))
		{
		case 0:
			CreateMachineSoldier(StartState, XComHQ, 'MW_DroneSoldier');
			break;
		case 1:
			CreateMachineSoldier(StartState, XComHQ, 'MW_MECSoldier');
			break;
		default:
			CreateMachineSoldier(StartState, XComHQ, 'SparkSoldier');
			break;
		}
	}

	`LOG("Machine Warfare: crew after = " $ XComHQ.Crew.Length $ ", squad = " $ XComHQ.Squad.Length);

	class'MW_ManipulatorGuard'.static.EnsureRegistered();
	class'MW_TrojanWatcher'.static.EnsureRegistered();
	class'MW_FacilityBonuses'.static.EnsureRegistered();
}

// Build one machine unit from its character template, class it and put it on
// the crew (and the start squad while there is a free slot).
static function XComGameState_Unit CreateMachineSoldier(XComGameState StartState, XComGameState_HeadquartersXCom XComHQ, name CharacterTemplate)
{
	local XComGameState_Unit UnitState;
	local XComOnlineProfileSettings ProfileSettings;

	ProfileSettings = `XPROFILESETTINGS;

	UnitState = `CHARACTERPOOLMGR.CreateCharacter(StartState, ProfileSettings.Data.m_eCharPoolUsage, CharacterTemplate);

	if (UnitState == none)
	{
		`LOG("Machine Warfare: CreateCharacter returned none for " $ CharacterTemplate);
		return none;
	}

	UnitState.RandomizeStats();
	UnitState.StartingRank = 1;
	UnitState.SetXPForRank(1);
	UnitState.ApplyInventoryLoadout(StartState);
	UnitState.ApplySquaddieLoadout(StartState, XComHQ);
	UnitState.bNeedsNewClassPopup = false;
	UnitState.bIsFamous = true;
	UnitState.SetHQLocation(eSoldierLoc_Barracks);
	XComHQ.AddToCrew(StartState, UnitState);

	if (XComHQ.Squad.Length < class'X2StrategyGameRulesetDataStructures'.static.GetMaxSoldiersAllowedOnMission())
	{
		XComHQ.Squad.AddItem(UnitState.GetReference());
	}

	`LOG("Machine Warfare: created " $ CharacterTemplate);

	return UnitState;
}
