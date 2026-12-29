class MW_ManipulatorGuard extends Object;

// Guards 2 and 3 of DESIGN.md's manipulator safety net.
//
//  3. Squad warning: when the deployment screen opens, or the mission is
//     confirmed, with a squad that has no unit able to do the campaign's
//     human interactions, show a plain text popup.
//  2. Recoverable part: when the Gremlin dies, the manipulator comes off the
//     wreck as a Third Arm item, so the capability survives the frame.
//
// Both handlers are static delegates (the vanilla DLC_3 achievement tracker
// registers static delegates the same way); the listener's source object is
// the MW_GuardAnchor template, which lives for the whole process.
static function EnsureRegistered()
{
	local Object SourceObj;

	SourceObj = class'X2StrategyElementTemplateManager'.static.GetStrategyElementTemplateManager().FindStrategyElementTemplate('MW_GuardAnchor');
	if (SourceObj == none)
	{
		`LOG("Machine Warfare: guard anchor template missing");
		return;
	}

	if (!`XEVENTMGR.IsRegistered(SourceObj, 'EnterSquadSelect', ELD_OnStateSubmitted, class'MW_ManipulatorGuard'.static.OnEnterSquadSelect))
	{
		`XEVENTMGR.RegisterForEvent(SourceObj, 'EnterSquadSelect', class'MW_ManipulatorGuard'.static.OnEnterSquadSelect, ELD_OnStateSubmitted, 50, , true);
	}

	if (!`XEVENTMGR.IsRegistered(SourceObj, 'LaunchMissionSelected', ELD_OnStateSubmitted, class'MW_ManipulatorGuard'.static.OnLaunchMissionSelected))
	{
		`XEVENTMGR.RegisterForEvent(SourceObj, 'LaunchMissionSelected', class'MW_ManipulatorGuard'.static.OnLaunchMissionSelected, ELD_OnStateSubmitted, 50, , true);
	}

	if (!`XEVENTMGR.IsRegistered(SourceObj, 'UnitDied', ELD_OnStateSubmitted, class'MW_ManipulatorGuard'.static.OnUnitDied))
	{
		`XEVENTMGR.RegisterForEvent(SourceObj, 'UnitDied', class'MW_ManipulatorGuard'.static.OnUnitDied, ELD_OnStateSubmitted, 50, , true);
	}
}

static function EventListenerReturn OnEnterSquadSelect(Object EventData, Object EventSource, XComGameState GameState, Name Event, Object CallbackData)
{
	WarnIfNoManipulator();
	return ELR_NoInterrupt;
}

static function EventListenerReturn OnLaunchMissionSelected(Object EventData, Object EventSource, XComGameState GameState, Name Event, Object CallbackData)
{
	WarnIfNoManipulator();
	return ELR_NoInterrupt;
}

// Guard 2: the Gremlin dies, the manipulator is recovered as a Third Arm.
static function EventListenerReturn OnUnitDied(Object EventData, Object EventSource, XComGameState GameState, Name Event, Object CallbackData)
{
	local XComGameState_Unit UnitState;
	local XComGameStateHistory History;
	local XComGameState_HeadquartersXCom XComHQ;
	local XComGameState NewGameState;
	local XComGameState_Item ItemState;
	local X2ItemTemplate ItemTemplate;

	if (GameState != none && GameState.GetContext() != none && GameState.GetContext().InterruptionStatus == eInterruptionStatus_Interrupt)
	{
		return ELR_NoInterrupt;
	}

	UnitState = XComGameState_Unit(EventData);
	if (UnitState == none || UnitState.GetMyTemplateName() != 'MW_GremlinSoldier')
	{
		return ELR_NoInterrupt;
	}

	History = `XCOMHISTORY;
	XComHQ = XComGameState_HeadquartersXCom(History.GetSingleGameStateObjectForClass(class'XComGameState_HeadquartersXCom'));
	if (XComHQ == none)
	{
		return ELR_NoInterrupt;
	}

	ItemTemplate = class'X2ItemTemplateManager'.static.GetItemTemplateManager().FindItemTemplate('MW_ThirdArm');
	if (ItemTemplate == none)
	{
		return ELR_NoInterrupt;
	}

	NewGameState = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState("Manipulator recovered from Gremlin wreck");
	XComHQ = XComGameState_HeadquartersXCom(NewGameState.ModifyStateObject(class'XComGameState_HeadquartersXCom', XComHQ.ObjectID));
	ItemState = ItemTemplate.CreateInstanceFromTemplate(NewGameState);
	XComHQ.PutItemInInventory(NewGameState, ItemState, true);
	`XCOMGAME.GameRuleset.SubmitGameState(NewGameState);

	`LOG("Machine Warfare: Gremlin down, manipulator recovered as a Third Arm");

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

static function WarnIfNoManipulator()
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
