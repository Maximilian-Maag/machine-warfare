class MachineWarfare_Items extends X2Item;

// Items owned by Machine Warfare. Template names are prefixed MW_ so they
// cannot collide with vanilla or other mods.
static function array<X2DataTemplate> CreateTemplates()
{
	local array<X2DataTemplate> Items;

	Items.AddItem(CreateThirdArm());

	return Items;
}

// The Third Arm: the manipulator. Grants the objective interactions that
// vanilla only hands to human soldiers, so any frame with a free slot can
// pick up the Blacksite vial, plant X4 charges and reach the stasis suit.
static function X2DataTemplate CreateThirdArm()
{
	local X2EquipmentTemplate Template;
	local ArtifactCost Resources;

	`CREATE_X2TEMPLATE(class'X2EquipmentTemplate', Template, 'MW_ThirdArm');

	Template.ItemCat = 'tech';
	Template.InventorySlot = eInvSlot_Utility;
	Template.strImage = "img:///UILibrary_PerkIcons.UIPerk_interact";

	// Vanilla grants these on the soldier character template
	// (X2Character_DefaultCharacters). The item re-grants them per frame.
	Template.Abilities.AddItem('Interact_PlantBomb');
	Template.Abilities.AddItem('Interact_TakeVial');
	Template.Abilities.AddItem('Interact_StasisTube');

	Template.CanBeBuilt = true;
	Template.Tier = 0;
	Template.TradingPostValue = 15;
	Template.PointsToComplete = 0;

	Template.Requirements.RequiredTechs.AddItem('MW_ThirdArm');

	Resources.ItemTemplateName = 'AlienAlloy';
	Resources.Quantity = 5;
	Template.Cost.ResourceCosts.AddItem(Resources);

	Resources.ItemTemplateName = 'Supplies';
	Resources.Quantity = 25;
	Template.Cost.ResourceCosts.AddItem(Resources);

	return Template;
}
