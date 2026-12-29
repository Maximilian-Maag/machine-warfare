class MW_GremlinCharacterGenerator extends XGCharacterGenerator;

// Machines get machine names, not human ones. The SPARK generator lives in
// DLC_3 which is compiled after this package, so it cannot be reused
// directly; mirror its naming scheme instead.
function GenerateName(int iGender, name CountryName, out string strFirst, out string strLast, optional int iRace = -1)
{
	strFirst = "Gremlin";
	strLast = "-" $ (1000 + Rand(9000));
}
