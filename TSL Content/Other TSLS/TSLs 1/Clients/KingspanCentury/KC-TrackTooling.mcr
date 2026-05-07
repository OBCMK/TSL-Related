#Version 8
#BeginDescription
modified by: Anno Sportel (as@hsb-cad.com)
date:29.01.2008
version 2.3


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 3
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
* v:1.0: initial version (09/July/2007) 
* Author: Santiago Ramírez (sr@hsb-cad.com)
* 
* Modified by: Santiago Ramírez (sr@hsb-cad.com)
* date:(13/Jul/2007) 
* version 1.1 
* comments:  prop Tolerance (X) added
* 
* Modified by: Santiago Ramírez (sr@hsb-cad.com)
* date:(13/Jul/2007) 
* version 1.2
* 
* Modified by: Anno Sportel (as@hsb-cad.com)
* date:(17/Jul/2007) 
* version 1.3: Add CncExport tool to the beam
* date:(18/Jul/2007) 
* version 1.4: Redesign of tsl
* date:(19/Jul/2007) 
* version 1.5: Apply to tracks (beams) instead of elements
* date:(20/Jul/2007) 
* version 1.6: Filter StickFrame walls based on the wall type/code
* date:(28.08.2007) 
* version 1.7: Subtract tolerance from maximum distance. This avoids exceeding of the maximum distance
* date:(10.09.2007) 
* version 1.8: Wall to wall connection added
* version 1.9: Offset from Center Line (CL) added.
* date:(13.09.2007) 
* version 1.10: Select elements instead of beams on insert.
* date:(17.09.2007) 
* version 1.11: Solve issue first point of standard distribution.
*				  Add property for distribution type and connection type
* version 1.12: Stud distribution implemented.
* date:(04.10.2007) 
* version 1.13: Wall to wall with beam inbetween implemented.
* date:(09.10.2007) 
* version 1.14: Insert for multiple elements implemented
*				 Remove point outside of wall (standard distribution)
*				 Assign to tooling layer of the element
*				 Correct visualization of OA 14x18 Obround hole
*				 Valid positions now based on PlaneProfile
*				 Tolerances based on edge of studs
* version 1.15: Tolerance replaced with 'Min distamce between 2 points'
* date: 12.11.2007
* version 2.0: Add vectors to steeltool
* Modified by: Brian Hassett (bhassett@century.ie)
* date: 07.01.2008
* version 2.1 :	Added extrusion profiles to ValidExtrusionProfiles
*				Changed Max Dist From Stud Edge to Min  Dist From Stud Edge (correct description of value being applied)
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 29.01.2008
* version 2.2 :	Changed the list of valid extrusion profiles into a list of invalid extrusion profiles
* version 2.3 :	Add option to apply tooling to top and bottom track at the same time
*/

U(1,"mm");
double dEps(0.1,"mm");

String arSSFCodes[] = {"A","B","C","D","E","H","I","J","K","L","M","N","O","P","Q","R","S"};

int bRecalculatePointsToDrill = TRUE;

//Properties
String arSSelection[] = {T("Top Track"), T("Bottom Track"), T("Top & Bottom Track")};
PropString sSelection(0, arSSelection, T("Selection"),1);
int nSelection = arSSelection.find(sSelection,1);

String arSHoleCode[]={
	"08",						//00
	"09",						//01
	"10",						//02
	"12",						//03
	"14",						//04
	"16",						//05
	"18",						//06
	"(OA) 14 x 18 Obround",	//07
	"(S2) 20 x 14 Slot",		//08
	"(S4) 28 x 14 Slot",		//09
	"(S3) 54 x 14 Slot"			//10
};
String arSToolCode[] = {
	"08",						//00
	"09",						//01
	"10",						//02
	"12",						//03
	"14",						//04
	"16",						//05
	"18",						//06
	"OA",						//07
	"S2",						//08
	"S4",						//09
	"S3"						//10
};
String arSDVisualisation[] = {
	"8",						//00
	"9",						//01
	"10",						//02
	"12",						//03
	"14",						//04
	"16",						//05
	"18",						//06
	"18.014",					//07
	"20.14",					//08
	"28.14",					//09
	"54.14"					//10
};
PropString sHoleCode(1,arSHoleCode,T("Hole Code"));
String sToolCode = arSToolCode[arSHoleCode.find(sHoleCode,0)];
String sDVis = arSDVisualisation[arSHoleCode.find(sHoleCode,0)];
String sDVisX = sDVis.token(0,".");
String sDVisY = sDVis.token(1,".");

