class MachineWarfare_AbilitySet extends X2Ability;

// Passive stat abilities granted by Machine Warfare modules. Same shape as the
// vanilla item-granted abilities (X2Ability_ItemGrantedAbilitySet:
// NanofiberVestBonus / PlatedVestBonus): an effect applied to the wearer on
// tactical start, never shown as an activatable icon.
static function array<X2DataTemplate> CreateTemplates()
{
	local array<X2DataTemplate> Templates;

	Templates.AddItem(PlatingBonusAbility());
	Templates.AddItem(TargetingModuleBonusAbility());
	Templates.AddItem(SensorArrayBonusAbility());
	Templates.AddItem(HeavyFrameBonusAbility());
	Templates.AddItem(CamoStealthBonusAbility());
	Templates.AddItem(TrojanDisguiseAbility());
	Templates.AddItem(EmergencyDisengageAbility());
	Templates.AddItem(HoverConversionAbility());

	return Templates;
}

// +1 armour. Armour is ArmorMitigation with an ArmorChance of 100, matching
// how PlatedVest grants its armour point in vanilla.
static function X2AbilityTemplate PlatingBonusAbility()
{
	local X2AbilityTemplate Template;
	local X2Effect_PersistentStatChange Effect;

	`CREATE_X2ABILITY_TEMPLATE(Template, 'MW_PlatingBonus');
	Template.IconImage = "img:///UILibrary_PerkIcons.UIPerk_item_nanofibervest";
	Template.AbilitySourceName = 'eAbilitySource_Item';
	Template.eAbilityIconBehaviorHUD = EAbilityIconBehavior_NeverShow;
	Template.Hostility = eHostility_Neutral;
	Template.bDisplayInUITacticalText = false;

	Template.AbilityToHitCalc = default.DeadEye;
	Template.AbilityTargetStyle = default.SelfTarget;
	Template.AbilityTriggers.AddItem(default.UnitPostBeginPlayTrigger);

	Effect = new class'X2Effect_PersistentStatChange';
	Effect.BuildPersistentEffect(1, true, false, false);
	Effect.SetDisplayInfo(ePerkBuff_Passive, Template.LocFriendlyName, Template.GetMyLongDescription(), Template.IconImage, false, , Template.AbilitySourceName);
	Effect.AddPersistentStatChange(eStat_ArmorChance, 100);
	Effect.AddPersistentStatChange(eStat_ArmorMitigation, 1);
	Template.AddTargetEffect(Effect);

	Template.BuildNewGameStateFn = TypicalAbility_BuildGameState;

	return Template;
}

// +8 aim.
static function X2AbilityTemplate TargetingModuleBonusAbility()
{
	local X2AbilityTemplate Template;
	local X2Effect_PersistentStatChange Effect;

	`CREATE_X2ABILITY_TEMPLATE(Template, 'MW_TargetingModuleBonus');
	Template.IconImage = "img:///UILibrary_PerkIcons.UIPerk_deadeye";
	Template.AbilitySourceName = 'eAbilitySource_Item';
	Template.eAbilityIconBehaviorHUD = EAbilityIconBehavior_NeverShow;
	Template.Hostility = eHostility_Neutral;
	Template.bDisplayInUITacticalText = false;

	Template.AbilityToHitCalc = default.DeadEye;
	Template.AbilityTargetStyle = default.SelfTarget;
	Template.AbilityTriggers.AddItem(default.UnitPostBeginPlayTrigger);

	Effect = new class'X2Effect_PersistentStatChange';
	Effect.BuildPersistentEffect(1, true, false, false);
	Effect.SetDisplayInfo(ePerkBuff_Passive, Template.LocFriendlyName, Template.GetMyLongDescription(), Template.IconImage, false, , Template.AbilitySourceName);
	Effect.AddPersistentStatChange(eStat_Offense, 8);
	Template.AddTargetEffect(Effect);

	Template.BuildNewGameStateFn = TypicalAbility_BuildGameState;

	return Template;
}

