#Version 8
#BeginDescription
Last modified by: Robert Pol (support.nl@hsbcad.com)

24.06.2019  -  version 1.01

This tsl will assign a beamcode to kingstuds between openings when the sheeting there has a width, less then the minimum specified.
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
// constants //region
/// <summary Lang=en>
/// Description
/// </summary>

/// <insert>
/// Specify insert
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.01" date="24-06-2019"></version>

/// <history>
/// RP - 1.00 - 20-06-2019 -  Pilot version.
/// RP - 1.01 - 24-06-2019 -  Check the width of the sheet with the body length in direction and move the centerpoint of the opening to the center of the element.

/// </history>
//endregion

U(1,"mm");	
double dEps =U(.1);
double minimalOverhang =U(30);
int nDoubleIndex, nStringIndex, nIntIndex;
String sDoubleClick= "TslDoubleClick";
int bDebug=_bOnDebug;
bDebug = (projectSpecial().makeUpper().find("DEBUGTSL",0)>-1?true:(projectSpecial().makeUpper().find(scriptName().makeUpper(),0)>-1?true:bDebug));	
String sDefault =T("|_Default|");
String sLastInserted =T("|_LastInserted|");	
String category = T("|General|");
String sNoYes[] = { T("|No|"), T("|Yes|")};
String executeKey = "ManualInsert";


String minimumSheetWidth=T("|Minimum sheet width|");	
PropDouble dMinimumSheetWidth(nDoubleIndex++, U(600), minimumSheetWidth);	
dMinimumSheetWidth.setDescription(T("|Defines the minimum sheet width|"));
dMinimumSheetWidth.setCategory(category);

String beamCode=T("|BeamCode|");	
PropString sbeamCode(nStringIndex++, "K", beamCode);	
sbeamCode.setDescription(T("|Defines the beamCode to assign to the kingstuds|"));
sbeamCode.setCategory(category);

// Set properties if inserted with an execute key
String catalogNames[] = TslInst().getListOfCatalogNames(scriptName());
if( _bOnDbCreated && catalogNames.find(_kExecuteKey) != -1 ) 
{
	setPropValuesFromCatalog(_kExecuteKey);	
}

// bOnInsert
if(_bOnInsert)
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
				
// silent/dialog
	String sKey = _kExecuteKey;
	sKey.makeUpper();

	if (sKey.length()>0)
	{
		String sEntries[] = TslInst().getListOfCatalogNames(scriptName());
		for(int i=0;i<sEntries.length();i++)
		{
			sEntries[i] = sEntries[i].makeUpper();	
		}
		
		if (sEntries.find(sKey)>-1)
		{
			setPropValuesFromCatalog(sKey);
			setCatalogFromPropValues(sLastInserted); // use because lastinserted was not set (should not be needed)
		}
		else
		{
			setPropValuesFromCatalog(sKey);
			setCatalogFromPropValues(sLastInserted); // use because lastinserted was not set (should not be needed)
		}
	}	
	else	
	{
		showDialog();
		setCatalogFromPropValues(sLastInserted); // use because lastinserted was not set (should not be needed)
	}
	
	// prompt for elements
	PrEntity ssE(T("|Select element(s)|"), Element());
  	if (ssE.go())
  	{
		_Element.append(ssE.elementSet());
  	}

	
	for (int e=0;e<_Element.length();e++) 
	{
		// prepare tsl cloning
		TslInst tslNew;
		Vector3d vecXTsl= _XE;
		Vector3d vecYTsl= _YE;
		GenBeam gbsTsl[] = {};
		Entity entsTsl[0];
		entsTsl.append(_Element[e]);
		Point3d ptsTsl[] = {};
		int nProps[]={};
		double dProps[]={};
		String sProps[]={};
		Map mapTsl;	
		String sScriptname = scriptName();
		
		ptsTsl.append(_Element[e].coordSys().ptOrg());
		
		tslNew.dbCreate(scriptName(),vecXTsl, vecYTsl, gbsTsl, entsTsl, ptsTsl, sLastInserted, true, mapTsl, executeKey, "");
	}
				
	eraseInstance();		
	return;
}	
// end on insert	__________________
	
// validate and declare element variables
if (_Element.length()<1)
{
	reportMessage(TN("|Element reference not found.|"));
	eraseInstance();
	return;	
}

Element element = _Element[0];
CoordSys cs = element.coordSys();
Vector3d vecX = cs.vecX();
Vector3d vecY = cs.vecY();
Vector3d vecZ = cs.vecZ();
Point3d ptOrg = cs.ptOrg();
assignToElementGroup(element,false, 0,'E');// assign to element tool sublayer

Sheet sheets[] = element.sheet(1);
Beam beams[] = element.beam();
Opening openings[] = element.opening();

for (int index=0;index<sheets.length();index++) 
{ 
	Sheet sheet = sheets[index]; 
	
	if (sheet.envelopeBody().lengthInDirection(vecX) > dMinimumSheetWidth) continue;
	
	Point3d sheetCenter = sheet.ptCen();

	Opening openingsForThisSheet[0];
	
	for (int index2=0;index2<openings.length();index2++) 
	{ 
		Opening opening = openings[index2]; 
		PLine openingPline = opening.plShape();
		
		PlaneProfile openingProfile(cs);
		openingProfile.joinRing(openingPline, false);
		
		Point3d closestPointTo = openingProfile.closestPointTo(sheetCenter);
		
		if (abs(vecX.dotProduct(sheetCenter - closestPointTo)) > 0.5 * dMinimumSheetWidth + U(100)) continue;
		
		openingsForThisSheet.append(opening);
	}
	
	if (openingsForThisSheet.length() < 2) continue;
	
	for (int index2=0;index2<openingsForThisSheet.length();index2++) 
	{ 
		Opening opening = openingsForThisSheet[index2]; 
		
		PLine openingPline = opening.plShape();
		PlaneProfile openingProfile(cs);
		openingProfile.joinRing(openingPline, false);
		Point3d openingCenter = openingProfile.extentInDir(vecX).ptMid();
		openingCenter += vecZ * vecZ.dotProduct(element.segmentMinMax().ptMid() - openingCenter);
		Vector3d vectorToCheck = vecX;
		if (vectorToCheck.dotProduct(sheetCenter - openingCenter) < 0)
		{
			vectorToCheck *= -1;
		}
		vectorToCheck.vis(openingCenter);
		openingProfile.vis();
		Beam interSectingBeams[] = Beam().filterBeamsHalfLineIntersectSort(beams, openingCenter, vectorToCheck);
		
		for (int index2=0;index2<interSectingBeams.length();index2++) 
		{ 
			Beam intersectingBeam = interSectingBeams[index2]; 

			if (intersectingBeam.type() != _kKingStud) continue;
			
			intersectingBeam.setBeamCode(sbeamCode);
			break;
		}
		
	}
	
}

if (_kExecuteKey == executeKey || _bOnElementConstructed)
{
	eraseInstance();
	return;
}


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
  <lst nm="TslInfo">
    <lst nm="TSLINFO" />
  </lst>
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End