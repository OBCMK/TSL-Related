#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
30.09.2009  -  version 1.8








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 8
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
* date: 03.09.2008
* version 0.1: 	Pilot version
* date: 04.12.2008
* version 1.0: 	Change arrows & textheight
*				Store state in dwg
*				Draw outline of the inner loadbearing walls
* date: 06.02.2009
* version 1.1: 	Only set the property. Visualization is transferred to the layout
* date: 20.02.2009
* version 1.2: 	Visualize the symbols again
* version 1.3: 	Text is _kDevice
* date: 01.07.2009
* version 1.4: 	Remove visualization of outline
* date: 02.07.2009
* version 1.5: 	Add option to draw in display representations
* date: 04.09.2009
* version 1.6: 	Ignore walls in the list of internal walls
* date: 12.09.2009 (Leif Isacsson)
* version 1.7: Add walls to be ignored in wall-list
* date: 30.09.2009
* version 1.8: Add option to swap sides for the arrows
*
*/
double dEps = U(.1, "mm");


String arSCodeInternalWalls[] = {
	"CA",
	"CB",
	"CC",
	"CF",
	"CL",
	"CP",
	"CT",
	"CV",
	"CX",
	"CY",
	"DI",
	"DJ",
	"DK",
	"DL",
	"DM",
	"DN",
	"DO",
	"DP",
	"DQ",
	"DR",
	"DS",
	"DT",
	"DU",
	"DV",
	"DX",
	"DY",
	"DZ",
	"FA",
	"FB",
	"FC",
	"FF",
	"FL",
	"FP",
	"FT",
	"MA",
	"MB",
	"MC",
	"MF",
	"ML",
	"MP",
	"MT",
	"Add codes for inner walls here"
};

//Color for outline of loadbearing inner walls
PropInt nColorLoadBearingInnerWalls(0, -1, T("|Color loadbearing inner walls|"));

//Text height (also radius of circle)
PropDouble dRadiusCircle(0, U(100), T("|Textheight|"));

//Display representation to draw the obejct in
PropString sDispRep(0, _ThisInst.dispRepNames(), T("|Draw in display representation|"));

String arSYesNo[] = {T("Yes"), T("No")};
int arNSwapArrowSide[] = {-1,1};
PropString sSwapArrowSide(1, arSYesNo, T("Swap sides"));

//Size arrow
double dArrow = U(75);

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	if( _kExecuteKey == "" )
		showDialog();
	
	PrEntity ssE(T("Select one or more elements"), ElementWallSF() );
	if( ssE.go() ){
		Element arSelectedElements[] = ssE.elementSet();
	
		String strScriptName = "Myr-StructuralOrLoadbearingWall"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Element lstElements[1];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
		
		for( int i=0;i<arSelectedElements.length();i++ ){
			Element selectedEl = arSelectedElements[i];
		
			lstElements[0] = selectedEl;
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
	}
	
	eraseInstance();
	return;

}

int nSwapArrowSide = arNSwapArrowSide[arSYesNo.find(sSwapArrowSide,1)];

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Display dp(-1);
dp.textHeight(dRadiusCircle);

Display dpDispRep(-1);
dpDispRep.textHeight(dRadiusCircle);
dpDispRep.showInDispRep(sDispRep);

Element el = _Element[0];
ElementWallSF elSF = (ElementWallSF)el;

if( arSCodeInternalWalls.find(elSF.code()) != -1 ){
	reportMessage(TN("|Ignore wall: |")+elSF.code() + elSF.number());
	eraseInstance();
	return;
}

CoordSys csEl = elSF.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

_Pt0 = csEl.ptOrg();

//Make it a loadbearing wall
elSF.setLoadBearing(TRUE);

//Visualize that it is loadbearing
Point3d ptStartElementOutline = elSF.ptStartOutline() + vz * nSwapArrowSide * .5 * el.zone(0).dH();
Point3d ptEndElementOutline = elSF.ptEndOutline() + vz * nSwapArrowSide * .5 * el.zone(0).dH();
LineSeg lnSegLoadBearing(elSF.ptStartOutline(), elSF.ptEndOutline());
dp.draw(lnSegLoadBearing);
dpDispRep.draw(lnSegLoadBearing);

