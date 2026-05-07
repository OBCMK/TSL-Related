#Version 8
#BeginDescription
Last modified: as@hsb-cad.com
03.03.2008: v1.5




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 5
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
* date: 05.07.2007
* version 1.0: Initial version
* date: 06.09.2007
* version 1.1: Tool positions changed
* date: 01.10.2007
* version 1.2: Position first drill as a property
*				Solve issue with second drill
* date: 29.10.2007
* version 1.3: add check: if( j<-1)j=-1;
* date: 01.11.2007
* version 1.4: Implement tooling for roof elements;
* date: 03.03.2008
* version 1.5: Fix drill locations;
*
*/

PropDouble dFirstDrill(0, U(550), T("Positie eerste boorgat"));
PropDouble dCenterSpacing(1, U(1050),T("H.o.h. afstand"));
PropDouble dDiameter(2, U(22),T("Diameter"));

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	PrEntity ssE(T("Selecteer een of meerdere elementen"), Element());
	
	if( ssE.go() ){
		Entity arEnt[] = ssE.set();
		for( int i=0;i<arEnt.length();i++ ){
			Entity ent = arEnt[i];
			Element el = (Element)ent;
			
			if( el.bIsValid() ){
				_Element.append(el);
			}
		}
	}
	showDialog();
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

int arNBmTypeToDrill[] = {
	_kSFTopPlate,
	_kTopPlate,
	_kSFBottomPlate
};

String arSBmCodeToDrill[] = {
	"SP"
};

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
//	ElementMulti elMW = (ElementMulti)el;
//	if( !elMW.bIsValid() ){
//		continue;
//	}

	//Find out what type it is: Roof? Floor? or Wall?
	int bIsRoofElement = FALSE;
	int bIsWallElement = FALSE;
	int bIsFloorElement = FALSE;
	if( el.bIsKindOf(ElementRoof()) ){
		if( abs(el.vecZ().dotProduct(_ZW)) < 1 ){
			bIsRoofElement = TRUE;
		}
		else{
			bIsFloorElement = TRUE;
		}
	}
	else{
		bIsWallElement = TRUE;
	}
	
	//CoordSys
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	_Pt0 = csEl.ptOrg();
	
	if( bIsRoofElement ){
		vx = -csEl.vecY();
		vy = csEl.vecX();
	}
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);
	
	//mid zone 0
	Point3d ptMidZn0 = el.ptOrg() - vz * .5 * el.zone(0).dH();
	double d = .5 * el.zone(0).dH();

	//Draw diagonal
	Display dp(-1);  	
	LineSeg lnSeg = el.segmentMinMax(); // get diagonal of multi element  	
	dp.draw(lnSeg);
	
	//Points to drill (ideal situation)
	Point3d ptStart = lnSeg.ptStart();
	Point3d ptMid = lnSeg.ptMid();
	Point3d ptEnd = lnSeg.ptEnd();
	if( bIsRoofElement ){
		Point3d ptTmp = ptStart;
		ptStart = ptStart + vx * vx.dotProduct(ptEnd - ptStart);
		ptEnd = ptEnd + vx * vx.dotProduct(ptTmp - ptEnd);
	}
	ptStart.vis(1);
	ptMid.vis(2);
	ptEnd.vis(3);
	
	double dTop = vy.dotProduct(ptEnd - ptMid);
	double dBottom = vy.dotProduct(ptMid - ptStart);
	
	Point3d arPtDrill[] = {ptStart + vx * dFirstDrill};
	int nIndex = 1;
	while( vx.dotProduct((ptStart + vx * (dFirstDrill + nIndex * dCenterSpacing)) - ptEnd) < 0 ){
		arPtDrill.append(ptStart + vx * (dFirstDrill + nIndex * dCenterSpacing));
		nIndex++;
	}
//	Point3d arPtDrill[] = {ptMid};
//	int nIndex = 1;
//	while( vx.dotProduct((ptMid + vx * nIndex * dCenterSpacing) - ptEnd) < 0 ){
//		arPtDrill.append(ptMid + vx * nIndex * dCenterSpacing);
//		arPtDrill.append(ptMid - vx * nIndex * dCenterSpacing);
//		nIndex++;
//	}

	Line lnX(ptMid + vz * vz.dotProduct(ptMidZn0 - ptMid), vx);
	arPtDrill = lnX.projectPoints(arPtDrill);
	arPtDrill = lnX.orderPoints(arPtDrill);
	
	Beam arBm[] = el.beam();
	Beam arBmToDrill[0];
	Beam arBmVert[0];
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		
		if( bIsWallElement ){
			if( arNBmTypeToDrill.find(bm.type()) != -1 ){
				arBmToDrill.append(bm);
			}
		}		
		else if( bIsRoofElement ){
			if( arSBmCodeToDrill.find(bm.beamCode()) != -1 ){
				arBmToDrill.append(bm);
			}
		}
		
		if( bm.vecX().isParallelTo(vy) ){
			arBmVert.append(bm);
		}
	}		
	
	arBmVert = vx.filterBeamsPerpendicularSort(arBmVert);
	for( int i=0;i<arPtDrill.length();i++ ){
		Point3d pt = arPtDrill[i];
		pt.vis(i);
		
//		//Check if ptDrill is a valid position
//		int nNrOfCorrections = 0;
//		for( int j=0;j<arBmVert.length();j++ ){
//			if( nNrOfCorrections == 3 ){
//				break;
//			}
//			Beam bmVert = arBmVert[j];
//			Point3d ptMax = bmVert.ptCenSolid() + vy * .5 * bmVert.solidLength();
//			Point3d ptMin = bmVert.ptCenSolid() - vy * .5 * bmVert.solidLength();
//			
//			if( 	abs(vy.dotProduct(ptMax - ptEnd)) < U(100) || abs(vy.dotProduct(ptMin - ptEnd)) < U(100) ||
//				abs(vy.dotProduct(ptMax - ptStart)) < U(100) || abs(vy.dotProduct(ptMin - ptStart)) < U(100) )
//			{
//				double dDist = vx.dotProduct(pt - bmVert.ptCen());
//				double dAllowedDist = U(60);
//				if( abs(dDist) < dAllowedDist ){
//					if( dDist < 0 ){
//						pt -= vx * (U(60) + dDist);
//						j -= 3;
//						if( j<-1)j=-1;
//					}
//					else{
//						pt += vx * (U(60) - dDist);
//					}
//					nNrOfCorrections++;
//				}
//			}
//		}
		
		Drill drill(pt + vy * dTop, pt - vy * dBottom, .5 * dDiameter);
		int nNrOfBeamsDrilled = drill.addMeToGenBeamsIntersect(arBmToDrill);
	}
}




#End
#BeginThumbnail





#End
