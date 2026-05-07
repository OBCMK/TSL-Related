#Version 7
#BeginDescription
Deze tsl plaatst markeringen op het element

		--------------------------------------------------------------------------------
			Version: 	1.5
			Date: 	14.04.2009
			Author: 	as@hsb-cad.com
		--------------------------------------------------------------------------------










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 5
#KeyWords Connected elements, 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
*  hsbSOFT N.V.
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel
* date: 17.07.2007 
* version 1.0: First version
* date: 23.08.2007
* version 1.1: Disable draw function on diagonal line, markingboundaries added. el.plEnvelope is boundary
* version 1.2: Change: Make this tsl a slave. Assign this tsl to layer E0 of the element
* date: 12.10.2007
* version 1.3: Only mark ringbeams on a wall if they are on top of this wall
* date: 19.10.2007
* version 1.4: Add makers on for 'hartlijnen' on 'topgevels'
* date: 14.04.2009
* version 1.5: Height 'MeterMark' as a property
*				Remove double instances
*
*/

String arSCodeOuterWalls[] = {
	"E",
	"T",
	"D"
};

double dEps(0.1,"mm");

int nToolIndex;

PropDouble dHeightMeterMark(0, U(1000), T("|Hoogte meterpeil|"));

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	PrEntity ssBm(T("Selecteer de ringbalken"), Beam());
	if( ssBm.go() ){
		Beam arSelectedBm[] = ssBm.beamSet();
		for( int i=0;i<arSelectedBm.length();i++ ){
			Beam bm = arSelectedBm[i];
			if( bm.beamCode() == "RB" ){
				_Beam.append(bm);
			}
		}
	}
	
	_Element.append(getElement(T("Selecteer een wand element")));
	
	return;
}

if( _Beam.length() == 0 || _Element.length() == 0 ){
	eraseInstance();
	return;
}

Element el = _Element[0];
ElementWallSF elSF = (ElementWallSF)el;
if( !elSF.bIsValid() )return;

//Check if the tsl is already applied: Remove old ones
TslInst arTsl[] = el.tslInst();
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	//Scriptname must be the same and handle must be different
	if( tsl.scriptName() == _ThisInst.scriptName() && tsl.handle() != _ThisInst.handle() )
		tsl.dbErase();
}

//CoordSys
CoordSys csSF = elSF.coordSys();
Vector3d vx = csSF .vecX();
Vector3d vy = csSF .vecY();
Vector3d vz = csSF .vecZ();
_Pt0 = csSF .ptOrg();

//Line to order points in element x direction
Line lnX(_Pt0, vx);

//Draw diagonal
Display dp(-1);  	
LineSeg lnSegSF = elSF.segmentMinMax(); // get diagonal of multi element  	
//	dp.draw(lnSegSF);
	
//perimeter of wall
Body bdElSF(elSF.plEnvelope(), vz * U(500),0);
	
//Points to drill (ideal situation)
Point3d ptStartSF = lnSegSF.ptStart();
Point3d ptMidSF = lnSegSF.ptMid();
Point3d ptEndSF = lnSegSF.ptEnd();

//Outline this wall
PLine plElSF = elSF.plOutlineWall();
Point3d arPtPl[] = plElSF.vertexPoints(TRUE);

//---------------------------------------------------------
//                       MeterMark
//---------------------------------------------------------
Line lnMeterMark(ptStartSF + vy * dHeightMeterMark, vx);
Point3d arPtMeterMark[] = bdElSF.intersectPoints(lnMeterMark);
if( arPtMeterMark.length() < 2 )return;

//	PLine plMeterMark(ptStartSF + vy * U(1000), ptStartSF + vx * vx.dotProduct(ptEndSF - ptStartSF) + vy * U(1000));
PLine plMeterMark(arPtMeterMark[0], arPtMeterMark[arPtMeterMark.length() - 1]);

int bFrontIsValid = FALSE;
int nZoneFront;
int bBackIsValid = FALSE;
int nZoneBack;
for( int i=0;i<6;i++ ){
	if( elSF.zone(i).dH() > 0 ){
		bFrontIsValid = TRUE;
		nZoneFront = i;
	}
	
	if( elSF.zone(-i).dH() > 0 ){
		bBackIsValid = TRUE;
		nZoneBack = -i;
	}
}
int arNValidZones[0];
if( bFrontIsValid ){
	arNValidZones.append(nZoneFront);
}
if( bBackIsValid ){
	arNValidZones.append(nZoneBack);
}
	
for( int i=0;i<arNValidZones.length();i++ ){
	int nZone = arNValidZones[i];
	ElemMarker elMeterMark( nZone, plMeterMark, nToolIndex );
	elSF.addTool(elMeterMark);
}
	
//---------------------------------------------------------
//                   Intersecting walls
//---------------------------------------------------------
Element arElConnected[] = elSF.getConnectedElements();

