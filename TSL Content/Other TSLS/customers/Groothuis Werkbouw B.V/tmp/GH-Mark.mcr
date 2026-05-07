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
* Revised: Anno Sportel 060127
* Change:  First revision
*
*/

Unit(1,"mm");

if(_bOnInsert){
	_Pt0 = getPoint(T("Select an insert point"));
	_Beam.append(getBeam(T("Select a beam")));
	
	return;
}

if( _Beam.length() == 0 ){eraseInstance(); return;}

Beam bm = _Beam[0];
Vector3d vMark;

if( _Map.hasVector3d("vMark") ){
	vMark = _Map.getVector3d("vMark");
}
else{
	return;
}

Mark mark(_Pt0, vMark);
bm.addTool(mark);

Display dp(-1);


#End
#BeginThumbnail

#End
