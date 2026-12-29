class MW_MachineCharacterGenerator extends XGCharacterGenerator;

// Machines get machine names, not human ones. The SPARK generator lives in
// DLC_3 which is compiled after this package, so it cannot be reused
// directly; mirror its naming scheme instead, keyed on the character
// template being generated.
var name m_TemplateName;

function X2CharacterTemplate SetCharacterTemplate(name CharacterTemplateName, name ArmorName)
{
	m_TemplateName = CharacterTemplateName;
	return super.SetCharacterTemplate(CharacterTemplateName, ArmorName);
}

function GenerateName(int iGender, name CountryName, out string strFirst, out string strLast, optional int iRace = -1)
{
	switch (m_TemplateName)
	{
	case 'MW_GremlinSoldier':
		strFirst = "Gremlin";
		break;
	case 'MW_DroneSoldier':
		strFirst = "Drone";
		break;
	case 'MW_MECSoldier':
		strFirst = "MEC";
		break;
	default:
		strFirst = "Unit";
		break;
	}
	strLast = "-" $ (1000 + Rand(9000));
}