String arSFixing[0];
String arSFixingObject[]={
	T("M8 Bolt"),				//00
	T("M8 Nut"),				//01
	T("M10 Bolt"),				//02
	T("M10 Washer"),			//03
	T("M10 Nut"),				//04
	T("M12 Bolt"),				//05
	T("M12 Washer"),			//06
	T("M12 Nut"),				//07
	T("M12 Hilti Bolt"),		//08
	T("M16 Bolt"),				//09
	T("M16 Washer"),			//10
	T("M16 Nut"),				//11
	T("M16 Lifting Eye"),		//12
	T("<none>")				//arSFixingObject.length() - 1
};
String arSArtNr[] = {
	"Art. Nr. 0",				//00
	"Art. Nr. 1",				//01
	"Art. Nr. 2",				//02
	"Art. Nr. 3",				//03
	"Art. Nr. 4",				//04
	"Art. Nr. 5",				//05
	"Art. Nr. 6",				//06
	"Art. Nr. 7",				//07
	"Art. Nr. 8",				//08	
	"Art. Nr. 9",				//09
	"Art. Nr. 10",				//10
	"Art. Nr. 11",				//11
	"Art. Nr. 12",				//12
	"<none>"					//arSArtNr.length() - 1
};
PropString sFixing01(2, arSFixingObject, T("Part 1 - Fixings"),5);arSFixing.append(sFixing01);
PropString sFixing02(3, arSFixingObject, T("Part 2 - Fixings"),6);arSFixing.append(sFixing02);
PropString sFixing03(4, arSFixingObject, T("Part 3 - Fixings"),7);arSFixing.append(sFixing03);
PropString sFixing04(5, arSFixingObject, T("Part 4 - Fixings"),arSFixingObject.length() - 1);arSFixing.append(sFixing04);
PropString sFixing05(6, arSFixingObject, T("Part 5 - Fixings"),arSFixingObject.length() - 1);arSFixing.append(sFixing05);
PropString sFixing06(7, arSFixingObject, T("Part 6 - Fixings"),arSFixingObject.length() - 1);arSFixing.append(sFixing06);

String arSHoleType[] = {
	T("Single on c/l"),
	T("Single offset from c/l (Icon side)"),
	T("Single offset from c/l (Opposite icon)"),
	T("Double offset from c/l")
};
PropString sHoleType(8, arSHoleType, T("Hole Type"),3);
int nHoleType = arSHoleType.find(sHoleType,0);

PropDouble dOffsetFromCL(0, U(20), T("Offset value from c/l (Web)"));
if( nHoleType == 2 )dOffsetFromCL = -dOffsetFromCL; 

String arSDistributionType[] = {
	T("Standard Distribution"),
	T("Stud Distribution"),
	T("Quantity Distribution")
};
PropString sDistributionType(9, arSDistributionType, T("Distribution Type"));
int nDistributionType = arSDistributionType.find(sDistributionType,0);

PropDouble dOffsetEnd(1,U(75),T("Distance from end of track (A)"));

PropDouble dMaxDis(2,U(600),T("Max distribution"));

PropDouble dMinDistanceFromStudEdge(3, U(40), T("Min distance from stud edge"));

PropInt nQtyOfHoles(0,0,T("Qty of holes"));

PropDouble dMinDistanceBetweenTwoPoints(4,U(25),T("Min distance between two points"));

String arSYesNo[] = {T("Yes"), T("No")};
int arBTrueFalse[] = {TRUE, FALSE};
PropString sWallToWallStacked(10, arSYesNo, T("Use for Wall-Wall Connection"),0);
int bUseForWallToWall = arBTrueFalse[arSYesNo.find(sWallToWallStacked,0)];

PropString sHoleCode2ndWall(11,arSHoleCode,T("Hole Code (Second wall)"));
String sToolCode2ndWall = arSToolCode[arSHoleCode.find(sHoleCode2ndWall,0)];
String sDVis2ndWall = arSDVisualisation[arSHoleCode.find(sHoleCode2ndWall,0)];
String sDVis2ndWallX = sDVis2ndWall.token(0,".");
String sDVis2ndWallY = sDVis2ndWall.token(1,".");

