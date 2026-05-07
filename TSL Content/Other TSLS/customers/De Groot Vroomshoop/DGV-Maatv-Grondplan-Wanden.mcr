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
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 070301 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 070307 (v1.1)
* Change: Width of walls are also dimensioned.
*
* Revised: Anno Sportel 110607 (v1.2)
* Change: Correct dimline for single shed.
*
* Revised: Anno Sportel 120607 (v1.3)
* Change: Only use last two digits of element number.
*
*/

double dEps = U(.1,"mm");

PropString sDimStyle(0, _DimStyles, T("Dimstyle"));

PropDouble dOffsetFromShed(0, U(500), T("Afstand tot het element"));
PropDouble dBetweenLines(1, U(300), T("Afstand tussen de maatlijnen"));

if( _bOnInsert ){
	_Viewport.append(getViewport(T("Selecteer een viewport.")));
	
	return;
}

if( _Viewport.length() == 0 ){eraseInstance(); return;}

Viewport vp = _Viewport[0];

if( !vp.element().bIsValid() )return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();

Display dp(-1);
dp.dimStyle(sDimStyle, ps2ms.scale());

Element elInVp = vp.element();
Point3d ptOrigin = elInVp.ptOrg();

//set vectors
Vector3d vx = _XW;
Vector3d vy = _YW;
Vector3d vz = _ZW;

Group grpEl = elInVp.elementGroup();
Group grpFloor = grpEl.namePart(0) + "\\" + grpEl.namePart(1);

Entity arEnt[] = grpFloor.collectEntities(TRUE, ElementWallSF(), _kAllSpaces);

Point3d ptVPCenMS = vp.ptCenPS();ptVPCenMS.transformBy(ps2ms);

Point3d arPtFrontOpening[0];
Point3d arPtFrontShed[0];
Point3d arPtFrontTotal[0];

Point3d arPtBackShed[0];
Point3d arPtBackOpening[0];

Point3d arPtLeftShed[0];
Point3d arPtLeftOpening[0];

Point3d arPtRightShed[0];
Point3d arPtRightOpening[0];

Point3d arPtAllElements[0];

for( int i=0;i<arEnt.length();i++ ){
	Entity ent = arEnt[i];
	ElementWallSF el = (ElementWallSF)ent;
	
	if( !el.bIsValid() )continue;
	
	Opening arOp[] = el.opening();
	Point3d arPtOp[0];
	for( int j=0;j<arOp.length();j++ ){
		Opening op = arOp[j];
		
		arPtOp.append(op.plShape().vertexPoints(TRUE));
	}
	
	int bIsWallOnLefthandSide = FALSE;
	int bIsWallOnRighthandSide = FALSE;
	int bIsWallInBetween = FALSE;
	int bIsWallOnFrontOrBack = FALSE;
	
	String sElementNumber = el.number();
	sElementNumber = sElementNumber.right(2);
	int nElementNumber = sElementNumber.atoi();
	if( arEnt.length() == 4 ){
		if( nElementNumber == 1 || nElementNumber == 3 ){
			bIsWallOnFrontOrBack = TRUE;
		}
		else if( nElementNumber == 2 ){
			bIsWallOnRighthandSide = TRUE;
		}
		else if( nElementNumber == 4 ){
			bIsWallOnLefthandSide = TRUE;
		}	
	}
	else{
		if( nElementNumber == 3 ){
			bIsWallOnLefthandSide = TRUE;
		}
		else if( nElementNumber == (arEnt.length() - (arEnt.length() - 1)/3) ){
			bIsWallOnRighthandSide = TRUE;
		}
		else if( nElementNumber > (1 + arEnt.length() - (arEnt.length() - 1)/3) ){
			bIsWallInBetween = TRUE;
		}
		else{
			bIsWallOnFrontOrBack = TRUE;
		}
	}
	
	PLine plEl = el.plOutlineWall();
	Point3d arPtEl[] = plEl.vertexPoints(TRUE);
	arPtAllElements.append(arPtEl);
	PLine plElPS = plEl;
	plElPS.transformBy(ms2ps);
	plElPS.vis(3);
	
	double dMinX;
	double dMaxX;	
	int bMinMaxXSet = FALSE;
	double dMinY;
	double dMaxY;
	int bMinMaxYSet = FALSE;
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
	
	Point3d ptTL = ptOrigin + vx * dMinX + vy * dMaxY;
	Point3d ptBL = ptOrigin + vx * dMinX + vy * dMinY;
	Point3d ptBR = ptOrigin + vx * dMaxX + vy * dMinY;
	Point3d ptTR = ptOrigin + vx * dMaxX + vy * dMaxY;
	
	if( bIsWallOnLefthandSide ){
		arPtFrontOpening.append(ptBL);
		arPtFrontShed.append(ptBL);
		arPtFrontShed.append(ptBR);
		arPtFrontTotal.append(ptBL);
		
		arPtBackOpening.append(ptTL);
		arPtBackShed.append(ptTL);
		arPtBackShed.append(ptTR);
		
		arPtLeftOpening.append(arPtOp);
	}	
	if( bIsWallInBetween ){
		arPtFrontShed.append(ptBL);
		arPtFrontShed.append(ptBR);
		
		arPtBackShed.append(ptBL);
		arPtBackShed.append(ptBR);
	}
	if( bIsWallOnRighthandSide ){
		arPtFrontOpening.append(ptBR);
		arPtFrontShed.append(ptBL);
		arPtFrontShed.append(ptBR);
		arPtFrontTotal.append(ptBR);
		
		arPtBackOpening.append(ptTL);
		arPtBackShed.append(ptTL);
		arPtBackShed.append(ptTR);
		
		arPtRightOpening.append(arPtOp);
	}
	if( bIsWallOnFrontOrBack ){
		if( vy.dotProduct(ptVPCenMS - el.ptOrg()) > 0 ){
			arPtFrontOpening.append(arPtOp);
			
			arPtLeftShed.append(ptBL);
			arPtRightShed.append(ptBR);
		}
		else{
			arPtBackOpening.append(arPtOp);
			
			arPtLeftShed.append(ptTL);
			arPtRightShed.append(ptTR);
		}
	}
}

