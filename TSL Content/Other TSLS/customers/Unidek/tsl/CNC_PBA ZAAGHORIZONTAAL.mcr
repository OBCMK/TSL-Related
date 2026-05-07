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
* Revised: Anno Sportel 041020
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

String strScriptName = "UN-PbaZaagHorizontaal"; // name of the script
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);

Beam lstBeams[0];
Element lstElements[0];
Point3d lstPoints[0];

int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

lstElements.append(el);    

lstPoints.append(_Pt0);
lstPoints.append(_PtG[0]);
lstPoints.append(_PtG[1]);

TslInst unPbaZaagHorizontaal;
unPbaZaagHorizontaal.dbCreate(strScriptName, vecUcsX, vecUcsY, lstBeams, lstElements, lstPoints, 
                              lstPropInt, lstPropDouble, lstPropString ); // create new instance

PLine pl(_PtG[0], _Pt0);
pl.addVertex(_PtG[1]);
Display dp(30);
dp.draw(pl);

_Pt0.vis(1);
_PtG[0].vis(2);
_PtG[1].vis(4);

//job done
eraseInstance();
#End
#BeginThumbnail

#End
