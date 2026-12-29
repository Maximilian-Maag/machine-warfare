class X2StrategyElement_MachineWarfareFacilities extends X2StrategyElement;

// The five Avenger rooms of DESIGN.md "Facilities". Each one is a normal
// buildable facility: cost, power, upkeep, one engineer slot, its own icon
// from Content/MachineWarfare_Art.upk and a room map cloned by
// tools/make_room_maps.py (Content/MW_*_A.upk). The staff-animation maps
// stay the vanilla ones.
//
// Capability wiring that exists today:
//   MW_MechaWorkshop  module projects (X2StrategyElement_MachineWarfareTechs)
//                     require the room
//   MW_RefitBay       the salvage rebuild projects
//                     (X2StrategyElement_MachineWarfareProjects) require it
// The remaining rooms (Salvage Yard, Test Range, Control Room) are buildable
// and enterable; their capabilities (wreck breakdown, relic tiers, network
// bonuses) are not implemented yet.
static function array<X2DataTemplate> CreateTemplates()
{
	local array<X2DataTemplate> Templates;

	Templates.AddItem(CreateEngineerStaffSlotTemplate());

	Templates.AddItem(CreateFacilityTemplate('MW_MechaWorkshop', "MW_MechaWorkshop_A", "AVG_Workshop_A_Anim",
		"img:///MachineWarfare_Art.facility_mecha_workshop", 10, -2, 20, 75));
	Templates.AddItem(CreateFacilityTemplate('MW_RefitBay', "MW_RefitBay_A", "AVG_ProvingGrounds_A_Anim",
		"img:///MachineWarfare_Art.facility_refit_bay", 14, -2, 20, 100));
	Templates.AddItem(CreateFacilityTemplate('MW_SalvageYard', "MW_SalvageYard_A", "AVG_Storage_A_Anim",
		"img:///MachineWarfare_Art.facility_salvage_yard", 10, -1, 15, 50));
	Templates.AddItem(CreateFacilityTemplate('MW_TestRange', "MW_TestRange_A", "AVG_ShadowChamber_A_Anim",
		"img:///MachineWarfare_Art.facility_test_range", 14, -2, 20, 100));
	Templates.AddItem(CreateFacilityTemplate('MW_ControlRoom', "MW_ControlRoom_A", "AVG_PsiLab_A_Anim",
		"img:///MachineWarfare_Art.facility_uplink_control", 14, -2, 25, 125));

	return Templates;
}

// A plain engineer slot: the vanilla default fill/empty functions, no
// facility-specific counters to keep in sync.
static function X2DataTemplate CreateEngineerStaffSlotTemplate()
{
	local X2StaffSlotTemplate Template;

	Template = class'X2StrategyElement_DefaultStaffSlots'.static.CreateStaffSlotTemplate('MW_EngineerStaffSlot');
	Template.bEngineerSlot = true;
	Template.UIStaffSlotClass = class'UIFacility_StaffSlot';
	return Template;
}

static function X2DataTemplate CreateFacilityTemplate(name TemplateName, string MapName, string AnimMapName,
	string Image, int Days, int Power, int Upkeep, int Supplies)
{
	local X2FacilityTemplate Template;
	local ArtifactCost Resources;
	local StaffSlotDefinition StaffSlotDef;

	`CREATE_X2TEMPLATE(class'X2FacilityTemplate', Template, TemplateName);

	Template.bIsCoreFacility = false;
	Template.bIsUniqueFacility = true;
	Template.bIsIndestructible = false;

	Template.MapName = MapName;
	Template.AnimMapName = AnimMapName;
	Template.strImage = Image;

	Template.SelectFacilityFn = class'X2StrategyElement_DefaultFacilities'.static.SelectFacility;
	Template.OnFacilityRemovedFn = class'X2StrategyElement_DefaultFacilities'.static.OnFacilityRemovedDefault;

	Template.UIFacilityClass = class'MW_UIFacility';
	Template.FacilityEnteredAkEvent = "";

	Template.BaseMinFillerCrew = 0;
	Template.MaxFillerCrew = 2;
	Template.FillerSlots.AddItem('Engineer');

	// One engineer slot.
	StaffSlotDef.StaffSlotTemplateName = 'MW_EngineerStaffSlot';
	Template.StaffSlotDefs.AddItem(StaffSlotDef);

	Template.PointsToComplete = class'X2StrategyElement_DefaultFacilities'.static.GetFacilityBuildDays(Days);
	Template.iPower = Power;
	Template.UpkeepCost = Upkeep;

	Resources.ItemTemplateName = 'Supplies';
	Resources.Quantity = Supplies;
	Template.Cost.ResourceCosts.AddItem(Resources);

	return Template;
}

// The Control Room replaces the Psi Lab: robots cannot use psionics, so the
// PsiChamber template is made permanently unavailable (a SpecialRequirements
// delegate that always returns false keeps it out of the build list).
static function ApplyVanillaPatches()
{
	local X2StrategyElementTemplateManager Manager;
	local X2FacilityTemplate PsiChamber;

	Manager = class'X2StrategyElementTemplateManager'.static.GetStrategyElementTemplateManager();
	PsiChamber = X2FacilityTemplate(Manager.FindStrategyElementTemplate('PsiChamber'));
	if (PsiChamber != none)
	{
		PsiChamber.Requirements.SpecialRequirementsFn = NeverBuildPsiLab;
		`LOG("Machine Warfare: Psi Lab disabled, Control Room takes the room");
	}
}

static function bool NeverBuildPsiLab()
{
	return false;
}
