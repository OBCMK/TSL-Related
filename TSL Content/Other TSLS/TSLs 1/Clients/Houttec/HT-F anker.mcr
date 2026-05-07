#Version 7
#BeginDescription
Deze tsl plaatst een F-Anker. Het anker is gekoppeld aan een balk.







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  Copyright (C) 2007 by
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
* Revised: Gerrit-Jan Brandriet 22.05.2007 (v1.0)
* Change:  First revision
*
* Revised: Anno Sportel 24.08.2007 (v1.1)
* Change:  Change size based on type
*			Export anchors to DxiEmetal Table of database
*
*/

Unit(1,"mm");

String arSType[] = {"A", "B", "C", "D", "E"};
PropString sAnchorType(0, arSType, T("Type"), 0);

double arDWMP[] = {U(80),U(80),U(80),U(30),U(10)};
double dWMP = arDWMP[arSType.find(sAnchorType,0)];
double arDLMP[] = {U(360),U(360),U(480),U(1500),U(10)};
double dLMP = arDLMP[arSType.find(sAnchorType,0)];

if(_bOnInsert){
  _Beam.append(getBeam(T("Select a beam")));
  _Pt0 = getPoint(T("Select a point"));
   
  return;
}

if (_Beam.length()==0){eraseInstance(); return;}

Beam bm = _Beam[0];

Vector3d vyBm = _Y0;
Vector3d vzBm = _Z0;
if (_Map.hasVector3d("vy"))
{  vyBm= _Map.getVector3d("vy");  }
Vector3d vxBm = vyBm.crossProduct(vzBm);


//set display for displaying text and cross
Display dp(-1);

double dMinHeight = U(92);
double dWidth = dWMP;
double dThick = U(8);
double dDepth = U(72);
double dHeight = U(100);
double dLength = dLMP;

//find point on the middle of the beam closest  to the beam
Line ln(bm.ptCen(), bm.vecX());
_Pt0 = ln.closestPointTo(_Pt0);

//define points for metalpart
Point3d ptBmBot = _Pt0 - vzBm * 0.5 * bm.dH(); //_ZW.vis(_Pt0);
Point3d ptBmFr = ptBmBot + vzBm * dMinHeight - vyBm  * 0.5 * bm.dW(); //_Y0.vis(_Pt0);
Point3d ptBmB = ptBmFr + vyBm  * bm.dW(); //vxBm.vis(_Pt0);
Point3d ptMpBot = ptBmFr - vzBm * dHeight;

//draw metalpart
MetalPart mpBmBot(ptBmBot, vxBm, vyBm , vzBm, dWidth, dDepth, dThick, 0, 0, -1);
MetalPart mpBmFr(ptBmFr, vxBm, vyBm , vzBm, dWidth, dThick, dHeight, 0, -1, -1); 
MetalPart mpBmB(ptBmB, vxBm, vyBm , vzBm, dWidth, dThick, dHeight, 0, 1, -1);
MetalPart mpMpBot(ptMpBot, vxBm, vyBm , vzBm, dWidth, dLength, dThick, 0, 1, 1);

//Place text with type of F-Anker
dp.textHeight(11);
dp.draw(sAnchorType, ptBmBot + vyBm * bm.dH(), vxBm, -vyBm, 2,0);

Group arGroup[] = bm.groups();
for( int i=0;i<arGroup.length();i++ ){
	arGroup[i].addEntity(_ThisInst);
}
exportToDxi(TRUE);
dxaout("TYPE",sAnchorType);









#End
#BeginThumbnail









#End
