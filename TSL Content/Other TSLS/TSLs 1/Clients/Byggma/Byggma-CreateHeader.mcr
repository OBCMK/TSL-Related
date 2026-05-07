#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
14.11.2008  -  version 1.4





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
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
* date: 04.11.2008
* version 1.0: 	Pilot version
* date: 05.11.2008
* version 1.1: 	Headers created and beams cut
* date: 07.11.2008
* version 1.2: 	Rectangular profile added
* date: 12.11.2008
* version 1.3: 	Toolpalette code added
* date: 14.11.2008
* version 1.4: 	Store state in dwg, do not recalc on dwgin
* version 1.5: 	Add a cut to the jacks over opening (instead of a beamcut)
*
*/

//Script uses mm
double dEps = U(.1,"mm");

double dSymbolSize = U(50);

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

//Extrusion profile
PropString sExtrProfileHeader(0, ExtrProfile().getAllEntryNames(), T("|Extrusion profile|"));

//Extra length
PropDouble dExtraLength(0, U(200), T("|Extra length|"));

//Sizes of beams if rectangular profile is choosen
PropDouble dWHeader(1, U(47), T("|Width|"));
PropDouble dHHeader(2, U(200), T("|Height|"));

//Sides
String arSSide[] = {T("|Back|"), T("|Front|"), T("|Both sides|")};
PropString sSide(1, arSSide, T("|Apply header on|"),2);

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Showdialog
	if (_kExecuteKey=="")
	showDialog();	
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more openings|"), OpeningSF());
	if (ssE.go()) {
		Entity arSelectedOpenings[] = ssE.set();

		//insertion point
		String strScriptName = "Byggma-CreateHeader"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Entity lstEntities[1];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
		
		for( int i=0;i<arSelectedOpenings.length();i++ ){
			OpeningSF opSF = (OpeningSF)arSelectedOpenings[i];
			if( !opSF.bIsValid() ){
				continue;
			}
			lstEntities[0] = opSF;
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstEntities, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
	}
	
	return;
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}
//Side
int nSide = arSSide.find(sSide,2);

//Check if there is a valid beam present
if( _Entity.length() == 0 ){
	eraseInstance();
	return;
}

//Get selected opening
OpeningSF op = (OpeningSF)_Entity[0];
if( !op.bIsValid() ){
	eraseInstance();
	return;
}

Element el = op.element();
if( !el.bIsValid() ){
	eraseInstance();
	return;
}
//Opening shape
PLine plOp = op.plShape();
Point3d arPtOp[] = plOp.vertexPoints(TRUE);

//CoordSys of element
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

//Lines used for ordering points
Line lnX(csEl.ptOrg(), vxEl);
Line lnY(csEl.ptOrg(), vyEl);
Point3d arPtOpX[] = lnX.orderPoints(arPtOp);
Point3d arPtOpY[] = lnY.orderPoints(arPtOp);
//Ordered points should be at least 2 per array
if( arPtOpX.length() < 2 || arPtOpY.length() < 2 ){
	eraseInstance();
	return;
}
Point3d ptOpCen = .5 * (arPtOpX[0] + arPtOpX[arPtOpX.length() - 1]);
ptOpCen += vyEl * vyEl.dotProduct((.5 * (arPtOpY[0] + arPtOpY[arPtOpY.length() - 1])) - ptOpCen);
ptOpCen += vzEl * vzEl.dotProduct((el.ptOrg() - vzEl * .5 * el.zone(0).dH()) - ptOpCen);
//Centre of opening
_Pt0 = ptOpCen;

//Display
Display dp(-1);

//Draw symbol
dp.draw(PLine(_Pt0 + vxEl * dSymbolSize, _Pt0 - vxEl * dSymbolSize));
dp.draw(PLine(_Pt0 + vyEl * dSymbolSize, _Pt0 - vyEl * dSymbolSize));
dp.draw(PLine(_Pt0 + vzEl * dSymbolSize, _Pt0 - vzEl * dSymbolSize));
dp.textHeight(.2*dSymbolSize);
dp.draw(scriptName(), _Pt0, vxEl, vyEl, 1.2, 2, _kDevice);

