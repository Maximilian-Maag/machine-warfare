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
	Techs.AddItem(CreateBuildRelicRifleTemplate());
	Techs.AddItem(CreateUpgradeRelicMk2Template());
	Techs.AddItem(CreateUpgradeRelicMk3Template());
	Techs.AddItem(CreateBreakdownWreckTemplate());

	return Techs;
}

static function X2DataTemplate CreateBuildDroneTemplate()
{
	local X2TechTemplate Template;

	Template = CreateBuildProjectTemplate('MW_BuildDrone', "img:///UILibrary_StrategyImages.ResearchTech.TECH_EXOSuit", 7);

	AddCost(Template, 'Supplies', 25);
	AddCost(Template, 'AlienAlloy', 5);

	Template.ResearchCompletedFn = BuildDrone;
	Template.Requirements.RequiredFacilities.AddItem('MW_RefitBay');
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
	Template.Requirements.RequiredFacilities.AddItem('MW_RefitBay');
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
	Template.Requirements.RequiredFacilities.AddItem('MW_RefitBay');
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
	Template.Requirements.RequiredFacilities.AddItem('MW_RefitBay');
	SetAutopsyRequirement(Template, 'AutopsySpectre');

	return Template;
}

// The relic weapon: a derelict-site prize, assembled once per campaign (not
// repeatable), handed over as an inventory item.
static function X2DataTemplate CreateBuildRelicRifleTemplate()
{
	local X2TechTemplate Template;

	Template = CreateBuildProjectTemplate('MW_BuildRelicRifle', "img:///UILibrary_StrategyImages.ResearchTech.TECH_Modular_Weapons", 21);
	Template.bRepeatable = false;

	AddCost(Template, 'Supplies', 150);
	AddCost(Template, 'AlienAlloy', 25);
	AddCost(Template, 'EleriumDust', 10);

	Template.ResearchCompletedFn = BuildRelicRifle;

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

static function BuildRelicRifle(XComGameState NewGameState, XComGameState_Tech TechState)
{
	local XComGameStateHistory History;
	local XComGameState_HeadquartersXCom XComHQ;
	local X2ItemTemplate ItemTemplate;
	local XComGameState_Item ItemState;

	History = `XCOMHISTORY;
	XComHQ = XComGameState_HeadquartersXCom(History.GetSingleGameStateObjectForClass(class'XComGameState_HeadquartersXCom'));
	if (XComHQ == none)
	{
		return;
	}

	ItemTemplate = class'X2ItemTemplateManager'.static.GetItemTemplateManager().FindItemTemplate('MW_RelicRifle');
	if (ItemTemplate == none)
	{
		return;
	}

	XComHQ = XComGameState_HeadquartersXCom(NewGameState.ModifyStateObject(class'XComGameState_HeadquartersXCom', XComHQ.ObjectID));
	ItemState = ItemTemplate.CreateInstanceFromTemplate(NewGameState);
	XComHQ.PutItemInInventory(NewGameState, ItemState, true);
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

// --- Test Range: relic rifle tiers ------------------------------------------
// Each upgrade consumes the previous rifle and hands back the next tier. The
// item requirement keeps the project visible only while you own the rifle.
static function X2DataTemplate CreateUpgradeRelicMk2Template()
{
	local X2TechTemplate Template;

	Template = CreateBuildProjectTemplate('MW_UpgradeRelicMk2', "img:///MachineWarfare_Art.relic_rifle", 14);
	Template.bRepeatable = false;
	Template.Requirements.RequiredFacilities.AddItem('MW_TestRange');
	Template.Requirements.RequiredItems.AddItem('MW_RelicRifle');

	AddCost(Template, 'Supplies', 75);
	AddCost(Template, 'AlienAlloy', 10);
	AddCost(Template, 'EleriumDust', 5);

	Template.ResearchCompletedFn = UpgradeRelicMk2;

	return Template;
}

static function X2DataTemplate CreateUpgradeRelicMk3Template()
{
	local X2TechTemplate Template;

	Template = CreateBuildProjectTemplate('MW_UpgradeRelicMk3', "img:///MachineWarfare_Art.relic_rifle", 21);
	Template.bRepeatable = false;
	Template.Requirements.RequiredFacilities.AddItem('MW_TestRange');
	Template.Requirements.RequiredItems.AddItem('MW_RelicRifleMk2');

	AddCost(Template, 'Supplies', 125);
	AddCost(Template, 'AlienAlloy', 20);
	AddCost(Template, 'EleriumDust', 10);

	Template.ResearchCompletedFn = UpgradeRelicMk3;

	return Template;
}

static function UpgradeRelicMk2(XComGameState NewGameState, XComGameState_Tech TechState)
{
	ReplaceRelicRifle(NewGameState, 'MW_RelicRifle', 'MW_RelicRifleMk2');
}

static function UpgradeRelicMk3(XComGameState NewGameState, XComGameState_Tech TechState)
{
	ReplaceRelicRifle(NewGameState, 'MW_RelicRifleMk2', 'MW_RelicRifleMk3');
}

// Swap the owned rifle for its next tier in the HQ inventory.
static function ReplaceRelicRifle(XComGameState NewGameState, name OldTemplate, name NewTemplate)
{
	local XComGameStateHistory History;
	local XComGameState_HeadquartersXCom XComHQ;
	local StateObjectReference ItemRef;
	local XComGameState_Item ItemState;
	local XComGameState_Item NewItem;
	local X2ItemTemplate NewItemTemplate;

	History = `XCOMHISTORY;
	XComHQ = XComGameState_HeadquartersXCom(History.GetSingleGameStateObjectForClass(class'XComGameState_HeadquartersXCom'));
	if (XComHQ == none)
	{
		return;
	}

	NewItemTemplate = class'X2ItemTemplateManager'.static.GetItemTemplateManager().FindItemTemplate(NewTemplate);
	if (NewItemTemplate == none)
	{
		return;
	}

	foreach XComHQ.Inventory(ItemRef)
	{
		ItemState = XComGameState_Item(History.GetGameStateForObjectID(ItemRef.ObjectID));
		if (ItemState == none || ItemState.GetMyTemplateName() != OldTemplate)
		{
			continue;
		}

		NewItem = NewItemTemplate.CreateInstanceFromTemplate(NewGameState);
		XComHQ = XComGameState_HeadquartersXCom(NewGameState.ModifyStateObject(class'XComGameState_HeadquartersXCom', XComHQ.ObjectID));
		XComHQ.RemoveItemFromInventory(NewGameState, ItemRef, 1);
		XComHQ.PutItemInInventory(NewGameState, NewItem, true);
		return;
	}
}

// --- Salvage Yard: wreck breakdown -----------------------------------------
static function X2DataTemplate CreateBreakdownWreckTemplate()
{
	local X2TechTemplate Template;

	Template = CreateBuildProjectTemplate('MW_BreakdownWreck', "img:///MachineWarfare_Art.facility_salvage_yard", 5);
	Template.Requirements.RequiredFacilities.AddItem('MW_SalvageYard');

	AddCost(Template, 'Supplies', 20);

	Template.ResearchCompletedFn = BreakdownWreck;

	return Template;
}

static function BreakdownWreck(XComGameState NewGameState, XComGameState_Tech TechState)
{
	local XComGameStateHistory History;
	local XComGameState_HeadquartersXCom XComHQ;

	History = `XCOMHISTORY;
	XComHQ = XComGameState_HeadquartersXCom(History.GetSingleGameStateObjectForClass(class'XComGameState_HeadquartersXCom'));
	if (XComHQ == none)
	{
		return;
	}

	XComHQ = XComGameState_HeadquartersXCom(NewGameState.ModifyStateObject(class'XComGameState_HeadquartersXCom', XComHQ.ObjectID));

	// A staffed engineer in the Salvage Yard gets a better yield.
	if (class'MW_FacilityBonuses'.static.FacilityHasEngineer('MW_SalvageYard'))
	{
		XComHQ.AddResource(NewGameState, 'AlienAlloy', 12);
	}
	else
	{
		XComHQ.AddResource(NewGameState, 'AlienAlloy', 8);
	}
}
