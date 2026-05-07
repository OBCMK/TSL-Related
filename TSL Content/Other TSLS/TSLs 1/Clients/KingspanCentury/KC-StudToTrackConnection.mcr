#Version 7
#BeginDescription
Modified by: Anno Sportel (as@hsb-cad.com)
date: 11.12.2007 
version 2.1

The name of the block is: VB<width of stud> If width of stud is 75 the name of the bracket will be VB75.








#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 2
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2007 by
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
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 18.07.2007
* version 1.0: Initial version
* version 1.1: 
* version 1.2: 
* date: 21.09.2007
* version 1.3: Make sure that there are no duplicate tsl's at the same location
* date: 05.11.2007
* version 2.0: Add vectors to steeltool
*				Add option to show or hide the V-Brackets
* date: 11.12.2007
* version 2.1: Add option to dis/enable tooling on the track
*
*/

Unit(1, "mm");

String arSHoleCode[] = {
	"<none>",						//00
	"OI (M8 C.formed Hole)",		//01
	"9I (M12 C.formed Hole)",	//02
	"DM (St/Tr Side Dimples)"	//03
};
String arSToolCode[] = {
	"<none>",						//00
	"OI",							//01
	"9I",							//02
	"DM"							//03
};
PropString sHoleCodeWeb(0, arSHoleCode, T("Hole Code (Web)"),1);
String sToolCodeWeb = arSToolCode[arSHoleCode.find(sHoleCodeWeb,1)];
PropString sHoleCodeTrackFlange(1, arSHoleCode, T("Hole Code (Track Flange)"),3);
String sToolCodeTrackFlange = arSToolCode[arSHoleCode.find(sHoleCodeTrackFlange,3)];

String arSFixingObject[] = {
	"V-Bracket",					//00
	"M8 KAPti - Nut",				//01
	"Self Piercing Rivet",			//02
	"M8 countersunk bolt",		//03
	"M10 countersunk bolt",		//04
	"<none>"
};

String arSArtNr[] = {
	"000000",						//00
	"111111",						//01
	"222222",						//02
	"333333",						//03
	"444444",						//04
	"<none>"
};

String arSFixing[0];
PropString sFixing01(2, arSFixingObject, T("Part 1 - Fixings"),0);arSFixing.append(sFixing01);
PropString sFixing02(3, arSFixingObject, T("Part 2 - Fixings"),1);arSFixing.append(sFixing02);
PropString sFixing03(4, arSFixingObject, T("Part 3 - Fixings"),2);arSFixing.append(sFixing03);
PropString sFixing04(5, arSFixingObject, T("Part 4 - Fixings"),2);arSFixing.append(sFixing04);
PropString sFixing05(6, arSFixingObject, T("Part 5 - Fixings"),2);arSFixing.append(sFixing05);
PropString sFixing06(7, arSFixingObject, T("Part 6 - Fixings"),2);arSFixing.append(sFixing06);
PropString sFixing07(8, arSFixingObject, T("Part 7 - Fixings"),3);arSFixing.append(sFixing07);
PropString sFixing08(9, arSFixingObject, T("Part 8 - Fixings"),5);arSFixing.append(sFixing08);
PropString sFixing09(10, arSFixingObject, T("Part 9 - Fixings"),5);arSFixing.append(sFixing09);
PropString sFixing10(11, arSFixingObject, T("Part 10 - Fixings"),5);arSFixing.append(sFixing10);

String arSTrueFalse[] = {T("Yes"), T("No")};
int arNTrueFalse[] = {TRUE, FALSE};
PropString sShowVBracket(12, arSTrueFalse, T("Show V-Bracket"),1);
int bShowVBracket = arNTrueFalse[arSTrueFalse.find(sShowVBracket,1)];

//---------------------------------------------------------
//                 Assign tsl to element
//---------------------------------------------------------
Element el = _Beam0.element();
if( !el.bIsValid() ){
	return;
}
_ThisInst.assignToElementGroup(el,TRUE,0,'T');

//---------------------------------------------------------
//                CoordSys of element
//---------------------------------------------------------
CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

