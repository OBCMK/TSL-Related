#Version 8
#BeginDescription
Runs validations from the model.

Modified by: Robert Pol (support.nl@hsbcad.com)
Date: 23.03.2021 - version 2.0









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 0
#KeyWords BOM, labels in paperspace
#BeginContents
Unit (1,"mm");//script uses mm

String sVersion=hsbOEVersion();sVersion.makeUpper();

String strAssemblyPath;


strAssemblyPath=_kPathHsbInstall + "\\Utilities\\hsbValidation\\hsbValidationTSL.dll";

String strType = "hsbCad.Validation.TSLValidationRunner";

String strGroupFunction = "GetGroups";

String strInAr[0];
strInAr.append(_kPathHsbCompany);


String sAllGroups[] = callDotNetFunction1(strAssemblyPath, strType, strGroupFunction , strInAr);

PropString sGroupName (0, sAllGroups, T("Test Group"));

//Properties
//Select dimstyle

String sProjectNumber=projectNumber();

//Collect data

if (_bOnDbCreated || _bOnInsert) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert )
{
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	if (_kExecuteKey=="")
		showDialogOnce();
		
	PrEntity ssE("\n"+T("Select a set of elements"),Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}

	return;
}

strAssemblyPath=_kPathHsbInstall + "\\Utilities.Acad\\hsbValidation\\hsbValidationInspectorAcad.dll";
strType = "hsbValidationInspector.MapTransaction";
// set some export flags
ModelMapComposeSettings mmFlags;
mmFlags.addSolidInfo(TRUE); // default FALSE
mmFlags.addAnalysedToolInfo(TRUE); // default FALSE
mmFlags.addElemToolInfo(TRUE); // default FALSE
mmFlags.addConstructionToolInfo(TRUE); // default FALSE
mmFlags.addHardwareInfo(TRUE); // default FALSE
mmFlags.addRoofplanesAboveWallsAndRoofSectionsForRoofs(TRUE); // default FALSE
mmFlags.addCollectionDefinitions(TRUE); // default FALSE

String strDestinationFolder = _kPathDwg;

Entity allEntities[0];
for (int i=0; i<_Element.length(); i++)
{
	if (_Element[i].bIsValid())
	{
		GenBeam gBm[]=_Element[i].genBeam();
		for(int j=0 ; j < gBm.length() ; j++)
		{
			Entity ent=(Entity) gBm[j];
			if (ent.bIsValid())
			{
				allEntities.append(ent);
			}
		}
		allEntities.append(_Element[i]);
		
	}
}

ModelMap mm;
mm.setEntities(allEntities);
mm.dbComposeMap(mmFlags);

Map mapIn();
mapIn.setMap("ModelMap", mm.map());
mapIn.setInt("AllResults", true);
mapIn.setString("GroupName", sGroupName);
mapIn.setString("CompanyPath", _kPathHsbCompany);

String strFunction = "LaunchValidationInspector";

Map mapOut = callDotNetFunction2(strAssemblyPath, strType, strFunction, mapIn);

eraseInstance();
return;


#End
#BeginThumbnail





#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HOSTSETTINGS">
      <dbl nm="PREVIEWTEXTHEIGHT" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BREAKPOINTS" />
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Run actual validationinspector" />
      <int nm="MAJORVERSION" vl="2" />
      <int nm="MINORVERSION" vl="0" />
      <str nm="DATE" vl="3/23/2021 11:51:17 AM" />
    </lst>
  </lst>
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End