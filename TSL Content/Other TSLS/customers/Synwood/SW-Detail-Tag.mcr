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
*  Copyright (C) 2007 by
*  Van Aarsen Automatisering Services
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from Van Aarsen Automatisering Services, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Harold van Aarsen 2008-03-12 (v.1.0);
* Change: First revision
*
*/

//script uses millimeters
Unit(1,"mm");

String arSDirection[] = {"Element","Lijn"};
String arSOrientation[] = {"Horizontaal","Vertikaal","Willekeurig"};

PropString		sText			(0,	"Detail"		,"Detail tekst");
PropString		sDirection		(1, arSDirection	,"Tekst richting",0);
PropString		sOrientation	(2, arSOrientation	,"Lijn richting",0);
PropString		sDimStyle		(3,	_DimStyles	,"Dimstijl",0);
PropDouble	dOffset			(4, 25				,"Offset Tekst");
PropInt			iColor			(5, 12				,"Kleur");
PropDouble	dLineLength	(6, 250				,"Minimale lijnlengte");

if(_bOnInsert){
	_Element.append(	getElement("Selecteer een element"));
	_Pt0 = getPoint("Selecteer een invoeg punt");
	_PtG.append(getPoint("Selecteer richting"));
	showDialogOnce();
	return;
}

//Check if there is an element selected.
if(_Element.length()==0){ eraseInstance();return; }

//Check if there is an extra point selected.
if(_PtG.length()==0){ eraseInstance();return; }

//Assign to locally declared Element; el.
Element el = _Element[0];

//Declare and initialize vectors.
Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d vz = el.vecZ();

assignToElementGroup(el, TRUE, 0, 'I');

//Set the el.ptOrg() to the center of the element
Point3d ptEl = el.ptOrg() - (0.5 * el.zone(0).dH() * vz);

//Place _Pt0 and _PtG[0] on the center line of the element
_Pt0 = _Pt0 + ( (vz.dotProduct(ptEl - _Pt0)) * vz );
_PtG[0] = _PtG[0] + ( (vz.dotProduct(ptEl - _PtG[0])) * vz );

if ( sOrientation == "Horizontaal" ) {
	double dl = vx.dotProduct(_Pt0 - _PtG[0]);
	if ( dl > -dLineLength && dl < dLineLength ) { 
		_PtG[0] = _Pt0 + ( dLineLength * vx );
	} else {
		_PtG[0] = _PtG[0] + ( (vy.dotProduct(_Pt0 - _PtG[0])) * vy );
	}
} else if  ( sOrientation == "Vertikaal" ) {
	double dl = vy.dotProduct(_Pt0 - _PtG[0]);
	if ( dl > -dLineLength && dl < dLineLength ) { 
		_PtG[0] = _Pt0 + ( dLineLength * vy );
	} else {
		_PtG[0] = _PtG[0] + ( (vx.dotProduct(_Pt0 - _PtG[0])) * vx );
	}
} else {
	double dl = (_Pt0 - _PtG[0]).length();
	if ( dl > -dLineLength && dl < dLineLength ) { 
		double dAngle = vx.angleTo(Line (_Pt0, _PtG[0]).vecX(),vz);
		Vector3d vTx = vx.rotateBy(dAngle,vz);
		_PtG[0] = _Pt0 + ( dLineLength * vTx );
	}
}

//Define display
Display disp(4);
disp.dimStyle(sDimStyle);
disp.color(iColor);
disp.elemZone(el,0,'Z');

//Draw the line
PLine ln(_Pt0, _PtG[0]);
disp.draw(ln);

//Draw the text
double dx = vx.dotProduct(_Pt0 - _PtG[0] );	
double dy = vy.dotProduct(_Pt0 - _PtG[0] );

if ( sDirection == "Element" ) {
	int iFlagX = 0;	if ( dx < 0 ) { iFlagX = 1; } else { iFlagX = -1; }
	int iFlagY = 1;	if ( dy < 0 ) { iFlagY = -1; } else { iFlagY = 1; }
	Point3d ptT = _Pt0 + ( iFlagY * dOffset * vy );
	disp.draw(sText, ptT, vx, vy , iFlagX, iFlagY, _kDevice);	
} else {
	double dAngle = vx.angleTo(Line (_Pt0, _PtG[0]).vecX(),vz);
	Vector3d vTx = vx.rotateBy(dAngle,vz); 
	Vector3d vTy;
	if ( dx < 0 ) { vTy = vTx.rotateBy(90, vz); } else { 	vTy = vTx.rotateBy(-90, vz); }
	Point3d ptT = _Pt0 + ( dOffset * vTy );
	disp.draw(sText, ptT, vTx, vTy , 1, 1, _kDevice);	
}

//For debugging purpose only. Draw entities.
if(_bOnDebug){
  Beam arBm[] = el.beam();
  Display dpDebug(32);
  for(int i=0; i<arBm.length(); i++){
    dpDebug.draw(arBm[i].realBody());
  }
  Sheet arSh[] = el.sheet();
  for(int i=0; i<arSh.length(); i++){
    if(arSh[i].myZoneIndex() == 1){
      dpDebug.color(5);
      dpDebug.draw(arSh[i].realBody());
    }
    else if(arSh[i].myZoneIndex() == -1){
      dpDebug.color(2);
      dpDebug.draw(arSh[i].realBody());
    }
  }
}

#End
#BeginThumbnail

#End