//Get information on the extrusion profile
String sExtrProfile = sExtrProfileHeader;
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
else if( sExtrProfile == "Rectangular" ){
	dFlangeWidth = dWHeader;
	dProfileHeight = dHHeader;
}
else{
	reportWarning(TN("|No profile with this name found!|")+TN("|Please update the catalogue|"));
	return;
}
double dWebHeight = dProfileHeight - 2 * dFlangeHeight;


//All beams
Beam arBm[] = el.beam();
Beam arBmVert[] = vxEl.filterBeamsPerpendicular(arBm);

//Find stud at left side of opening
Beam arBmLeft[] = Beam().filterBeamsHalfLineIntersectSort(arBmVert, ptOpCen, -vxEl);
Beam bmLeft;
int bLeftFound = FALSE;
if( arBmLeft.length() != 0 ){
	bmLeft = arBmLeft[0];
	bLeftFound = TRUE;
}
//Find stud at right side of opening
Beam arBmRight[] = Beam().filterBeamsHalfLineIntersectSort(arBmVert, ptOpCen, vxEl);
Beam bmRight;
int bRightFound = FALSE;
if( arBmRight.length() != 0 ){
	bmRight = arBmRight[0];
	bRightFound = TRUE;
}
//Check if there is a beam on the left and right
if( !(bLeftFound && bRightFound) ){
	reportNotice(T("|No beam on left or right found|"));
	eraseInstance();
	return;
}

//Insert position
Point3d ptHeader = ptOpCen + vyEl * (vyEl.dotProduct((bmLeft.ptCen() + vyEl * .5 * bmLeft.solidLength()) - ptOpCen) - .5 * dProfileHeight);
ptHeader.vis();

//Module name
String sModule = bmLeft.module();

//Header length
double dBmLength = vxEl.dotProduct( (bmRight.ptCen() + vxEl * .5 * bmRight.dD(vxEl)) - (bmLeft.ptCen() - vxEl * .5 * bmLeft.dD(vxEl)) ) + dExtraLength;

//Points to create a header
int arNSide[0];
if( nSide == 0 ){//back
	arNSide.append(-1);
}
else if( nSide == 1 ){//front
	arNSide.append(1);
}
else{//both
	arNSide.append(-1);
	arNSide.append(1);
}

double dBmWidth = dFlangeWidth;
double dBmHeight = dProfileHeight;
for( int i=0;i<arNSide.length();i++ ){
	int nSide = arNSide[i];
	Point3d ptThisHeader = ptHeader + vzEl * nSide * .5 * (bmLeft.dD(vzEl) - dFlangeWidth);
	ptThisHeader.vis();
	Point3d ptThisBmCut = ptThisHeader - vzEl * nSide * .5 * dFlangeWidth - vyEl * .5 * dProfileHeight;
	
	//Apply beamCut before the header is created
	BeamCut bmCut(ptThisBmCut, vxEl, -vzEl, vyEl, dBmLength, 2*dFlangeWidth, 2*dProfileHeight, 0, -nSide, 1);
	Cut cut(ptThisBmCut, vyEl); 
	Body bdBmCut = bmCut.cuttingBody();
	for( int j=0;j<arBmVert.length();j++ ){
		Beam bm = arBmVert[j];
		Body bdBm = bm.envelopeBody();	
		if( bdBm.hasIntersection(bdBmCut) ){
			if( bm.type() == _kSFJackOverOpening ){
				bm.addToolStatic(cut, _kStretchOnInsert);
			}
			else{
				bm.addToolStatic(bmCut);
			}
		}
	}
	
	//Create header
	Beam bmHeader;
	bmHeader.dbCreate(ptThisHeader, vxEl, -vzEl, vyEl, dBmLength, dFlangeWidth, dProfileHeight, 0, 0, 0);
	bmHeader.setExtrProfile(sExtrProfileHeader);
	bmHeader.assignToElementGroup(el, TRUE, 0, 'Z');
	bmHeader.setColor(bmLeft.color());
	bmHeader.setModule(sModule);
}

eraseInstance();




#End
#BeginThumbnail






#End
