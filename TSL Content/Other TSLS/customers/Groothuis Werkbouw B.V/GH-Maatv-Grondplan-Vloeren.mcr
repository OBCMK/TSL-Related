#Version 7
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2006 by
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
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 060925 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 060927 (v1.1)
* Change: Solve problem with element edges
*
* Revised: Anno Sportel 060928 (v1.2)
* Change: Add opening dimensions
*
* Revised: Anno Sportel 060928 (v1.3)
* Change: Draw beams with code RB (RingBalk)
*
*/

double dEps = U(.1,"mm");

PropString sDimStyle(0, _DimStyles, T("Dimstyle"));

PropDouble dOffset(0, U(100), T("Offset"));

if( _bOnInsert ){
	_Viewport.append(getViewport("Selecteer een viewport."));
	
	return;
}

if( _Viewport.length() == 0 ){eraseInstance(); return;}

Viewport vp = _Viewport[0];

if( !vp.element().bIsValid() )return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();

Display dp(-1);
dp.dimStyle(sDimStyle, ps2ms.scale());
Display dpBeam(32);


Element elInVp = vp.element();
Point3d ptOrigin = elInVp.ptOrg();

//set vectors
Vector3d vx = _XW;
Vector3d vy = _YW;
Vector3d vz = _ZW;

Group grpEl = elInVp.elementGroup();
Group grpFloor = grpEl.namePart(0) + "\\" + grpEl.namePart(1);

Entity arEnt[] = grpFloor.collectEntities(TRUE, Element(), _kAllSpaces);

Entity arEntRB[] = grpFloor.collectEntities(TRUE, Beam(), _kAllSpaces);
for( int i=0;i<arEntRB.length();i++ ){
	Beam bm = (Beam)arEntRB[i];
	
	if( !bm.bIsValid() )continue;
	
	if( bm.beamCode() != "RB" )continue;
	
	Body bdBmRB = bm.realBody();
	bdBmRB.transformBy(ms2ps);
	dpBeam.draw(bdBmRB);
}

Element arElLeft[0];
Element arElFront[0];
Element arElRight[0];
Element arElTop[0];

double dMinX;
double dMaxX;
int bMinMaxXSet = FALSE;
double dMinY;
double dMaxY;
int bMinMaxYSet = FALSE;

Point3d arPtLeft[0];
Point3d arPtFront[0];
Point3d arPtRight[0];
Point3d arPtTop[0];

