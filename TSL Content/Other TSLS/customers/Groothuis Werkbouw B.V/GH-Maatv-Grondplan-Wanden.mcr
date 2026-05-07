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
* Revised: Anno Sportel 060928 (v1.0)
* Change: First revision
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
Display dpLine(-1);
dpLine.lineType("DASHED");
Display dpCenterLine(-1);
dpCenterLine.lineType("DASHDOT");

//Draw center lines
Point3d ptVPCenLeft = vp.ptCenPS() - _XW * .5 * vp.widthPS();
Point3d ptVPCenRight = vp.ptCenPS() + _XW * .5 * vp.widthPS();
PLine plVpCenLeftRight(ptVPCenLeft, ptVPCenRight);
dpCenterLine.draw(plVpCenLeftRight);

Point3d ptVPCenFront = vp.ptCenPS() - _YW * .5 * vp.heightPS();
Point3d ptVPCenTop = vp.ptCenPS() + _YW * .5 * vp.heightPS();
PLine plVpCenFrontTop(ptVPCenFront, ptVPCenTop);
dpCenterLine.draw(plVpCenFrontTop);

Element elInVp = vp.element();
Point3d ptOrigin = elInVp.ptOrg();

//set vectors
Vector3d vx = _XW;
Vector3d vy = _YW;
Vector3d vz = _ZW;

Line lnX(ptOrigin, vx);
Line lnY(ptOrigin, vy);
Line lnInvX(ptOrigin, -vx);
Line lnInvY(ptOrigin, -vy);

Group grpEl = elInVp.elementGroup();
Group grpFloor = grpEl.namePart(0) + "\\" + grpEl.namePart(1);

Entity arEnt[] = grpFloor.collectEntities(TRUE, Element(), _kAllSpaces);

//Draw ringbeam
Group grpZoldervloer = grpEl.namePart(0) + "\\zoldervloer";
Entity arEntRB[] = grpZoldervloer.collectEntities(TRUE, Beam(), _kAllSpaces);
Point3d arPtRB[0];
for( int i=0;i<arEntRB.length();i++ ){
	Beam bm = (Beam)arEntRB[i];
	
	if( !bm.bIsValid() )continue;
	
	if( bm.beamCode() != "RB" )continue;
	
	arPtRB.append(bm.realBody().allVertices());
}

Point3d arPtRBX[] = lnX.orderPoints(arPtRB);
Point3d arPtRBY[] = lnY.orderPoints(arPtRB);

if( arPtRBX.length() < 2 || arPtRBY.length() < 2 ){
	reportWarning("\nRingbalk niet gevonden!\nRingbalk hoort aanwezig te zijn in groep: "+grpZoldervloer);
}
Point3d ptRBLeft = arPtRBX[0];
Point3d ptRBFront = arPtRBY[0];
Point3d ptRBRight = arPtRBX[arPtRBX.length() - 1];
Point3d ptRBTop = arPtRBY[arPtRBY.length() - 1];

PLine plRB;
plRB.addVertex(ptRBLeft + vy * vy.dotProduct(ptRBTop - ptRBLeft));
plRB.addVertex(ptRBLeft + vy * vy.dotProduct(ptRBFront - ptRBLeft));
plRB.addVertex(ptRBRight + vy * vy.dotProduct(ptRBFront - ptRBRight));
plRB.addVertex(ptRBRight + vy * vy.dotProduct(ptRBTop - ptRBRight));
plRB.close();

plRB.transformBy(ms2ps);
dpLine.draw(plRB);

//Find dimpoints element
Point3d arPtTopLeft[0];
Point3d arPtLeftTop[0];
Point3d arPtLeftFront[0];
Point3d arPtFrontLeft[0];
Point3d arPtFrontRight[0];
Point3d arPtRightFront[0];
Point3d arPtRightTop[0];
Point3d arPtTopRight[0];

Point3d arPtAllElements[0];

Point3d ptVPCenMS = vp.ptCenPS();ptVPCenMS.transformBy(ps2ms);

