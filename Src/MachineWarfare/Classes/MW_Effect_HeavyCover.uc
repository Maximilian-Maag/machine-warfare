class MW_Effect_HeavyCover extends X2Effect_Persistent;

// The heavy frame's intrinsic cover, as designed in DESIGN.md: full cover
// (+40 defence, i.e. -40 to the attacker's hit chance) against attacks from
// the front arc, half cover (+20, i.e. -20) from the rear sector. The rear
// sector is a cone of +-60 degrees around dead aft, so shots from the side
// still meet full cover.
//
// Melee and indirect fire (grenades) ignore cover, as in vanilla.

// 60 degrees in Unreal rotation units (65536 == 360 degrees)
const REAR_HALF_ANGLE = 10923;

function GetToHitAsTargetModifiers(XComGameState_Effect EffectState, XComGameState_Unit Attacker, XComGameState_Unit Target, XComGameState_Ability AbilityState, class<X2AbilityToHitCalc> ToHitType, bool bMelee, bool bFlanking, bool bIndirectFire, out array<ShotModifierInfo> ShotModifiers)
{
	local ShotModifierInfo ModInfo;
	local int Intrinsic, TerrainCover, Value;

	if (bMelee || bIndirectFire)
	{
		return;
	}

	Intrinsic = IsAttackerInRearSector(Target, Attacker, bFlanking) ? 20 : 40;

	// Terrain cover resolves as vanilla; the intrinsic value tops it up rather
	// than stacking on top of it (DESIGN.md, frame matrix).
	TerrainCover = 0;
	if (!bFlanking && Target.CanTakeCover())
	{
		switch (Target.GetCoverTypeFromLocation())
		{
		case CT_MidLevel:
			TerrainCover = 20;
			break;
		case CT_Standing:
			TerrainCover = 40;
			break;
		}
	}

	Value = Intrinsic - TerrainCover;
	if (Value <= 0)
	{
		return;
	}

	ModInfo.ModType = eHit_Success;
	ModInfo.Reason = FriendlyName;
	ModInfo.Value = -Value;

	ShotModifiers.AddItem(ModInfo);
}

// True when the attacker sits in the rear cone of the target. If the target's
// tactical actor cannot be found, fall back to the game's own flank flag.
static function bool IsAttackerInRearSector(XComGameState_Unit Target, XComGameState_Unit Attacker, bool bFlanking)
{
	local XGUnit TargetUnit;
	local vector TargetPos, AttackerPos, ToAttacker;
	local int FacingYaw, AttackerYaw, Delta;

	TargetUnit = XGUnit(Target.GetVisualizer());
	if (TargetUnit == none)
	{
		return bFlanking;
	}

	TargetPos = `XWORLD.GetPositionFromTileCoordinates(Target.TileLocation);
	AttackerPos = `XWORLD.GetPositionFromTileCoordinates(Attacker.TileLocation);
	ToAttacker = AttackerPos - TargetPos;

	FacingYaw = NormalizeRotAxis(TargetUnit.Rotation.Yaw);
	AttackerYaw = NormalizeRotAxis(int(Atan2(ToAttacker.Y, ToAttacker.X) * 10430.3784));

	Delta = Abs(NormalizeRotAxis(AttackerYaw - FacingYaw));

	return Delta >= (32768 - REAR_HALF_ANGLE);
}
