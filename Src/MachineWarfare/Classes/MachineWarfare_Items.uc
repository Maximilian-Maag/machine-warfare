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

	Template = NewModuleTemplate('MW_ThirdArm', "img:///UILibrary_PerkIcons.UIPerk_interact");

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

	Template = NewModuleTemplate('MW_Plating', "img:///UILibrary_PerkIcons.UIPerk_item_nanofibervest");

	Template.Abilities.AddItem('MW_PlatingBonus');
	Template.Requirements.RequiredTechs.AddItem('MW_Plating');

	AddCost(Template, 'AlienAlloy', 4);

	return Template;
}

// +8 aim (MW_TargetingModuleBonus).
static function X2DataTemplate CreateTargetingModule()
{
	local X2EquipmentTemplate Template;

	Template = NewModuleTemplate('MW_TargetingModule', "img:///UILibrary_PerkIcons.UIPerk_deadeye");

	Template.Abilities.AddItem('MW_TargetingModuleBonus');
	Template.Requirements.RequiredTechs.AddItem('MW_TargetingModule');

	AddCost(Template, 'AlienAlloy', 3);

	return Template;
}

// +2 sight radius (MW_SensorArrayBonus).
static function X2DataTemplate CreateSensorArray()
{
	local X2EquipmentTemplate Template;

	Template = NewModuleTemplate('MW_SensorArray', "img:///UILibrary_PerkIcons.UIPerk_scanning");

	Template.Abilities.AddItem('MW_SensorArrayBonus');
	Template.Requirements.RequiredTechs.AddItem('MW_SensorArray');

	AddCost(Template, 'AlienAlloy', 3);

	return Template;
}
