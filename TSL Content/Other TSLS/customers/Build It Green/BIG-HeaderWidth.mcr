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
* Revised: Anno Sportel 051026
* Change: First revision
*
* Revised: Anno Sportel 051028
* Change: Calculate width of panel based on its sips
* 
*/

//------------------------------------------------------------------------------------------------------------------------
//                                                                    Insert

if( _bOnInsert ){
	PrEntity ssE(T("Select a set of elements."), Element());
	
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


//------------------------------------------------------------------------------------------------------------------------
//             Loop over all elements, collect all beams, find the headers and change the width.

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	Wall wall = (Wall)el;
	ElementWallSF elWallSF = (ElementWallSF)el;
	
	Sip arSip[] = el.sip();
	//debug info
	if( _bOnDebug ){
		Display dpDB(-1);
		GenBeam arGBm[] = el.genBeam();
		for(int i=0;i<arGBm.length();i++){
			GenBeam gBm = arGBm[i];
			dpDB.color(gBm.color());
	//		dpDB.draw(gBm.realBody());
		}
	}
	
	double dFront;
	double dBack;

	if( elWallSF.bIsValid() ){	
		for( int i=1;i<6;i++ ){
			dFront = dFront + el.zone(i).dH();
		}
		for( int i=-5;i<1;i++ ){
			dBack = dBack - el.zone(i).dH();
		}
	}
	else if( wall.bIsValid() ){
//		Body bdWall = wall.realBody();
//		dFront = 0;
//		bdWall.vis();
//		Point3d ptC = bdWall.ptCen();
//		ptC.vis();
//		Point3d arPtBd[] = bdWall.intersectPoints(Line(el.ptOrg() + el.vecX() * U(1) + el.vecY() * U(1), el.vecZ()));
//		if( arPtBd.length() < 2 ){eraseInstance();return;} 
//		dBack = el.vecZ().dotProduct(arPtBd[arPtBd.length() - 1] - arPtBd[0]);
		if( arSip.length() >0 ){
			dBack = -arSip[0].dH();
		}
	}
	else{
		reportError(T("\n\nInvalid object. Cannot measure width."));
	}

	Point3d ptElFront = el.ptOrg() + el.vecZ() * dFront;ptElFront.vis(1);
	Point3d ptElBack = el.ptOrg() + el.vecZ() * dBack;ptElBack.vis(1);
	
	Point3d ptElCenter = (ptElFront + ptElBack)/2;
	ptElCenter.vis(3);	
	
	Beam arBm[] = el.beam();
	
	int arNBmType[] = {
		_kHeader
	};
	
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		if( arNBmType.find(bm.type()) != -1 ){
			ptElCenter = ptElCenter + el.vecX() * el.vecX().dotProduct(bm.ptCen() - ptElCenter) + el.vecY() * el.vecY().dotProduct(bm.ptCen() - ptElCenter);
			ptElCenter.vis(1);
			Vector3d vTransform( ptElCenter - bm.ptCen() );
			bm.transformBy(vTransform);
			bm.setD(el.vecZ(), dFront - dBack);
		}
	}		
}


//------------------------------------------------------------------------------------------------------------------------
//                                                                     Erase this instance

eraseInstance();




#End
#BeginThumbnail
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
9]6H`K4Y/]8OU%3_9T]6I4MTWKRW6@#__V0``
`
#End
