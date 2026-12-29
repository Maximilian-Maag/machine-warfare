class MW_ManipulatorGuard extends Object;

// Guard 3 of DESIGN.md's manipulator safety net: never let the player walk
// into a story mission without a manipulator carrier in the squad. Listens to
// the squad-select screen opening and to the mission launch confirmation, and
// shows a plain text popup when the squad has no unit that can do the
// human interactions.
// Idempotent: the event manager is reset around mission transitions, so the
// registration is re-asserted from every strategy-layer hook. The listener
// instance is kept on the MW_GuardAnchor template object.
static function EnsureRegistered()
{
	local MW_GuardAnchor Anchor;
	local MW_ManipulatorGuard Guard;
	local Object GuardObj;

	Anchor = MW_GuardAnchor(class'X2StrategyElementTemplateManager'.static.GetStrategyElementTemplateManager().FindStrategyElementTemplate('MW_GuardAnchor'));
	if (Anchor == none)
	{
		`LOG("Machine Warfare: guard anchor template missing");
		return;
	}

	if (Anchor.GuardInstance == none)
	{
		Anchor.GuardInstance = new class'MW_ManipulatorGuard';
	}
	Guard = Anchor.GuardInstance;
	GuardObj = Guard;

	if (!`XEVENTMGR.IsRegistered(GuardObj, 'EnterSquadSelect', ELD_OnStateSubmitted, Guard.OnEnterSquadSelect))
	{
		`XEVENTMGR.RegisterForEvent(GuardObj, 'EnterSquadSelect', Guard.OnEnterSquadSelect, ELD_OnStateSubmitted);
	}

	if (!`XEVENTMGR.IsRegistered(GuardObj, 'LaunchMissionSelected', ELD_OnStateSubmitted, Guard.OnLaunchMissionSelected))
	{
		`XEVENTMGR.RegisterForEvent(GuardObj, 'LaunchMissionSelected', Guard.OnLaunchMissionSelected, ELD_OnStateSubmitted);
	}
}

function EventListenerReturn OnEnterSquadSelect(Object EventData, Object EventSource, XComGameState GameState, Name Event, Object CallbackData)
{
	WarnIfNoManipulator();
	return ELR_NoInterrupt;
}

function EventListenerReturn OnLaunchMissionSelected(Object EventData, Object EventSource, XComGameState GameState, Name Event, Object CallbackData)
{
	WarnIfNoManipulator();
	return ELR_NoInterrupt;
}

static function bool SquadHasManipulator(XComGameState_HeadquartersXCom XComHQ)
{
	local XComGameStateHistory History;
	local XComGameState_Unit UnitState;
	local StateObjectReference UnitRef;
	local int i;

	History = `XCOMHISTORY;

	for (i = 0; i < XComHQ.Squad.Length; ++i)
	{
		UnitRef = XComHQ.Squad[i];
		if (UnitRef.ObjectID == 0)
		{
			continue;
		}

		UnitState = XComGameState_Unit(History.GetGameStateForObjectID(UnitRef.ObjectID));
		if (UnitState == none)
		{
			continue;
		}

		// The Gremlin always has the manipulator built in; any other frame
		// needs the Third Arm module, which grants the interact abilities.
		if (UnitState.GetMyTemplateName() == 'MW_GremlinSoldier'
			|| UnitState.HasSoldierAbility('Interact_PlantBomb')
			|| UnitState.HasSoldierAbility('Interact_TakeVial')
			|| UnitState.HasSoldierAbility('Interact_StasisTube'))
		{
			return true;
		}
	}

	return false;
}

static function bool SquadIsEmpty(XComGameState_HeadquartersXCom XComHQ)
{
	local int i;

	for (i = 0; i < XComHQ.Squad.Length; ++i)
	{
		if (XComHQ.Squad[i].ObjectID != 0)
		{
			return false;
		}
	}

	return true;
}

function WarnIfNoManipulator()
{
	local XComGameStateHistory History;
	local XComGameState_HeadquartersXCom XComHQ;

	History = `XCOMHISTORY;
	XComHQ = XComGameState_HeadquartersXCom(History.GetSingleGameStateObjectForClass(class'XComGameState_HeadquartersXCom', true));

	if (XComHQ == none)
	{
		return;
	}

	// Nothing picked yet is not a warning: the player is still choosing.
	if (SquadIsEmpty(XComHQ))
	{
		return;
	}

	if (SquadHasManipulator(XComHQ))
	{
		return;
	}

	if (`HQPRES != none)
	{
		`HQPRES.UITempPopup("Machine Warfare", "No manipulator in the squad",
			"No unit in this squad can do the campaign's hands-on interactions (place X4, take the vial, take the stasis suit). Field the Gremlin or a frame carrying the Third Arm module.", true);
	}
}