// +2 sight radius.
static function X2AbilityTemplate SensorArrayBonusAbility()
{
	local X2AbilityTemplate Template;
	local X2Effect_PersistentStatChange Effect;

	`CREATE_X2ABILITY_TEMPLATE(Template, 'MW_SensorArrayBonus');
	Template.IconImage = "img:///UILibrary_PerkIcons.UIPerk_intrusionprotocol";
	Template.AbilitySourceName = 'eAbilitySource_Item';
	Template.eAbilityIconBehaviorHUD = EAbilityIconBehavior_NeverShow;
	Template.Hostility = eHostility_Neutral;
	Template.bDisplayInUITacticalText = false;

	Template.AbilityToHitCalc = default.DeadEye;
	Template.AbilityTargetStyle = default.SelfTarget;
	Template.AbilityTriggers.AddItem(default.UnitPostBeginPlayTrigger);

	Effect = new class'X2Effect_PersistentStatChange';
	Effect.BuildPersistentEffect(1, true, false, false);
	Effect.SetDisplayInfo(ePerkBuff_Passive, Template.LocFriendlyName, Template.GetMyLongDescription(), Template.IconImage, false, , Template.AbilitySourceName);
	Effect.AddPersistentStatChange(eStat_SightRadius, 2);
	Template.AddTargetEffect(Effect);

	Template.BuildNewGameStateFn = TypicalAbility_BuildGameState;

	return Template;
}

// The heavy frame's built-in protection: maximum armour and intrinsic cover
// against every attack. Intrinsic cover is a flat defence bonus (full cover
// is +40 in XCOM 2), so it reads the same as standing in full cover, from any
// angle. The rear-arc halving from DESIGN.md needs a shot-time hook and is
// not modelled here yet.
static function X2AbilityTemplate HeavyFrameBonusAbility()
{
	local X2AbilityTemplate Template;
	local X2Effect_PersistentStatChange Effect;
	local MW_Effect_HeavyCover CoverEffect;

	`CREATE_X2ABILITY_TEMPLATE(Template, 'MW_HeavyFrameBonus');
	Template.IconImage = "img:///UILibrary_PerkIcons.UIPerk_platedarmor";
	Template.AbilitySourceName = 'eAbilitySource_Item';
	Template.eAbilityIconBehaviorHUD = EAbilityIconBehavior_NeverShow;
	Template.Hostility = eHostility_Neutral;
	Template.bDisplayInUITacticalText = false;

	Template.AbilityToHitCalc = default.DeadEye;
	Template.AbilityTargetStyle = default.SelfTarget;
	Template.AbilityTriggers.AddItem(default.UnitPostBeginPlayTrigger);

	Effect = new class'X2Effect_PersistentStatChange';
	Effect.BuildPersistentEffect(1, true, false, false);
	Effect.SetDisplayInfo(ePerkBuff_Passive, Template.LocFriendlyName, Template.GetMyLongDescription(), Template.IconImage, false, , Template.AbilitySourceName);
	Effect.AddPersistentStatChange(eStat_ArmorChance, 100);
	Effect.AddPersistentStatChange(eStat_ArmorMitigation, 2);
	Template.AddTargetEffect(Effect);

	// Intrinsic cover: full from the front arc, half from the rear cone
	// (MW_Effect_HeavyCover.GetToHitAsTargetModifiers).
	CoverEffect = new class'MW_Effect_HeavyCover';
	CoverEffect.BuildPersistentEffect(1, true, false, false);
	CoverEffect.SetDisplayInfo(ePerkBuff_Passive, Template.LocFriendlyName, Template.GetMyLongDescription(), Template.IconImage, false, , Template.AbilitySourceName);
	Template.AddTargetEffect(CoverEffect);

	Template.BuildNewGameStateFn = TypicalAbility_BuildGameState;

	return Template;
}

// The camo frame's built-in stealth: the vanilla Shadow (Reaper) stealth
// effect as a passive, so the frame stays concealed until it breaks
// concealment itself.
static function X2AbilityTemplate CamoStealthBonusAbility()
{
	local X2AbilityTemplate Template;
	local X2Effect_Shadow StealthEffect;

	`CREATE_X2ABILITY_TEMPLATE(Template, 'MW_CamoStealthBonus');
	Template.IconImage = "img:///UILibrary_XPACK_Common.PerkIcons.UIPerk_shadow";
	Template.AbilitySourceName = 'eAbilitySource_Item';
	Template.eAbilityIconBehaviorHUD = EAbilityIconBehavior_NeverShow;
	Template.Hostility = eHostility_Neutral;
	Template.bDisplayInUITacticalText = false;

	Template.AbilityToHitCalc = default.DeadEye;
	Template.AbilityTargetStyle = default.SelfTarget;
	Template.AbilityTriggers.AddItem(default.UnitPostBeginPlayTrigger);

	StealthEffect = new class'X2Effect_Shadow';
	StealthEffect.BuildPersistentEffect(1, true, true, false, eGameRule_PlayerTurnEnd);
	StealthEffect.SetDisplayInfo(ePerkBuff_Passive, Template.LocFriendlyName, Template.GetMyLongDescription(), Template.IconImage, false, , Template.AbilitySourceName);
	StealthEffect.bRemoveWhenTargetConcealmentBroken = true;
	Template.AddTargetEffect(StealthEffect);

	Template.BuildNewGameStateFn = TypicalAbility_BuildGameState;

	return Template;
}

// The Trojan disguise: the same stealth effect as the camo frame, but a
// separate ability so the Trojan watcher can tell a disguised frame from a
// camo frame.
static function X2AbilityTemplate TrojanDisguiseAbility()
{
	local X2AbilityTemplate Template;
	local X2Effect_Shadow StealthEffect;

	`CREATE_X2ABILITY_TEMPLATE(Template, 'MW_TrojanDisguise');
	Template.IconImage = "img:///UILibrary_XPACK_Common.PerkIcons.UIPerk_shadow";
	Template.AbilitySourceName = 'eAbilitySource_Item';
	Template.eAbilityIconBehaviorHUD = EAbilityIconBehavior_NeverShow;
	Template.Hostility = eHostility_Neutral;
	Template.bDisplayInUITacticalText = false;

	Template.AbilityToHitCalc = default.DeadEye;
	Template.AbilityTargetStyle = default.SelfTarget;
	Template.AbilityTriggers.AddItem(default.UnitPostBeginPlayTrigger);

	StealthEffect = new class'X2Effect_Shadow';
	StealthEffect.BuildPersistentEffect(1, true, true, false, eGameRule_PlayerTurnEnd);
	StealthEffect.SetDisplayInfo(ePerkBuff_Passive, Template.LocFriendlyName, Template.GetMyLongDescription(), Template.IconImage, false, , Template.AbilitySourceName);
	StealthEffect.bRemoveWhenTargetConcealmentBroken = true;
	Template.AddTargetEffect(StealthEffect);

	Template.BuildNewGameStateFn = TypicalAbility_BuildGameState;

	return Template;
}

