#Version 8
#BeginDescription
Deze tsl plaatst een aantal extra regels in een wand

		--------------------------------------------------------------------------------
			Version: 	1.2
			Date: 	01.02.2007
			Author: 	as@hsb-cad.com
		--------------------------------------------------------------------------------




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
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
* date: 17.12.2007 
* version 1.0: First version
* date: 21.01.2008 
* version 1.1: 	Add _bOnInserted || _bOnElementConstructed
*				Add dimensioning
* date: 01.02.2008 
* version 1.2: Declare the alignment after the dialog is shown
*
*/

double dEps(0.1,"mm");

PropDouble dLengthMill(0, U(170), T("Length of milling"));

PropDouble dDepthMill(1, U(10), T("Depth of milling"));

PropDouble dBmW(2, U(38),T("Beam width"));

PropInt nNrOfStuds(0, 4, T("Nr of beams"));

String arSAlignment[] = {"L", "C", "R"};
double arDAlignment[] = {0, .5, 1};
PropString sAlignment(0, arSAlignment, T("Alignment"),1);

PropString sDimStyle(1, _DimStyles, T("Dimstyle"));

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	_Element.append(getElement(T("Select an element")));
	_Pt0 = getPoint(T("Select insertpoint"));
	showDialogOnce("|_Default|");
}

double dAlignment = arDAlignment[arSAlignment.find(sAlignment,1)];

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Element el = _Element[0];
if( _bOnElementConstructed || _bOnInsert ){
	double dBmH = el.dBeamWidth();
	Beam arBm[] = el.beam();

	LineSeg lnSegEl = el.segmentMinMax();
	Line lnX(lnSegEl.ptMid() + el.vecZ() * el.vecZ().dotProduct((el.ptOrg() - el.vecZ() * .5 * dBmH) - lnSegEl.ptMid()), el.vecX());
	_Pt0 = lnX.closestPointTo(_Pt0);
	Point3d ptFirstBm = _Pt0 - el.vecX() * dAlignment * nNrOfStuds * dBmW;
	//Create <nNrOfStuds> beams at this position
	String sModule = "";
	for( int j=0;j<nNrOfStuds;j++ ){
		Point3d ptBm = ptFirstBm + el.vecX() * j * dBmW;
			
		//find bmTop and bmBottom
		Beam bmTop;
		Beam bmBottom;
		double dTop;
		double dBottom;
		int bTopSet = FALSE;
		int bBottomSet = FALSE;
		Line lnBm(ptBm, el.vecY());
		for( int k=0;k<arBm.length();k++ ){
			Beam bm = arBm[k];
			
			Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
			Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();
			
			if( bm.vecX().isParallelTo(el.vecY()) )continue;
			Point3d ptIntersect = lnBm.intersect(Plane(bm.ptCen(), bm.vecX().crossProduct(el.vecZ())),0);
			
			if( (bm.vecX().dotProduct(ptIntersect - ptMin) * bm.vecX().dotProduct(ptIntersect - ptMax)) < 0 ){
				double dDist = el.vecY().dotProduct(ptIntersect - _Pt0);
				if( dDist < 0 ){
					if( !bBottomSet ){
						bBottomSet = TRUE;
						bmBottom = bm;
						dBottom = dDist;
					}
					else{
						if( (dDist - dBottom) > dEps ){
							dBottom = dDist;
							bmBottom = bm;
						}
					}
				}
				else{
					if( !bTopSet ){
						bTopSet = TRUE;
						bmTop = bm;
						dTop = dDist;
					}
					else{
						if( (dTop - dDist) > dEps ){
							dTop = dDist;
							bmTop = bm;
						}
					}
				}
			}				
		}
		
		Beam bmNew;
		bmNew.dbCreate(ptBm, el.vecY(), -el.vecX(), el.vecZ(), U(100), dBmW, dBmH, 1, -1, 0);	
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

//Milling
Point3d ptMill = _Pt0 - el.vecX() * dAlignment * dLengthMill;
Point3d arPtEl[] = el.plEnvelope().intersectPoints(Plane(ptMill, el.vecX()));
Line lnZ(ptMill, _ZW);
arPtEl = lnZ.orderPoints(arPtEl);
if( arPtEl.length() > 1 ){
	GenBeam arGBm[] = el.genBeam();
	ptMill = arPtEl[arPtEl.length() - 1] - _ZW * dDepthMill;
	BeamCut bmCutMill(ptMill, el.vecX(), el.vecY(), el.vecZ(), dLengthMill, 2 * dDepthMill, U(300), 1, 1, 0);
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
		gBm.addToolStatic(bmCutMill);
	}
}
	
//Dimensioning
Display dp(-1);
dp.dimStyle(sDimStyle);

Point3d arPtDimH[] = {ptMill, ptMill + el.vecX() * dLengthMill};
Point3d arPtDimV[] = {ptMill, ptMill + el.vecY() * dDepthMill};

DimLine dimLineH(ptMill + el.vecY() * 1.5 * dDepthMill, el.vecX(), el.vecY());
Dim dimH(dimLineH, arPtDimH, "<>", "<>", _kDimPar, _kDimNone);
dp.draw(dimH);

DimLine dimLineV(ptMill - el.vecX() * .5 * dDepthMill, el.vecY(), -el.vecX());
Dim dimV(dimLineV, arPtDimV, "<>", "<>", _kDimPar, _kDimNone);
dp.draw(dimV);




#End
#BeginThumbnail





#End
