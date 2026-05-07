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
* Revised: Anno Sportel 060926 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 060927 (v1.1)
* Change: Use the class ElemRoofEdge to find the end points of the elements
*
* Revised: Anno Sportel 060928 (v1.2)
* Change: Place the dimlines at the right positions.
*
* Revised: Anno Sportel 060929 (v1.3)
* Change: Add outerwalls as reference line.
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

Element elInVp = vp.element();
Point3d ptOrigin = elInVp.ptOrg();

//set vectors
Vector3d vx = _XW;
Vector3d vy = _YW;
Vector3d vz = _ZW;

Group grpEl = elInVp.elementGroup();
Group grpFloor = grpEl.namePart(0) + "\\" + grpEl.namePart(1);

Entity arEnt[] = grpFloor.collectEntities(TRUE, Element(), _kAllSpaces);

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
	
	PLine plEl;
	
	ElemRoofEdge arElRoofEdge[] = el.elemRoofEdges();
	Point3d arPtRoofEdge[0];
	for( int j=0;j<arElRoofEdge.length(); j++ ){
		ElemRoofEdge elRoofEdge = arElRoofEdge[j];
		
		Point3d pt = elRoofEdge.ptNode();
		arPtRoofEdge.append(pt);
		
		plEl.addVertex(pt);
	}
	plEl.close();
	PLine plElPS = plEl; plElPS.transformBy(ms2ps);
	plElPS.vis(1);
	
	Line lnSort(el.ptOrg(), el.vecX());
	arPtRoofEdge = lnSort.projectPoints(arPtRoofEdge);
	arPtRoofEdge = lnSort.orderPoints(arPtRoofEdge);
	
	if( arPtRoofEdge.length()< 2 ){
		reportWarning(T("\nNot enough points found for dimensioning element: ")+el.code()+el.number());
		continue;
	}
	
	Point3d ptLeft = arPtRoofEdge[0];
	Point3d ptRight = arPtRoofEdge[arPtRoofEdge.length() - 1];
	
	if( el.vecX().isParallelTo(_XW) ){
		if( el.vecX().isCodirectionalTo(_XW) ){
			arPtFront.append(ptLeft);
			arPtFront.append(ptRight);
		}
		else{
			arPtTop.append(ptLeft);
			arPtTop.append(ptRight);
		}
	}
	if( el.vecX().isParallelTo(_YW) ){
		if( el.vecX().isCodirectionalTo(_YW) ){
			arPtRight.append(ptLeft);
			arPtRight.append(ptRight);
		}
		else{
			arPtLeft.append(ptLeft);
			arPtLeft.append(ptRight);
		}
	}

	Point3d arPtEl[] = plEl.vertexPoints(TRUE);
	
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
}

double dDistToOuterWall = U(238.830);

Point3d ptTL = ptOrigin + vx * (dMinX - dDistToOuterWall) + vy * (dMaxY + dDistToOuterWall);
Point3d ptBL = ptOrigin + vx * (dMinX - dDistToOuterWall) + vy * (dMinY - dDistToOuterWall);
Point3d ptBR = ptOrigin + vx * (dMaxX + dDistToOuterWall) + vy * (dMinY - dDistToOuterWall);
Point3d ptTR = ptOrigin + vx * (dMaxX + dDistToOuterWall) + vy * (dMaxY + dDistToOuterWall);

PLine plOuterWall(ptTL, ptBL, ptBR, ptTR);
plOuterWall.close();
plOuterWall.transformBy(ms2ps);
dp.lineType("DASHED");
dp.draw(plOuterWall);

Line lnX(ptBL, _XW);
Line lnY(ptBL, _YW);
//Front
arPtFront.append(ptBL);
arPtFront.append(ptBR);

arPtFront = lnX.orderPoints(arPtFront);

DimLine dimLineFrontEl(ptBL - _YW * dOffset, _XW, _YW);
Dim dimFrontEl(dimLineFrontEl, arPtFront, "<>", "<>", _kDimDelta, _kDimNone);
dimFrontEl.transformBy(ms2ps);
dp.draw(dimFrontEl);

DimLine dimLineFront(ptBL - _YW * 2 * dOffset, _XW, _YW);
Dim dimFront(dimLineFront, ptBL, ptBR, "<>");
dimFront.transformBy(ms2ps);
dp.draw(dimFront);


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
