class MW_TrojanWatcher extends Object;

// Trojan disguise rules (DESIGN.md, "Trojan disguise"):
//
//  * A pod that can see the disguised frame when it attacks becomes aware.
//  * The disguise breaks on the attack itself (vanilla concealment does that).
//  * When every aware pod has been destroyed, the frame re-establishes the
//    disguise against the pods that never were aware.
//  * A scanner (ADVENT officer / shieldbearer) in a pod that can see the
//    disguised frame reveals it at the end of that pod's turn. The Signal
//    Jammer module buys one extra turn.
//
// Pods are the game's own AI groups (XComGameState_AIGroup); per-pod state is
// kept in MW_TrojanState so it saves with the campaign.

static function EnsureRegistered()
{
	local Object SourceObj;

	SourceObj = class'X2StrategyElementTemplateManager'.static.GetStrategyElementTemplateManager().FindStrategyElementTemplate('MW_GuardAnchor');
	if (SourceObj == none)
	{
		`LOG("Machine Warfare: trojan watcher anchor missing");
		return;
	}

	if (!`XEVENTMGR.IsRegistered(SourceObj, 'AbilityActivated', ELD_OnStateSubmitted, class'MW_TrojanWatcher'.static.OnAbilityActivated))
	{
		`XEVENTMGR.RegisterForEvent(SourceObj, 'AbilityActivated', class'MW_TrojanWatcher'.static.OnAbilityActivated, ELD_OnStateSubmitted, 50, , true);
	}
	if (!`XEVENTMGR.IsRegistered(SourceObj, 'UnitDied', ELD_OnStateSubmitted, class'MW_TrojanWatcher'.static.OnUnitDied))
	{
		`XEVENTMGR.RegisterForEvent(SourceObj, 'UnitDied', class'MW_TrojanWatcher'.static.OnUnitDied, ELD_OnStateSubmitted, 50, , true);
	}
	if (!`XEVENTMGR.IsRegistered(SourceObj, 'UnitGroupTurnEnded', ELD_OnStateSubmitted, class'MW_TrojanWatcher'.static.OnGroupTurnEnded))
	{
		`XEVENTMGR.RegisterForEvent(SourceObj, 'UnitGroupTurnEnded', class'MW_TrojanWatcher'.static.OnGroupTurnEnded, ELD_OnStateSubmitted, 50, , true);
	}
	if (!`XEVENTMGR.IsRegistered(SourceObj, 'OnTacticalBeginPlay', ELD_OnStateSubmitted, class'MW_TrojanWatcher'.static.OnTacticalBeginPlay))
	{
		`XEVENTMGR.RegisterForEvent(SourceObj, 'OnTacticalBeginPlay', class'MW_TrojanWatcher'.static.OnTacticalBeginPlay, ELD_OnStateSubmitted, 50, , true);
	}
	if (!`XEVENTMGR.IsRegistered(SourceObj, 'UnitGroupTurnBegun', ELD_OnStateSubmitted, class'MW_TrojanWatcher'.static.OnGroupTurnBegun))
	{
		`XEVENTMGR.RegisterForEvent(SourceObj, 'UnitGroupTurnBegun', class'MW_TrojanWatcher'.static.OnGroupTurnBegun, ELD_OnStateSubmitted, 50, , true);
	}
}

static function MW_TrojanState GetState()
{
	local XComGameStateHistory History;
	local XComGameState NewGameState;
	local MW_TrojanState TrojanState;

	History = `XCOMHISTORY;
	TrojanState = MW_TrojanState(History.GetSingleGameStateObjectForClass(class'MW_TrojanState', true));
	if (TrojanState == none)
	{
		NewGameState = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState("Machine Warfare: trojan state");
		TrojanState = MW_TrojanState(NewGameState.CreateStateObject(class'MW_TrojanState'));
		NewGameState.AddStateObject(TrojanState);
		`XCOMGAME.GameRuleset.SubmitGameState(NewGameState);
		TrojanState = MW_TrojanState(History.GetSingleGameStateObjectForClass(class'MW_TrojanState', true));
	}
	return TrojanState;
}

static function bool IsDisguised(XComGameState_Unit UnitState)
{
	local MW_TrojanState TrojanState;

	if (UnitState == none || !UnitState.IsAlive() || UnitState.GetTeam() != eTeam_XCOM || !UnitState.HasSoldierAbility('MW_TrojanDisguise'))
	{
		return false;
	}

	TrojanState = GetState();
	return TrojanState != none && TrojanState.RevealedUnitIDs.Find(UnitState.ObjectID) == INDEX_NONE;
}

// Can this enemy unit carry a scanner? (ADVENT officer / shieldbearer class)
static function bool IsScannerTemplate(XComGameState_Unit UnitState)
{
	local string TemplateName;

	TemplateName = string(UnitState.GetMyTemplateName());
	return InStr(TemplateName, "AdvCaptain") == 0 || InStr(TemplateName, "AdvShieldBearer") == 0;
}

// Tactical start: decide which pods carry a scanner this mission. The roll
// is per pod, once; reinforcements that arrive later are not scanned for.
static function EventListenerReturn OnTacticalBeginPlay(Object EventData, Object EventSource, XComGameState GameState, Name Event, Object CallbackData)
{
	local XComGameStateHistory History;
	local XComGameState_CampaignSettings Settings;
	local XComGameState_AIGroup GroupState;
	local XComGameState_Unit Member;
	local StateObjectReference MemberRef;
	local XComGameState NewGameState;
	local MW_TrojanState TrojanState;
	local int Chance;
	local bool bCandidate;

	History = `XCOMHISTORY;
	Settings = XComGameState_CampaignSettings(History.GetSingleGameStateObjectForClass(class'XComGameState_CampaignSettings'));

	// Rookie 1/6, veteran 1/5, commander 1/3, legend 1/2.
	Chance = 20;
	if (Settings != none)
	{
		switch (Settings.DifficultySetting)
		{
		case 0: Chance = 17; break;
		case 1: Chance = 20; break;
		case 2: Chance = 33; break;
		default: Chance = 50; break;
		}
	}

	TrojanState = GetState();
	if (TrojanState == none)
	{
		return ELR_NoInterrupt;
	}

	NewGameState = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState("Machine Warfare: scanner roll");
	TrojanState = MW_TrojanState(NewGameState.ModifyStateObject(class'MW_TrojanState', TrojanState.ObjectID));
	TrojanState.ScannerGroupIDs.Length = 0;
	TrojanState.ScanPendingGroupIDs.Length = 0;
	TrojanState.AwareGroupIDs.Length = 0;

	foreach History.IterateByClassType(class'XComGameState_AIGroup', GroupState)
	{
		bCandidate = false;
		foreach GroupState.m_arrMembers(MemberRef)
		{
			Member = XComGameState_Unit(History.GetGameStateForObjectID(MemberRef.ObjectID));
			if (Member != none && Member.IsAlive() && IsScannerTemplate(Member))
			{
				bCandidate = true;
				break;
			}
		}
		if (bCandidate && Rand(100) < Chance)
		{
			TrojanState.ScannerGroupIDs.AddItem(GroupState.ObjectID);
		}
	}

	`XCOMGAME.GameRuleset.SubmitGameState(NewGameState);
	`LOG("Machine Warfare: scanner pods this mission = " $ TrojanState.ScannerGroupIDs.Length);

	return ELR_NoInterrupt;
}

static function bool GroupCanSeeUnit(XComGameState_AIGroup GroupState, XComGameState_Unit UnitState)
{
	local XComGameStateHistory History;
	local XComGameState_Unit Member;
	local StateObjectReference MemberRef;

	History = `XCOMHISTORY;
	foreach GroupState.m_arrMembers(MemberRef)
	{
		Member = XComGameState_Unit(History.GetGameStateForObjectID(MemberRef.ObjectID));
		if (Member != none && Member.IsAlive() && class'X2TacticalVisibilityHelpers'.static.CanUnitSeeLocation(Member.ObjectID, UnitState.TileLocation))
		{
			return true;
		}
	}
	return false;
}

static function bool GroupHasLivingMembers(XComGameState_AIGroup GroupState)
{
	local XComGameStateHistory History;
	local XComGameState_Unit Member;
	local StateObjectReference MemberRef;

	History = `XCOMHISTORY;
	foreach GroupState.m_arrMembers(MemberRef)
	{
		Member = XComGameState_Unit(History.GetGameStateForObjectID(MemberRef.ObjectID));
		if (Member != none && Member.IsAlive())
		{
			return true;
		}
	}
	return false;
}

// The ADVENT twin of a frame: a pod accepts a disguised frame only if one of
// its living members carries the same template family (DESIGN.md, "Trojan
// disguise"). Frames without a twin (Gremlin, Drone, SPARK) are accepted
// nowhere.
static function string UnitFamily(XComGameState_Unit UnitState)
{
	local string TemplateName;

	TemplateName = string(UnitState.GetMyTemplateName());
	if (InStr(TemplateName, "MEC") >= 0 || InStr(TemplateName, "Shiv") >= 0)
	{
		return "MEC";
	}
	if (InStr(TemplateName, "Heavy") >= 0)
	{
		return "Sectopod";
	}
	if (InStr(TemplateName, "Camo") >= 0)
	{
		return "Spectre";
	}
	return "";
}

static function bool PodMatchesUnit(XComGameState_AIGroup GroupState, XComGameState_Unit UnitState)
{
	local XComGameStateHistory History;
	local XComGameState_Unit Member;
	local StateObjectReference MemberRef;
	local string Family;

	Family = UnitFamily(UnitState);
	if (Family == "")
	{
		return false;
	}

	History = `XCOMHISTORY;
	foreach GroupState.m_arrMembers(MemberRef)
	{
		Member = XComGameState_Unit(History.GetGameStateForObjectID(MemberRef.ObjectID));
		if (Member != none && Member.IsAlive() && InStr(string(Member.GetMyTemplateName()), Family) >= 0)
		{
			return true;
		}
	}
	return false;
}

// A pod with no matching member does not accept the disguise: once it can
// see the frame, that pod is aware and the disguise is gone. Re-checked at
// the start of every pod turn, which covers pods that gained or lost members.
static function EventListenerReturn OnGroupTurnBegun(Object EventData, Object EventSource, XComGameState GameState, Name Event, Object CallbackData)
{
	local XComGameState_AIGroup GroupState;
	local XComGameStateHistory History;
	local XComGameState_Unit UnitState;
	local MW_TrojanState TrojanState;
	local XComGameState NewGameState;

	GroupState = XComGameState_AIGroup(EventSource);
	if (GroupState == none)
	{
		return ELR_NoInterrupt;
	}

	History = `XCOMHISTORY;
	NewGameState = none;

	foreach History.IterateByClassType(class'XComGameState_Unit', UnitState)
	{
		if (!IsDisguised(UnitState) || !GroupCanSeeUnit(GroupState, UnitState) || PodMatchesUnit(GroupState, UnitState))
		{
			continue;
		}

		TrojanState = GetState();
		if (TrojanState != none && TrojanState.AwareGroupIDs.Find(GroupState.ObjectID) == INDEX_NONE)
		{
			if (NewGameState == none)
			{
				NewGameState = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState("Machine Warfare: pod sees past the disguise");
				TrojanState = MW_TrojanState(NewGameState.ModifyStateObject(class'MW_TrojanState', TrojanState.ObjectID));
			}
			TrojanState.AwareGroupIDs.AddItem(GroupState.ObjectID);
		}

		RevealUnit(UnitState);
		`LOG("Machine Warfare: a pod with no matching machine saw through the disguise");
	}

	if (NewGameState != none)
	{
		`XCOMGAME.GameRuleset.SubmitGameState(NewGameState);
	}

	return ELR_NoInterrupt;
}

// The disguised frame attacked: every pod that could see it is now aware.
static function EventListenerReturn OnAbilityActivated(Object EventData, Object EventSource, XComGameState GameState, Name Event, Object CallbackData)
{
	local XComGameState_Ability Ability;
	local XComGameState_Unit UnitState;
	local X2AbilityTemplate AbilityTemplate;
	local XComGameStateHistory History;
	local XComGameState_AIGroup GroupState;
	local MW_TrojanState TrojanState;
	local XComGameState NewGameState;
	local bool bSees;

	Ability = XComGameState_Ability(EventData);
	UnitState = XComGameState_Unit(EventSource);
	if (Ability == none || UnitState == none || !IsDisguised(UnitState))
	{
		return ELR_NoInterrupt;
	}

	AbilityTemplate = Ability.GetMyTemplate();
	if (AbilityTemplate == none || AbilityTemplate.Hostility != eHostility_Offensive)
	{
		return ELR_NoInterrupt;
	}

	TrojanState = GetState();
	if (TrojanState == none)
	{
		return ELR_NoInterrupt;
	}

	History = `XCOMHISTORY;
	NewGameState = none;
	foreach History.IterateByClassType(class'XComGameState_AIGroup', GroupState)
	{
		if (TrojanState.AwareGroupIDs.Find(GroupState.ObjectID) != INDEX_NONE)
		{
			continue;
		}
		bSees = GroupCanSeeUnit(GroupState, UnitState);
		if (!bSees)
		{
			continue;
		}
		if (NewGameState == none)
		{
			NewGameState = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState("Machine Warfare: pod aware of disguise");
			TrojanState = MW_TrojanState(NewGameState.ModifyStateObject(class'MW_TrojanState', TrojanState.ObjectID));
		}
		TrojanState.AwareGroupIDs.AddItem(GroupState.ObjectID);
	}

	if (NewGameState != none)
	{
		`XCOMGAME.GameRuleset.SubmitGameState(NewGameState);
		`LOG("Machine Warfare: pod saw through the disguise");
	}

	return ELR_NoInterrupt;
}

// An aware pod lost its last member: forget it, and if no aware pod is left
// the frame puts the disguise back on.
static function EventListenerReturn OnUnitDied(Object EventData, Object EventSource, XComGameState GameState, Name Event, Object CallbackData)
{
	local XComGameState_Unit DeadUnit;
	local XComGameStateHistory History;
	local XComGameState_AIGroup GroupState;
	local XComGameState_Unit UnitState;
	local MW_TrojanState TrojanState;
	local XComGameState NewGameState;
	local int Idx;
	local bool bAnyAware;

	DeadUnit = XComGameState_Unit(EventData);
	if (DeadUnit == none || DeadUnit.GetTeam() == eTeam_XCOM)
	{
		return ELR_NoInterrupt;
	}

	History = `XCOMHISTORY;
	TrojanState = GetState();
	if (TrojanState == none || TrojanState.AwareGroupIDs.Length == 0)
	{
		return ELR_NoInterrupt;
	}

	NewGameState = none;
	for (Idx = TrojanState.AwareGroupIDs.Length - 1; Idx >= 0; --Idx)
	{
		GroupState = XComGameState_AIGroup(History.GetGameStateForObjectID(TrojanState.AwareGroupIDs[Idx]));
		if (GroupState != none && GroupHasLivingMembers(GroupState))
		{
			continue;
		}
		if (NewGameState == none)
		{
			NewGameState = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState("Machine Warfare: aware pod destroyed");
			TrojanState = MW_TrojanState(NewGameState.ModifyStateObject(class'MW_TrojanState', TrojanState.ObjectID));
		}
		TrojanState.AwareGroupIDs.Remove(Idx, 1);
	}

	if (NewGameState == none)
	{
		return ELR_NoInterrupt;
	}

	bAnyAware = TrojanState.AwareGroupIDs.Length > 0;
	`XCOMGAME.GameRuleset.SubmitGameState(NewGameState);

	if (!bAnyAware)
	{
		foreach History.IterateByClassType(class'XComGameState_Unit', UnitState)
		{
			if (UnitState.GetTeam() == eTeam_XCOM && UnitState.IsAlive() && UnitState.HasSoldierAbility('MW_TrojanDisguise'))
			{
				ReapplyDisguise(UnitState);
			}
		}
		`LOG("Machine Warfare: aware pods gone, disguise re-established");
	}

	return ELR_NoInterrupt;
}

static function ReapplyDisguise(XComGameState_Unit UnitState)
{
	local XComGameState NewGameState;
	local XComGameState_Unit NewUnit;
	local X2Effect_Shadow Effect;
	local EffectAppliedData Params;
	local MW_TrojanState TrojanState;
	local int Idx;

	NewGameState = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState("Machine Warfare: re-disguise");
	NewUnit = XComGameState_Unit(NewGameState.ModifyStateObject(class'XComGameState_Unit', UnitState.ObjectID));

	TrojanState = GetState();
	if (TrojanState != none)
	{
		TrojanState = MW_TrojanState(NewGameState.ModifyStateObject(class'MW_TrojanState', TrojanState.ObjectID));
		Idx = TrojanState.RevealedUnitIDs.Find(UnitState.ObjectID);
		if (Idx != INDEX_NONE)
		{
			TrojanState.RevealedUnitIDs.Remove(Idx, 1);
		}
	}

	Effect = new class'X2Effect_Shadow';
	Effect.BuildPersistentEffect(1, true, false, false);
	Effect.EffectName = 'Shadow';

	Params.TargetStateObjectRef = UnitState.GetReference();
	Params.SourceStateObjectRef = UnitState.GetReference();
	Params.PlayerStateObjectRef = UnitState.ControllingPlayer;
	Effect.ApplyEffect(Params, NewUnit, NewGameState);

	`XCOMGAME.GameRuleset.SubmitGameState(NewGameState);
}

// Scanner check at the end of a pod's turn.
static function EventListenerReturn OnGroupTurnEnded(Object EventData, Object EventSource, XComGameState GameState, Name Event, Object CallbackData)
{
	local XComGameState_AIGroup GroupState;
	local XComGameStateHistory History;
	local XComGameState_Unit UnitState;
	local MW_TrojanState TrojanState;
	local XComGameState NewGameState;
	local bool bJammer;
	local bool bPending;

	GroupState = XComGameState_AIGroup(EventSource);
	if (GroupState == none)
	{
		return ELR_NoInterrupt;
	}

	History = `XCOMHISTORY;
	TrojanState = GetState();
	if (TrojanState == none || TrojanState.ScannerGroupIDs.Find(GroupState.ObjectID) == INDEX_NONE)
	{
		return ELR_NoInterrupt;
	}

	bPending = TrojanState.ScanPendingGroupIDs.Find(GroupState.ObjectID) != INDEX_NONE;
	NewGameState = none;

	foreach History.IterateByClassType(class'XComGameState_Unit', UnitState)
	{
		if (!IsDisguised(UnitState))
		{
			continue;
		}
		if (!GroupCanSeeUnit(GroupState, UnitState))
		{
			continue;
		}

		bJammer = UnitState.HasItemOfTemplateType('MW_SignalJammer');

		// Signal Jammer: the first scan against this frame only starts the
		// clock; the verdict lands on the scanner's next turn.
		if (bJammer && !bPending)
		{
			if (NewGameState == none)
			{
				NewGameState = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState("Machine Warfare: scan jammed");
				TrojanState = MW_TrojanState(NewGameState.ModifyStateObject(class'MW_TrojanState', TrojanState.ObjectID));
			}
			if (TrojanState.ScanPendingGroupIDs.Find(GroupState.ObjectID) == INDEX_NONE)
			{
				TrojanState.ScanPendingGroupIDs.AddItem(GroupState.ObjectID);
			}
			`LOG("Machine Warfare: scanner jammed, scan delayed a turn");
			continue;
		}

		RevealUnit(UnitState);
		`LOG("Machine Warfare: scanner revealed the disguised frame");
	}

	if (NewGameState != none)
	{
		`XCOMGAME.GameRuleset.SubmitGameState(NewGameState);
	}

	return ELR_NoInterrupt;
}

// The scanner's verdict: strip the stealth effect from the frame.
static function RevealUnit(XComGameState_Unit UnitState)
{
	local XComGameStateHistory History;
	local XComGameState NewGameState;
	local XComGameState_Effect EffectState;
	local XComGameState_Effect NewEffect;
	local StateObjectReference EffectRef;
	local X2Effect_Persistent PersistentEffect;
	local MW_TrojanState TrojanState;

	History = `XCOMHISTORY;
	NewGameState = none;

	TrojanState = GetState();
	if (TrojanState != none && TrojanState.RevealedUnitIDs.Find(UnitState.ObjectID) == INDEX_NONE)
	{
		NewGameState = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState("Machine Warfare: disguise gone");
		TrojanState = MW_TrojanState(NewGameState.ModifyStateObject(class'MW_TrojanState', TrojanState.ObjectID));
		TrojanState.RevealedUnitIDs.AddItem(UnitState.ObjectID);
	}

	foreach UnitState.AffectedByEffects(EffectRef)
	{
		EffectState = XComGameState_Effect(History.GetGameStateForObjectID(EffectRef.ObjectID));
		if (EffectState == none)
		{
			continue;
		}
		PersistentEffect = EffectState.GetX2Effect();
		if (PersistentEffect == none || PersistentEffect.EffectName != 'Shadow')
		{
			continue;
		}
		if (NewGameState == none)
		{
			NewGameState = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState("Machine Warfare: disguise revealed");
			NewEffect = XComGameState_Effect(NewGameState.ModifyStateObject(class'XComGameState_Effect', EffectState.ObjectID));
		}
		else
		{
			NewEffect = XComGameState_Effect(NewGameState.ModifyStateObject(class'XComGameState_Effect', EffectState.ObjectID));
		}
		NewEffect.RemoveEffect(NewGameState, NewGameState, true);
	}

	if (NewGameState != none)
	{
		`XCOMGAME.GameRuleset.SubmitGameState(NewGameState);
	}
}