for( int i=0;i<arElConnected.length();i++ ){
	Element elConnected = arElConnected[i];
		
	ElementWallSF elSFConnected = (ElementWallSF)elConnected;
	if( !elSFConnected.bIsValid() )continue;
	
	//CoordSys
	CoordSys csSFConnected = elSFConnected.coordSys();
	Vector3d vxConnected = csSFConnected.vecX();
	Vector3d vyConnected = csSFConnected.vecY();
	Vector3d vzConnected = csSFConnected.vecZ();
		
	//Draw diagonal
//	Display dpConnected(3);  	
	LineSeg lnSegSFConnected = elSFConnected.segmentMinMax(); // get diagonal of multi element  	
//	dpConnected.draw(lnSegSFConnected);

	//Points to drill (ideal situation)
	Point3d ptStartSFConnected = lnSegSFConnected.ptStart();
	Point3d ptMidSFConnected = lnSegSFConnected.ptMid();
	Point3d ptEndSFConnected = lnSegSFConnected.ptEnd();
	//Intersection point
	Line lnElSFConnected(elSFConnected.ptOrg() - vzConnected * .5 * elSFConnected.zone(0).dH(), vxConnected);
	Point3d ptIntersect;
	if( !vz.isParallelTo(vzConnected) ){
		ptIntersect = lnElSFConnected.intersect(Plane(elSF.ptOrg() - vz * .5 * elSF.zone(0).dH(), vz),0);
	}
	else{
		ptIntersect = elSF.ptOrg() - vz * .5 * elSF.zone(0).dH();
		if( vx.dotProduct(ptStartSFConnected - ptStartSF) > 0 ){
			ptIntersect = elSFConnected.ptOrg() - vzConnected * .5 * elSFConnected.zone(0).dH();
		}
	}
	
	//Outline other wall
	PLine plElSFConnected = elSFConnected.plOutlineWall();
	Point3d arPtPlConnected[] = plElSFConnected.vertexPoints(TRUE);
	
	int nNrOfPointsOnOutlineThisWall = 0;
	Point3d arPtOnOutlineThisWall[0];
	for( int j=0;j<arPtPlConnected.length();j++ ){
		Point3d pt = arPtPlConnected[j];
		pt.vis();
		Point3d ptOnPLine = plElSF.closestPointTo(pt);
		if( Vector3d(pt - ptOnPLine).length() < U(0.1) ){ //plElSF.isOn(pt) ){
			arPtOnOutlineThisWall.append(pt);
			nNrOfPointsOnOutlineThisWall++;
		}
	}
	int nNrOfPointsOnOutlineOtherWall = 0;
	Point3d arPtOnOutlineOtherWall[0];
	for( int j=0;j<arPtPl.length();j++ ){
		Point3d pt = arPtPl[j];
		pt.vis();
		Point3d ptOnPLine = plElSFConnected.closestPointTo(pt);
		if( Vector3d(pt - ptOnPLine).length() < U(0.1) ){ //plElSFConnected.isOn(pt) ){
			arPtOnOutlineOtherWall.append(pt);
			nNrOfPointsOnOutlineOtherWall++;
		}
	}

	if( nNrOfPointsOnOutlineOtherWall == 0 && nNrOfPointsOnOutlineThisWall == 0 ){
		continue;
	}
		
	if( nNrOfPointsOnOutlineThisWall == 2 && nNrOfPointsOnOutlineOtherWall < 2){//Valid-Connection (T or Corner)
		int nZone = nZoneFront;
		int nZoneOpposite = nZoneBack;
		Point3d ptMarkOpposite;
		for( int j=0;j<arPtOnOutlineThisWall.length();j++ ){
			Point3d ptMark = arPtOnOutlineThisWall[j];
			ptMarkOpposite += ptMark;
			int bIsValidPtMark = TRUE;
			for( int k=0;k<arPtOnOutlineOtherWall.length();k++ ){
				Point3d ptNoMark = arPtOnOutlineOtherWall[k];
				if( Vector3d(ptMark - ptNoMark).length() < U(1) ){
					bIsValidPtMark = FALSE;
					break;
				}
			}
			if( !bIsValidPtMark )continue;
			
			Line lnMark(ptMark, vy);
			Point3d arPtMark[] = bdElSF.intersectPoints(lnMark);
			if( arPtMark.length() < 2 )continue;
		
//			PLine plMark(ptMark + vy * vy.dotProduct(ptStartSF - ptMark), ptMark + vy * vy.dotProduct(ptEndSF - ptMark));
			PLine plMark(arPtMark[0], arPtMark[arPtMark.length() - 1]);
			if( vz.dotProduct(elSF.ptOrg() - ptMark) > dEps ){
				nZone = nZoneBack;
				nZoneOpposite = nZoneFront;
			}
			ElemMarker elMark(nZone, plMark, nToolIndex);
			elSF.addTool(elMark);
		}
		ptMarkOpposite = ptMarkOpposite/2;
		
		Line lnMarkOpposite(ptMarkOpposite, vy);
		Point3d arPtMarkOpposite[] = bdElSF.intersectPoints(lnMarkOpposite);
		if( arPtMarkOpposite.length() < 2 )continue;
		
//		PLine plMarkOpposite(ptMarkOpposite + vy * vy.dotProduct(ptStartSF - ptMarkOpposite), ptMarkOpposite + vy * vy.dotProduct(ptEndSF - ptMarkOpposite));
		PLine plMarkOpposite(arPtMarkOpposite[0], arPtMarkOpposite[arPtMarkOpposite.length() - 1]);
		ElemMarker elMarkOpposite(nZoneOpposite, plMarkOpposite, nToolIndex);
		elSF.addTool(elMarkOpposite);
	}
}

