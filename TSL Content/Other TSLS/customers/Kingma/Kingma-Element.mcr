#Version 7
#BeginDescription

			--------------------------------------------------
		  	          19.07.2007 - (v1.0)
			           as@hsb-cad.com
			--------------------------------------------------







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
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
* Revised: Anno Sportel 19.07.2007 (v1.0)
* Change: First revision
*
*/

Unit(1,"mm");
double dEps = U(0.1);

//-----------------------------------------------------------------------------------------------------------------------
//                                                                Properties

PropString sElName(0,"",T("Element naam"));

PropDouble dRadius(0, U(0), T("Radius"));

//-----------------------------------------------------------------------------------------------------------------------
//                                                                  Insert

if( _bOnInsert ){
	PrEntity ssE("Selecteer de sub-elementen", ElementWallSF());
	
	if( ssE.go() ){
		_Element.append( ssE.elementSet() );
		reportMessage("\n"+_Element.length() + T(" sub-elementen geselecteerd"));
	}

	showDialogOnce();

}


//-----------------------------------------------------------------------------------------------------------------------
//                                          Check if current group is set at the right level

if( _Element.length() == 0 ){eraseInstance(); return;}

Group grpCurrent = _kCurrentGroup;
if( _bOnInsert ){
	//Group name. Floor group needs to be current
	if( grpCurrent.namePart(0) == ""){
		reportError("\nGeen huidige groep geselecteerd");
	}
	else if( grpCurrent.namePart(1) == "" || grpCurrent.namePart(2) != "" ){
		reportError("\nMaak een groep op 'floor-niveau' huidig");
	}
	else{
		reportMessage("\nElement is toegevoegd aan " + grpCurrent.name());
	}
}

Group grpNew = grpCurrent.name() + "\\" + sElName;

//-----------------------------------------------------------------------------------------------------------------------
//                                                 Determine main directions of new element

Point3d arPtFront[0];
Point3d arPtBack[0];

Vector3d vzAllElements;
for( int i=0;i<_Element.length();i++ ){
	Element el = _Element[i];
	Vector3d vz = el.vecZ();
	vzAllElements += vz;
	
	Line lnZ(el.ptOrg(), vz);
	
	PLine plElement = el.plOutlineWall();
	Point3d arPtPlElement[] = plElement.vertexPoints(TRUE);
	
	Point3d arPtPlElementZ[] = lnZ.orderPoints(arPtPlElement);
	if( arPtPlElementZ.length() != 4 ){
		return;
	}
	else{
		for( int j=0;j<arPtPlElementZ.length();j++ ){
		Point3d pt = arPtPlElementZ[j];
			if( j<2 ){
				pt.vis(2);
				arPtBack.append(pt);
				arPtBack.append(pt);
			}
			else{
				pt.vis(1);
				arPtFront.append(pt);
				arPtFront.append(pt);
			}
		}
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

PLine plEl(vy);
if( dRadius == 0 ){
	plEl.addVertex(ptFrontLeft);
	plEl.addVertex(ptFrontRight);
	plEl.addVertex(ptBackRight);
	plEl.addVertex(ptBackLeft);
	plEl.close();
}
else{
	plEl.addVertex(ptFrontLeft);
	plEl.addVertex(ptFrontRight, dRadius, _kCWise);
	plEl.addVertex(ptBackRight);
	plEl.addVertex(ptBackLeft, dRadius - Vector3d(ptFrontLeft - ptBackLeft).length(), _kCCWise);
	plEl.close();
}

plEl.projectPointsToPlane(Plane(_Pt0, vy), vy);
plEl.vis();

if( _bOnInsert ){
	ElementRoof elNew;
	elNew.dbCreate(grpNew, plEl);
	for( int i=0;i<_Element.length();i++ ){
		_Element[i].assignToElementGroup(elNew, FALSE);
	}
	_Element.setLength(0);
	_Element.append(elNew);
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Element el = _Element[0];
ElementRoof elRoof = (ElementRoof)el;
if( !elRoof.bIsValid() ){
	eraseInstance();
	return;
}
elRoof.setVecY(vy);

Group grpEl[] = elRoof.groups();
if( grpEl.length() == 0 ){eraseInstance(); return;}

eraseEntity();






#End
#BeginThumbnail








#End
