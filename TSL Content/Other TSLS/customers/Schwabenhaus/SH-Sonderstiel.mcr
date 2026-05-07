#Version 7
#BeginDescription
Create a connection between two walls. The angle between the walls is 45 or 60 degrees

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
* Revised: Anno Sportel 040211
* Change:  First revision
*
* Revised: Anno Sportel 040211
* Change:  Apply cuttingBodyon sheeting
*
* Revised: Anno Sportel 040707
* Change:  Circle for insertion point
*
* Revised: Anno Sportel 041026
* Change:  Make tsl work for inner and outer corners
*/

//Script uses mm
Unit(1,"mm");

//What kind of extrusionprofile is needed? Set properties accordingly
String  arSType[] = {"AW Putz 60","AW Putz 45","IW 12,5cm 120","IW 12,5cm 135"};
int arNType[] = {0,1,2,3};
double arDAngle[] = {60,67.5,60,67.5};
PropString strType(0,arSType,T("Type"),0);
int index = arSType.find(strType,0);
int nType = arNType[index];
double dAngle = arDAngle[index];

String arSExtrProfile[] = {"Aussenkeil_60","Aussenkeil_45","Innenkeil_120","Innenkeil_135°"};
String strExtrProfile = arSExtrProfile[nType];

//Insert done in script
if(_bOnInsert){
  //Two walls needed.
  _Element.append(getElement(T("Select first wall")));
  _Element.append(getElement(T("Select second wall")));

  //Determine _Pt0
  Point3d ptOrg0 = _Element[0].ptOrg() - (0.5*_Element[0].zone(0).dH())*_Element[0].vecZ();
  Point3d ptOrg1 = _Element[1].ptOrg() - (0.5*_Element[1].zone(0).dH())*_Element[1].vecZ();
  Line ln(ptOrg0,_Element[0].vecX());
  _Pt0 = ln.intersect(Plane(ptOrg1, _Element[1].vecZ()),0);

  //Show dialog. Specify corner-type
  showDialog();

  //return to drawing. _bOnInsert is set to FALSE.
  return;
}

//Check if there are two elements selected. If not: return to drawing and erase tsl form DB
if(_Element.length()<2){eraseInstance();return;}

//clear map
if( _Map.hasEntity("bmExtrProfile") ){
  Entity ent = _Map.getEntity("bmExtrProfile");
  //erase beam.
  ent.dbErase();
}
_Map = Map();

//declare two elements
Element el0;
Element el1;
//Make the right element el0.
if( _Element[0].vecX().dotProduct(_Element[1].ptOrg() - _Element[0].ptOrg()) < 0 ){
  el1 = _Element[0];
  el0 = _Element[1];
}
else{
  el0 = _Element[0];
  el1 = _Element[1];
}

// Define a coordinate system. Based on the element, through _Pt0
CoordSys csEl0 = el0.coordSys();
CoordSys csEl1 = el1.coordSys();
// Add this TSL tozone Z0
assignToElementGroup(el0,TRUE,0,'Z');
Display dp(-1);
//dp.draw(scriptName(),_Pt0, _XW,_YW,0,0);

//beam which will be created.
Beam bm;
double dBmX;
double dBmY;
double dBmZ;

//Loop over all genbeams
//Find the beam closest to _Pt0.
GenBeam arGBm[] = el0.genBeam();
int nMinXSet = FALSE;
double dMinX;
int nIndexX = -1;
int nMinMaxYSet = FALSE;
double dMinY;
double dMaxY;
for(int i=0; i<arGBm.length(); i++){
  if( arGBm[i].bIsKindOf(Beam()) ){
    double dDistX = abs(csEl0.vecX().dotProduct(_Pt0 - arGBm[i].ptCen()));
    if( !nMinXSet ){
      nMinXSet = TRUE;
      dMinX = dDistX;
      nIndexX = i;
    }
    else{
      if( dMinX-dDistX > U(0.05) ){
        dMinX = dDistX;
        nIndexX = i;
      }
    }
  }
  Point3d arPts[] = Body(arGBm[i].realBody()).allVertices();
  for(int j=0; j<arPts.length(); j++){
    double dDistY = csEl0.vecY().dotProduct(arPts[j] - el0.ptOrg());
    if( !nMinMaxYSet ){
      nMinMaxYSet = TRUE;
      dMinY = dDistY;
      dMaxY = dDistY;
    }
    else{
      if( dMinY-dDistY > U(0.05) ){
        dMinY = dDistY;
      }
      if( dDistY-dMaxY > U(0.05) ){
        dMaxY = dDistY;
      }
    }
  }
}
dBmX = dMaxY - dMinY;

