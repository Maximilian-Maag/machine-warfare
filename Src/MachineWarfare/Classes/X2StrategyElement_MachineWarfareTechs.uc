class X2StrategyElement_MachineWarfareTechs extends X2StrategyElement;

// Research entries owned by Machine Warfare. Every module is a Proving Ground
// project, matching the design: the Mecha Workshop builds modules behind a
// research gate.
static function array<X2DataTemplate> CreateTemplates()
{
	local array<X2DataTemplate> Techs;
	local MW_GuardAnchor GuardAnchor;

	// State holder for the squad manipulator guard (see MW_GuardAnchor).
	GuardAnchor = new class'MW_GuardAnchor';
	GuardAnchor.SetTemplateName('MW_GuardAnchor');
	Techs.AddItem(GuardAnchor);

	Techs.AddItem(CreateModuleTechTemplate('MW_ThirdArm', "img:///UILibrary_StrategyImages.ResearchTech.TECH_EXOSuit", 5));
	Techs.AddItem(CreateModuleTechTemplate('MW_Plating', "img:///UILibrary_StrategyImages.ResearchTech.TECH_Nanofiber_Materials", 3));
	Techs.AddItem(CreateModuleTechTemplate('MW_TargetingModule', "img:///UILibrary_StrategyImages.ResearchTech.TECH_Modular_Weapons", 3));
	Techs.AddItem(CreateModuleTechTemplate('MW_SensorArray', "img:///UILibrary_StrategyImages.ResearchTech.TECH_Advent_Officer", 3, 0, 'MW_ControlRoom'));
	Techs.AddItem(CreateModuleTechTemplate('MW_JumpJets', "img:///UILibrary_StrategyImages.ResearchTech.TECH_EXOSuit", 3, 3));
	Techs.AddItem(CreateModuleTechTemplate('MW_HoverConversion', "img:///UILibrary_StrategyImages.ResearchTech.TECH_EXOSuit", 5, 5));
	Techs.AddItem(CreateModuleTechTemplate('MW_SignalJammer', "img:///UILibrary_StrategyImages.ResearchTech.TECH_Advent_Officer", 3, 5, 'MW_ControlRoom'));
	Techs.AddItem(CreateModuleTechTemplate('MW_ShieldProjector', "img:///UILibrary_StrategyImages.ResearchTech.TECH_EXOSuit", 6, 8));
	Techs.AddItem(CreateModuleTechTemplate('MW_PileBunker', "img:///UILibrary_StrategyImages.ResearchTech.TECH_Modular_Weapons", 6));
	Techs.AddItem(CreateModuleTechTemplate('MW_RepairRig', "img:///UILibrary_StrategyImages.ResearchTech.TECH_Nanofiber_Materials", 4));
	Techs.AddItem(CreateModuleTechTemplate('MW_OverdriveCore', "img:///UILibrary_StrategyImages.ResearchTech.TECH_Elerium", 0, 10));
	Techs.AddItem(CreateModuleTechTemplate('MW_TrojanSuite', "img:///UILibrary_StrategyImages.ResearchTech.TECH_Advent_Officer", 4, 4, 'MW_ControlRoom'));

	return Techs;
}

// One Proving Ground project per module: a week of staff time and a little
// alloy. Deliberately cheap and ungated so the Gremlin's death never locks the
// campaign (see DESIGN.md, "Manipulator").
static function X2DataTemplate CreateModuleTechTemplate(name TemplateName, string Image, int AlloyCost, optional int EleriumCost = 0, optional name ExtraFacility = '')
{
	local X2TechTemplate Template;
	local ArtifactCost Resources;

	`CREATE_X2TEMPLATE(class'X2TechTemplate', Template, TemplateName);

	Template.PointsToComplete = class'X2StrategyElement_DefaultTechs'.static.StafferXDays(1, 7);
	Template.SortingTier = 1;
	Template.strImage = Image;
	Template.bProvingGround = true;

	// Modules are built in the Mecha Workshop; the network modules also
	// need the Control Room.
	Template.Requirements.RequiredFacilities.AddItem('MW_MechaWorkshop');
	if (ExtraFacility != '')
	{
		Template.Requirements.RequiredFacilities.AddItem(ExtraFacility);
	}

	if (AlloyCost > 0)
	{
		Resources.ItemTemplateName = 'AlienAlloy';
		Resources.Quantity = AlloyCost;
		Template.Cost.ResourceCosts.AddItem(Resources);
	}

	if (EleriumCost > 0)
	{
		Resources.ItemTemplateName = 'EleriumDust';
		Resources.Quantity = EleriumCost;
		Template.Cost.ResourceCosts.AddItem(Resources);
	}

	return Template;
}
