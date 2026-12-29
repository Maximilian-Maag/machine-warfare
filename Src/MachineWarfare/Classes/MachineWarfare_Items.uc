class MachineWarfare_Items extends X2Item;

// Items owned by Machine Warfare. Template names are prefixed MW_ so they
// cannot collide with vanilla or other mods.
static function array<X2DataTemplate> CreateTemplates()
{
	local array<X2DataTemplate> Items;

	Items.AddItem(CreateThirdArm());
	Items.AddItem(CreatePlating());
	Items.AddItem(CreateTargetingModule());
	Items.AddItem(CreateSensorArray());
	Items.AddItem(CreateJumpJets());
	Items.AddItem(CreateHoverConversion());
	Items.AddItem(CreateSignalJammer());
	Items.AddItem(CreateShieldProjector());
	Items.AddItem(CreatePileBunker());
	Items.AddItem(CreateRepairRig());
	Items.AddItem(CreateOverdriveCore());
	Items.AddItem(CreateTrojanSuite());
	Items.AddItem(CreateRelicRifle());
	Items.AddItem(CreateRelicRifleMk2());
	Items.AddItem(CreateRelicRifleMk3());

	return Items;
}

// Shared shape for every module: utility slot, price from MODULES.md.
static function X2EquipmentTemplate NewModuleTemplate(name TemplateName, string Image)
{
	local X2EquipmentTemplate Template;

	`CREATE_X2TEMPLATE(class'X2EquipmentTemplate', Template, TemplateName);

	Template.ItemCat = 'tech';
	Template.InventorySlot = eInvSlot_Utility;
	Template.strImage = Image;
	Template.CanBeBuilt = true;
	Template.Tier = 0;
	Template.TradingPostValue = 15;
	Template.PointsToComplete = 0;

	return Template;
}

static function AddCost(X2EquipmentTemplate Template, name ResourceName, int Quantity)
{
	local ArtifactCost Resources;

	Resources.ItemTemplateName = ResourceName;
	Resources.Quantity = Quantity;
	Template.Cost.ResourceCosts.AddItem(Resources);
}

// The Third Arm: the manipulator. Grants the objective interactions that
// vanilla only hands to human soldiers, so any frame with a free slot can
// pick up the Blacksite vial, plant X4 charges and reach the stasis suit.
static function X2DataTemplate CreateThirdArm()
{
	local X2EquipmentTemplate Template;

	Template = NewModuleTemplate('MW_ThirdArm', "img:///MachineWarfare_Art.module_third_arm");

	// Vanilla grants these on the soldier character template
	// (X2Character_DefaultCharacters). The item re-grants them per frame.
	Template.Abilities.AddItem('Interact_PlantBomb');
	Template.Abilities.AddItem('Interact_TakeVial');
	Template.Abilities.AddItem('Interact_StasisTube');

	Template.Requirements.RequiredTechs.AddItem('MW_ThirdArm');

	AddCost(Template, 'AlienAlloy', 5);
	AddCost(Template, 'Supplies', 25);

	return Template;
}

// +1 armour (MW_PlatingBonus in MachineWarfare_AbilitySet).
static function X2DataTemplate CreatePlating()
{
	local X2EquipmentTemplate Template;

	Template = NewModuleTemplate('MW_Plating', "img:///MachineWarfare_Art.module_plating");

	Template.Abilities.AddItem('MW_PlatingBonus');
	Template.Requirements.RequiredTechs.AddItem('MW_Plating');

	AddCost(Template, 'AlienAlloy', 4);

	return Template;
}

// +8 aim (MW_TargetingModuleBonus).
static function X2DataTemplate CreateTargetingModule()
{
	local X2EquipmentTemplate Template;

	Template = NewModuleTemplate('MW_TargetingModule', "img:///MachineWarfare_Art.module_targeting_module");

	Template.Abilities.AddItem('MW_TargetingModuleBonus');
	Template.Requirements.RequiredTechs.AddItem('MW_TargetingModule');

	AddCost(Template, 'AlienAlloy', 3);

	return Template;
}

// +2 sight radius (MW_SensorArrayBonus).
static function X2DataTemplate CreateSensorArray()
{
	local X2EquipmentTemplate Template;

	Template = NewModuleTemplate('MW_SensorArray', "img:///MachineWarfare_Art.module_sensor_array");

	Template.Abilities.AddItem('MW_SensorArrayBonus');
	Template.Requirements.RequiredTechs.AddItem('MW_SensorArray');

	AddCost(Template, 'AlienAlloy', 3);

	return Template;
}

// The rest of the module list from MODULES.md. Each is a utility-slot module
// behind its own Proving Ground project. Where a vanilla ability exists for
// the effect it is granted directly; the others are costed and buildable but
// their gameplay hook is still to come.
static function X2DataTemplate CreateJumpJets()
{
	local X2EquipmentTemplate Template;

	Template = NewModuleTemplate('MW_JumpJets', "img:///MachineWarfare_Art.module_jump_jets");
	Template.Abilities.AddItem('IcarusJump');
	Template.Requirements.RequiredTechs.AddItem('MW_JumpJets');
	AddCost(Template, 'AlienAlloy', 3);
	AddCost(Template, 'EleriumDust', 3);

	return Template;
}

static function X2DataTemplate CreateHoverConversion()
{
	local X2EquipmentTemplate Template;

	Template = NewModuleTemplate('MW_HoverConversion', "img:///MachineWarfare_Art.module_hover_conversion");
	Template.Requirements.RequiredTechs.AddItem('MW_HoverConversion');
	AddCost(Template, 'AlienAlloy', 5);
	AddCost(Template, 'EleriumDust', 5);

	return Template;
}

static function X2DataTemplate CreateSignalJammer()
{
	local X2EquipmentTemplate Template;

	Template = NewModuleTemplate('MW_SignalJammer', "img:///MachineWarfare_Art.module_signal_jammer");
	Template.Requirements.RequiredTechs.AddItem('MW_SignalJammer');
	AddCost(Template, 'AlienAlloy', 3);
	AddCost(Template, 'EleriumDust', 5);

	return Template;
}

static function X2DataTemplate CreateShieldProjector()
{
	local X2EquipmentTemplate Template;

	Template = NewModuleTemplate('MW_ShieldProjector', "img:///MachineWarfare_Art.module_shield_projector");
	Template.Abilities.AddItem('EnergyShield');
	Template.Requirements.RequiredTechs.AddItem('MW_ShieldProjector');
	AddCost(Template, 'AlienAlloy', 6);
	AddCost(Template, 'EleriumDust', 8);

	return Template;
}

// Melee arm; reuses the vanilla SPARK Strike ability.
static function X2DataTemplate CreatePileBunker()
{
	local X2EquipmentTemplate Template;

	Template = NewModuleTemplate('MW_PileBunker', "img:///MachineWarfare_Art.module_pile_bunker");
	Template.Abilities.AddItem('Strike');
	Template.Requirements.RequiredTechs.AddItem('MW_PileBunker');
	AddCost(Template, 'AlienAlloy', 6);

	return Template;
}

// Field repair; reuses the vanilla SPARK Repair ability.
static function X2DataTemplate CreateRepairRig()
{
	local X2EquipmentTemplate Template;

	Template = NewModuleTemplate('MW_RepairRig', "img:///MachineWarfare_Art.module_repair_rig");
	Template.Abilities.AddItem('Repair');
	Template.Requirements.RequiredTechs.AddItem('MW_RepairRig');
	AddCost(Template, 'AlienAlloy', 4);

	return Template;
}

// Extra action while powered; reuses the vanilla SPARK Overdrive ability.
static function X2DataTemplate CreateOverdriveCore()
{
	local X2EquipmentTemplate Template;

	Template = NewModuleTemplate('MW_OverdriveCore', "img:///MachineWarfare_Art.module_overdrive_core");
	Template.Abilities.AddItem('Overdrive');
	Template.Requirements.RequiredTechs.AddItem('MW_OverdriveCore');
	AddCost(Template, 'EleriumDust', 10);

	return Template;
}

// Disguise suite. The Trojan rules (per-pod disguise, scanner counter) are
// not implemented yet; the module exists so the slot and cost are real.
static function X2DataTemplate CreateTrojanSuite()
{
	local X2EquipmentTemplate Template;

	Template = NewModuleTemplate('MW_TrojanSuite', "img:///MachineWarfare_Art.module_trojan_suite");
	// First slice of the Trojan: the disguise is the vanilla stealth effect
	// (the design's "conditional concealment state"): the enemy ignores the
	// frame until it breaks concealment by attacking. Per-pod matching and
	// the scanner race are not in yet.
	Template.Abilities.AddItem('MW_TrojanDisguise');
	Template.Abilities.AddItem('MW_EmergencyDisengage');
	Template.Requirements.RequiredTechs.AddItem('MW_TrojanSuite');
	AddCost(Template, 'AlienAlloy', 4);
	AddCost(Template, 'EleriumDust', 4);

	return Template;
}

// The relic weapon: a one-of-a-kind rifle (one per campaign - the Proving
// Ground project that yields it is not repeatable). Its worth is the effect
// rather than the damage: two upgrade slots and an innate aim bonus. The
// Test Range upgrades it through three tiers.
static function X2DataTemplate CreateRelicRifle()
{
	return CreateRelicRifleTier('MW_RelicRifle', 3, 1, 1, 5, 5);
}

static function X2DataTemplate CreateRelicRifleMk2()
{
	return CreateRelicRifleTier('MW_RelicRifleMk2', 4, 2, 1, 7, 7);
}

static function X2DataTemplate CreateRelicRifleMk3()
{
	return CreateRelicRifleTier('MW_RelicRifleMk3', 5, 3, 2, 10, 10);
}

static function X2DataTemplate CreateRelicRifleTier(name TemplateName, int DamageBonus, int CritBonus, int PierceBonus, int AimBonus, int CritChanceBonus)
{
	local X2WeaponTemplate Template;

	`CREATE_X2TEMPLATE(class'X2WeaponTemplate', Template, TemplateName);
	Template.WeaponPanelImage = "_ConventionalRifle";
	Template.EquipSound = "Conventional_Weapon_Equip";

	Template.ItemCat = 'weapon';
	Template.WeaponCat = 'rifle';
	Template.WeaponTech = 'magnetic';
	Template.strImage = "img:///MachineWarfare_Art.relic_rifle";
	Template.Tier = 1;

	Template.RangeAccuracy = class'X2Item_DefaultWeapons'.default.MEDIUM_CONVENTIONAL_RANGE;
	Template.BaseDamage = class'X2Item_DefaultWeapons'.default.ASSAULTRIFLE_CONVENTIONAL_BASEDAMAGE;
	Template.BaseDamage.Damage += DamageBonus;
	Template.BaseDamage.Crit += CritBonus;
	Template.BaseDamage.Pierce += PierceBonus;
	Template.Aim = AimBonus;
	Template.CritChance = CritChanceBonus;
	Template.iClipSize = 4;
	Template.iSoundRange = class'X2Item_DefaultWeapons'.default.ASSAULTRIFLE_CONVENTIONAL_ISOUNDRANGE;
	Template.iEnvironmentDamage = class'X2Item_DefaultWeapons'.default.ASSAULTRIFLE_CONVENTIONAL_IENVIRONMENTDAMAGE;

	Template.NumUpgradeSlots = 2;
	Template.InventorySlot = eInvSlot_PrimaryWeapon;

	Template.Abilities.AddItem('StandardShot');
	Template.Abilities.AddItem('Overwatch');
	Template.Abilities.AddItem('OverwatchShot');
	Template.Abilities.AddItem('Reload');
	Template.Abilities.AddItem('HotLoadAmmo');

	Template.GameArchetype = "WP_AssaultRifle_CV.WP_AssaultRifle_CV";
	Template.UIArmoryCameraPointTag = 'UIPawnLocation_WeaponUpgrade_AssaultRifle';
	Template.iPhysicsImpulse = 5;

	Template.CanBeBuilt = false;
	Template.bInfiniteItem = false;
	Template.fKnockbackDamageAmount = 5.0f;
	Template.DamageTypeTemplateName = 'Projectile_MagXCom';

	return Template;
}