PropString sBeamPresent(12, arSYesNo, T("Beam Present"),1);
int bBeamPresent = arBTrueFalse[arSYesNo.find(sBeamPresent,1)];

PropDouble dDiamHoleInBeam(5, U(12), T("Hole Diameter (Beam)"));

PropDouble dMaxDisSecondWall(6,U(400),T("Max distribution (2nd Wall)"));
double dMaxDis2ndWall = dMaxDisSecondWall;
if( dMaxDis2ndWall == 0 )dMaxDis2ndWall = dMaxDis;

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	showDialogOnce("|_Default|");
	
	PrEntity ssE(T("Select one or more elements"), ElementWallSF());
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	String sScriptName = scriptName();
	Vector3d vUcsX = _XU;
	Vector3d vUcsY = _YU;
	
	int nArPropInt[0];
	nArPropInt.append(nQtyOfHoles); //00
	double dArPropDouble[0];
	dArPropDouble.append(dOffsetFromCL); //00
	dArPropDouble.append(dOffsetEnd); //01
	dArPropDouble.append(dMaxDis); //02
	dArPropDouble.append(dMinDistanceFromStudEdge); //03
	dArPropDouble.append(dMinDistanceBetweenTwoPoints); //04
	dArPropDouble.append(dDiamHoleInBeam); //05
	dArPropDouble.append(dMaxDisSecondWall); //06
	String sArPropString[0];
	sArPropString.append(sSelection);//00
	sArPropString.append(sHoleCode);  //01
	sArPropString.append(sFixing01); //02
	sArPropString.append(sFixing02); //03
	sArPropString.append(sFixing03); //04
	sArPropString.append(sFixing04); //05
	sArPropString.append(sFixing05); //06
	sArPropString.append(sFixing06); //07
	sArPropString.append(sHoleType); //08
	sArPropString.append(sDistributionType); //09
	sArPropString.append(sWallToWallStacked); //10
	sArPropString.append(sHoleCode2ndWall); //11
	sArPropString.append(sBeamPresent); //12
		
	Point3d ptAr[0];
	GenBeam gBmAr[0];
	Element elAr[0];
	
	for( int e=0;e<_Element.length();e++ ){
		elAr.setLength(0);
		elAr.append(_Element[e]);
	
		TslInst thisTsl;
		thisTsl.dbCreate(sScriptName, vUcsX, vUcsY, gBmAr, elAr, ptAr, nArPropInt, dArPropDouble, sArPropString);
	}
	
	eraseInstance();
	return;
}

if( _Map.hasInt("bRecalculatePointsToDrill") )
{
	bRecalculatePointsToDrill = FALSE;
	_Map.removeAt(bRecalculatePointsToDrill, TRUE);
}
_Map.setInt("bRecalculatePointsToDrill",bRecalculatePointsToDrill);	

//Selected element
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

//Distribution Type
int bIsStandardDistribution = FALSE;
int bIsStudDistribution = FALSE;
int bIsQuantityDistribution = FALSE;
if( nDistributionType == 0 ){
	bIsStandardDistribution = TRUE;
}
else if( nDistributionType == 1 ){
	bIsStudDistribution = TRUE;
}
else if( nDistributionType == 2 ){
	bIsQuantityDistribution = TRUE;
}

//Connection Type
int bIsWallToWallConnection = FALSE;
int bIsWallToWallWithBeamConnection = FALSE;
int bIsWallToBeamBelowConnection = FALSE;
int bIsWallToBeamAboveConnection = FALSE;
if( bUseForWallToWall ){
	if( bBeamPresent ){
		bIsWallToWallWithBeamConnection = TRUE;
	}
	else{
		bIsWallToWallConnection = TRUE;
	}
}
else{
	if( nSelection == 0 ){//Top track
		bIsWallToBeamAboveConnection = TRUE;
	}
	else if( nSelection == 1 ){//Bottom track
		bIsWallToBeamBelowConnection = TRUE;
	}
	else if( nSelection == 2 ){//Top & Bottom track
		bIsWallToBeamAboveConnection = TRUE;
		bIsWallToBeamBelowConnection = TRUE;
	}
}

