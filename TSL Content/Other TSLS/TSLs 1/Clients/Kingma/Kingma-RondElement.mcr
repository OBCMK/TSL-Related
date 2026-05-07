#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
date:03.12.2007
version 1.2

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
* Written by: Anno Sportel (as@hsb-cad.com)
* date: 16.10.2007
* version 1.0: Intial version
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 29.11.2007
* version 1.1: Add arrow and element name
* date: 03.12.2007
* version 1.2: Offset arrows and dimensions from the same point (bottom-left-front of element)
*
*/

PropString sDimStyle(0, _DimStyles, T("Dimension style"));

PropDouble dOffSetDimElement(0, U(500), T("Offset elementmaat"));
PropDouble dOffSetDimTotal(1, U(1000), T("Offset totaalmaat"));

PropDouble dOffsetArrowSubElement(2, U(175), T("Offset pijl sub-element"));
PropDouble dOffsetArrowMainElement(3, U(450), T("Offset pijl hoofd-element"));

if( _bOnInsert){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	PrEntity ssE(T("Selecteer een of meedere elementen"), Element() );
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	showDialogOnce();
	return;	
}

Display dpDim(1);
dpDim.dimStyle(sDimStyle);
Display dpEl(3);
dpEl.textHeight(U(40));

Point3d arPtFront[0];
Point3d arPtBack[0];

Vector3d vzAllElements;
//Display floorgroup
String sFloorGroupName;
//PlaneProfile of all elements
PlaneProfile ppEl;
for( int e=0;e<_Element.length();e++ ){
	ElementWallSF el = (ElementWallSF)_Element[e];
	Vector3d vx = el.vecX();
	Vector3d vy = el.vecY();
	Vector3d vz = el.vecZ();
	vzAllElements += vz;
	
	if( sFloorGroupName == "" ){
		Group grpElement = el.elementGroup();
		sFloorGroupName = grpElement.namePart(1);
	}
	
	assignToElementGroup(el, FALSE,0, 'D');
	
	Line lnZ(el.ptOrg(), vz);
	
	PLine plElement = el.plOutlineWall();
	ppEl.joinRing(plElement, FALSE);
	Point3d arPtPlElement[] = plElement.vertexPoints(TRUE);
	
	//draw arrow, code and number
	Point3d ptStartArrow = el.ptArrow() + vz * dOffsetArrowSubElement;
	PLine plArrow(vy);
	plArrow.addVertex(ptStartArrow);
	plArrow.addVertex(ptStartArrow - vz * U(150));
	plArrow.addVertex(ptStartArrow - vz * U(100) + vx * U(50));
	plArrow.addVertex(ptStartArrow - vz * U(150));
	plArrow.addVertex(ptStartArrow - vz * U(100) - vx * U(50));
	dpEl.draw(plArrow);
//	dpEl.draw( el.code(), ptStartArrow, vx, -vz, -3, 2);
	dpEl.draw( el.number(), ptStartArrow, vx, -vz, 2, 2);

	Point3d arPtDimElement[0];
	Point3d arPtPlElementZ[] = lnZ.orderPoints(arPtPlElement);
	if( arPtPlElementZ.length() != 4 ){
		return;
	}
	else{
		for( int i=0;i<arPtPlElementZ.length();i++ ){
			Point3d pt = arPtPlElementZ[i];
			if( i<2 ){
				pt.vis(2);
				arPtBack.append(pt);
			}
			else{
				pt.vis(1);
				arPtFront.append(pt);
				arPtDimElement.append(pt);
			}
		}
	}
	//Point3d arPtDimElement[] = {ptFrontLeft, ptFrontRight};
	if( arPtDimElement.length() > 0 ){
		DimLine dimLineElement(arPtDimElement[0] + vz * dOffSetDimElement, -vx, vz);
		Dim dimElement(dimLineElement, arPtDimElement, "<>", "<>", _kDimPar, _kDimNone);
		dpDim.draw(dimElement);
	}
}

Vector3d vy = _ZW;
Vector3d vz = vzAllElements;
vz.normalize();
Vector3d vx = vy.crossProduct(vz);

Line lnX(_Pt0, vx);
Point3d arPtFrontX[] = lnX.orderPoints(arPtFront);
Point3d arPtBackX[] = lnX.orderPoints(arPtBack);

if( arPtFrontX.length() < 2 || arPtBackX.length() < 2 ){
	eraseInstance();
	return;
}
	
Point3d ptBackLeft = arPtBackX[0];
Point3d ptFrontLeft = arPtFrontX[0];
Point3d ptFrontRight = arPtFrontX[arPtFrontX.length() - 1];
Point3d ptBackRight = arPtBackX[arPtBackX.length() - 1];
	
_Pt0 = ptFrontLeft;
	
Point3d arPtDimTotal[] = {ptFrontLeft, ptFrontRight};
DimLine dimLineTotal(ptFrontLeft + vz * dOffSetDimTotal, -vx, vz);
Dim dimTotal(dimLineTotal, arPtDimTotal, "<>", "<>", _kDimPar, _kDimNone);
dpDim.draw(dimTotal);


//Round Element
ppEl.shrink(-U(10));
ppEl.shrink(U(10));
PLine arPlEl[] = ppEl.allRings();

PLine plEl(vy);
if( arPlEl.length() > 0 ){
	plEl = arPlEl[0];
}

plEl.projectPointsToPlane(Plane(_Pt0, vy), vy);
plEl.vis();

Body bdEl(plEl,U(1100)*_ZW,0);
//bdEl.vis();

Point3d ptEl = (ptFrontLeft + ptFrontRight)/2;
//Line lnEl(ptEl,vz);
//Point3d arPtNewEl[] = bdEl.intersectPoints(lnEl);
//arPtNewEl = lnEl.orderPoints(arPtNewEl);
//if( arPtNewEl.length() > 0 ){
//	ptEl = arPtNewEl[arPtNewEl.length() - 1];
//}
ptEl.vis(2);

Point3d ptStartArrow = ptEl + vz *dOffsetArrowMainElement;
dpEl.textHeight(U(100));
dpEl.draw( sFloorGroupName, ptStartArrow, vx, -vz, 0, -1);

PLine plArrow(vy);
plArrow.addVertex(ptStartArrow);
plArrow.addVertex(ptStartArrow - vz * U(250));
plArrow.addVertex(ptStartArrow - vz * U(200) + vx * U(50));
plArrow.addVertex(ptStartArrow - vz * U(250));
plArrow.addVertex(ptStartArrow - vz * U(200) - vx * U(50));

dpEl.draw(plArrow);
#End
#BeginThumbnail


#End
