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
*  Copyright (C) 2004 by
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
* Revised: Anno Sportel 040901
* Change:  First revision
*
*/

Unit(1,"mm");

//Insert
if(_bOnInsert){
  _Element.append(getElement(T("Select an element")));
  return;
}

if(_Element.length()==0){eraseInstance(); return;}

if(_bOnElementDeleted )eraseInstance();

//set marble diamter
setMarbleDiameter(U(1));

//Current element
Element el = _Element[0];
//Coordsys of current element
CoordSys csEl = el.coordSys();

double dElH = el.zone(0).dH() + el.zone(1).dH() + el.zone(-1).dH();

ElemItem item(1, T("HOUTDRAADBOUT"), el.ptOrg() + csEl.vecZ() * dElH, -csEl.vecZ(), _Map);
item.setShow(_kYes);
el.addTool(item);

_Pt0 = el.ptOrg();

#End
#BeginThumbnail



#End