//Element where beam belongs to
Element el = _Element[0];
if( !el.bIsValid() || arSSFCodes.find(el.code()) != -1){
	eraseInstance();
	return;
}

//Coordsys of element where beam belongs to
CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
_Pt0 = csEl.ptOrg();
_Pt0.vis(1);

if( _bOnDebug ){
	int nColor(1);
	Display dp(nColor); // use color of entity for frame
	dp.draw(scriptName(), _Pt0, _XW, _YW, 0, 0);
}

String arSValidBmCodes[] = {
	"Q"
};

Beam arBm[] = el.beam();
Beam arBmSelected[0];
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	
	if( arSValidBmCodes.find(bm.name("beamCode").token(0)) != -1 ){
		if( nSelection == 0 ){//Top track
			if( vy.dotProduct(bm.ptCen()  - bm.realBody().ptCen()) < 0 ){
				//valid top track
				arBmSelected.append(bm);
				break;
			}
		}
		if( nSelection == 1 ){//Bottom track
			if( vy.dotProduct(bm.ptCen()  - bm.realBody().ptCen()) > 0 ){
				//valid bottom track
				arBmSelected.append(bm);
				break;
			}
		}
		if( nSelection == 2 ){//Top & Bottom track
			arBmSelected.append(bm);
		}
	}
}

