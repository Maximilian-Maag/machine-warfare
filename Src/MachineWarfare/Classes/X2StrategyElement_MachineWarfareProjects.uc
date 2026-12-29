class X2StrategyElement_MachineWarfareProjects extends X2StrategyElement;

// The rebuild half of the salvage chain: once the matching enemy has been
// autopsied, a repeatable Proving Ground project assembles a frame of that
// class and hands it to the crew as a ready soldier.
//
//   AutopsyAdventMEC  -> MW_BuildDrone, MW_BuildMEC
//   AutopsySectopod   -> MW_BuildHeavy
static function array<X2DataTemplate> CreateTemplates()
{
	local array<X2DataTemplate> Techs;

	Techs.AddItem(CreateBuildDroneTemplate());
	Techs.AddItem(CreateBuildMECTemplate());
	Techs.AddItem(CreateBuildHeavyTemplate());
	Techs.AddItem(CreateBuildCamoTemplate());

	return Techs;
}

static function X2DataTemplate CreateBuildDroneTemplate()
{
	local X2TechTemplate Template;

	Template = CreateBuildProjectTemplate('MW_BuildDrone', "img:///UILibrary_StrategyImages.ResearchTech.TECH_EXOSuit", 7);

	AddCost(Template, 'Supplies', 25);
	AddCost(Template, 'AlienAlloy', 5);

	Template.ResearchCompletedFn = BuildDrone;
	SetAutopsyRequirement(Template, 'AutopsyAdventMEC');

	return Template;
}

static function X2DataTemplate CreateBuildMECTemplate()
{
	local X2TechTemplate Template;

	Template = CreateBuildProjectTemplate('MW_BuildMEC', "img:///UILibrary_StrategyImages.ResearchTech.TECH_EXOSuit", 14);

	AddCost(Template, 'Supplies', 50);
	AddCost(Template, 'AlienAlloy', 10);

	Template.ResearchCompletedFn = BuildMEC;
	SetAutopsyRequirement(Template, 'AutopsyAdventMEC');

	return Template;
}

static function X2DataTemplate CreateBuildHeavyTemplate()
{
	local X2TechTemplate Template;

	Template = CreateBuildProjectTemplate('MW_BuildHeavy', "img:///UILibrary_StrategyImages.ResearchTech.TECH_EXOSuit", 21);

	AddCost(Template, 'Supplies', 100);
	AddCost(Template, 'AlienAlloy', 20);
	AddCost(Template, 'EleriumDust', 5);

	Template.ResearchCompletedFn = BuildHeavy;
	SetAutopsyRequirement(Template, 'AutopsySectopod');

	return Template;
}

static function X2DataTemplate CreateBuildCamoTemplate()
{
	local X2TechTemplate Template;

	Template = CreateBuildProjectTemplate('MW_BuildCamo', "img:///UILibrary_StrategyImages.ResearchTech.TECH_EXOSuit", 14);

	AddCost(Template, 'Supplies', 50);
	AddCost(Template, 'AlienAlloy', 10);

	Template.ResearchCompletedFn = BuildCamo;
	SetAutopsyRequirement(Template, 'AutopsySpectre');

	return Template;
}

static function X2TechTemplate CreateBuildProjectTemplate(name TemplateName, string Image, int Days)
{
	local X2TechTemplate Template;

	`CREATE_X2TEMPLATE(class'X2TechTemplate', Template, TemplateName);

	Template.PointsToComplete = class'X2StrategyElement_DefaultTechs'.static.StafferXDays(1, Days);
	Template.SortingTier = 1;
	Template.strImage = Image;
	Template.bProvingGround = true;
	Template.bRepeatable = true;

	return Template;
}

static function AddCost(X2TechTemplate Template, name ItemName, int Quantity)
{
	local ArtifactCost Resources;

	Resources.ItemTemplateName = ItemName;
	Resources.Quantity = Quantity;
	Template.Cost.ResourceCosts.AddItem(Resources);
}

// The project shows up only after the matching autopsy is done.
static function SetAutopsyRequirement(X2TechTemplate Template, name AutopsyTech)
{
	Template.Requirements.RequiredTechs.AddItem(AutopsyTech);
}

static function BuildDrone(XComGameState NewGameState, XComGameState_Tech TechState)
{
	CreateFrameSoldier(NewGameState, 'MW_DroneSoldier');
}

static function BuildMEC(XComGameState NewGameState, XComGameState_Tech TechState)
{
	CreateFrameSoldier(NewGameState, 'MW_MECSoldier');
}

static function BuildHeavy(XComGameState NewGameState, XComGameState_Tech TechState)
{
	CreateFrameSoldier(NewGameState, 'MW_HeavySoldier');
}

static function BuildCamo(XComGameState NewGameState, XComGameState_Tech TechState)
{
	CreateFrameSoldier(NewGameState, 'MW_CamoSoldier');
}

// Same shape as the vanilla BuildSpark completion: new unit from the
// character template, active, geared, on the crew.
static function CreateFrameSoldier(XComGameState NewGameState, name CharacterTemplateName)
{
	local XComGameStateHistory History;
	local XComGameState_HeadquartersXCom XComHQ;
	local XComGameState_Unit UnitState;
	local XComOnlineProfileSettings ProfileSettings;

	History = `XCOMHISTORY;

	foreach NewGameState.IterateByClassType(class'XComGameState_HeadquartersXCom', XComHQ)
	{
		break;
	}

	if (XComHQ == none)
	{
		XComHQ = XComGameState_HeadquartersXCom(History.GetSingleGameStateObjectForClass(class'XComGameState_HeadquartersXCom'));
		XComHQ = XComGameState_HeadquartersXCom(NewGameState.ModifyStateObject(class'XComGameState_HeadquartersXCom', XComHQ.ObjectID));
	}

	ProfileSettings = `XPROFILESETTINGS;
	UnitState = `CHARACTERPOOLMGR.CreateCharacter(NewGameState, ProfileSettings.Data.m_eCharPoolUsage, CharacterTemplateName);
	UnitState.RandomizeStats();
	UnitState.ApplyInventoryLoadout(NewGameState);
	UnitState.ApplySquaddieLoadout(NewGameState, XComHQ);
	UnitState.SetStatus(eStatus_Active);
	UnitState.bNeedsNewClassPopup = false;
	XComHQ.AddToCrew(NewGameState, UnitState);
}
