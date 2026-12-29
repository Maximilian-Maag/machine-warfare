class MW_FacilityBonuses extends Object;

// The facility bonuses of DESIGN.md "Facilities": the headline is the
// capability (which lives on the projects themselves, see the facility
// requirements in X2StrategyElement_MachineWarfareTechs/Projects), the
// second line is the bonus. A staffed engineer shortens the projects that
// belong to the room; the Control Room gives the squad its network bonus.
//
// Listeners hang off the MW_GuardAnchor strategy template, same pattern as
// MW_TrojanWatcher (UScript has no statics).

const CONTROL_ROOM_AIM_BONUS = 5;

static function EnsureRegistered()
{
	local Object SourceObj;

	SourceObj = class'X2StrategyElementTemplateManager'.static.GetStrategyElementTemplateManager().FindStrategyElementTemplate('MW_GuardAnchor');
	if (SourceObj == none)
	{
		return;
	}

	if (!`XEVENTMGR.IsRegistered(SourceObj, 'ChooseProvingGroundProject', ELD_OnStateSubmitted, class'MW_FacilityBonuses'.static.OnProjectChosen))
	{
		`XEVENTMGR.RegisterForEvent(SourceObj, 'ChooseProvingGroundProject', class'MW_FacilityBonuses'.static.OnProjectChosen, ELD_OnStateSubmitted, 50, , true);
	}
	if (!`XEVENTMGR.IsRegistered(SourceObj, 'OnTacticalBeginPlay', ELD_OnStateSubmitted, class'MW_FacilityBonuses'.static.OnTacticalBeginPlay))
	{
		`XEVENTMGR.RegisterForEvent(SourceObj, 'OnTacticalBeginPlay', class'MW_FacilityBonuses'.static.OnTacticalBeginPlay, ELD_OnStateSubmitted, 50, , true);
	}
}

// A Proving Ground project just started: if it belongs to a facility that has
// a staffed engineer, the work is cut by a quarter.
static function EventListenerReturn OnProjectChosen(Object EventData, Object EventSource, XComGameState GameState, Name Event, Object CallbackData)
{
	local XComGameState_HeadquartersProjectProvingGround Project;
	local XComGameState_Tech TechState;
	local X2TechTemplate TechTemplate;

	if (GameState == none)
	{
		return ELR_NoInterrupt;
	}

	foreach GameState.IterateByClassType(class'XComGameState_HeadquartersProjectProvingGround', Project)
	{
		TechState = XComGameState_Tech(GameState.GetGameStateForObjectID(Project.ProjectFocus.ObjectID));
		if (TechState == none)
		{
			continue;
		}
		TechTemplate = TechState.GetMyTemplate();
		if (TechTemplate == none)
		{
			continue;
		}

		if (TechTemplate.Requirements.RequiredFacilities.Find('MW_MechaWorkshop') != INDEX_NONE && FacilityHasEngineer('MW_MechaWorkshop'))
		{
			ShortenProject(Project);
		}
		else if (TechTemplate.Requirements.RequiredFacilities.Find('MW_RefitBay') != INDEX_NONE && FacilityHasEngineer('MW_RefitBay'))
		{
			ShortenProject(Project);
		}
	}

	return ELR_NoInterrupt;
}

static function ShortenProject(XComGameState_HeadquartersProjectProvingGround Project)
{
	Project.ProjectPointsRemaining = (Project.ProjectPointsRemaining * 3) / 4;
	Project.InitialProjectPoints = (Project.InitialProjectPoints * 3) / 4;
}

// Control Room: the squad network bonus. At tactical start every living
// soldier gets +5 aim, once per mission (the effect carries the name so a
// second tactical start in the same mission does not stack it).
static function EventListenerReturn OnTacticalBeginPlay(Object EventData, Object EventSource, XComGameState GameState, Name Event, Object CallbackData)
{
	local XComGameStateHistory History;
	local XComGameState_Unit UnitState;
	local XComGameState NewGameState;
	local XComGameState_Unit NewUnit;
	local X2Effect_PersistentStatChange Effect;
	local EffectAppliedData Params;

	if (!HQHasFacility('MW_ControlRoom'))
	{
		return ELR_NoInterrupt;
	}

	History = `XCOMHISTORY;
	NewGameState = none;

	foreach History.IterateByClassType(class'XComGameState_Unit', UnitState)
	{
		if (UnitState.GetTeam() != eTeam_XCOM || !UnitState.IsAlive() || !UnitState.IsSoldier())
		{
			continue;
		}
		if (UnitState.IsUnitAffectedByEffectName('ControlRoomNetwork'))
		{
			continue;
		}
		if (NewGameState == none)
		{
			NewGameState = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState("Machine Warfare: control room network bonus");
		}
		NewUnit = XComGameState_Unit(NewGameState.ModifyStateObject(class'XComGameState_Unit', UnitState.ObjectID));

		Effect = new class'X2Effect_PersistentStatChange';
		Effect.BuildPersistentEffect(1, true, false, false);
		Effect.EffectName = 'ControlRoomNetwork';
		Effect.SetDisplayInfo(ePerkBuff_Passive, "Control Room uplink", "Squad network bonus from the Control Room.", "img:///MachineWarfare_Art.facility_uplink_control", false, , 'eAbilitySource_Perk');
		Effect.AddPersistentStatChange(eStat_Offense, CONTROL_ROOM_AIM_BONUS);
		Effect.ApplyEffect(Params, NewUnit, NewGameState);
	}

	if (NewGameState != none)
	{
		`XCOMGAME.GameRuleset.SubmitGameState(NewGameState);
	}

	return ELR_NoInterrupt;
}

static function bool FacilityHasEngineer(name FacilityName)
{
	local XComGameStateHistory History;
	local XComGameState_HeadquartersXCom XComHQ;
	local XComGameState_FacilityXCom Facility;
	local XComGameState_StaffSlot SlotState;
	local StateObjectReference FacilityRef;
	local int i;

	History = `XCOMHISTORY;
	XComHQ = XComGameState_HeadquartersXCom(History.GetSingleGameStateObjectForClass(class'XComGameState_HeadquartersXCom'));
	if (XComHQ == none)
	{
		return false;
	}

	foreach XComHQ.Facilities(FacilityRef)
	{
		Facility = XComGameState_FacilityXCom(History.GetGameStateForObjectID(FacilityRef.ObjectID));
		if (Facility == none || Facility.GetMyTemplateName() != FacilityName)
		{
			continue;
		}
		for (i = 0; i < Facility.StaffSlots.Length; ++i)
		{
			SlotState = Facility.GetStaffSlot(i);
			if (SlotState != none && SlotState.IsSlotFilled())
			{
				return true;
			}
		}
		return false;
	}

	return false;
}

static function bool HQHasFacility(name FacilityName)
{
	local XComGameStateHistory History;
	local XComGameState_HeadquartersXCom XComHQ;

	History = `XCOMHISTORY;
	XComHQ = XComGameState_HeadquartersXCom(History.GetSingleGameStateObjectForClass(class'XComGameState_HeadquartersXCom'));
	if (XComHQ == none)
	{
		return false;
	}
	return XComHQ.GetFacilityByName(FacilityName) != none;
}