for( int i=0;i<arEnt.length();i++ ){
	Entity ent = arEnt[i];
	ElementWallSF el = (ElementWallSF)ent;
	
	if( !el.bIsValid() )continue;
		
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
	
	if( el.vecX().isParallelTo(vx) ){//dimpoints on left or right
		if( vx.dotProduct(ptVPCenMS - ptTL) > 0 ){
			//Left
			if( vy.dotProduct(ptVPCenMS - ptTL) > 0 ){
				//Left Front
				arPtLeftFront.append(ptTL);
			}
			else{
				//Left Top
				arPtLeftTop.append(ptTL);
			}
			if( vy.dotProduct(ptVPCenMS - ptBL) > 0 ){
				//Left Front
				arPtLeftFront.append(ptBL);
			}
			else{
				//Left Top
				arPtLeftTop.append(ptBL);
			}
		}
		else{
			//Right
			if( vy.dotProduct(ptVPCenMS - ptTL) > 0 ){
				//Right Front
				arPtRightFront.append(ptTL);
			}
			else{
				//Right Top
				arPtRightTop.append(ptTL);
			}
			if( vy.dotProduct(ptVPCenMS - ptBL) > 0 ){
				//Right Front
				arPtRightFront.append(ptBL);
			}
			else{
				//Right Top
				arPtRightTop.append(ptBL);
			}
		}
	}
	else if(el.vecX().isParallelTo(vy) ){//dimpoints on front or top
		if( vy.dotProduct(ptVPCenMS - ptBL) > 0 ){
			//Front
			if( vx.dotProduct(ptVPCenMS - ptBL) > 0 ){
				//Front Left
				arPtFrontLeft.append(ptBL);
			}
			else{
				//Front Right
				arPtFrontRight.append(ptBL);
			}
			if( vx.dotProduct(ptVPCenMS - ptBR) > 0 ){
				//Front Left
				arPtFrontLeft.append(ptBR);
			}
			else{
				//Front Right
				arPtFrontRight.append(ptBR);
			}
		}
		else{
			//Top
			if( vx.dotProduct(ptVPCenMS - ptBL) > 0 ){
				//Top Left
				arPtTopLeft.append(ptBL);
			}
			else{
				//Top Right
				arPtTopRight.append(ptBL);
			}
			if( vx.dotProduct(ptVPCenMS - ptBR) > 0 ){
				//Top Left
				arPtTopLeft.append(ptBR);
			}
			else{
				//Top Right
				arPtTopRight.append(ptBR);
			}
		}
	}
	else{
		//diagonal wall found
	}
}

//Draw outline of inner walls
Point3d arPtAllElementsX[] = lnX.orderPoints(arPtAllElements);
Point3d arPtAllElementsY[] = lnY.orderPoints(arPtAllElements);

if( arPtAllElementsX.length() < 2 || arPtAllElementsY.length() < 2 ){
	reportWarning("\nRingbalk niet gevonden!\nRingbalk hoort aanwezig te zijn in groep: "+grpZoldervloer);
}
Point3d ptElementsLeft = arPtAllElementsX[0];
Point3d ptElementsFront = arPtAllElementsY[0];
Point3d ptElementsRight = arPtAllElementsX[arPtAllElementsX.length() - 1];
Point3d ptElementsTop = arPtAllElementsY[arPtAllElementsY.length() - 1];

Point3d ptTLElements = ptElementsLeft + vy * vy.dotProduct(ptElementsTop - ptElementsLeft);
Point3d ptBLElements = ptElementsLeft + vy * vy.dotProduct(ptElementsFront - ptElementsLeft);
Point3d ptBRElements = ptElementsRight + vy * vy.dotProduct(ptElementsFront - ptElementsRight);
Point3d ptTRElements = ptElementsRight + vy * vy.dotProduct(ptElementsTop - ptElementsRight);

PLine plEndWalls (ptTLElements, ptBLElements, ptBRElements, ptTRElements);
plEndWalls.close();
plEndWalls.transformBy(ms2ps);
dpLine.draw(plEndWalls);

