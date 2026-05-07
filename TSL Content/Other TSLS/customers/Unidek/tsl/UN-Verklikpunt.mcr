#Version 7
#BeginDescription
Doel:
Deze TSL plaatst een symbool op het verklikpunt. Het verklikpunt wordt bepaald door het snijpunt van de buitenkant van zone 1 of 6 met de afschuining aan # het einde van het element. 
 
Variabelen in OPM:
-. Geen

Werking
Deze TSL wordt automatisch ingevoegd door UN-Master, maar kan echter handmatig ingevoerd worden.
Bij handmatig invoegen dienen de volgende handelingen uitgevoerd te worden:
Selecteer één of meerdere elementen. De TSL wordt uitgevoerd op de geselecteerde elementen.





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
* Revised: Anno Sportel 040716
* Change:  First revision
*
*/

Unit(1,"mm");

if(_bOnInsert){
  _Element.append(getElement(T("Select an element")));
}

if(_Element.length()==0){ eraseInstance(); return; }

if(_bOnElementDeleted){eraseInstance();return;}

setMarbleDiameter(U(1));

Element el = _Element[0];
CoordSys csEl = el.coordSys();

assignToElementGroup(el);

_Pt0 = el.ptOrg();
_PtG.setLength(0);

Point3d ptLine = el.ptOrg() - csEl.vecZ() * (el.zone(0).dH() + el.zone(-1).dH());
Line ln(ptLine, csEl.vecY());

Beam arBm[] = el.beam();
for(int i=0; i<arBm.length(); i++){
  if( !arBm[i].vecX().isPerpendicularTo(el.vecX()) ){
    continue;
  }
  //vertical beam
  String sCut;
  String sAngle;
  double dAngle;
  String sAngleSnd;
  double dAngleSnd;
  if( arBm[i].vecX().isCodirectionalTo(el.vecY()) ){
    //get the angle of the beam on the positive side of the beam Add a ">" sign to it (this is the token).
    sCut = arBm[i].strCutP() + ">";
    //filter the angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
    sAngle = sCut.token(0,">");
    //Convert angle to double
    dAngle = sAngle.atof();
    //filter the second angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
    sAngleSnd = sCut.token(1,">");
    //Convert angle to double
    dAngleSnd = sAngleSnd.atof();

    if(abs(dAngle > 0) && dAngleSnd == 0){
      Point3d ptBmMax = arBm[i].ptRef() + arBm[i].vecX() * arBm[i].dLMax();ptBmMax.vis();
      ptBmMax = ptBmMax - arBm[i].vecX() * 0.5 * arBm[i].dH() * tan(dAngle);
      Point3d ptDim = ln.intersect(Plane(ptBmMax, arBm[i].vecX().rotateBy(dAngle, -csEl.vecX())),0);ptDim.vis(3);
      Plane pn(ptBmMax, arBm[i].vecX().rotateBy(dAngle, -csEl.vecX()));pn.vis(1);
      _PtG.append(ptDim);
    }
  }
  else{
    //get the angle of the beam on the negative side of the beam Add a ">" sign to it (this is the token).
    sCut = arBm[i].strCutN() + ">";
    //filter the angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
    sAngle = sCut.token(0,">");
    //Convert angle to double
    dAngle = sAngle.atof();
    //filter the second angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
    sAngleSnd = sCut.token(1,">");
    //Convert angle to double
    dAngleSnd = sAngleSnd.atof();

    if(abs(dAngle > 0) && dAngleSnd == 0){
      Point3d ptBmMin = arBm[i].ptRef() + arBm[i].vecX() * arBm[i].dLMax();
      ptBmMin = ptBmMin - arBm[i].vecX() * 0.5 * arBm[i].dD(csEl.vecZ())*tan(dAngle);
      Point3d ptDim = ln.intersect(Plane(ptBmMin, arBm[i].vecX().rotateBy(dAngle, -csEl.vecX())),0);
      _PtG.append(ptDim);
    }
  }
}