for( int i=0;i<arEnt.length();i++ ){
	Entity ent = arEnt[i];
	ElementRoof el = (ElementRoof)ent;
	
	if( !el.bIsValid() )continue;
	
	Beam arBm[] = el.beam();
	
	double dBmMinX;
	double dBmMaxX;
	int bBmMinMaxXSet = FALSE;
	double dBmMinY;
	double dBmMaxY;
	int bBmMinMaxYSet = FALSE;
	for( int j=0;j<arBm.length();j++ ){
		Beam bm = arBm[j];
		Point3d arPtBm[] = bm.envelopeBody().allVertices();
		for( int k=0;k<arPtBm.length();k++ ){
			Point3d ptBm = arPtBm[k];
			
			double dDist = el.vecX().dotProduct(ptBm - el.ptOrg());
			if( !bBmMinMaxXSet ){
				bBmMinMaxXSet = TRUE;
				dBmMinX = dDist;
				dBmMaxX = dDist;
			}
			else{
				if( (dBmMinX - dDist) > dEps ){
					dBmMinX = dDist;
				}
				if( (dDist - dBmMaxX) > dEps ){
					dBmMaxX = dDist;
				}
			}
			
			dDist = el.vecY().dotProduct(ptBm - el.ptOrg());
			if( !bBmMinMaxYSet ){
				bBmMinMaxYSet = TRUE;
				dBmMinY = dDist;
				dBmMaxY = dDist;
			}
			else{
				if( (dBmMinY - dDist) > dEps ){
					dBmMinY = dDist;
				}
				if( (dDist - dBmMaxY) > dEps ){
					dBmMaxY = dDist;
				}
			}
		}
	}
	
	Point3d ptLeft = el.ptOrg() + el.vecX() * dBmMinX;
	Point3d ptRight = el.ptOrg() + el.vecX() * dBmMaxX;
	Point3d ptBottom = el.ptOrg() + el.vecY() * dBmMinY;
	Point3d ptTop = el.ptOrg() + el.vecY() * dBmMaxY;

	arPtFront.append(ptLeft);
	arPtFront.append(ptRight);
	arPtTop.append(ptLeft);
	arPtTop.append(ptRight);
	arPtRight.append(ptTop);
	arPtRight.append(ptBottom);
	arPtLeft.append(ptTop);
	arPtLeft.append(ptBottom);
		
	PLine plEl = el.plEnvelope();
	Point3d arPtEl[] = plEl.vertexPoints(TRUE);
	PLine plElPS = plEl;
	plElPS.transformBy(ms2ps);
	plElPS.vis(3);
	
	for( int j=0;j<arPtEl.length();j++ ){
		Point3d pt = arPtEl[j];
		
		double dDistX = vx.dotProduct(pt - ptOrigin);
		if( !bMinMaxXSet ){
			bMinMaxXSet = TRUE;
			dMinX = dDistX;
			dMaxX = dDistX;
		}
		else{
			if( (dMinX - dDistX)>dEps ){
				dMinX = dDistX;
			}
			if( (dDistX - dMaxX) > dEps ){
				dMaxX = dDistX;
			}
		}
				
		double dDistY = vy.dotProduct(pt - ptOrigin);
		if( !bMinMaxYSet ){
			bMinMaxYSet = TRUE;
			dMinY = dDistY;
			dMaxY = dDistY;
		}
		else{
			if( (dMinY - dDistY)>dEps ){
				dMinY = dDistY;
			}
			if( (dDistY - dMaxY) > dEps ){
				dMaxY = dDistY;
			}
		}
	}
	
	Point3d arPtOp[0];
	PlaneProfile ppEl = el.profNetto(0);
	PLine arPlEl[] = ppEl.allRings();
	int arBRingIsOpening[] = ppEl.ringIsOpening();
	for( int j=0;j<arPlEl.length();j++ ){
		PLine plEl = arPlEl[j];
		if( !arBRingIsOpening[j] )continue;
		
		arPtOp.append(plEl.vertexPoints(TRUE));
	}
	
	if( arPtOp.length() > 0 ){
		Line lnElY(el.ptOrg(), el.vecY());
		Point3d arPtOpLeft[] = lnElY.orderPoints(arPtOp);
		Line lnElX(el.ptOrg(), el.vecX());
		Point3d arPtOpTop[] = lnElX.orderPoints(arPtOp);
		
		//Left
		arPtOpLeft.append(ptTop);
		DimLine dimLineOpLeft(arPtOpTop[0] - el.vecX() * dOffset, el.vecY(), -el.vecX());
		Dim dimOpLeft(dimLineOpLeft, arPtOpLeft, "<>", "<>", _kDimDelta, _kDimNone);
		dimOpLeft.transformBy(ms2ps);
		dp.draw(dimOpLeft);
		
		//Top
		arPtOpTop.append(ptLeft);
		DimLine dimLineOpTop(el.ptOrg() + el.vecX() * dBmMinX + el.vecY() * (dBmMaxY + dOffset), el.vecX(), el.vecY());
		Dim dimOpTop(dimLineOpTop, arPtOpTop, "<>", "<>", _kDimDelta, _kDimNone);
		dimOpTop.transformBy(ms2ps);
		dp.draw(dimOpTop);
	}
}

Point3d ptTL = ptOrigin + vx * dMinX + vy * dMaxY;
Point3d ptBL = ptOrigin + vx * dMinX + vy * dMinY;
Point3d ptBR = ptOrigin + vx * dMaxX + vy * dMinY;
Point3d ptTR = ptOrigin + vx * dMaxX + vy * dMaxY;

Line lnX(ptBL, _XW);
Line lnY(ptBL, _YW);

//Front
arPtTop.append(ptTL);
arPtTop.append(ptTR);

arPtTop = lnX.orderPoints(arPtTop);

DimLine dimLineTopEl(ptTL + _YW * 2 * dOffset, _XW, _YW);
Dim dimTopEl(dimLineTopEl, arPtTop, "<>", "<>", _kDimDelta, _kDimNone);
dimTopEl.transformBy(ms2ps);
dp.draw(dimTopEl);

DimLine dimLineTop(ptTL + _YW * 3 * dOffset, _XW, _YW);
Dim dimTop(dimLineTop, ptTL, ptTR, "<>");
dimTop.transformBy(ms2ps);
dp.draw(dimTop);


//Left
arPtLeft.append(ptBL);
arPtLeft.append(ptTL);

arPtLeft = lnY.orderPoints(arPtLeft);

DimLine dimLineLeftEl(ptBL - _XW * dOffset, _YW, -_XW);
Dim dimLeftEl(dimLineLeftEl, arPtLeft, "<>", "<>", _kDimDelta, _kDimNone);
dimLeftEl.transformBy(ms2ps);
dp.draw(dimLeftEl);

DimLine dimLineLeft(ptBL - _XW * 2 * dOffset, _YW, -_XW);
Dim dimLeft(dimLineLeft, ptBL, ptTL, "<>");
dimLeft.transformBy(ms2ps);
dp.draw(dimLeft);



#End
#BeginThumbnail


#End