//Draw outline of outer walls
double dOuterWall = U(375);
Point3d ptTLOut = ptTLElements + (-vx + vy) * dOuterWall;
Point3d ptBLOut = ptBLElements + (-vx - vy) * dOuterWall;
Point3d ptBROut = ptBRElements + (vx - vy) * dOuterWall;
Point3d ptTROut = ptTRElements + (vx + vy) * dOuterWall;

PLine plOuterWalls (ptTLOut, ptBLOut, ptBROut, ptTROut);
plOuterWalls.close();
plOuterWalls.transformBy(ms2ps);
dpLine.draw(plOuterWalls);

//Draw dimlines
arPtTopLeft = lnInvX.projectPoints(arPtTopLeft);
arPtTopLeft = lnInvX.orderPoints(arPtTopLeft);
for( int i=0;i<arPtTopLeft.length();i++ ){
	DimLine dimLine( ptTLOut + vy * (i+1) * dOffset, vx, vy );
	Dim dim(dimLine, ptVPCenMS, arPtTopLeft[i], "<>");
	dim.transformBy(ms2ps);
	dp.draw(dim);
}
arPtLeftTop = lnY.projectPoints(arPtLeftTop);
arPtLeftTop = lnY.orderPoints(arPtLeftTop);
for( int i=0;i<arPtLeftTop.length();i++ ){
	DimLine dimLine( ptBLOut - vx * (i+1) * dOffset, vy, -vx );
	Dim dim(dimLine, ptVPCenMS, arPtLeftTop[i], "<>");
	dim.transformBy(ms2ps);
	dp.draw(dim);
}
arPtLeftFront = lnInvY.projectPoints(arPtLeftFront);
arPtLeftFront = lnInvY.orderPoints(arPtLeftFront);
for( int i=0;i<arPtLeftFront.length();i++ ){
	DimLine dimLine( ptBLOut - vx * (i+1) * dOffset, vy, -vx );
	Dim dim(dimLine, ptVPCenMS, arPtLeftFront[i], "<>");
	dim.transformBy(ms2ps);
	dp.draw(dim);
}
arPtFrontLeft = lnInvX.projectPoints(arPtFrontLeft);
arPtFrontLeft = lnInvX.orderPoints(arPtFrontLeft);
for( int i=0;i<arPtFrontLeft.length();i++ ){
	DimLine dimLine( ptBLOut - vy * (i+1) * dOffset, vx, vy );
	Dim dim(dimLine, ptVPCenMS, arPtFrontLeft[i], "<>");
	dim.transformBy(ms2ps);
	dp.draw(dim);
}
arPtFrontRight = lnX.projectPoints(arPtFrontRight);
arPtFrontRight = lnX.orderPoints(arPtFrontRight);
for( int i=0;i<arPtFrontRight.length();i++ ){
	DimLine dimLine( ptBLOut - vy * (i+1) * dOffset, vx, vy );
	Dim dim(dimLine, ptVPCenMS, arPtFrontRight[i], "<>");
	dim.transformBy(ms2ps);
	dp.draw(dim);
}
arPtRightFront = lnInvY.projectPoints(arPtRightFront);
arPtRightFront = lnInvY.orderPoints(arPtRightFront);
for( int i=0;i<arPtRightFront.length();i++ ){
	DimLine dimLine( ptBROut + vx * (i+1) * dOffset, vy, -vx );
	Dim dim(dimLine, ptVPCenMS, arPtRightFront[i], "<>");
	dim.transformBy(ms2ps);
	dp.draw(dim);
}
arPtRightTop = lnY.projectPoints(arPtRightTop);
arPtRightTop = lnY.orderPoints(arPtRightTop);
for( int i=0;i<arPtRightTop.length();i++ ){
	DimLine dimLine( ptBROut + vx * (i+1) * dOffset, vy, -vx );
	Dim dim(dimLine, ptVPCenMS, arPtRightTop[i], "<>");
	dim.transformBy(ms2ps);
	dp.draw(dim);
}
arPtTopRight = lnX.projectPoints(arPtTopRight);
arPtTopRight = lnX.orderPoints(arPtTopRight);
for( int i=0;i<arPtTopRight.length();i++ ){
	DimLine dimLine( ptTLOut + vy * (i+1) * dOffset, vx, vy );
	Dim dim(dimLine, ptVPCenMS, arPtTopRight[i], "<>");
	dim.transformBy(ms2ps);
	dp.draw(dim);
}


