#Version 7
#BeginDescription





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2005 by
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
* Revised: Anno Sportel 051101
* Change:  First revision
*
*/

String arSBmCodeToMill[] = {
	"HO-HK-1",
	"HO-HK-2",
	"HO-HK-3",
	"HO-HK-EX-1",
	"HO-HK-EX-2",
	"HO-HK-EX-3",
	"HO-HK-OS-1"
};

String arSBmCodeFindMill[] = {
	"GO-K-BK-D-2",
	"GO-K-BK-H-2",
	"GO-K-BK-V-2",
	"GO-K-OK-D-2",
	"GO-K-OK-H-2",
	"GO-K-OK-V-2",
	"WO-K-BK-D-2",
	"WO-K-BK-H-2",
	"WO-K-BK-V-2",
	"GO-K-BK-D-1",
	"GO-K-BK-H-1",
	"GO-K-BK-V-1",
	"GO-K-OK-D-1",
	"GO-K-OK-H-1",
	"GO-K-OK-V-1",
	"WO-K-BK-D-1",
	"WO-K-BK-H-1",
	"WO-K-BK-V-1"
};


//-------------------------------------------------------------------------------------------------------------------------------
//                                                                     insert

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	PrEntity ssE("\nSelect a set of elements",Element());
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}
_Pt0 = _Element[0].ptOrg();
setMarbleDiameter(U(1));

//-------------------------------------------------------------------------------------------------------------------------------
//                                                                

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];

	//Debug info
	if( _bOnDebug ){
		Display dpDB(-1);
		GenBeam arGBm[] = el.genBeam();
		for( int i=0;i<arGBm.length();i++ ){
			GenBeam gBm = arGBm[i];
			if( arSBmCodeToMill.find(gBm.name("beamcode").token(0)) != -1 || arSBmCodeFindMill.find(gBm.name("beamcode").token(0)) != -1 ){
				dpDB.color(gBm.color());
				dpDB.draw(gBm.realBody());
			}
		}
	}
	
	Beam arBm[] = el.beam();
	Beam arBmToMill[0];
	Line lnMill;
	Line lnMillTmp;
	
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		
		if( arSBmCodeToMill.find(bm.name("beamcode").token(0)) != -1 ){
			arBmToMill.append(bm);
		}
		
		if( arSBmCodeFindMill.find(bm.name("beamcode").token(0)) != -1 ){
			lnMill = Line( bm.ptCen() + el.vecY() * 0.5 * bm.dD(el.vecY()) + el.vecZ() * 0.5 * bm.dD(el.vecZ()), bm.vecX() );
			lnMillTmp = Line( bm.ptCen() + el.vecY() * 0.5 * bm.dD(el.vecY()) - el.vecZ() * 0.5 * bm.dD(el.vecZ()), bm.vecX() );
		}
	}
	
	for( int i=0;i<arBmToMill.length();i++ ){
		Beam bm = arBmToMill[i];
Body(bm.realBody()).vis(2);
		Vector3d vYBm = bm.vecY();
		Vector3d vZBm = bm.vecZ();
		if( el.vecZ().dotProduct(vZBm) < 0 ){
			vZBm = -vZBm;
		}
		if( el.vecX().dotProduct(vYBm) < 0 ){
			vYBm = -vYBm;
		}
		Vector3d vXBm = vYBm.crossProduct(vZBm);


		Point3d ptMill;
		Point3d ptMillTmp;
		int nFactor = 1;
		if( el.vecX().dotProduct(vZBm) < 0 ){
			nFactor = -1;
		}
		ptMill = lnMill.intersect( Plane(bm.ptCen() + nFactor * vYBm * 0.5 * bm.dW(), vYBm), 0 );
//		ptMillTmp = lnMillTmp.intersect( Plane(bm.ptCen() - nFactor * vYBm * 0.5 * bm.dW(), vYBm), 0 );
		
	//	ptMill = ptMill - nFactor * vYBm * bm.dD(vYBm);

		Plane pnElY(lnMillTmp.ptOrg(), el.vecY());
		Line lnBmX(ptMill, vXBm);
		ptMill = lnBmX.intersect(pnElY,0);
		
		ptMill.vis(5);
		(-el.vecY()).vis(ptMill,2);
		vXBm.vis(ptMill,1);
		vYBm.vis(ptMill,3);
		vZBm.vis(ptMill,150);
		
		Vector3d vTmp = vXBm.crossProduct(el.vecZ());
		vTmp.vis(ptMill, 130);
		
		BeamCut bmCut(ptMill, vXBm, vTmp, el.vecZ(), U(5000), U(5000), U(5000), 1, 0, -0.999999999);
Body bdCut = bmCut.cuttingBody();
bdCut.vis(e);

//		BeamCut bmCut(ptMill, vXBm, vYBm, vZBm, U(5000), U(5000), U(5000), 1, 0, -0.999999999);
		bm.addTool(bmCut);
	}	
}





#End
#BeginThumbnail





#End