for( int b=0;b<arBmSelected.length();b++ ){
	Beam bmSelected = arBmSelected[b];
	
if( !bmSelected.bIsValid() ){
	return;
}
PlaneProfile ppBmSelected = Body(bmSelected.envelopeBody()).getSlice(Plane(bmSelected.ptCen(), _ZW));

String arSTlCode[0];
arSTlCode.append(sToolCode);
String arSDVisX[0];
arSDVisX.append(sDVisX);
String arSDVisY[0];
arSDVisY.append(sDVisY);
Beam arBmTool[0];
arBmTool.append(bmSelected);

//Find all elements in drawing
Element arEl[0];
Beam arAdditionalBm[0];
String arSInvalidExtrusionProfiles[] = {
	"<Fill in the invalid extrusion profiles here>"
};
if( bIsWallToWallWithBeamConnection || bIsWallToWallConnection ){
	Entity arAllElements[] = Group().collectEntities(TRUE, ElementWallSF(), _kModelSpace);

	for( int i=0;i<arAllElements.length();i++ ){
		Element elem = (Element)arAllElements[i];
		if( elem.bIsValid() && elem.handle() != el.handle() ){
			arEl.append(elem);
		}
	}
}
if(  bIsWallToBeamBelowConnection || bIsWallToBeamAboveConnection || bIsWallToWallWithBeamConnection ){
	Entity arAllBeams[] = Group().collectEntities(TRUE, Beam(), _kModelSpace);

	for( int i=0;i<arAllBeams.length();i++ ){
		Beam bm = (Beam)arAllBeams[i];
		if( arSInvalidExtrusionProfiles.find(bm.extrProfile()) == -1 ){//bm.bIsValid() && bm.handle() != bmSelected.handle() ){
			arAdditionalBm.append(bm);
		}
	}
}

Beam arBmIntersectingElements[0];
for( int i=0;i<arEl.length();i++ ){
	Element elem = arEl[i];
	Beam arBm[] = elem.beam();
	Beam arBmHor[] = vy.filterBeamsPerpendicularSort(arBm);
	Beam arBmIntersect[0];
	if( bIsWallToWallConnection ){
		arBmIntersect.append(bmSelected.filterBeamsCapsuleIntersect(arBmHor));
	}
	else if( bIsWallToWallWithBeamConnection ){
		Beam arBmBetweenElements[] = bmSelected.filterBeamsCapsuleIntersect(arAdditionalBm);
		for( int j=0;j<arBmBetweenElements.length();j++ ){
			Beam bmBetweenEl = arBmBetweenElements[j];
			arBmIntersect.append(bmBetweenEl.filterBeamsCapsuleIntersect(arBmHor));
		}
	}	
	
	for( int j=0;j<arBmIntersect.length();j++ ){
		if( j == 0 ){
			arBmIntersectingElements.append(arBm);
		}
		arBmTool.append(arBmIntersect[j]);
		arSTlCode.append(sToolCode2ndWall);
		arSDVisX.append(sDVis2ndWallX);
		arSDVisY.append(sDVis2ndWallY);
	}
}

//Find mid point of the element
LineSeg lnSegElement = el.segmentMinMax();
Point3d ptMidLnSegElement = lnSegElement.ptMid();

//Extreme points of  beam to drill
Point3d ptLeft = bmSelected.ptCenSolid() - vx * .5 * bmSelected.solidLength() + vy * .5 * bmSelected.dD(vy);
Point3d ptRight = bmSelected.ptCenSolid() + vx * .5 * bmSelected.solidLength() + vy * .5 * bmSelected.dD(vy);
Vector3d vxTool = -vy;
if( vy.dotProduct(bmSelected.ptCen() - ptMidLnSegElement) < 0 ){//Bottom track
	ptLeft -= vy * bmSelected.dD(vy);
	ptRight -= vy * bmSelected.dD(vy);
	
	vxTool = vy;
}

//Line(s) to order and project points on
Line lnX(ptLeft, vx);
//Line lnY(ptLeft, vy);

//vertical beams
Beam arBmVert[]=vx.filterBeamsPerpendicularSort(el.beam());

Beam arBmCapsuleIntersect[] = bmSelected.filterBeamsCapsuleIntersect(arBmVert);
for( int i=0;i<arBmCapsuleIntersect.length();i++ ){
	Beam bmCapsuleIntersect = arBmCapsuleIntersect[i];
	PlaneProfile ppBmIntersect = Body(bmCapsuleIntersect.envelopeBody()).getSlice(Plane(bmCapsuleIntersect.ptCen(), _ZW));
	ppBmIntersect.shrink(-dMinDistanceFromStudEdge);
	ppBmSelected.subtractProfile(ppBmIntersect);
}
ppBmSelected.vis(1);
Beam arBmVertIntersectingWalls[] = vx.filterBeamsPerpendicularSort(arBmIntersectingElements);
PlaneProfile arPpBmIntersectingWall[0];
for( int i=1;i<arBmTool.length();i++ ){
	Beam bmTool = arBmTool[i];
	Beam arBmCapsuleIntersect[] = bmTool.filterBeamsCapsuleIntersect(arBmVertIntersectingWalls);
	for( int j=0;j<arBmCapsuleIntersect.length();j++ ){
		Beam bmCapsuleIntersect = arBmCapsuleIntersect[i];
		PlaneProfile ppBmIntersect = Body(bmCapsuleIntersect.envelopeBody()).getSlice(Plane(bmCapsuleIntersect.ptCen(), _ZW));
		ppBmIntersect.shrink(-dMinDistanceFromStudEdge);
		arPpBmIntersectingWall.append(ppBmIntersect);
	}
}

if( bIsWallToWallConnection ){
	for( int i=0;i<arPpBmIntersectingWall.length();i++ ){
		ppBmSelected.subtractProfile(arPpBmIntersectingWall[i]);
	}
}
ppBmSelected.vis(2);

if (_kNameLastChangedProp=="Distribution Type")
{
	bRecalculatePointsToDrill = TRUE;
}
if (_kNameLastChangedProp=="Qty of holes" && bIsQuantityDistribution)  // the name of the last one changed 
{
	bRecalculatePointsToDrill = TRUE;
}
if (_kNameLastChangedProp=="Max distribution" && bIsStandardDistribution )
{
	bRecalculatePointsToDrill = TRUE;
}
if (_kNameLastChangedProp=="Distance from end of track (A)" && (bIsStandardDistribution || bIsQuantityDistribution) )
{
	bRecalculatePointsToDrill = TRUE;
}

if( _kNameLastChangedProp=="Max distance from stud centre" && bIsStudDistribution ){
	bRecalculatePointsToDrill = TRUE;
}


String sNameLastChangedProp = _kNameLastChangedProp;
String sNameLastChangedPropFirst4Char = sNameLastChangedProp.left(4);
int nIndexMovedGrip = -1;
if( sNameLastChangedPropFirst4Char == "_PtG" ){
	String sIndexMovedGrip = sNameLastChangedProp.right(sNameLastChangedProp.length() - 4);
	nIndexMovedGrip = sIndexMovedGrip.atoi();
	
	if( _PtG.length() <= nIndexMovedGrip ){
		return;
	}
	Point3d ptMoved = _PtG[nIndexMovedGrip];
	
	Point3d arPtGrip[0];
	for( int i=0;i<_PtG.length();i++ ){
		if( i==nIndexMovedGrip )continue;
		LineSeg lnSegGrip(_PtG[i] - vx * dMinDistanceBetweenTwoPoints + vz * U(500), _PtG[i] + vx * dMinDistanceBetweenTwoPoints - vz * U(500));
		PLine plGrip(_ZW);
		plGrip.createRectangle(lnSegGrip, vx, vz);
		PlaneProfile ppGrip(plGrip);
		ppBmSelected.subtractProfile(ppGrip);
		arPtGrip.append(_PtG[i]);
	}
	
	if( ppBmSelected.pointInProfile(ptMoved) == _kPointOutsideProfile ){
		ptMoved = ppBmSelected.closestPointTo(ptMoved);
	}
	arPtGrip.append(ptMoved);
	arPtGrip = lnX.projectPoints(arPtGrip);
	arPtGrip = lnX.orderPoints(arPtGrip);
	_PtG.setLength(0);
	_PtG.append(arPtGrip);
}

ppBmSelected.vis(3);

if( bRecalculatePointsToDrill ){
	//Reset points
	_PtG.setLength(0);
	
	if( nQtyOfHoles <= 0 && dMaxDis <= 0 )	{
		reportMessage("\nNOTE: Hole distribution is not set");
		return;
	}
	
	//First and last drill
	Point3d ptFirstDrill = ptLeft + vx * dOffsetEnd;
	Point3d ptLastDrill = ptRight - vx * dOffsetEnd;
	double dDistanceBetweenFirstAndLastDrill = abs(vx.dotProduct(ptLastDrill - ptFirstDrill));

	Point3d arPtToDrill[0];	
	
	if( bIsStandardDistribution ){
		double dNumberOfHoles=dDistanceBetweenFirstAndLastDrill/dMaxDis;
		
		int nNumberOfHoles = int(dNumberOfHoles);
		if( (dNumberOfHoles - int(dNumberOfHoles)) < dEps ){
			nNumberOfHoles--;
		}
		double dDistanceBetweenDrills = dDistanceBetweenFirstAndLastDrill/nNumberOfHoles;
		
		Point3d ptPreviousDrill = ptFirstDrill;
		arPtToDrill.append(ptFirstDrill);
		for(int i=0;i<nNumberOfHoles;i++)
		{
			Point3d ptDrill=ptPreviousDrill + vx * dMaxDis;ptDrill.vis();
			arPtToDrill.append(ptDrill);
			
			ptPreviousDrill = ptDrill;
		}	
		arPtToDrill.append(ptLastDrill);ptLastDrill.vis();
		
		if( bIsWallToWallWithBeamConnection && dMaxDis != dMaxDis2ndWall ){
			
		}
	}
	else if( bIsStudDistribution ){
		for( int i=0;i<arBmVert.length();i++ ){
			Beam bm = arBmVert[i];
			if( i<(arBmVert.length() - 1) ){
				arPtToDrill.append(ptFirstDrill + vx * (vx.dotProduct(bm.ptCen() - ptFirstDrill) + .5 * bm.dD(vx) + dMinDistanceFromStudEdge));
			}
			else{
				arPtToDrill.append(ptFirstDrill + vx * (vx.dotProduct(bm.ptCen() - ptFirstDrill) - .5 * bm.dD(vx) - dMinDistanceFromStudEdge));
			}
		}			
	}
	else if( bIsQuantityDistribution ){
		if( nQtyOfHoles != 0 ){//Place an exact amount of points
			if( nQtyOfHoles == 1 ){//One hole in the middle
				arPtToDrill.append((ptLeft+ptRight)/2);
			}
			else if( nQtyOfHoles == 2 ){//Hole left and hole right
				arPtToDrill.append(ptFirstDrill);
				arPtToDrill.append(ptLastDrill);
			}
			else{//Distribute holes
				double dDistBetweenHoles = dDistanceBetweenFirstAndLastDrill/(nQtyOfHoles-1);
				for(int i=0;i<nQtyOfHoles;i++){
					Point3d ptDrill = ptLeft + vx* dDistBetweenHoles * i;
					arPtToDrill.append(ptDrill);
				}
			}
		}	
	}

	for( int i=0;i<arPtToDrill.length();i++ ){
		
		//@TODO
		//Recalculate following points after correction of this point.
		//@TODO
		
		Point3d pt = arPtToDrill[i];

		if( ppBmSelected.pointInProfile(pt) == _kPointOutsideProfile ){
			pt = ppBmSelected.closestPointTo(pt);
		}

		_PtG.append(pt);
		LineSeg lnSegGrip(pt - vx * dMinDistanceBetweenTwoPoints + vz * U(500), pt + vx * dMinDistanceBetweenTwoPoints - vz * U(500));
		PLine plGrip(_ZW);
		plGrip.createRectangle(lnSegGrip, vx, vz);
		PlaneProfile ppGrip(plGrip);
		ppBmSelected.subtractProfile(ppGrip);
	}
}

ppBmSelected.vis(4);

//Make sure that all grips are on right line
_PtG = lnX.projectPoints(_PtG);
Point3d arPtTool[0];

for( int i=0;i<_PtG.length();i++ ){
	Point3d pt = _PtG[i];
	
	if( nHoleType == 0 ){
		arPtTool.append(pt);
	}
	else if( nHoleType < 3 ){
		arPtTool.append(pt + vz * dOffsetFromCL);
	}
	else if( nHoleType == 3 ){
		arPtTool.append(pt + vz * dOffsetFromCL);
		arPtTool.append(pt - vz * dOffsetFromCL);
	}
}



//Add tooling to beam and export material to dxa
double dBmH = bmSelected.dD(vy);

//Drill beams and apply cncExports
Display dpTool(7);
dpTool.textHeight(U(2.5));
for( int i=0;i<arBmTool.length();i++ ){
	Beam bmTool = arBmTool[i];
	String sTlCode = arSTlCode[i];
	String sDVisX = arSDVisX[i];
	String sDVisY = arSDVisY[i];
	
	//Vectors for steeltool
	Vector3d vBeamBm = bmTool.vecX();		
	Vector3d vFlangeBm(bmTool.ptCenSolid() - bmTool.realBody().ptCen());
	vFlangeBm.normalize();
	Vector3d vFlangeTmp = bmTool.vecD(vFlangeBm);
	if( vFlangeBm.dotProduct(vFlangeTmp) < 0 ){
		vFlangeBm = -vFlangeTmp;
	}
	else{
		vFlangeBm = vFlangeTmp;	
	}
	Vector3d vWebBm = vBeamBm.crossProduct(vFlangeBm);

//	Vector3d vzBm = _ZW;
//	if( vzBm.dotProduct(bmTool.ptCen() - bmTool.realBody().ptCen()) < 0 ){
//		vzBm = -vzBm;
//	}
	Plane pnBm(bmTool.ptCen() - vFlangeBm * .5 * bmTool.dD(vFlangeBm), _ZW);
	
	for( int j=0;j<arPtTool.length();j++ ){
		Point3d ptTool = arPtTool[j];
		ptTool = ptTool.projectPoint(pnBm,0);
		
		PLine plTool(ptTool + vFlangeBm * U(15), ptTool - vFlangeBm * U(15));
		dpTool.draw(plTool);
		dpTool.color(1); //////////bh bh bh
		dpTool.draw(sTlCode, ptTool, vx, -vz, 0, 0);
		dpTool.color(7);
		
		//Tool to dxa file
		Map mapCncExportWebDrill;
		mapCncExportWebDrill.setString("FACE","WE");
		mapCncExportWebDrill.setPoint3d("POSITION",ptTool);
		mapCncExportWebDrill.setString("TOOLCODE", sTlCode);
		mapCncExportWebDrill.setVector3d("VEC_BEAM", vBeamBm);
		mapCncExportWebDrill.setVector3d("VEC_WEB", vWebBm);
		mapCncExportWebDrill.setVector3d("VEC_FLANGE", vFlangeBm);
		CncExport cncExportWebDrill("STEELTOOL", mapCncExportWebDrill);	
		bmTool.addTool(cncExportWebDrill);
		//ptDrillDef
		//visualize tooling
		//Visualize tool
		if( bBeamPresent ){
			Drill drill(ptTool - vy * .5 * bmTool.dD(vy), ptTool + vy * .5 * bmTool.dD(vy), .5 * dDiamHoleInBeam);
			int n = drill.addMeToGenBeamsIntersect(arAdditionalBm);
		}
		if( sDVisY == "" ){//Drill with radius: sDVisX.atof()
			Drill drillHole(ptTool - vy * .5 * bmTool.dD(vy), ptTool + vy * .5 * bmTool.dD(vy), .5 * sDVisX.atof());
			drillHole.excludeMachineForCNC(_kAnyMachine);
			bmTool.addTool(drillHole);
//			int n = bmCut.addMeToGenBeamsIntersect(arAdditionalBm);
		}
		else{
			double dDVisX = sDVisX.atof();
			double dDVisY = sDVisY.atof();
			if( sDVisX.left(1) == "0" ){//Vertical slot
				//Center of slot
				BeamCut bmCut(ptTool, vx, vy, vz, dDVisY, bmTool.dD(vy), dDVisX - dDVisY);
				bmCut.excludeMachineForCNC(_kAnyMachine);
				bmTool.addTool(bmCut);
//				int n = bmCut.addMeToGenBeamsIntersect(arAdditionalBm);

				//Drill 1
				Drill drillHole1(ptTool + vz * .5 * (dDVisX - dDVisY) - vy * .5 * bmTool.dD(vy), ptTool + vz * .5 * (dDVisX - dDVisY) + vy * .5 * bmTool.dD(vy), .5 * dDVisX);
				drillHole1.excludeMachineForCNC(_kAnyMachine);
				bmTool.addTool(drillHole1);
//				n = drillHole1.addMeToGenBeamsIntersect(arAdditionalBm);

				//Drill 2
				Drill drillHole2(ptTool - vz * .5 * (dDVisX - dDVisY) - vy * .5 * bmTool.dD(vy), ptTool - vz * .5 * (dDVisX - dDVisY) + vy * .5 * bmTool.dD(vy), .5 * dDVisX);
				drillHole2.excludeMachineForCNC(_kAnyMachine);
				bmTool.addTool(drillHole2);
//				n = drillHole2.addMeToGenBeamsIntersect(arAdditionalBm);

			}
			else if( sDVisY.left(1) == "0"){//Horizontal slot
				//Center of slot
				BeamCut bmCut(ptTool, vx, vy, vz, dDVisX - dDVisY, bmTool.dD(vy), dDVisY);
				bmCut.excludeMachineForCNC(_kAnyMachine);
				bmTool.addTool(bmCut);
//				int n = bmCut.addMeToGenBeamsIntersect(arAdditionalBm);

				//Drill 1
				Drill drillHole1(ptTool + vx * .5 * (dDVisX - dDVisY) - vy * .5 * bmTool.dD(vy), ptTool + vx * .5 * (dDVisX - dDVisY) + vy * .5 * bmTool.dD(vy), .5 * dDVisY);
				drillHole1.excludeMachineForCNC(_kAnyMachine);
				bmTool.addTool(drillHole1);
//				n = drillHole1.addMeToGenBeamsIntersect(arAdditionalBm);

				//Drill 2
				Drill drillHole2(ptTool - vx * .5 * (dDVisX - dDVisY) - vy * .5 * bmTool.dD(vy), ptTool - vx * .5 * (dDVisX - dDVisY) + vy * .5 * bmTool.dD(vy), .5 * dDVisY);
				drillHole2.excludeMachineForCNC(_kAnyMachine);
				bmTool.addTool(drillHole2);
//				n = drillHole2.addMeToGenBeamsIntersect(arAdditionalBm);

			}
			else{ //Square
				BeamCut bmCut(ptTool, vx, vy, vz, dDVisX, bmTool.dD(vy), dDVisY);
				bmCut.excludeMachineForCNC(_kAnyMachine);
				bmTool.addTool(bmCut);
//				int n = bmCut.addMeToGenBeamsIntersect(arAdditionalBm);

			}
		}
//	Drill drBm(pt, vxDrill, dBmH, dDiameter[nHole]*.5);
//	drBm.excludeMachineForCNC(_kAnyMachine);
//	bmToDrill .addTool(drBm,1);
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

assignToElementGroup(el, TRUE, 0, 'T');


}







#End
#BeginThumbnail












#End
