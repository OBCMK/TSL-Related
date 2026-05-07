#Version 7
#BeginDescription
Modified by: Anno Sportel (as@hsb-cad.com)
date: 12.11.2007 
version 2.0






#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 2
#MinorVersion 0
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
* Version 1.2
* Date: 28.08.2007 
* Change: Check if _Beam1 is valid. If not erase tsl
* Version 1.3
* Date: 24.09.2007 
* Change: Change defaults
* date: 12.11.2007
* version 2.0: Add vectors to steeltool
*/

Unit(1, "mm");

double dTPlate = U(10);

String arSHoleCode[] = {
	"08",							//00
	"09",							//01
	"10",							//02
	"12",							//03
	"14",							//04	
	"16",							//05
	"18"							//06
};
String arSToolCode[] = {
	"08",							//00
	"09",							//01
	"10",							//02
	"12",							//03
	"14",							//04	
	"16",							//05
	"18"							//06
};

double arDDiameter[] = {
	U(8),							//00
	U(9),							//01
	U(10),							//02
	U(12),							//03
	U(14),							//04	
	U(16),							//05
	U(18)							//06
};

PropString sHoleCodeWeb(0, arSHoleCode, T("Hole Code (Web)"),4);
String sToolCodeWeb = arSToolCode[arSHoleCode.find(sHoleCodeWeb,4)];
double dDiameter = arDDiameter[arSHoleCode.find(sHoleCodeWeb,4)];

String arSFixingObject[] = {
	"Bolt - M8 x 40mm",			//00
	"Bolt - M10 x 40mm",			//01
	"Bolt - M12 x 40mm",			//02
	"Bolt - M16 x 40mm",			//03
	"Nut - M8",					//04
	"Nut - M10",					//05
	"Nut - M12",					//06
	"Nut - M16",					//07
	"<none>"						//08
};
String arSFixing[0];
PropString sFixing01(1, arSFixingObject, T("Part 1 - Fixings"),0);arSFixing.append(sFixing01);
PropString sFixing02(2, arSFixingObject, T("Part 2 - Fixings"),4);arSFixing.append(sFixing02);
PropString sFixing03(3, arSFixingObject, T("Part 3 - Fixings"),arSFixingObject.length() -1);arSFixing.append(sFixing03);
PropString sFixing04(4, arSFixingObject, T("Part 4 - Fixings"),arSFixingObject.length() -1);arSFixing.append(sFixing04);
PropString sFixing05(5, arSFixingObject, T("Part 5 - Fixings"),arSFixingObject.length() -1);arSFixing.append(sFixing05);
PropString sFixing06(6, arSFixingObject, T("Part 6 - Fixings"),arSFixingObject.length() -1);arSFixing.append(sFixing06);

String arSVertPos[] = {"Offset from C/L 1","Offset from Edge"};
PropString sVertPos(7, arSVertPos, T("Vertical Hole Positions"));
PropDouble dDimA(0,U(40),T("Offset Dist From C/L 1 (A)"));
PropDouble dDimB(1, 0, T("Dim B"));
PropDouble dDimC(2, 0, T("Dim C"));
String arSHorPos[] = {"Offset from C/L 2","Offset from Edge"};
PropString sHorPos(8, arSHorPos, T("Horizontal Hole Positions"));
PropDouble dDimD(3,U(20), T("Offset Dist From C/L 2 (D)"));
PropDouble dDimE(4, 0, T("Dim E"));
PropDouble dDimF(5, 0, T("Dim F"));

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
//                          Cut lintel
//---------------------------------------------------------
Cut ctLintel(_Pt0 - _X0 * dTPlate,  _Z1);
_Beam0.addTool(ctLintel,1);

//---------------------------------------------------------
//                          Create plate
//---------------------------------------------------------
if( _Map.hasEntity("Plate") ){
	Entity ent = _Map.getEntity("Plate");
	ent.dbErase();
	_Map.removeAt("Plate", TRUE);
}

//Check if female beams is valid
if( !_Beam1.bIsValid() ){
	eraseInstance();
	return;
}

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


//Create plate as beam
Beam bmPlate;
bmPlate.dbCreate(_Pt0, _X0, _Y0, _Z0, dTPlate, _W0, _H0, -1,0,0);
bmPlate.assignToElementGroup(el, TRUE, 0, 'Z');
bmPlate.setColor(4);
bmPlate.setName("Plate");
bmPlate.setBeamCode("PLATE");
_Map.setEntity("Plate", bmPlate);

//---------------------------------------------------------
//             Holes in jambstud and plate
//---------------------------------------------------------

double dDimYP = dDimA;
double dDimYN= dDimA;
double dDimZP = dDimD;
double dDimZN = dDimD;
if( arSVertPos.find(sVertPos) == 1 ){
	dDimYP = .5 * _Beam0.dD(vy) - dDimB;
	dDimYN = .5 * _Beam0.dD(vy) - dDimC;
}	
if( arSHorPos.find(sHorPos) == 1 ){
	dDimZP = .5 * _Beam0.dD(vz) - dDimE;
	dDimZN = .5 * _Beam0.dD(vz) - dDimF;
}
	
Point3d arPtHole[0];	
arPtHole.append(_Pt0 + vy * dDimYP + vz * dDimZP);
arPtHole.append(_Pt0 + vy * dDimYP - vz * dDimZN);
arPtHole.append(_Pt0 - vy * dDimYN - vz * dDimZN);
arPtHole.append(_Pt0 - vy * dDimYN + vz * dDimZP);

//Tool to dxa file
for( int i=0;i<arPtHole.length();i++ ){
	Point3d ptHole = arPtHole[i];
	
	Map mapCncExportHole;
	mapCncExportHole.setString("FACE","WE");
	mapCncExportHole.setPoint3d("POSITION",ptHole );
	mapCncExportHole.setString("TOOLCODE", sToolCodeWeb);
	mapCncExportHole.setVector3d("VEC_BEAM", vBeamBm);
	mapCncExportHole.setVector3d("VEC_WEB", vWebBm);
	mapCncExportHole.setVector3d("VEC_FLANGE", vFlangeBm);
	CncExport cncExportHole("STEELTOOL", mapCncExportHole);

	//Add tool to beam
	_Beam1.addTool(cncExportHole);

	//Visualize tool
	Drill drillHole(ptHole, _Z1, U(10),.5*dDiameter);
	drillHole.excludeMachineForCNC(_kAnyMachine);
	_Beam1.addTool(drillHole);
	
	Drill drillPlate(ptHole, -_Z1, U(10),.5*dDiameter);
	drillPlate.excludeMachineForCNC(_kAnyMachine);
	bmPlate.addTool(drillPlate);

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
	itemMapFixing.setString("QUANTITY",4*nAmount); 
	itemMapFixing.setString("MATERIAL","");
	itemMapFixing.setString("ARTICLENUMBER","");
	ElemItem itemFixing(1, sName, _Pt0, el.vecZ(), itemMapFixing);
	itemFixing.setShow(_kNo);
	el.addTool(itemFixing);
}










#End
#BeginThumbnail




#End
