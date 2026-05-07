#Version 7
#BeginDescription
TSL om bepaalde balken los te leveren
---------------------------------------------------------------

Omschrijving:
---------------------
De TSL biedt de mogelijkheid om balken met een specifieke balkcode aan de hoofdgroep toe te kennen. Hierdoor komen ze als los lever materiaal in de database.

Hoe te plaatsen:
--------------------------
Stap 1. Selecteer de betrokken elementen.
Stap 2. Controleer of de standaard ingestelde waarden in het 'Property Dialog...' voldoen; wijzig ze eventueel.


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
* Revised: Anno Sportel 060227
* Change: First revision
*
*/

PropString sBmCode(0, "L", T("Balken met code toevoegen aan hoofdgroep"));
PropString sDimStyle(1,_DimStyles, T("DimStyle"));

if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	PrEntity ssE("\nSelecteer een aantal elementen",Element());
	if(ssE.go()){
		_Element.append(ssE.elementSet());
	}
	_Pt0 = getPoint(T("Selecteer een invoegpunt"));
	showDialogOnce("_Default");
	return;
}

if( _Element.length()==0 ){eraseInstance();return;}

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	
	Group grpEl = el.elementGroup();
	Group grpFloor = grpEl.namePart(0) + "\\" + grpEl.namePart(1);
	
	Beam arBm[] = el.beam();
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		if( bm.name("beamcode").token(0) == sBmCode )
			grpFloor.addEntity(bm, TRUE);
	}
}

Display dp(-1);
dp.dimStyle(sDimStyle);
dp.draw( T("Balken met balkcode: ")+sBmCode, _Pt0, _XW, _YW, 1, 1.2, _kDevice );
dp.draw( T("\nzijn toegevoegd aan de hoofdgroep."), _Pt0, _XW, _YW, 1, -0.2, _kDevice );


#End
#BeginThumbnail



#End