// Fallback when the disguise is blown (DESIGN.md, "Balance intent"): one
// free move per mission, only usable once the frame is no longer disguised
// (no Shadow effect left). A free action with a single charge per mission:
// it costs no action point, so the frame can step back out of line of sight
// and the squad has to reach it.
static function X2AbilityTemplate EmergencyDisengageAbility()
{
	local X2AbilityTemplate Template;
	local X2AbilityCharges Charges;
	local X2AbilityCost_Charges ChargeCost;
	local X2Effect_GrantActionPoints PointEffect;
	local X2Condition_UnitEffects EffectCondition;

	`CREATE_X2ABILITY_TEMPLATE(Template, 'MW_EmergencyDisengage');
	Template.IconImage = "img:///MachineWarfare_Art.module_trojan_suite";
	Template.AbilitySourceName = 'eAbilitySource_Item';
	Template.eAbilityIconBehaviorHUD = EAbilityIconBehavior_AlwaysShow;
	Template.Hostility = eHostility_Neutral;

	Template.AbilityToHitCalc = default.DeadEye;
	Template.AbilityTargetStyle = default.SelfTarget;
	Template.AbilityTriggers.AddItem(default.PlayerInputTrigger);

	Charges = new class'X2AbilityCharges';
	Charges.InitialCharges = 1;
	Template.AbilityCharges = Charges;

	ChargeCost = new class'X2AbilityCost_Charges';
	ChargeCost.NumCharges = 1;
	Template.AbilityCosts.AddItem(ChargeCost);

	Template.AbilityCosts.AddItem(default.FreeActionCost);

	Template.AbilityShooterConditions.AddItem(default.LivingShooterProperty);
	Template.AddShooterEffectExclusions();

	// Only while the disguise is gone.
	EffectCondition = new class'X2Condition_UnitEffects';
	EffectCondition.AddExcludeEffect('Shadow', 'AA_UnitIsConcealed');
	Template.AbilityShooterConditions.AddItem(EffectCondition);

	PointEffect = new class'X2Effect_GrantActionPoints';
	PointEffect.NumActionPoints = 1;
	PointEffect.PointType = class'X2CharacterTemplateManager'.default.StandardActionPoint;
	Template.AddTargetEffect(PointEffect);

	Template.BuildNewGameStateFn = TypicalAbility_BuildGameState;

	return Template;
}

// Hover Conversion: the driving frame loses its terrain limit. What the
// driving template forbids are the vertical traversals (ladder, climb, jump
// up, drop down), so the module flips them back on with the vanilla
// persistent traversal-change effect; the frame keeps its own pawn and stats.
static function X2AbilityTemplate HoverConversionAbility()
{
	local X2AbilityTemplate Template;
	local X2Effect_PersistentTraversalChange TraversalEffect;

	`CREATE_X2ABILITY_TEMPLATE(Template, 'MW_HoverConversion');
	Template.IconImage = "img:///MachineWarfare_Art.module_hover_conversion";
	Template.AbilitySourceName = 'eAbilitySource_Item';
	Template.eAbilityIconBehaviorHUD = EAbilityIconBehavior_NeverShow;
	Template.Hostility = eHostility_Neutral;

	Template.AbilityToHitCalc = default.DeadEye;
	Template.AbilityTargetStyle = default.SelfTarget;
	Template.AbilityTriggers.AddItem(default.UnitPostBeginPlayTrigger);

	TraversalEffect = new class'X2Effect_PersistentTraversalChange';
	TraversalEffect.BuildPersistentEffect(1, true, false, false);
	TraversalEffect.SetDisplayInfo(ePerkBuff_Passive, Template.LocFriendlyName, Template.GetMyLongDescription(), Template.IconImage, false, , Template.AbilitySourceName);
	TraversalEffect.AddTraversalChange(eTraversal_ClimbLadder, true);
	TraversalEffect.AddTraversalChange(eTraversal_ClimbOver, true);
	TraversalEffect.AddTraversalChange(eTraversal_ClimbOnto, true);
	TraversalEffect.AddTraversalChange(eTraversal_DropDown, true);
	TraversalEffect.AddTraversalChange(eTraversal_JumpUp, true);
	TraversalEffect.AddTraversalChange(eTraversal_Ramp, true);
	Template.AddTargetEffect(TraversalEffect);

	Template.BuildNewGameStateFn = TypicalAbility_BuildGameState;

	return Template;
}
