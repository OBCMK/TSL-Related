#Version 8
#BeginDescription
Last modified by: Ronald van Wijngaarden (support.nl@hsbcad.com)
17.05.2021  -  version 1.02

This tsl converts material and grade to uppercase

Version1.2 17-5-2021 Change check for material name. Only material with "DF No. 1" was changed, now "DF No. 2" also is. , Author Ronald van Wijngaarden
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl numbers all genBeams
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// </remark>
String sLastInserted =T("|_LastInserted|");	

String sNoYes[] = {T("|No|"),T("|Yes|")};
String addHash=T("|Add Hash|");	
PropString pAddHash(0, sNoYes, addHash);	
pAddHash.setDescription(T("|Defines the addHash|"));

if (_bOnInsert) 
{
	if (insertCycleCount() > 1) 
	{
		eraseInstance();
		return;
	}
	
	// silent/dialog
	String sKey = _kExecuteKey;
	
	if (sKey.length() > 0)
	{
		String sEntries[] = TslInst().getListOfCatalogNames(scriptName());
		for (int i = 0; i < sEntries.length(); i++)
		{
			sEntries[i] = sEntries[i].makeUpper();
		}
		
		if (sEntries.find(sKey) >- 1)
		{
			setPropValuesFromCatalog(sKey);
		}
		else
		{
			setPropValuesFromCatalog(sLastInserted);
		}
	}
	else
	{
		showDialog();
		setCatalogFromPropValues(sLastInserted); //use because lastinserted was not set (should not be needed)
	}

//	_Entity.append(Group().collectEntities(true, Sheet(), _kModelSpace));
	_Entity.append(Group().collectEntities(true, Beam(), _kModelSpace));
//	_Entity.append(Group().collectEntities(true, TslInst(), _kModelSpace));

	return;
}

for (int g = 0; g < _Entity.length(); g++) 
{
	
	GenBeam gBm = (GenBeam)_Entity[g];
	if ( ! gBm.bIsValid()) continue;
	if (gBm.material() == "DF No. 1" || gBm.material() == "DF No. 2")
	{
		gBm.setMaterial(gBm.material().makeUpper());
		gBm.setGrade(gBm.grade().makeUpper());		
	}
	
	if (pAddHash == T("No")) continue;
	
	if (gBm.material().makeUpper() == "DF NO. 1")
	{
		gBm.setMaterial("DF NO#1");	
//		gBm.setGrade("DF NO#1");
	}
	else if (gBm.material().makeUpper() == "DF NO. 2")
	{
		gBm.setMaterial("DF NO#2");	
//		gBm.setGrade("DF NO#2");
	}	
}

eraseInstance();
return;


#End
#BeginThumbnail


#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="Change check for material name. Only material with &quot;DF No. 1&quot; was changed, now &quot;DF No. 2&quot; also is." />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="5/17/2021 12:34:27 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Also add # when it is already uppercase" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="4/19/2021 4:53:12 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="First Version" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="4/19/2021 11:49:49 AM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End