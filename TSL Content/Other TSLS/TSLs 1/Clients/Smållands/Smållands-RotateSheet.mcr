#Version 7
#BeginDescription
Modified by: Anno Sportel (as@hsb-cad.com)
date: 19.12.2007 
version 1.0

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
* Created by: Anno Sportel(as@hsb-cad.com)
* date: 19.12.2007
* version 1.0: Initial version
* Modified by: 
*
*/

double dAngle = 0.22;

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	PrEntity ssE("\nSelect a set of elements",Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	return;
}

//Check if there is an element selected.
if( _Element.length() == 0 ){eraseInstance(); return; }

for( int e=0;e<_Element.length();e++ ){
	if( _Element[e].bIsKindOf(ERoofPlane()) )continue;
	//Assign selected element to el
	Element el = _Element[e];

_Pt0 = el.ptOrg();

	GenBeam arGBm[] = el.genBeam();
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
		if( gBm.myZoneIndex() == 1 ){
			CoordSys csOld = el.coordSys(gBm.ptCen());
			Vector3d vxOld = csOld.vecX();
			Vector3d vyOld = csOld.vecY();
			Vector3d vzOld = csOld.vecZ();
			
			Vector3d vxNew = vxOld;
 			Vector3d vzNew = vzOld.rotateBy(dAngle, -vxOld);
			Vector3d vyNew = vzNew.crossProduct(vxNew);

			Vector3d vMove = vzOld + vzNew;
			vMove.normalize();
			vMove.vis(csOld.ptOrg(), 1);
			double dMove = gBm.realBody().lengthInDirection(csOld.vecY()) * sin(.5 * dAngle);
			Point3d ptOrgNew = csOld.ptOrg() + vMove * dMove;
			
			CoordSys csNew = csOld;
			csNew.setToAlignCoordSys(csOld.ptOrg(), vxOld, vyOld, vzOld, ptOrgNew, vxNew, vyNew, vzNew);
			
			csNew.vis();
			gBm.transformBy(csNew);			
		}			
	}
}	

eraseInstance();



#End
#BeginThumbnail




#End