//Loop over all beams of element 1
//Find beam closest to _Pt0.
Beam arBm1[] = el1.beam();
int nMinXSet1 = FALSE;
double dMinX1;
int nIndexX1 = -1;
for(int i=0; i<arBm1.length(); i++){
  double dDistX = abs(csEl1.vecX().dotProduct(_Pt0 - arBm1[i].ptCen()));
  if( !nMinXSet1 ){
    nMinXSet1 = TRUE;
    dMinX1 = dDistX;
    nIndexX1 = i;
  }
  else{
    if( dMinX1-dDistX > U(0.05) ){
      dMinX1 = dDistX;
      nIndexX1 = i;
    }
  }
}

//determine what kind of angle we are dealing with.
int nInvert = 1;
double d = csEl0.vecY().dotProduct( csEl1.vecZ().crossProduct(csEl0.vecZ()) );
if( csEl0.vecY().dotProduct( csEl1.vecZ().crossProduct(csEl0.vecZ()) ) < 0 ){
  nInvert = -1;
}

//Calculate dimensions of the beam.
Point3d ptEnd0 = arGBm[nIndexX].ptCen() +
                (0.5*el0.dBeamHeight())*csEl0.vecX() -
                (nInvert*0.5*el0.dBeamWidth())*csEl0.vecZ();
Point3d ptEnd1 = arBm1[nIndexX1].ptCen() -
                (0.5*el1.dBeamHeight())*csEl1.vecX() -
                (nInvert*0.5*el1.dBeamWidth())*csEl1.vecZ();

dBmY = abs(csEl0.vecZ().dotProduct((ptEnd1 + nInvert*csEl1.vecZ()*el1.zone(0).dH()) - ptEnd0));
dBmZ = abs(csEl0.vecX().dotProduct(ptEnd1 - ptEnd0));

//Create beam
bm.dbCreate(ptEnd0,csEl0.vecY(),nInvert * csEl0.vecZ(),csEl0.vecX(),dBmX,dBmY,dBmZ,0,1,1);
//Apply extrusion profile to beam.
bm.setExtrProfile(strExtrProfile);
//Add beam to map
_Map.setEntity("bmExtrProfile",bm);

//Define cuts for cuttingthe sheeting
Cut cut0(_Pt0,nInvert * csEl0.vecX().rotateBy(dAngle,nInvert * csEl0.vecY()).crossProduct(csEl0.vecY()));
Sheet arSh0[] = el0.sheet();
for(int i=0;i<arSh0.length();i++){
  arSh0[i].addTool(cut0);
}
Cut cut1(_Pt0,nInvert * csEl1.vecX().rotateBy(-dAngle,nInvert * csEl1.vecY()).crossProduct(csEl1.vecY()));
Sheet arSh1[] = el1.sheet();
for(int i=0;i<arSh1.length();i++){
  arSh1[i].addTool(cut1);
}

//Debug only
if(_bOnDebug){
  Beam arBeams[] = el0.beam();
  arBeams.append( el1.beam() );
  dp.color(32);
  for(int i=0;i<arBeams.length();i++){
    if(i==7){
      dp.color(2);
      dp.draw( Body(arBeams[i].realBody()) );
      dp.color(32);
      continue;
    }
    dp.draw( Body(arBeams[i].realBody()) );
  }
}

//Draw a circle
PLine pl0(_ZW);
pl0.createCircle (_Pt0,_ZW,U(5));
dp.draw(pl0);


#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
C0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`_]D`
`



#End
