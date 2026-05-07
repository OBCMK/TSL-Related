#Version 7
#BeginDescription
Deze tsl plaatst 4 extra regels in een wand ter plekke van de ringbalk

		--------------------------------------------------------------------------------
			Version: 	1.2
			Date: 	12.10.2007
			Author: 	as@hsb-cad.com
		--------------------------------------------------------------------------------


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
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
* date: 21.06.2007 
* version 1.0: First version
* date: 23.08.2007
* version 1.1: Change beamtype into Stud
* date: 12.10.2007
* version 1.2: End insert loop after one cycle
*
*/

double dEps(0.1,"mm");

double dBmW = U(38);
double dBmH = U(89);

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
	
	PrEntity ssEl(T("Selecteer de betrokken wand elementen"), ElementWallSF());
	if( ssEl.go() ){
		_Element.append(ssEl.elementSet());
	}
	
	return;
}

if( _Beam.length() == 0 || _Element.length() == 0 ){
	eraseInstance();
	return;
}

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	
	Beam arBm[] = el.beam();
	
	PLine plEl = el.plEnvelope();
	
	Point3d arPtPointLoad[0];
	for( int b=0;b<_Beam.length();b++ ){
		Beam bm = _Beam[b];
		Plane pn(bm.ptCen(), _ZW.crossProduct(bm.vecX()));
		
		arPtPointLoad.append(plEl.intersectPoints(pn));
	}
	
	Line lnX(el.ptOrg(), el.vecX());
	arPtPointLoad = lnX.projectPoints(arPtPointLoad);
	arPtPointLoad = lnX.orderPoints(arPtPointLoad, U(1));
	for( int i=0;i<arPtPointLoad.length();i++ ){
		Point3d pt = arPtPointLoad[i];
		Point3d ptFirstBm = pt - el.vecX() * 1.5 * dBmW;
		//Create 4 beams at this position
		String sModule = "";
		for( int j=0;j<4;j++ ){
			Point3d ptBm = ptFirstBm + el.vecX() * j * dBmW;
			
			//find bmTop and bmBottom
			Beam bmTop;
			Beam bmBottom;
			double dTop;
			double dBottom;
			int bTopBottomSet = FALSE;
			Line lnBm(ptBm, el.vecY());
			for( int k=0;k<arBm.length();k++ ){
				Beam bm = arBm[k];
				
				Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
				Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();
				
				if( bm.vecX().isParallelTo(el.vecY()) )continue;
				Point3d ptIntersect = lnBm.intersect(Plane(bm.ptCen(), bm.vecX().crossProduct(el.vecZ())),0);
				
				if( (bm.vecX().dotProduct(ptIntersect - ptMin) * bm.vecX().dotProduct(ptIntersect - ptMax)) < 0 ){
					double dDist = el.vecY().dotProduct(ptIntersect - el.ptOrg());
					if( !bTopBottomSet ){
						bTopBottomSet = TRUE;
						bmTop = bm;
						bmBottom = bm;
						dTop = dDist;
						dBottom = dDist;
					}
					else{
						if( (dDist - dTop) > dEps ){
							dTop = dDist;
							bmTop = bm;
						}
						if( (dBottom - dDist) > dEps ){
							dBottom = dDist;
							bmBottom = bm;
						}
					}
				}				
			}
			
			Beam bmNew;
			bmNew.dbCreate(ptBm, el.vecY(), -el.vecX(), el.vecZ(), U(100), dBmW, dBmH, 1, 0, -1);	
			if( j==0 )sModule = bmNew.handle();
			bmNew.stretchDynamicTo(bmTop);
			bmNew.stretchDynamicTo(bmBottom);
			bmNew.setColor(2);
			bmNew.setBeamCode("PL");
			bmNew.setType(_kStud);
			bmNew.setModule(sModule);
			bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		}
	}
}
eraseInstance();






#End
#BeginThumbnail



#End
