#Version 7
#BeginDescription
This tsl inserts UN-Frees-01, UN-Frees-02, ....UN-Frees-05. After that this tsl is erased.
This tsl is called bij the DSP-details.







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

PropDouble dAngle1(0,U(270),"Angle1");
PropDouble dAngle2(1,U(180),"Angle2");

PropDouble dWidthX(2,U(0),"WidthX");
PropDouble dWidthY(3,U(60), "WidthY");

if(_bOnInsert){
  _Element.append(getElement(T("Select an element")));
  _Pt0 = getPoint(T("Select a point."));
  _PtG.append(getPoint(T("Select a second  point.")));
  return;
}

if(_Element.length()==0){eraseInstance(); return;}

if(_bOnElementDeleted){eraseInstance();return;}

setMarbleDiameter(U(1));

Element el = _Element[0];

//assign this tsl to the element. 
assignToElementGroup(el);

CoordSys csEl = el.coordSys();
_PtG.setLength(2);

//int nSide = -1;
//if( csEl.vecX().dotProduct(_PtG[0] - _Pt0) > 0 ) nSide = 1;

Vector3d vLine(_PtG[0] - _Pt0);
vLine.normalize();
Vector3d vY = csEl.vecZ();
Vector3d vX = vLine.crossProduct(vY);

_PtG[1] = _Pt0 + vX * dWidthX + vY * dWidthY; 



#End
#BeginThumbnail







#End