//---------------------------------------------------------
//                            Ring beam
//---------------------------------------------------------
PLine plEl = el.plEnvelope();
Point3d arPtRingBeam[0];
for( int b=0;b<_Beam.length();b++ ){
	Beam bm = _Beam[b];
	Vector3d vyRB = _ZW.crossProduct(bm.vecX());
	Plane pnL(bm.ptCen() - vyRB * .5 * bm.dD(vyRB), _ZW.crossProduct(bm.vecX()));
	Plane pnR(bm.ptCen() + vyRB * .5 * bm.dD(vyRB), _ZW.crossProduct(bm.vecX()));

	Point3d ptBmMin = bm.ptCenSolid() - bm.vecX() * .5 * bm.solidLength();
	Point3d ptBmMax = bm.ptCenSolid() + bm.vecX() * .5 * bm.solidLength();
	
	ptBmMin.vis(1);
	ptBmMax.vis(2);
	
	Point3d ptArL[] = plEl.intersectPoints(pnL);
	Point3d ptArR[] = plEl.intersectPoints(pnR);

	//Check if ptL is between ptBmMin and ptBmMax. 
	//Only add points for marking if ptL is between ptBmMin and ptBmMax
	Point3d ptL;
	if( ptArL.length() > 0 ){
		ptL = ptArL[0];
		ptL.vis(3);

		if( (vz.dotProduct(ptL - ptBmMin) * vz.dotProduct(ptL - ptBmMax)) < 0 ){
			arPtRingBeam.append(ptArL);
			arPtRingBeam.append(ptArR);
		}
	}
}
arPtRingBeam = lnX.projectPoints(arPtRingBeam);
arPtRingBeam = lnX.orderPoints(arPtRingBeam);
for( int i=0;i<arPtRingBeam.length();i++ ){
	Point3d pt = arPtRingBeam[i];
	pt+=vy*vy.dotProduct(ptEndSF - pt);
	PLine plMarkRingBeam(pt, pt - vy*U(300));
	
	for( int i=0;i<arNValidZones.length();i++ ){
		int nZone = arNValidZones[i];
		ElemMarker elMarkRingBeam( nZone, plMarkRingBeam, nToolIndex );
		elSF.addTool(elMarkRingBeam);
	}
	pt+=vy*vy.dotProduct(ptStartSF - pt);
	plMarkRingBeam = PLine(pt, pt + vy*U(300));
	
	for( int i=0;i<arNValidZones.length();i++ ){
		int nZone = arNValidZones[i];
		ElemMarker elMarkRingBeam( nZone, plMarkRingBeam, nToolIndex );
		elSF.addTool(elMarkRingBeam);
	}
}

//---------------------------------------------------------
//                            Hartlijn
//---------------------------------------------------------
if( arSCodeOuterWalls.find(el.code()) != -1 ){
	//Place mark
	Entity arEntTslInst[] = Group().collectEntities( TRUE, TslInst(), _kModelSpace );
	for( int i=0;i<arEntTslInst.length();i++ ){
		TslInst tsl = (TslInst)arEntTslInst[i];
		if( !tsl.bIsValid() )continue;
		
		Vector3d vxLine;
		Point3d ptLine;
		if( tsl.scriptName() == "GH-Hartlijnen" ){
			Map mapTsl = tsl.map();
			if( mapTsl.hasPoint3d("ptStartLine") && mapTsl.hasPoint3d("ptEndLine")){
				Point3d ptStartLine = mapTsl.getPoint3d("ptStartLine");
				Point3d ptEndLine = mapTsl.getPoint3d("ptEndLine");
				
				ptLine = ptStartLine;
				vxLine = (ptEndLine - ptStartLine);
				vxLine.normalize();
				vxLine.vis(ptLine,3);
			}
			else{
				continue;
			}
		}
		else{
			continue;
		}
		
		if( vxLine.isPerpendicularTo(vz) )continue;
		Line lnLine(ptLine, vxLine);
		Point3d ptMark = lnLine.intersect(Plane(ptMidSF, vz), 0);
		
		if( (vx.dotProduct(ptStartSF - ptMark) * vx.dotProduct(ptEndSF - ptMark)) < 0 ){
			//valid position
			Line lnMark(ptMark, vy);
			Point3d arPtMark[] = bdElSF.intersectPoints(lnMark);
			if( arPtMark.length() < 2 )continue;
		
			PLine plMark(arPtMark[0], arPtMark[arPtMark.length() - 1]);

			ElemMarker elMark(nZoneFront, plMark, nToolIndex);
			elSF.addTool(elMark);
		}
	}
} 

assignToElementGroup(el, TRUE, 0, 'E');




#End
#BeginThumbnail










#End
