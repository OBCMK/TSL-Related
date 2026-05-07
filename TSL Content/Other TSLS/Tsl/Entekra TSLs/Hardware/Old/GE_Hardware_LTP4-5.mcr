#Version 8
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 14
#KeyWords 
#BeginContents
/*
<>--<>--<>--<>--<>--<>--<>--<>____ Craig Colomb _____<>--<>--<>--<>--<>--<>--<>--<>

-------DESCRIPTION!!!!!!!

V0.1 _ !!DATE!!__!!VERSION DESCRIPTION!!!!!

                                                       cc@hsb-cad.com
<>--<>--<>--<>--<>--<>--<>--<>_____  craigcad.us  _____<>--<>--<>--<>--<>--<>--<>--<>


//######################################################################################
//############################ Documentation #########################################

//########################## End Documentation #########################################
//######################################################################################
*/


//region  Props_and_Basics
//######################################################################################		
//######################################################################################	



	

//constants
int bIsMetricDwg = U(1, "mm") == 1;//__script units are inches
double dUnitConversion = bIsMetricDwg ? 1: 1/25.4 ;
double dAreaConversion = pow(dUnitConversion, 2);
double dVolumeConversion = pow(dUnitConversion, 3);
double dEquivalientTolerance = .01;		
int bInDebug;
bInDebug=true;

String stModels[] = { "LTP4", "LTP5"};
String stYN[] = { T("|No|"), T("|Yes|")};
String stLocationOptions[] = { "Framing Surface", "Sheathing Surface"};
String stWallFaces[] = { "Outside", "Inside"};


PropString psModel(0, stModels, "|Model|");

PropString psWallFace(1, stWallFaces, T("|Face|"));
PropString psLocationOption(4, stLocationOptions, T("|Placement|"));
double dRotations[] = { 0, 90};
PropDouble pdRotation (1, dRotations, T("|Rotate|"));
pdRotation.setFormat(_kAngle);

PropDouble pdSpacing(0, U(24, "inch"), T("|Spacing|"));
pdSpacing.setDescription(T("|Set to 0 or below to do single instance|"));

//__enforce only positive spacing values
if (pdSpacing < 0) pdSpacing.set(0);

String stSpacingOptions[] = { T("|Exact|"), T("|Fill|")};
PropString psSpacingOption (2, stSpacingOptions, T("|Spacing Option|"));

String stDisplayOptions[] = { T("|Linework|"), T("|Solid|")};
PropString psDisplayOption (3, stDisplayOptions, T("|Display Option|"));

String stInstall[]={"Shop Install","Ship Loose"};
PropString psShopInstall(5, stYN, "Installation");
int bShopInstalled = psShopInstall == stInstall[0];

String stManufacturers[] = { "Simpson", "USP"};
PropString psManufacturer(6, stManufacturers, "Manufacturer");

PropString psNotes(7, "", "Notes");

// bOnInsert
if(_bOnInsert)
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
				
	showDialogOnce();
	
	_Element.append(getElement());
	if(pdSpacing <= 0)
	{ 
		_Pt0 = getPoint(T("|Select Location|"));
	}
	
	PrPoint prp("Select direction reference/extent", _Pt0)	;
	if (prp.go() == _kOk) _PtG.append(prp.value());
	
	if (_PtG.length() == 0) eraseInstance();
	
	
	return;
}	
// end on insert
//######################################################################################
//######################################################################################	
//endregion End Props_and_Basics 		


//region  Manage points, build geometry
//######################################################################################		
//######################################################################################	

// Assign selected element to el.
Element el = _Element0;	

if( ! el.bIsValid() ) 
{
	eraseInstance();
	return;
}

assignToElementGroup(el, false);