//_PtG.setLength(0);
if( _PtG.length() < 6 ){
	_PtG.append(	ptStartElementOutline );
	_PtG.append(	ptStartElementOutline + vz * 4 * dRadiusCircle + vx * 2.1 * dRadiusCircle );
	_PtG.append(	ptStartElementOutline + vz * 4 * dRadiusCircle + vx * 4 * dRadiusCircle );
	
	_PtG.append(	ptEndElementOutline );
	_PtG.append(	ptEndElementOutline + vz * 4 * dRadiusCircle - vx * 2.1 * dRadiusCircle );
	_PtG.append(	ptEndElementOutline + vz * 4 * dRadiusCircle - vx * 4 * dRadiusCircle );
}
else{
	_PtG[0] = ptStartElementOutline;
	_PtG[3] = ptEndElementOutline;
}


Vector3d vxTxt = vx;
Vector3d vyTxt = -vz;
if( (-_XW+_YW).dotProduct(-vz) < dEps ){
	vxTxt = -vx;
	vyTxt = vz; 
}

//START
//Arrow
Vector3d vXArrowStart(_PtG[1] - _PtG[0]);
vXArrowStart.normalize();
Vector3d vYArrowStart = vy.crossProduct(vXArrowStart);
PLine plArrowStart(_PtG[0], 
	_PtG[0] + vXArrowStart * 2 * dArrow - vYArrowStart * .5 * dArrow,
	_PtG[0] + vXArrowStart * 2 * dArrow + vYArrowStart * .5 * dArrow
);
plArrowStart.close();
dp.draw(plArrowStart);
dpDispRep.draw(plArrowStart);

//Leader
PLine plStart(
	(_PtG[0] + vXArrowStart * 2 * dArrow - vYArrowStart * .5 * dArrow + _PtG[0] + vXArrowStart * 2 * dArrow + vYArrowStart * .5 * dArrow)/2,
	_PtG[1],
	_PtG[2]
);
dp.draw(plStart);
dpDispRep.draw(plStart);

//Circle
PLine plCircleStart(vy);
Point3d ptCenCircleStart = _PtG[2] + vx * dRadiusCircle;
plCircleStart.createCircle(ptCenCircleStart, vy, dRadiusCircle);
dp.draw(plCircleStart);
dpDispRep.draw(plCircleStart);
//Draw text
dp.textHeight(dRadiusCircle);
dp.draw("2", ptCenCircleStart, vxTxt, vyTxt, 0, 0, _kDevice);
dpDispRep.draw("2", ptCenCircleStart, vxTxt, vyTxt, 0, 0, _kDevice);

//END
//Arrow
Vector3d vXArrowEnd(_PtG[4] - _PtG[3]);
vXArrowEnd.normalize();
Vector3d vYArrowEnd = vy.crossProduct(vXArrowEnd);
PLine plArrowEnd(_PtG[3], 
	_PtG[3] + vXArrowEnd * 2 * dArrow - vYArrowEnd * .5 * dArrow,
	_PtG[3] + vXArrowEnd * 2 * dArrow + vYArrowEnd * .5 * dArrow
);
plArrowEnd.close();
dp.draw(plArrowEnd);
dpDispRep.draw(plArrowEnd);

//Leader
PLine plEnd(
	(_PtG[3] + vXArrowEnd * 2 * dArrow - vYArrowEnd * .5 * dArrow + _PtG[3] + vXArrowEnd * 2 * dArrow + vYArrowEnd * .5 * dArrow)/2, 
	_PtG[4],
	_PtG[5]
);
dp.draw(plEnd);
dpDispRep.draw(plEnd);

//Circle
PLine plCircleEnd(vy);
Point3d ptCenCircleEnd = _PtG[5] - vx * dRadiusCircle;
plCircleEnd.createCircle(ptCenCircleEnd, vy, dRadiusCircle);
dp.draw(plCircleEnd);
dpDispRep.draw(plCircleEnd);

//Draw text
dp.draw("1", ptCenCircleEnd, vxTxt, vyTxt, 0, 0, _kDevice);
dpDispRep.draw("1", ptCenCircleEnd, vxTxt, vyTxt, 0, 0, _kDevice);

//Assign to T0 layer (Tooling of zone 0)
assignToElementGroup(el, TRUE, -5, 'I');





#End
#BeginThumbnail








#End