Sheet arSh[]= el.sheet();
Point3d ptTop;
Body arBd[0];
for(int i=0;i<arSh.length();i++){
  if(arSh[i].myZoneIndex() == -1){
    arBd.append(arSh[i].realBody());
  }
  else if(arSh[i].myZoneIndex() == 1){
    Body bdSh(arSh[i].envelopeBody());
    Point3d arPtSh[] = bdSh.extremeVertices(csEl.vecY());
    if(arPtSh.length()==0){
      reportNotice("\nError!\nExtreme points of sheet in zone 1 cannot be calculated!");
      return;
    }
    int nPtTop = FALSE;
    double dMax;
    for(int j=0; j<arPtSh.length();j++){
      double dDist = abs(csEl.vecY().dotProduct(el.ptOrg() - arPtSh[j]));
      if( !nPtTop ){
        ptTop = arPtSh[j];
        nPtTop = TRUE;
        dMax = dDist;
      }
      else{
        if(dDist > dMax){
          ptTop = arPtSh[j];
          dMax = dDist;
        }
      }
    }
  }
}

Point3d ptsMinX[0];
Point3d ptsMaxX[0];
Point3d ptsMinY[0];
Point3d ptsMaxY[0];
   
double dMinX;
double dMaxX;
double dMinY;
double dMaxY;

int boundXSet = FALSE;  
int boundYSet = FALSE;
for (int i=0; i<arBd.length();i++){
  /*  
  if (_bOnDebug) {
    Body drBd = arBd[i];
    drBd.transformBy(ms2ps);
    dp.color(3);
    dp.draw(drBd);
  }
  */
  Point3d pts[] = arBd[i].allVertices();
  for (int j=0;j<pts.length();j++){
    //Place all points in the same plane
    double dCorr = csEl.vecZ().dotProduct(pts[j]-el.ptOrg());
    pts[j] = pts[j]-dCorr*csEl.vecZ();
    
    double dDist = csEl.vecX().dotProduct(pts[j]-el.ptOrg());
    if(!boundXSet){
      boundXSet = TRUE;
      dMinX = dDist;
      dMaxX = dDist;
      ptsMinX.append(pts[j]);
      ptsMaxX.append(pts[j]);
    }
    else{
      if( (dDist - dMinX)<=0.05 && (dDist - dMinX)>=-0.05 ){ //is dDist between -0.05 and 0.05?
        ptsMinX.append(pts[j]);
      }
      if( (dDist - dMaxX)<=0.05 && (dDist -dMaxX)>=-0.05 ){
        ptsMaxX.append(pts[j]);
      }
      else if( (dDist - dMinX)<-0.05 ){
        dMinX = dDist;
        ptsMinX.setLength(0);
        ptsMinX.append(pts[j]);
      }
      else if( (dDist - dMaxX)>0.05 ){
        dMaxX = dDist;
        ptsMaxX.setLength(0);
        ptsMaxX.append(pts[j]);
      }
      else{
      }
    }
  
    dDist = csEl.vecY().dotProduct(pts[j]-el.ptOrg());
    if(!boundYSet){
      boundYSet = TRUE;
      dMinY = dDist;
      dMaxY = dDist;
      ptsMinY.append(pts[j]);
      ptsMaxY.append(pts[j]);
    }
    else{
      if( (dDist - dMinY)<=0.05 && (dDist - dMinY)>=-0.05 ){
        ptsMinY.append(pts[j]);
      }
      if( (dDist - dMaxY)<=0.05 && (dDist - dMaxY)>=-0.05 ){
        ptsMaxY.append(pts[j]);
      }
      else if( (dDist - dMinY)<-0.05 ){
        dMinY = dDist;
        ptsMinY.setLength(0);
        ptsMinY.append(pts[j]);
      }
      else if( (dDist - dMaxY)>0.05 ){
        dMaxY = dDist;
        ptsMaxY.setLength(0);
        ptsMaxY.append(pts[j]);
      }
      else{
      }
    }
  }
}
Point3d ptMinXMinY;
Point3d ptMinXMaxY;

double dMin;
double dMax;
 