// Define coordinate system.
Vector3d vZ = el.vecZ() ;
Vector3d vX = el.vecX() ;
Vector3d vY = el.vecY() ;
//__get width
PlaneProfile ppElBase (el.plOutlineWall() );	
LineSeg lsElBase = ppElBase.extentInDir( vZ ) ;
double dElW = abs( vZ.dotProduct( lsElBase.ptStart() - lsElBase.ptEnd() ) ) ;
//__get height
PLine plElEnv = el.plEnvelope() ;
PlaneProfile ppEl ( plElEnv ) ;
LineSeg lsElEnv = ppEl.extentInDir( vY ) ;
double dElH = abs( vY.dotProduct( lsElEnv.ptStart() - lsElEnv.ptEnd() ) ) ;
//__get length
lsElEnv = ppEl.extentInDir( vX ) ;
double dElL = abs( vX.dotProduct(  lsElEnv.ptStart() - lsElEnv.ptEnd() ) ) ;
//__useful points
Point3d ptElOrg = el.ptOrg() ;
Point3d ptElFront = ptElOrg + vY * dElH ;
Point3d ptElBack = ptElFront - vZ * dElW ;
Point3d ptElMid = lsElBase.ptMid();
//__useful planes
Plane pnElFront(ptElFront, vZ);
Plane pnElBack(ptElBack, vZ);

Plane pnPlate = pnElFront;
Vector3d vOut = vZ;
int iInsideZones[] = { - 1, - 2, - 3, - 4, - 5};
int iZones[] =  { 1, 2, 3, 4, 5};//_set to default of outside

if(psWallFace == stWallFaces[1])//__set for inside face
{ 
	pnPlate = pnElBack;
	vOut = - vZ;
	iZones.setLength(0);
	for (int i=0;i<iInsideZones.length();i++) iZones.append(iInsideZones[i]); 
}



if(psLocationOption == stLocationOptions[1])
{ 
	double dOffset;
	for(int i=1; i<iZones.length(); i++)
	{ 
		ElemZone ez = el.zone(i);
		dOffset += ez.dH();
	}
	pnPlate.transformBy(vOut * dOffset);
}

//__plate plane established, manage grips
Point3d& pt0 = _Pt0;
Point3d& ptGrip = _PtG[0];
pt0 = pnPlate.closestPointTo(pt0);
ptGrip = pnPlate.closestPointTo(ptGrip);

Vector3d vSpacingExtents = _PtG[0] - _Pt0;
Vector3d vSpacingDir = vSpacingExtents;
vSpacingDir.normalize();
Line lnDistribution (pt0, vSpacingDir);

//__standard orientation
double dClipLength = U(4.25);
if (psModel == stModels[1]) dClipLength = U(5.125);
//__alternate orientation
if(pdRotation == dRotations[0])
{ 
	dClipLength = U(3);
	if (psModel == stModels[1]) dClipLength = U(4.5);
}

//__enforce minimum spacing
if (pdSpacing < dClipLength && pdSpacing > 0) pdSpacing.set(dClipLength);

Point3d ptStartLimit = pt0 + vSpacingDir * dClipLength / 2;
Point3d ptEndLimit = ptGrip - vSpacingDir * dClipLength / 2;


if(bInDebug)
{ 
	PLine plDB = plElEnv;
	plDB.transformBy(vZ * U(6));
	plDB.vis(3);
	
}

PLine plClip;
CoordSys csAlignToFace;
Vector3d vClipPerp = vOut.crossProduct(vSpacingDir);
csAlignToFace.setToAlignCoordSys(pt0, _XW, _YW, _ZW, pt0, vSpacingDir, vClipPerp, vOut);
csAlignToFace.vis(3);