//---------------------------------------------------------
//Check if it is a valid position
//---------------------------------------------------------
Point3d ptMin = _Beam1.ptCenSolid() - _X1 * .5 * _Beam1.solidLength();
Point3d ptMax = _Beam1.ptCenSolid() + _X1 * .5 * _Beam1.solidLength();
if( (_X1.dotProduct(ptMin - _Pt0) * _X1.dotProduct(ptMax - _Pt0)) > 0 ){
	eraseInstance();
	return;
}

//
//  @@@  Do this check in the master --> perfomance issue!  @@@
//
//TslInst arTsl[] = el.tslInst();
//for( int i=0;i<arTsl.length();i++ ){
//	TslInst tsl = arTsl[i];
//	
//	String sScriptName = tsl.scriptName();
//	String sThisScriptName = _ThisInst.scriptName();
//	if( sScriptName != sThisScriptName )continue;
//	
//	String sHandle = tsl.handle();
//	String sThisHandle = _ThisInst.handle();
//	if( sHandle == sThisHandle )continue;
//		
//	Point3d ptOrgTsl = tsl.ptOrg();
//	if( Vector3d(ptOrgTsl - _Pt0).length() < U(1) ){
//		eraseInstance();
//	}
//}
//
//  @@@ Do this check in the master --> perfomance issue!  @@@
//


//Vectors for steeltool
Vector3d vBeamBm = _Beam1.vecX();		
Vector3d vFlangeBm(_Beam1.ptCenSolid() - _Beam1.realBody().ptCen());
vFlangeBm.normalize();
Vector3d vFlangeTmp = _Beam1.vecD(vFlangeBm);
if( vFlangeBm.dotProduct(vFlangeTmp) < 0 ){
	vFlangeBm = -vFlangeTmp;
}
else{
	vFlangeBm = vFlangeTmp;
}
Vector3d vWebBm = vBeamBm.crossProduct(vFlangeBm);


//---------------------------------------------------------
//                          Hole in track
//---------------------------------------------------------
Point3d ptHoleInTrack = _Pt0 + _Z1 * _H1;

//Tool to dxa file
Map mapCncExportHoleInTrack;
mapCncExportHoleInTrack.setString("FACE","WE");
mapCncExportHoleInTrack.setPoint3d("POSITION",ptHoleInTrack );
mapCncExportHoleInTrack.setString("TOOLCODE", sToolCodeWeb);
mapCncExportHoleInTrack.setVector3d("VEC_BEAM", vBeamBm);
mapCncExportHoleInTrack.setVector3d("VEC_WEB", vWebBm);
mapCncExportHoleInTrack.setVector3d("VEC_FLANGE", vFlangeBm);
CncExport cncExportHoleInTrack("STEELTOOL", mapCncExportHoleInTrack);


//Add tool to beam
if( arSToolCode.find(sToolCodeWeb) > 0 ){
	_Beam1.addTool(cncExportHoleInTrack);

	//Visualize tool
	Drill drillHoleInTrack(ptHoleInTrack, -_Z1, U(10),U(4));
	drillHoleInTrack.excludeMachineForCNC(_kAnyMachine);
	_Beam1.addTool(drillHoleInTrack);
}

//Show V-Bracket
Display dp(-1);
String sBlockName = "VB";
double dBmHeight = _Beam0.dD(vz);
sBlockName += (int)dBmHeight;

if( bShowVBracket ){
	Block block(sBlockName);
	dp.draw(block, ptHoleInTrack - _Z1 * U(10), vx, vz, -_X0);
}

