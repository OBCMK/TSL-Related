#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
26.03.2009  -  version 1.10






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 10
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 24.09.2008
* version 1.0: 	Pilot version
* date: 30.09.2008
* version 1.1: 	Add this tsl to the subassembly
* date: 15.10.2008
* version 1.2: 	Change the insert procedure of this tsl.
* date: 28.10.2008
* version 1.3: 	Add rotation.
* date: 04.11.2008
* version 1.4: 	Index of rotation property changed.
*				Assign to element layer
* date: 11.11.2008
* version 1.5: 	ShopdrawInformation added.
* date: 12.11.2008
* version 1.6:Export overhang to element as an ElemItem, with articleNumber.
* version 1.7:Add toolpalette info
* date: 13.11.2008
* version 1.8: Store state in dwg, do not recalc at dwgin
*				Add quality level, change articleNumber
* date: 26.03.2009
* version 1.9: Not needed to link this to a subAssembly
* version 1.10: SetCompareKey
*
*/

double dEps = U(.1,"mm");

String sShopdrawInformation = "AH"; //AH = After Hundegger; BH = Before Hundegger; ABH = After & Before Hundegger

//Catalogue information on the extrusion profiles
String sFileLocation = _kPathHsbCompany+"\\Profile";
String sFileName = "ByggmaProfileCatalogue.xml";
String sFullPath = sFileLocation + "\\" + sFileName;
//Read this into a local map
Map mapExtrProfiles;
int bMapIsRead = mapExtrProfiles.readFromXmlFile(sFullPath);
if( !bMapIsRead ){
	reportWarning(TN("|The following file is missing:|")+"\n"+sFullPath);
	eraseInstance();
	return;
} 

//Properties
PropDouble dOffset(0, U(0), T("|Offset along beam-axis|"));

//Alignment
double arDFlagX[] = {-1, 0, 1};
String arSFlagX[] = {T("|Towards insertion point|"), T("|Centred|"), T("|Away from insertion point|")};
PropString sAlignmentX(0, arSFlagX, T("Alignment relative to beam-axis"),1);

//Sizes of nail plate
PropDouble dLNailplate(1, U(200), T("|Length of nail plate|"));
PropDouble dWNailplate(2, U(100), T("|Width of nail plate|"));
PropDouble dTNailplate(3, U(2), T("|Thickness of nail plate|"));

//Side of nailplate
String arSSide[] = {T("|Left|"), T("|Right|")};
int arNSide[] = {-1, 1};
PropString sSide(1, arSSide, T("|Side of beam|"));

//Offset from flange
PropDouble dOffsetFromFlange(4, U(0), T("|Offset from flange|"));
String arSFlange[] = {T("|Top flange|"), T("|Bottom flange|")};
int arNFlange[] = {1,-1};
PropString sMeasureFromFlange(2, arSFlange, T("|Offsets measured from upper or lower flange|"));

//Rotation
PropDouble dRotation(5, 0, T("|Rotation|"));
dRotation.setFormat(_kAngle);