Line lnX(ptVPCenMS, vx);
Line lnY(ptVPCenMS, vy);

Point3d arPtAllElementsX[] = lnX.orderPoints(arPtAllElements);
Point3d arPtAllElementsY[] = lnY.orderPoints(arPtAllElements);

if( arPtAllElementsX.length() < 2 || arPtAllElementsY.length() < 2 ){
	reportError(T("Niet genoeg punten gevonden."));
}
Point3d ptElementsLeft = arPtAllElementsX[0];
Point3d ptElementsFront = arPtAllElementsY[0];
Point3d ptElementsRight = arPtAllElementsX[arPtAllElementsX.length() - 1];
Point3d ptElementsTop = arPtAllElementsY[arPtAllElementsY.length() - 1];

Point3d ptTLElements = ptElementsLeft + vy * vy.dotProduct(ptElementsTop - ptElementsLeft);
Point3d ptBLElements = ptElementsLeft + vy * vy.dotProduct(ptElementsFront - ptElementsLeft);
Point3d ptBRElements = ptElementsRight + vy * vy.dotProduct(ptElementsFront - ptElementsRight);
Point3d ptTRElements = ptElementsRight + vy * vy.dotProduct(ptElementsTop - ptElementsRight);

arPtFrontOpening = lnX.projectPoints(arPtFrontOpening);
arPtFrontOpening = lnX.orderPoints(arPtFrontOpening, U(1));
arPtFrontShed = lnX.projectPoints(arPtFrontShed);
arPtFrontShed = lnX.orderPoints(arPtFrontShed, U(1));
arPtFrontTotal = lnX.projectPoints(arPtFrontTotal);
arPtFrontTotal = lnX.orderPoints(arPtFrontTotal, U(1));

arPtBackOpening = lnX.projectPoints(arPtBackOpening);
arPtBackOpening = lnX.orderPoints(arPtBackOpening, U(1));
arPtBackShed = lnX.projectPoints(arPtBackShed);
arPtBackShed = lnX.orderPoints(arPtBackShed, U(1));

arPtLeftOpening = lnY.projectPoints(arPtLeftOpening);
arPtLeftOpening = lnY.orderPoints(arPtLeftOpening, U(1));
arPtLeftShed = lnY.projectPoints(arPtLeftShed);
arPtLeftShed = lnY.orderPoints(arPtLeftShed, U(1));

arPtRightOpening = lnY.projectPoints(arPtRightOpening);
arPtRightOpening = lnY.orderPoints(arPtRightOpening, U(1));
arPtRightShed = lnY.projectPoints(arPtRightShed);
arPtRightShed = lnY.orderPoints(arPtRightShed, U(1));

