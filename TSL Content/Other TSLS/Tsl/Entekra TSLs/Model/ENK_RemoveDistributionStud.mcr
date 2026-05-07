#Version 8
#BeginDescription
Last modified by: Robert Pol (robert.pol@hsbcad.com)
13.01.2021  -  version 1.00

This tsl will set the thickness of studs at a sheet joint and relocate a stud where there is no stud on a sheet joint
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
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

/// <version  value="1.00" date="28-01-2021"></version>

/// <history>
/// RP - 1.00 - 28-01-2021 -  Pilot version.

/// </history>
//endregion

U(1,"mm");	
double pointTolerance =U(.1);
double vectorTolerance = U(.01);
int nDoubleIndex, nStringIndex, nIntIndex;
String sDoubleClick= "TslDoubleClick";
int bDebug=_bOnDebug;
bDebug = (projectSpecial().makeUpper().find("DEBUGTSL",0)>-1?true:(projectSpecial().makeUpper().find(scriptName().makeUpper(),0)>-1?true:bDebug));	
String sDefault =T("|_Default|");
String sLastInserted =T("|_LastInserted|");	
String category = T("|General|");
String sNoYes[] = { T("|No|"), T("|Yes|")};
String executeKey = "ManualInsert";
String sDisabled = T("<|Disabled|>");

// bOnInsert
if(_bOnInsert)
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
	
	// prompt for elements
	PrEntity ssB(T("|Select beam(s)|"), Beam());
  	if (ssB.go())
  	{
		_Beam.append(ssB.beamSet());
  	}

	
	for (int b=0;b<_Beam.length();b++) 
	{
		Beam beam = _Beam[b];
		Element element = beam.element();
		// prepare tsl cloning
		TslInst tslNew;
		Vector3d vecXTsl= _XE;
		Vector3d vecYTsl= _YE;
		GenBeam gbsTsl[0];
		Entity entsTsl[0];
		entsTsl.append(element);
		Point3d ptsTsl[] = {};
		int nProps[]={};
		double dProps[]={};
		String sProps[]={};
		Map mapTsl;	
		String sScriptname = scriptName();
		
		ptsTsl.append(beam.ptCen());
				
		tslNew.dbCreate(scriptName(),vecXTsl, vecYTsl, gbsTsl, entsTsl, ptsTsl, sLastInserted, true, mapTsl, executeKey, "");
	}
	
	for (int index=0;index<_Beam.length();index++) 
	{ 
		Beam beam = _Beam[index]; 
		beam.dbErase(); 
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
if (! element.bIsValid())
{
	eraseInstance();
	return;
}
CoordSys cs = element.coordSys();
Vector3d vecX = cs.vecX();
Vector3d vecY = cs.vecY();
Vector3d vecZ = cs.vecZ();
Point3d ptOrg = cs.ptOrg();
assignToElementGroup(element,false, 0,'T');// assign to element tool sublayer

element.setRangeNoDistributionStud(_Pt0, _Pt0);

Display dp(-1);
dp.textHeight(U(25));
PLine pline(_ZW);
pline.createCircle(_Pt0, _ZW, U(25));
dp.draw(pline);
dp.draw("N", _Pt0, _XW, _YW, 0, 0);
#End
#BeginThumbnail













#End
#BeginMapX

#End