PropString sQuality(3, "EPN", T("|Quality|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	_Beam.append(getBeam(T("|Select a beam|")));
	_Pt0 = getPoint(T("|Select a point|"));
	
	//Showdialog
	if (_kExecuteKey=="")
	showDialog();
	return;
}

double dAlignmentX = arDFlagX[arSFlagX.find(sAlignmentX,1)];
int nSide = arNSide[arSSide.find(sSide,0)];
int nMeasureFromFlange = arNFlange[arSFlange.find(sMeasureFromFlange,0)];

if( _Beam.length() == 0 ){
	eraseInstance();
	return;
}

//Beam
Beam bm = _Beam[0];

//Element
Element el = bm.element();
if( !el.bIsValid() ){
	eraseInstance();
	return;
}
assignToElementGroup(el, TRUE, 0, 'E');

//CoordSys
CoordSys csBm = bm.coordSys();
Point3d ptOrgBm = bm.ptCen();
Vector3d vxBm = csBm.vecX();
if( _ZW.dotProduct(vxBm) < 0 ){
	vxBm = -vxBm;
}
Vector3d vzBm = bm.vecD(_ZW);
Vector3d vyBm = vzBm.crossProduct(vxBm);

Vector3d vxNailplate = vxBm.rotateBy(dRotation, vyBm);
Vector3d vyNailplate = vyBm;
Vector3d vzNailplate = vxNailplate.crossProduct(vyNailplate);

//Project point on beam axis
Line lnBmX(ptOrgBm, vxBm);
_Pt0 = lnBmX.closestPointTo(_Pt0);

//Project _Pt0 to correct side of beam
_Pt0 += vyBm * vyBm.dotProduct( (bm.ptCen() + vyBm * nSide * .5 * bm.dD(vyBm)) - _Pt0 );

//Display
Display dpNailplate(-1);

//Get information on the extrusion profile
String sExtrProfile = bm.extrProfile();
PlaneProfile ppBmProfileShape = ExtrProfile(sExtrProfile).planeProfile();
ppBmProfileShape.vis();
double dProfileHeight;
double dFlangeWidth;
double dFlangeHeight;
double dWebWidth;
if( mapExtrProfiles.hasMap(sExtrProfile) ){
	Map mapThisExtrProfile = mapExtrProfiles.getMap(sExtrProfile);
	
	dProfileHeight = mapThisExtrProfile.getDouble("ProfileHeight");
	dFlangeWidth = mapThisExtrProfile.getDouble("FlangeWidth");
	dFlangeHeight = mapThisExtrProfile.getDouble("FlangeHeight");
	dWebWidth = mapThisExtrProfile.getDouble("WebWidth");
}
else{
	reportWarning(TN("|No profile with this name found!|")+TN("|Please update the catalogue|"));
	return;
}
double dWebHeight = dProfileHeight - 2 * dFlangeHeight;

//Point offsetted from _Pt0
Point3d ptNailplate = _Pt0 + vxBm * dOffset + vzBm * nMeasureFromFlange * (.5 * (dWebHeight - dWNailplate) - dOffsetFromFlange);
ptNailplate.vis();_Pt0.vis(1);
//Points to describe PLine
Point3d ptA = ptNailplate - vzNailplate * .5 * dWNailplate - vxNailplate * -(dAlignmentX-1) * .5 * dLNailplate;
Point3d ptB = ptA + vxNailplate * dLNailplate;
Point3d ptC = ptB + vzNailplate * dWNailplate;
Point3d ptD = ptC - vxNailplate * dLNailplate;
PLine plNailplate(ptA, ptB, ptC, ptD);
plNailplate.close();
plNailplate.setNormal(vyBm*nSide);
plNailplate.vis();

//Add this PLine to the _Map
_Map.setPLine("Nailplate", plNailplate);
_Map.setString("subLabel2", sShopdrawInformation);

//Create nailplate as a body
Body bdNailplate(ptNailplate, vxNailplate, vzNailplate, vyNailplate, dLNailplate, dWNailplate, dTNailplate, dAlignmentX, 0, nSide);

//Draw nailplate
dpNailplate.draw(bdNailplate);

String sLNailplate;	sLNailplate.formatUnit(dLNailplate, 2, 0);
String sWNailplate;	sWNailplate.formatUnit(dWNailplate, 2, 0);
String sTNailplate;	sTNailplate.formatUnit(dTNailplate, 2, 0);

String sArticleNumber = sQuality + sWNailplate + "x" + sLNailplate;
String sDescription = "Nailplate " + sArticleNumber;
sDescription.makeUpper();
Map itemMapFixing= Map();
 itemMapFixing.setString("DESCRIPTION", sDescription );
 itemMapFixing.setString("LENGTH", sLNailplate);
 itemMapFixing.setString("WIDTH", sWNailplate);
 itemMapFixing.setString("THICKNESS",sTNailplate);
 itemMapFixing.setString("DIAMETER","");
 itemMapFixing.setString("QUANTITY",1); 
 itemMapFixing.setString("MATERIAL","");
 itemMapFixing.setString("ARTICLENUMBER",sArticleNumber);
 ElemItem itemFixing(1, "NAILPLATE", _Pt0, el.vecZ(), itemMapFixing);
 itemFixing.setShow(_kNo);
 el.addTool(itemFixing);

setCompareKey(sLNailplate + sWNailplate + sTNailplate);
/*
//Link to subassembly
TslInst tslSubAssembly = bm.subAssembly();
if( !tslSubAssembly.bIsValid() ){
	String strScriptName = "Byggma-SubAssembly"; // name of the script
	Vector3d vecUcsX(vxBm);
	Vector3d vecUcsY(vzBm);
	Beam lstBeams[1];
	lstBeams[0] = bm;
	Element lstElements[0];
	
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
reportNotice("\nNailplate: "+_ThisInst.handle());
	tslSubAssembly.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
}

//Add those plates to the sub assembly tsl
int bEntityAlreadyPartOfSubAssembly = FALSE;
Map mapSubAssembly = tslSubAssembly.map();
for( int i=0;i<mapSubAssembly.length();i++ ){
	if( mapSubAssembly.keyAt(i) == "LinkedEntity" ){
		Entity ent = mapSubAssembly.getEntity(i);
		if( ent.handle() == _ThisInst.handle() ){
			bEntityAlreadyPartOfSubAssembly = TRUE;
			break;
		}
	}
}
if( !bEntityAlreadyPartOfSubAssembly ){
	mapSubAssembly.appendEntity("LinkedEntity", _ThisInst);
}

tslSubAssembly.setMap(mapSubAssembly);
tslSubAssembly.transformBy(_XW*0);
*/






#End
#BeginThumbnail






#End