double dOffsetFront = dOffsetFromShed;
if( arPtFrontOpening.length() > 2 ){
	Line ln(ptBLElements - vy * dOffsetFront, vx);
	arPtFrontOpening = ln.projectPoints(arPtFrontOpening);
	DimLine dimLine(ptBLElements - vy * dOffsetFront, vx, vy);
	Dim dim(dimLine, arPtFrontOpening, "<>", "<>", _kDimDelta);
	dim.transformBy(ms2ps);
	dp.draw(dim);
	dOffsetFront += dBetweenLines;
}

if( arPtFrontShed.length() > 0 ){
	Line ln(ptBLElements - vy * dOffsetFront, vx);
	arPtFrontShed = ln.projectPoints(arPtFrontShed);
	DimLine dimLine(ptBLElements - vy * dOffsetFront, vx, vy);
	Dim dim(dimLine, arPtFrontShed, "<>", "<>", _kDimDelta);
	dim.transformBy(ms2ps);
	dp.draw(dim);
	dOffsetFront += dBetweenLines;
}
	
if( arPtFrontTotal.length() > 0 ){
	Line ln(ptBLElements - vy * dOffsetFront, vx);
	arPtFrontTotal = ln.projectPoints(arPtFrontTotal);
	DimLine dimLine(ptBLElements - vy * dOffsetFront, vx, vy);
	Dim dim(dimLine, arPtFrontTotal, "<>", "<>", _kDimDelta);
	dim.transformBy(ms2ps);
	dp.draw(dim);
	dOffsetFront += dBetweenLines;
}

double dOffsetBack = dOffsetFromShed;
if( arPtBackOpening.length() > 2 ){
	Line ln(ptTLElements + vy * dOffsetBack, vx);
	arPtBackOpening = ln.projectPoints(arPtBackOpening);
	DimLine dimLine(ptTLElements + vy * dOffsetBack, vx, vy);
	Dim dim(dimLine, arPtBackOpening, "<>", "<>", _kDimDelta);
	dim.transformBy(ms2ps);
	dp.draw(dim);
	dOffsetBack += dBetweenLines;
}

if( arPtBackShed.length() > 0 ){
	Line ln(ptTLElements + vy * dOffsetBack, vx);
	arPtBackShed = ln.projectPoints(arPtBackShed);
	DimLine dimLine(ptTLElements + vy * dOffsetBack, vx, vy);
	Dim dim(dimLine, arPtBackShed, "<>", "<>", _kDimDelta);
	dim.transformBy(ms2ps);
	dp.draw(dim);
	dOffsetBack += dBetweenLines;
}

double dOffsetLeft = dOffsetFromShed;
if( arPtLeftOpening.length() > 2 ){
	Line ln(ptBLElements - vx * dOffsetLeft, vy);
	arPtLeftOpening = ln.projectPoints(arPtLeftOpening);
	DimLine dimLine(ptBLElements - vx * dOffsetLeft, vy, -vx);
	Dim dim(dimLine, arPtLeftOpening, "<>", "<>", _kDimDelta);
	dim.transformBy(ms2ps);
	dp.draw(dim);
	dOffsetLeft += dBetweenLines;
}

if( arPtLeftShed.length() > 0 ){
	Line ln(ptBLElements - vx * dOffsetLeft, vy);
	arPtLeftShed = ln.projectPoints(arPtLeftShed);
	DimLine dimLine(ptBLElements - vx * dOffsetLeft, vy, -vx);
	Dim dim(dimLine, arPtLeftShed, "<>", "<>", _kDimDelta);
	dim.transformBy(ms2ps);
	dp.draw(dim);
	dOffsetLeft += dBetweenLines;
}

double dOffsetRight = dOffsetFromShed;
if( arPtRightOpening.length() > 2 ){
	Line ln(ptBRElements + vx * dOffsetRight, vy);
	arPtRightOpening = ln.projectPoints(arPtRightOpening);
	DimLine dimLine(ptBRElements + vx * dOffsetRight, vy, -vx);
	Dim dim(dimLine, arPtRightOpening, "<>", "<>", _kDimDelta);
	dim.transformBy(ms2ps);
	dp.draw(dim);
	dOffsetRight += dBetweenLines;
}

if( arPtRightShed.length() > 0 ){
	Line ln(ptBRElements + vx * dOffsetRight, vy);
	arPtRightShed = ln.projectPoints(arPtRightShed);
	DimLine dimLine(ptBRElements + vx * dOffsetRight, vy, -vx);
	Dim dim(dimLine, arPtRightShed, "<>", "<>", _kDimDelta);
	dim.transformBy(ms2ps);
	dp.draw(dim);
	dOffsetRight += dBetweenLines;
}



#End
#BeginThumbnail








#End
