#Version 7
#BeginDescription
Doel:
Deze TSL is een F-Anker geplaatst door UN-F-Ankers-plaatsen. Deze TSL heeft een grippoint. Met dit grippoint kan het F-Anker nog verplaatst langs de balk # verplaatst worden.
De F-Ankers worden, zonder hun bevestigingsmateriaal, geëxporteerd naar de DXA, en kunnen dus ook in de database uitgelezen worden (bijv. # materiaallijsten).
 
Variabelen in OPM:
-. Type (welke ankers moeten geplaatst worden?)
-. Teken F-Anker of kruis.

Werking
Deze TSL wordt automatisch ingevoegd door UN-F-Ankers-plaatsen, maar kan echter handmatig ingevoerd worden.
Bij handmatig invoegen dienen de volgende handelingen uitgevoerd te worden:
Selecteer een element. Selecteer vervolgens een punt. De TSL projecteert het punt loodrecht op de muurplaat en plaatst hier vervolgens een F-Anker.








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
* Revised: Anno Sportel 040723
* Change:  First revision
*
*/

Unit(1,"mm");

String arSType[] = {"F-Anker 100 hoog", "F-Anker 200 hoog", "F-Anker 300 hoog"};
String arSArtNr[] = {"34F100", "34F200", "44F300"};
int arNType[] = {1, 2, 3};
PropString sType(0, arSType, T("Type"),0);
int nType = arNType[arSType.find(sType,0)];
String sArtNr = arSArtNr[arSType.find(sType,0)];

String arSMp[] = {T("F-Anker"),T("Cross")};
int arNMp[] = {TRUE, FALSE};
PropString sMp(1, arSMp, T("Draw F-Anker or cross"),0);
int nMp = arNMp[arSMp.find(sMp,0)];

if(_bOnInsert){
  _Beam.append(getBeam(T("Select a beam")));
  _Pt0 = getPoint(T("Select a point"));
  _PtG.append(getPoint(T("Select point inside")));
 
  return;
}

if(_PtG.length()==0 || _Beam.length()==0){eraseInstance(); return;}

Beam bm = _Beam[0];

assignToElementGroup(bm.element());
assignToElementFloorGroup(bm.element());
exportToDxi(TRUE);
dxaout("ARTIKELNUMMER",sArtNr);

Line ln(bm.ptCen(), bm.vecX());
Line lnDir(_Pt0, bm.vecY());
_Pt0 = ln.closestPointTo(_Pt0);
_PtG[0] = lnDir.closestPointTo(_PtG[0]);

Vector3d vDir(_PtG[0] - _Pt0);
Vector3d vy = bm.vecD(vDir);
Vector3d vz = bm.vecZ();
if( _ZW.dotProduct(bm.vecZ()) < 0 ){
  vz = -bm.vecZ();
}
Vector3d vx = vy.crossProduct(vz);

////visualize vectors and points
//vx.vis(bm.ptCen(),1);
//vy.vis(bm.ptCen(),3);
//vz.vis(bm.ptCen(),150);
//_Pt0.vis();
//_PtG[0].vis(2);

//set display for displaying text and cross
Display dp(-1);
if( nMp ){
  //draw metalpart
  double dMinHeight = U(92);
  double dWidth = U(80);
  double dThickness = U(8);
  double dDepth = U(72);
  double dHeight;
  if( nType == 1){
    dHeight = U(100);
  }
  else if( nType == 2){
    dHeight = U(200);
  }
  else if( nType == 3){
    dHeight = U(300);
  }
  double dLength = U(310);

  Point3d ptBmBot = _Pt0 - vz * 0.5 * bm.dH();
  Point3d ptBmFr = ptBmBot + vz * dMinHeight - vy * 0.5 * bm.dW();
  Point3d ptBmB = ptBmFr + vy * bm.dW();
  Point3d ptMpBot = ptBmFr - vz * dHeight;
  MetalPart mpBmBot(ptBmBot, vx, vy, vz, dWidth, dDepth, dThickness, 0, 0, -1);
  MetalPart mpBmFr(ptBmFr, vx, vy, vz, dWidth, dThickness, dHeight, 0, -1, -1);
  MetalPart mpBmB(ptBmB, vx, vy, vz, dWidth, dThickness, dHeight, 0, 1, -1);
  MetalPart mpMpBot(ptMpBot, vx, vy, vz, dWidth, dLength, dThickness, 0, 1, 1);
}
else{
  //display cross instead of metalpart.
  PLine pl1( _Pt0 - vx.rotateBy(45,vz) * 0.5 * bm.dW()/sin(45), _Pt0 + vx.rotateBy(45,vz) * 0.5 * bm.dW()/sin(45) );
  PLine pl2( _Pt0 - vx.rotateBy(135,vz) * 0.5 * bm.dW()/sin(45), _Pt0 + vx.rotateBy(135,vz) * 0.5 * bm.dW()/sin(45) );
  PLine pl3( _Pt0 - vy.rotateBy(45,vx) * 0.5 * bm.dW()/sin(45), _Pt0 + vy.rotateBy(45,vx) * 0.5 * bm.dW()/sin(45) );
  PLine pl4( _Pt0 - vy.rotateBy(135,vx) * 0.5 * bm.dW()/sin(45), _Pt0 + vy.rotateBy(135,vx) * 0.5 * bm.dW()/sin(45) );
  dp.draw(pl1);
  dp.draw(pl2);
  dp.draw(pl3);
  dp.draw(pl4);
}

//Place text with type of F-Anker
dp.textHeight(11);
dp.draw(sType, _Pt0 + vy * bm.dW(), vy, -vx, 1,0);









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
M!0`4`%`!0`^)-S>PZU,G9#2N6:S-`H`*`"@!"<"@".J)"@`H`C)R<U1(4P"@
M`H`*``#)H`:QR?84(&)3$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`%I%V+C\ZR;N:)6'4AA0`4`%`$;')JD)B4"
M"@!KGM^=-"8VJ$%`!0`4`%``3@>YH`93$%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$T*?Q'\*B3Z%174FJ"PH`*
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
CH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`_]D`
`









#End