//---------------------------------------------------------
//       Indents on track for stud alignment
//---------------------------------------------------------
if( arSToolCode.find(sToolCodeTrackFlange) > 0 ){
	Point3d arPtIndent[0];
	arPtIndent.append( _Pt0 + _Z1 * (_H1 - U(13)) + vx * U(15) );
	arPtIndent.append( _Pt0 + _Z1 * (_H1 - U(13)) - vx * U(15) );

	for( int i=0;i<arPtIndent.length();i++ ){
		Point3d ptIndent = arPtIndent[i];
		
		//Point on flange top
		Point3d ptIndentTop = ptIndent + vz * .5 * _W1;
	
		//Tool to dxa file
		Map mapCncExportIndentFlangeTop;
		mapCncExportIndentFlangeTop.setString("FACE","FT");
		mapCncExportIndentFlangeTop.setPoint3d("POSITION",ptIndentTop );
		mapCncExportIndentFlangeTop.setString("TOOLCODE", sToolCodeTrackFlange);
		mapCncExportIndentFlangeTop.setVector3d("VEC_BEAM", vBeamBm);
		mapCncExportIndentFlangeTop.setVector3d("VEC_WEB", vWebBm);
		mapCncExportIndentFlangeTop.setVector3d("VEC_FLANGE", vFlangeBm);
		CncExport cncExportIndentFlangeTop("STEELTOOL", mapCncExportIndentFlangeTop);
	
		//Add tool to beam
		_Beam1.addTool(cncExportIndentFlangeTop);
		
		//Visualize tool
		Drill drillIndentFlangeTop(ptIndentTop, -vz, U(1),U(2));
		drillIndentFlangeTop.excludeMachineForCNC(_kAnyMachine);
		_Beam1.addTool(drillIndentFlangeTop);
		
		//Point on flange bottom
		Point3d ptIndentBottom = ptIndent - vz * .5 * _W1;
	
		//Tool to dxa file
		Map mapCncExportIndentFlangeBottom;
		mapCncExportIndentFlangeBottom.setString("FACE","FB");
		mapCncExportIndentFlangeBottom.setPoint3d("POSITION",ptIndentBottom );
		mapCncExportIndentFlangeBottom.setString("TOOLCODE", sToolCodeTrackFlange);
		mapCncExportIndentFlangeBottom.setVector3d("VEC_BEAM", vBeamBm);
		mapCncExportIndentFlangeBottom.setVector3d("VEC_WEB", vWebBm);
		mapCncExportIndentFlangeBottom.setVector3d("VEC_FLANGE", vFlangeBm);
		CncExport cncExportIndentFlangeBottom("STEELTOOL", mapCncExportIndentFlangeBottom);
	
		//Add tool to beam
		_Beam1.addTool(cncExportIndentFlangeBottom);
		
		//Visualize tool
		Drill drillIndentFlangeBottom(ptIndentBottom, vz, U(1),U(2));
		drillIndentFlangeBottom.excludeMachineForCNC(_kAnyMachine);
		_Beam1.addTool(drillIndentFlangeBottom);
	}
}
//---------------------------------------------------------
//                    Export data to dxa
//---------------------------------------------------------


int arNAmount[0];
String arSName[0];

for( int i=0;i<arSFixing.length();i++ ){
	String sFixing = arSFixing[i];
	int nFixingIndex = arSName.find(sFixing);
	if( nFixingIndex < 0 ){
		arSName.append(sFixing);
		arNAmount.append(1);
	}
	else{
		arNAmount[nFixingIndex]++;
	}
}

for( int i=0;i<arSName.length();i++ ){
	String sName = arSName[i];
	int nAmount = arNAmount[i];
	
	if( sName == "<none>" )continue;
	
	Map itemMapFixing= Map();
	itemMapFixing.setString("DESCRIPTION", sName);
	itemMapFixing.setString("LENGTH", "");
	itemMapFixing.setString("WIDTH", "");
	itemMapFixing.setString("THICKNESS","");
	itemMapFixing.setString("DIAMETER","");
	itemMapFixing.setString("QUANTITY",nAmount); 
	itemMapFixing.setString("MATERIAL","");
	itemMapFixing.setString("ARTICLENUMBER",arSArtNr[arSFixingObject.find(sName,(arSFixingObject.length() - 1))]);
	ElemItem itemFixing(1, sName, _Pt0, el.vecZ(), itemMapFixing);
	itemFixing.setShow(_kNo);
	el.addTool(itemFixing);
}













#End
#BeginThumbnail









#End
