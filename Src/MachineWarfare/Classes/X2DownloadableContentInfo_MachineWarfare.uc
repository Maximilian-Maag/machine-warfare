class X2DownloadableContentInfo_MachineWarfare extends X2DownloadableContentInfo;

// Entry point for patching vanilla templates after they have all loaded.
// Kept deliberately small for now: the item and tech templates register
// themselves through their own CreateTemplates(), this hook is for changes
// that have to be applied to existing character/ability templates.
static event OnPostTemplatesCreated()
{
	local X2ItemTemplateManager ItemManager;

	ItemManager = class'X2ItemTemplateManager'.static.GetItemTemplateManager();

	`Warn("Machine Warfare: OnPostTemplatesCreated");

	if (ItemManager.FindItemTemplate('MW_ThirdArm') == none)
	{
		`LOG("Machine Warfare: MW_ThirdArm item template did not register");
	}
	else
	{
		`LOG("Machine Warfare: templates loaded");
	}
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
	local int i, NumStarting;

	`Warn("Machine Warfare: InstallNewCampaign");

	foreach StartState.IterateByClassType(class'XComGameState_HeadquartersXCom', XComHQ)
	{
		break;
	}

	if (XComHQ == none)
	{
		return;
	}

	// Drop the human starting soldiers (the crew consists only of them at
	// this point; staff are added later). Crew is privatewrite, so go
	// through RemoveFromCrew; Squad is a plain array.
	for (i = XComHQ.Crew.Length - 1; i >= 0; --i)
	{
		UnitRef = XComHQ.Crew[i];
		StartState.RemoveStateObject(UnitRef.ObjectID);
		XComHQ.RemoveFromCrew(UnitRef);
	}
	XComHQ.Squad.Length = 0;

	NumStarting = class'XGTacticalGameCore'.default.NUM_STARTING_SOLDIERS;

	// The Gremlin always starts; it is the manipulator carrier.
	CreateMachineSoldier(StartState, XComHQ, 'MW_GremlinSoldier');

	// Tier-1 pool. SPARKs for now.
	for (i = 1; i < NumStarting; ++i)
	{
		CreateMachineSoldier(StartState, XComHQ, 'SparkSoldier');
	}
}

// Build one machine unit from its character template, class it and put it on
// the crew (and the start squad while there is a free slot).
static function XComGameState_Unit CreateMachineSoldier(XComGameState StartState, XComGameState_HeadquartersXCom XComHQ, name CharacterTemplate)
{
	local XComGameState_Unit UnitState;
	local XComOnlineProfileSettings ProfileSettings;

	ProfileSettings = `XPROFILESETTINGS;

	UnitState = `CHARACTERPOOLMGR.CreateCharacter(StartState, ProfileSettings.Data.m_eCharPoolUsage, CharacterTemplate);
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

	return UnitState;
}