int boundSet = FALSE;
for(int i=0;i<ptsMinX.length();i++){
  double dDist = ptsMinX[i].dotProduct(csEl.vecY());
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMinXMinY = ptsMinX[i];
    ptMinXMaxY = ptsMinX[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMinXMinY = ptsMinX[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMinXMaxY = ptsMinX[i];
    }
    else{
    }
  }
}

Point3d ptMaxXMinY;
Point3d ptMaxXMaxY; 
boundSet = FALSE;
for(int i=0;i<ptsMaxX.length();i++){
  double dDist = ptsMaxX[i].dotProduct(csEl.vecY());
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMaxXMinY = ptsMaxX[i];
    ptMaxXMaxY = ptsMaxX[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMaxXMinY = ptsMaxX[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMaxXMaxY = ptsMaxX[i];
    }
    else{
    }
  }
}

Point3d ptMinYMinX;
Point3d ptMinYMaxX;
boundSet = FALSE;
for(int i=0;i<ptsMinY.length();i++){
  double dDist = ptsMinY[i].dotProduct(csEl.vecX());
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMinYMinX = ptsMinY[i];
    ptMinYMaxX = ptsMinY[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMinYMinX = ptsMinY[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMinYMaxX = ptsMinY[i];
    }
    else{
    }
  }
}

Point3d ptMaxYMinX;
Point3d ptMaxYMaxX;
boundSet = FALSE;
for(int i=0;i<ptsMaxY.length();i++){
  double dDist = ptsMaxY[i].dotProduct(csEl.vecX());
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMaxYMinX = ptsMaxY[i];
    ptMaxYMaxX = ptsMaxY[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMaxYMinX = ptsMaxY[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMaxYMaxX = ptsMaxY[i];
    }
    else{
    }
  }
}

Vector3d vLeftTop(ptMaxYMinX - ptMinXMaxY);
Vector3d vRightTop(ptMaxYMaxX - ptMaxXMaxY);
int nLeft = FALSE;
int nRight = FALSE;

if(vLeftTop.length() > U(0.5)){
  nLeft = TRUE;
}
else if(vRightTop.length() > U(0.5)){
  nRight = TRUE;
}

if(vLeftTop.length() > U(1)){
  Line ln(ptMaxYMinX, vLeftTop);
  Point3d ptDim = ln.intersect(Plane(ptTop, csEl.vecY()),0);
  if( nLeft ){
    for(int i=0; i<_PtG.length(); i++){
      _PtG[i] = _PtG[i] + csEl.vecX() * csEl.vecX().dotProduct(ptDim - _PtG[i]);
    }
  }
  _PtG.append(ptDim);
}

if(vRightTop.length() > U(1)){
  Line ln(ptMaxYMaxX, vRightTop);
  Point3d ptDim = ln.intersect(Plane(ptTop, csEl.vecY()),0);
  if( nRight ){
    for(int i=0; i<_PtG.length(); i++){
      _PtG[i] = _PtG[i] + csEl.vecX() * csEl.vecX().dotProduct(ptDim - _PtG[i]);
    }
  }
  _PtG.append(ptDim);
}

if(_PtG.length() > 0){
  _Pt0 = _PtG[0];
}

//Display dp(-1);
//dp.draw(scriptName(),ptLine,_XW,_YW,0,0);

if(_bOnDebug){
//Debug
ln.vis(1);
Display dp(-1);
dp.color(32);
for(int i=0;i<arBm.length();i++){
if(arBm[i].beamCode() == "SCHARNIER") continue;
  dp.draw(Body(arBm[i].realBody()));
}
Sheet arS1[] = el.sheet(1);
dp.color(2);
dp.draw(Body(arS1[0].realBody()));

Sheet arS6[] = el.sheet(-1);
dp.color(5);
dp.draw(Body(arS6[0].realBody()));


}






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
M!0`4`%`!0`4`20Q-,^%Z=SZ4F[`:4<:QH%4<?SK,8ZD`4;@%,`H`*`,RX_U[
M_6M([`R*F(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"2&)IGPO3N?2DW8#2CC6-`JCC^=9C
M'4@"C<`I@%`!0`4`9EQ_KW^M:1V!D5,04`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`20Q-,^%Z=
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
("@`H`*``_]D"
`








#End