//Add dimpoints for RB, inner walls & outer walls

int nNrOfDimLinesFront = arPtFrontLeft.length();
if( arPtFrontRight.length() > nNrOfDimLinesFront ){
	nNrOfDimLinesFront = arPtFrontRight.length();
}
int nNrOfDimLinesLeft = arPtLeftFront.length();
if( arPtLeftTop.length() > nNrOfDimLinesLeft ){
	nNrOfDimLinesLeft = arPtLeftTop.length();
}

Point3d arPtExtraFrontRight[0];
arPtExtraFrontRight.append(ptRBRight);
arPtExtraFrontRight.append(ptBRElements);
arPtExtraFrontRight.append(ptBROut);

Point3d arPtExtraFrontLeft[0];
arPtExtraFrontLeft.append(ptRBLeft);
arPtExtraFrontLeft.append(ptBLElements);
arPtExtraFrontLeft.append(ptBLOut);

Point3d arPtExtraLeftFront[0];
arPtExtraLeftFront.append(ptRBFront);
arPtExtraLeftFront.append(ptBLElements);
arPtExtraLeftFront.append(ptBLOut);

Point3d arPtExtraLeftTop[0];
arPtExtraLeftTop.append(ptRBTop);
arPtExtraLeftTop.append(ptTLElements);
arPtExtraLeftTop.append(ptTLOut);

arPtExtraLeftTop = lnY.projectPoints(arPtExtraLeftTop);
arPtExtraLeftTop = lnY.orderPoints(arPtExtraLeftTop);
for( int i=0;i<arPtExtraLeftTop.length();i++ ){
	DimLine dimLine( ptBLOut - vx * (i+nNrOfDimLinesLeft+1) * dOffset, vy, -vx );
	Dim dim(dimLine, ptVPCenMS, arPtExtraLeftTop[i], "<>");
	dim.transformBy(ms2ps);
	dp.draw(dim);
}
arPtExtraLeftFront = lnInvY.projectPoints(arPtExtraLeftFront);
arPtExtraLeftFront = lnInvY.orderPoints(arPtExtraLeftFront);
for( int i=0;i<arPtExtraLeftFront.length();i++ ){
	DimLine dimLine( ptBLOut - vx * (i+nNrOfDimLinesLeft+1) * dOffset, vy, -vx );
	Dim dim(dimLine, ptVPCenMS, arPtExtraLeftFront[i], "<>");
	dim.transformBy(ms2ps);
	dp.draw(dim);
}
arPtExtraFrontLeft = lnInvX.projectPoints(arPtExtraFrontLeft);
arPtExtraFrontLeft = lnInvX.orderPoints(arPtExtraFrontLeft);
for( int i=0;i<arPtExtraFrontLeft.length();i++ ){
	DimLine dimLine( ptBLOut - vy * (i+nNrOfDimLinesFront+1) * dOffset, vx, vy );
	Dim dim(dimLine, ptVPCenMS, arPtExtraFrontLeft[i], "<>");
	dim.transformBy(ms2ps);
	dp.draw(dim);
}
arPtExtraFrontRight = lnX.projectPoints(arPtExtraFrontRight);
arPtExtraFrontRight = lnX.orderPoints(arPtExtraFrontRight);
for( int i=0;i<arPtExtraFrontRight.length();i++ ){
	DimLine dimLine( ptBLOut - vy * (i+nNrOfDimLinesFront+1) * dOffset, vx, vy );
	Dim dim(dimLine, ptVPCenMS, arPtExtraFrontRight[i], "<>");
	dim.transformBy(ms2ps);
	dp.draw(dim);
}

#End
#BeginThumbnail

#End
