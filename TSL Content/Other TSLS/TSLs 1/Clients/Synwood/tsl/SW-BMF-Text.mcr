#Version 7
#BeginDescription








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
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
* Revised: Anno Sportel 050411 (v1.01)
* Change: First revision
*
* Revised: Anno Sportel 060223 (v1.02)
* Change: Translate tsl
*
*/

//script uses millimeters
Unit(1,"mm");

PropString sDimStyle(0,_DimStyles, T("Dimension style"));

String arSTxt[] = {"BMF", "2xBMF"};
PropString sTxt(1,arSTxt,T("Tekst"));

//Insert
if(_bOnInsert){
  //Select a side
  _PtG.append(getPoint(T("Selecteer een punt")));
}

int nSide = 1; //default
if(_Map.hasInt("Side")){
  nSide = _Map.getInt("Side");
}

Display dp(-1);
dp.dimStyle(sDimStyle);
dp.draw(sTxt, _Pt0, _XW, _YW, nSide, 1, _kDeviceX);









#End
#BeginThumbnail


#End
