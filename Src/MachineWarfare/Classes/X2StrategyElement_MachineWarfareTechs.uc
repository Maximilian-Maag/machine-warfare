class X2StrategyElement_MachineWarfareTechs extends X2StrategyElement;

// Research entries owned by Machine Warfare. The third arm is a Proving
// Ground project, matching the design: the Mecha Workshop builds modules
// behind a research gate.
static function array<X2DataTemplate> CreateTemplates()
{
	local array<X2DataTemplate> Techs;

	Techs.AddItem(CreateThirdArmTechTemplate());

	return Techs;
}

static function X2DataTemplate CreateThirdArmTechTemplate()
{
	local X2TechTemplate Template;
	local ArtifactCost Resources;

	`CREATE_X2TEMPLATE(class'X2TechTemplate', Template, 'MW_ThirdArm');

	Template.PointsToComplete = StafferXDays(1, 7);
	Template.SortingTier = 1;
	Template.strImage = "img:///UILibrary_StrategyImages.ResearchTech.TECH_EXOSuit";
	Template.bProvingGround = true;

	Resources.ItemTemplateName = 'AlienAlloy';
	Resources.Quantity = 5;
	Template.Cost.ResourceCosts.AddItem(Resources);

	return Template;
}
