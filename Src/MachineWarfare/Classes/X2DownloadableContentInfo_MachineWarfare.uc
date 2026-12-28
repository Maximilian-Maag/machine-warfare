class X2DownloadableContentInfo_MachineWarfare extends X2DownloadableContentInfo;

// Entry point for patching vanilla templates after they have all loaded.
// Kept deliberately small for now: the item and tech templates register
// themselves through their own CreateTemplates(), this hook is for changes
// that have to be applied to existing character/ability templates.
static event OnPostTemplatesCreated()
{
	local X2ItemTemplateManager ItemManager;

	ItemManager = class'X2ItemTemplateManager'.static.GetItemTemplateManager();

	if (ItemManager.FindItemTemplate('MW_ThirdArm') == none)
	{
		`LOG("Machine Warfare: MW_ThirdArm item template did not register");
	}
	else
	{
		`LOG("Machine Warfare: templates loaded");
	}
}
