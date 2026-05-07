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
* Revised: Anno Sportel 051110
* Change: Change name of split header
*
*/


PropString sName(0, "2 Ply Header", T("Name"));

//------------------------------------------------------------------------------------------------------------------------
//                                                                    Insert

if( _bOnInsert ){
	PrEntity ssE(T("Select a set of elements."), Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	showDialogOnce();
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}
_Pt0 = _Element[0].ptOrg();


//------------------------------------------------------------------------------------------------------------------------
//             Loop over all elements, collect all beams, find the headers and split them.

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	
	//debug info
	if( _bOnDebug ){
		Display dpDB(-1);
		GenBeam arGBm[] = el.genBeam();
		for(int i=0;i<arGBm.length();i++){
			GenBeam gBm = arGBm[i];
			dpDB.color(gBm.color());
			dpDB.draw(gBm.realBody());
		}
	}	
	
	Beam arBm[] = el.beam();
	
	int arNBmType[] = {
		_kHeader
	};
	
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		if( arNBmType.find(bm.type()) != -1 ){
			double dWBm = bm.dD(el.vecZ());
			Vector3d vTransform( (bm.ptCen() - el.vecZ() * 0.25 * dWBm) - bm.ptCen() );
			bm.transformBy(vTransform);
			bm.setD(el.vecZ(), 0.5 * dWBm);
			bm.setName(sName);
			Beam bmCp = bm.dbCopy();
			vTransform = Vector3d( (bm.ptCen() + el.vecZ() * 0.5 * dWBm) - bm.ptCen() );
			bmCp.transformBy(vTransform);			
		}
	}		
}


//------------------------------------------------------------------------------------------------------------------------
//                                                                     Erase this instance

eraseInstance();


#End
#BeginThumbnail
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
()_K%^HH`_]D`
`

#End
