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
* Revised: Anno Sportel 060111
* Change:  First revision
*
*/

Unit(1,"mm");

Display dp(-1);

if( _Beam.length() == 0 ){eraseInstance(); return;}

Vector3d vCut;

if( _Map.hasVector3d("vCut") ){
	vCut = _Map.getVector3d("vCut");
}
else{
	return;
}

Cut cut(_Pt0, vCut);
for( int i=0;i<_Beam.length();i++ ){
	Beam bm = _Beam[i];
	bm.addTool(cut,2);
	cut.setMustCut(TRUE);
}





#End
#BeginThumbnail

#End
