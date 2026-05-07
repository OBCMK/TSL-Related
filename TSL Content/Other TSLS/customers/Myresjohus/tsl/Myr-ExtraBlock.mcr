#Version 7
#BeginDescription
This TSL inserts an extra block in a wall. It is positioned at a specific height and automatically stretched to the beams and left- and righthandside of the insertpoint. 

To insert the TSL: Select an element, select an insertion point and fill in the height (dialogbox pops up automatically)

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
* Revised: Anno Sportel 060623 (v1.0)
* Change: First revision
*
*/


double dEps = U(0.01,"mm");

//---------------------------------Properties
//Height
PropDouble dHeight(0, U(1000), T("Height"));

//---------------------------------Insert
if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
	
	_Pt0 = getPoint(T("Select an insertion point"));
	
	showDialogOnce("|_Default|");
	return;
}

//Check if there is an element selected.
if( _Element.length()==0 ){eraseInstance();return;}
Element el = _Element[0];

//Project point to center of zone 0 at a specific height: dHeight form el.ptOrg().
Line ln(_Pt0, el.vecZ());
_Pt0 = ln.intersect(Plane(el.ptOrg(), el.vecZ()), -.5*el.zone(0).dH());
_Pt0 += el.vecY() * el.vecY().dotProduct((el.ptOrg() + el.vecY() * dHeight) - _Pt0);

//find left and right beam to stretch the block to.
Line lnBlock(_Pt0, el.vecX());
Beam arBm[] = el.beam();
double dLeft;
int bLeftSet = FALSE;
Beam bmLeft;
double dRight;
int bRightSet = FALSE;
Beam bmRight;
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm [i];
	Point3d ptBmMin = bm.ptRef() + bm.vecX() * bm.dLMin();
	Point3d ptBmMax = bm.ptRef() + bm.vecX() * bm.dLMax();
	
	Point3d ptIntersect = lnBlock.intersect(Plane(bm.ptCen(), el.vecX()), 0);
	if( (el.vecY().dotProduct(ptIntersect - ptBmMin) * el.vecY().dotProduct(ptIntersect - ptBmMax)) < 0 ){
		double dDist = el.vecX().dotProduct(ptIntersect - _Pt0);
		
		if( dDist<0 ){
			if( !bLeftSet ){
				dLeft = dDist;
				bmLeft = bm;
				bLeftSet = TRUE;
			}
			else{
				if( (dDist-dLeft)>dEps ){
					dLeft = dDist;
					bmLeft = bm;
				}
			}
		}
		else{
			if( !bRightSet ){
				dRight = dDist;
				bmRight = bm;
				bRightSet = TRUE;
			}
			else{
				if( (dRight - dDist)>dEps ){
					dRight = dDist;
					bmRight = bm;
				}
			}
		}
	}
}
//Check if right beam is found
if( !bLeftSet ){
	reportWarning(T("\nBeam on left is not found"));
	return;
}
//Check if right beam is found			
if( !bRightSet ){
	reportWarning(T("\nBeam on right is not found"));
	return;
}

//Sizes of the new beam
double dBmL = U(100);
double dBmW = el.dBeamHeight();
double dBmH = el.dBeamWidth();

//Create beam.
Beam bmBlock;
bmBlock.dbCreate(_Pt0, el.vecX(), el.vecY(), el.vecZ(), dBmL, dBmW, dBmH);
bmBlock.stretchDynamicTo(bmLeft);
bmBlock.stretchDynamicTo(bmRight);
bmBlock.setColor(32);
bmBlock.assignToElementGroup(el,TRUE,0,'Z');
bmBlock.setName("Block");

//Job is done --> erase the tsl.
eraseInstance();
#End
#BeginThumbnail

#End