if(psModel == stModels[0])
{ 
	plClip.addVertex(_Pt0 + Vector3d( -1, -2.125, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.5, -2.125, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.5, -1.625, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.375, -1.5, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.125, -1.5, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1, -1.375, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1, -0.875, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.125, -0.75, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.375, -0.75, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.5, -0.625, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.5, -0.125, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.375, 0, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.125, 0, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1, 0.125, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1, 0.625, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.125, 0.75, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.375, 0.75, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.5, 0.875, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.5, 1.375, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.375, 1.5, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.125, 1.5, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1, 1.625, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1, 2.125, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1.5, 2.125, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1.5, 1.625, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1.375, 1.5, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1.125, 1.5, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1, 1.375, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1, 0.875, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1.125, 0.75, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1.375, 0.75, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1.5, 0.625, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1.5, 0.125, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1.375, 0, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1.125, 0, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1, -0.125, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1, -0.625, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1.125, -0.75, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1.375, -0.75, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1.5, -0.875, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1.5, -1.375, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1.375, -1.5, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1.125, -1.5, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1, -1.625, 0));
	plClip.addVertex(_Pt0 + Vector3d( -1, -2.125, 0));
	plClip.vis(1);
}
else
{
	plClip.addVertex(_Pt0 + Vector3d( - 1.3755, - 2.5627, 0));
	plClip.addVertex(_Pt0 + Vector3d( 2.1245, - 2.5627, 0));
	plClip.addVertex(_Pt0 + Vector3d( 2.2495, - 2.4377, 0));
	plClip.addVertex(_Pt0 + Vector3d( 2.2495, - 2.0627, 0));
	plClip.addVertex(_Pt0 + Vector3d( 2.1245, - 1.9377, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.6245, - 1.9377, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.4995, - 1.8127, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.4995, - 1.3127, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.6245, - 1.1877, 0));
	plClip.addVertex(_Pt0 + Vector3d( 2.1245, - 1.1877, 0));
	plClip.addVertex(_Pt0 + Vector3d( 2.2495, - 1.0627, 0));
	plClip.addVertex(_Pt0 + Vector3d( 2.2495, - 0.5627, 0));
	plClip.addVertex(_Pt0 + Vector3d( 2.1245, - 0.4377, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.6245, - 0.4377, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.4995, - 0.3127, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.4995, 0.1873, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.6245, 0.3123, 0));
	plClip.addVertex(_Pt0 + Vector3d( 2.1245, 0.3123, 0));
	plClip.addVertex(_Pt0 + Vector3d( 2.2495, 0.4373, 0));
	plClip.addVertex(_Pt0 + Vector3d( 2.2495, 0.9373, 0));
	plClip.addVertex(_Pt0 + Vector3d( 2.1245, 1.0623, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.6245, 1.0623, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.4995, 1.1873, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.4995, 1.6873, 0));
	plClip.addVertex(_Pt0 + Vector3d( 1.6245, 1.8123, 0));
	plClip.addVertex(_Pt0 + Vector3d( 2.1245, 1.8123, 0));
	plClip.addVertex(_Pt0 + Vector3d( 2.2495, 1.9373, 0));
	plClip.addVertex(_Pt0 + Vector3d( 2.2495, 2.4373, 0));
	plClip.addVertex(_Pt0 + Vector3d( 2.1245, 2.5623, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 1.3755, 2.5623, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 1.5005, 2.4373, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 1.5005, 1.9373, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 1.6255, 1.8123, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 2.1255, 1.8123, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 2.2505, 1.6873, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 2.2505, 1.1873, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 2.1255, 1.0623, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 1.6255, 1.0623, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 1.5005, 0.9373, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 1.5005, 0.4373, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 1.6255, 0.3123, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 2.1255, 0.3123, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 2.2505, 0.1873, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 2.2505, - 0.3127, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 2.1255, - 0.4377, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 1.6255, - 0.4377, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 1.5005, - 0.5627, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 1.5005, - 1.0627, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 1.6255, - 1.1877, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 2.1255, - 1.1877, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 2.2505, - 1.3127, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 2.2505, - 1.8127, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 2.1255, - 1.9377, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 1.6255, - 1.9377, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 1.5005, - 2.0627, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 1.5005, - 2.4377, 0));
	plClip.addVertex(_Pt0 + Vector3d( - 1.3755, - 2.5627, 0));
}

plClip.transformBy(csAlignToFace);


Point3d ptsPlates[] = { pt0};//__case of single plate

if(pdSpacing > 0)//__requires multiple plates, calculate locations
{ 
	ptsPlates.setLength(0);
	
	double dDistributionLength = (ptStartLimit - ptEndLimit).length();
	int iBayCount =	(int)dDistributionLength / pdSpacing;
	int iPlateCount = iBayCount + 1 ;//__add one for starting plate
	double dActualSpacing = pdSpacing;//__default
	
	if(psSpacingOption == stSpacingOptions[1])//__set to fill, adjust spacing, add additional plate
	{ 
		iPlateCount++;
		dActualSpacing = dDistributionLength / (iBayCount+1);//__might be less than pdSpacing
		
		//__do safety check in case of overlap
		if(dActualSpacing < dClipLength)
		{ 
			dActualSpacing = dClipLength;
			iPlateCount--;
		}
	}
	
	for (int i=0;i<iPlateCount;i++) 
	{ 
		ptsPlates.append(ptStartLimit + vSpacingDir*dActualSpacing*i);
	}
}

