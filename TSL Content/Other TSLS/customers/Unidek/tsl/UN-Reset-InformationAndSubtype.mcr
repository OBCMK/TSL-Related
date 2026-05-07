#Version 8
#BeginDescription









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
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
* Revised: Anno Sportel 050614
* Change: First revision
*
* Revised: Anno Sportel 050811
* Change: Solved some bugs
*
*/

if (_bOnInsert) {
	PrEntity ssE("Select a set of elements", Element());
	
	if( ssE.go() ){
		Entity arEnt[] = ssE.set();

	
		for( int i=0;i<arEnt.length();i++ ){
			ERoofPlane rfPln = (ERoofPlane)arEnt[i];
			if( rfPln.bIsValid() )continue;
		
			_Element.append( (Element)arEnt[i] );
		}
	}
}

if( _Element.length() == 0 ){
	return;
}

Display dp(2);
dp.textHeight(150);

for( int i=0;i<_Element.length();i++ ){
	Element el = _Element[i];
	el.setSubType("");
	el.setInformation("");
}

#End
#BeginThumbnail


#End