int iQuantity = ptsPlates.length();
Point3d ptsPlate[] = plClip.vertexPoints(1);
Point3d ptPlineCen; ptPlineCen.setToAverage(ptsPlate);
CoordSys csPlateFlip;
csPlateFlip.setToRotation(pdRotation*.01745, vOut, ptPlineCen);
plClip.transformBy(csPlateFlip);
Display dp(-1);
dp.showInDxa(true);

for(int i=0;i<ptsPlates.length();i++)
{
	Point3d ptPlate = ptsPlates[i];
	Vector3d vToPlate = ptPlate - ptPlineCen;
	PLine plDisplay = plClip; //__create a copy
	plDisplay.transformBy(vToPlate);
	if(psDisplayOption == stDisplayOptions[0])
	{ 
		dp.draw(plDisplay);
	}
	else
	{ 
		Body bdPlate(plDisplay, vOut * U(.08, "inch"), 1);
		dp.draw(bdPlate);
	}
}

Display dpHandle(9);
PLine plBase;
plBase.createCircle(pt0, vOut, U(.25));
dpHandle.draw(plBase);
//######################################################################################
//######################################################################################	
//endregion End Manage points, build geometry 			

//region  Declare export data
//################################################################
//################################################################



//__Data fields to save to our variety of formats
String stManufacturer = psManufacturer;
String stType = "Flat Clip";
String stName = psModel;
String stArticleNumber = scriptName();
String stResponsibility = bShopInstalled ? "Shop Install" : "Ship Loose";

//__stored in Map for ElementBom in Layout
if(bShopInstalled)
{ 
	Map mpTslBomBucket, mpTslBom;
	mpTslBom.setString("Type", stType);
	mpTslBom.setString("Name", stName);
	mpTslBom.setString("Manufacturer", stManufacturer);
	mpTslBom.setString("Responsibility", stResponsibility);
	mpTslBom.setInt("Quantity", iQuantity);
	mpTslBomBucket.setMap("TSLBOM", mpTslBom);
	_Map.setMap("TSLBOM[]", mpTslBomBucket);
}
	

//__PropSet which exposes Install
String stPropSetName = "HardwareData";
Map mpPropSet;
mpPropSet.setString("Manufacturer", stManufacturer);
mpPropSet.setString("Name", stName);
mpPropSet.setString("Type", stType);
mpPropSet.setString("Responsibility", stResponsibility);
mpPropSet.setInt("Quantity", iQuantity);
mpPropSet.setString("Notes", psNotes);
String stExistingPropSetNames[] = _ThisInst.availablePropSetNames();
if(stExistingPropSetNames.find(stPropSetName) < 0)
{ 
	_ThisInst.createPropSetDefinition(stPropSetName, mpPropSet, true);
}
_ThisInst.attachPropSet(stPropSetName);
_ThisInst.setAttachedPropSetFromMap(stPropSetName, mpPropSet);

//__also save to HardwareComp for Excel exporter if needed
HardWrComp hwc(stArticleNumber, 1);
hwc.setManufacturer(stManufacturer);
hwc.setName(stName);
hwc.setModel(stType);
hwc.setCategory(stResponsibility);
hwc.setGroup(el.number());
hwc.setNotes(psNotes);
hwc.setQuantity(iQuantity);

HardWrComp hwcStored[] = _ThisInst.hardWrComps();
HardWrComp hwcNew[0];
hwcNew.append(hwc);

for(int i=0;i<hwcStored.length();i++)
{
	hwc = hwcStored[i];
	if (hwc.articleNumber() == stArticleNumber) continue;
	hwcNew.append(hwc);
}
_ThisInst.setHardWrComps(hwcNew);

setCompareKey(stManufacturer + psModel + psNotes + psShopInstall);

//################################################################
//################################################################
//   End Declare export data
//endregion    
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
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End