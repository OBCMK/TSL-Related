#Version 7
#BeginDescription
Het maken van een doorsnede over een polylijn
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm");

//Display instellingen
Display disp3(3);  // Groen
Display disp6(6);  // Magenta

PropString Bijschrift (0, "A", "Bijschrift"); 
PropDouble Grootte (1, U(250),"Symbool grootte");
PropDouble Hoogte (2,U(10000),"Doorsnede hoogte");

Point3d ptSec;
Point3d ptLast;

if (_bOnInsert) {
// Zoek de elementen op die doorsneden worden
  PrEntity ssE("\nSelecteer de te doorsnijden elementen ",Element());
  while (ssE.go() && (ssE.set().length()>0)) {
    Entity ents[0];
    ents = ssE.set();
    for (int i=0; i<ents.length(); i++) {
      Element el = (Element)ents[i];
      _Element.append(el);
    } // end of for (int i=0; i<ents.length(); i++) {
  } // end of while (ssE.go() && (ssE.set().length()>0)) {
//reportNotice("\nAantal elementen :" + _Element.length());

// De punten opnemen die de doorsnedelijn moeten vormen en een orientatiepunt voor de zichtrichting
  _Pt0 = getPoint("\nSelecteer start punt");
  ptLast =_Pt0;
  while (1) {
    PrPoint ssP2("\nSelecteer volgend punt",ptLast); 
    if (ssP2.go()==_kOk) {	// do the actual query
      ptLast = ssP2.value();	// Zet het geselecteerde punt in ptLast
      _PtG.append(ptLast);	// Voeg het geselecteeerde punt toe aan de lijst van grippoints _PtG
    }
    else { break; }	// indien geen goede selectie stop while
  }
  showDialog(); 
  return;
} // end of if (_bOnInsert) {

//Punten corrigeren naar Z = 0
  if (_Pt0.Z() != 0) { _Pt0.setZ(0);}
  for(int i=0;i<_PtG.length();i++){
    if (_PtG[i].Z() != 0) { _PtG[i].setZ(0);}
  }

//Extra punten verzamelen en lijn tekenen
  PLine Lijn1(_ZW);
    Lijn1.addVertex(_Pt0);
    for(int i=0;i<_PtG.length();i++){
      Lijn1.addVertex(_PtG[i]);
      if (i == 0) { ptSec=_PtG[i]; }
      ptLast =_PtG[i];
    }
  disp3.draw(Lijn1);

//Vector richting van de lijn instellen
  Vector3d vcTmp(ptSec - _Pt0);
  Vector3d vcX = vcTmp.normal();
  Vector3d vcY = vcTmp.rotateBy(90, _ZW).normal();
  Vector3d vcZ = vcTmp.rotateBy(-90, vcY).normal();

// Plaats Bijschrift en symbolen
  Point3d ptS = _Pt0 - (Grootte * vcX); 
  Point3d ptE = ptLast  + (Grootte * vcX);
  if (Bijschrift !=""){
    disp6.textHeight(Grootte);
    disp6.draw(Bijschrift, ptS, vcX, vcY , 0, 0, 0);  // Tekst bij beginpunt
    disp6.draw(Bijschrift, ptE, vcX, vcY , 0, 0, 0);  // Tekst bij eindpunt
  }

// Cirkel bij beginpunt
  Point3d ptY1 = ptS -  (Grootte * vcY );
  Point3d ptY2 = ptS + (Grootte * vcY );
  PLine Lijn2( vcZ );
  Lijn2.addVertex(ptY1);
  Lijn2.addVertex(ptY2,1);
  Lijn2.addVertex(ptY1,1);
  disp3.draw(Lijn2);

//Richtingpijl bij beginpunt
  Point3d ptY21 = ptS - (Grootte * vcY);
  Point3d ptY22 = ptY21 + (Grootte * vcX) - (Grootte * vcY);
  Point3d ptY23 = ptY21 - (Grootte * vcX) - (Grootte * vcY);
  PLine Lijn21( ptY21, ptY22 );  disp6.draw(Lijn21);
  PLine Lijn22( ptY21, ptY23 );  disp6.draw(Lijn22);

// Cirkel bij eindpunt
  Point3d ptY3 = ptE -  (Grootte * vcY);
  Point3d ptY4 = ptE + (Grootte * vcY );
  PLine Lijn3( vcZ );
  Lijn3.addVertex(ptY3);
  Lijn3.addVertex(ptY4,1);
  Lijn3.addVertex(ptY3,1);
  disp3.draw(Lijn3);

//Richtingpijl bij eindpunt
  Point3d ptY31 = ptE - (Grootte * vcY);
  Point3d ptY32 = ptY31 + (Grootte * vcX) - (Grootte * vcY);
  Point3d ptY33 = ptY31 - (Grootte * vcX) - (Grootte * vcY);
  PLine Lijn31( ptY31, ptY32 );  disp6.draw(Lijn31);
  PLine Lijn32( ptY31, ptY33 );  disp6.draw(Lijn32);

// Een plane creëeren die het dak doorsnijdt
Point3d pnt1;
Point3d pnt2;
Point3d pnt3;
Plane pl[0];

    for(int i=0;i<_PtG.length();i++){
      if (i ==0) {
        pnt1 = _Pt0;
        pnt2 = _PtG[i];
        pnt3 = _PtG[i] + ( Hoogte * vcZ );
      }
      else{
        pnt1 = _PtG[i-1];
        pnt2 = _PtG[i];
        pnt3 = _PtG[i] + ( Hoogte * vcZ );
      }
      Plane plTmp(pnt1, pnt2, pnt3);
      pl.append(plTmp);
      pl[i].vis();
    }

/*
Beam arBms[0];

for (int e=0; e<_Element.length(); e++) {
  Element el = _Element[e];
  Beam arBm[] = el.beam();
  for (int b=0; b<arBm.length(); b++) {
    if (arBm[b].beamCode() == "Z"){
      arBm[b].setColor(50);
      arBms.append(arBm[b]);
	arBm[b].setInformation(arBms.length());
      double ptxBm = arBm[b].ptCen().X();
      double ptyBm = arBm[b].ptCen().Y();
      double ptzBm = arBm[b].ptCen().Z();
      double angBm = _YW.angleTo(arBm[b].vecX());
      reportNotice("\nNr: " + arBms.length() + " ptzBm: " + ptzBm  + " angBm: " + angBm + " ptxBm: " + ptxBm + " ptyBm: " + ptyBm );
    }
  }
}
*/

// De doorsnede lijn aan de geselecteerde elementen toekennen
for(int i=0;i<_Element.length();i++){
  assignToElementGroup(_Element[i], false, 11, 'Z');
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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
MZBDQ/I_70;3&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#E^Z_P!/
MZBDQ/I_70;3&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#E^Z_P!/
MZBDQ/I_70;3&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#E^Z_P!/
MZBDQ/I_70;3&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#E^Z_P!/
MZBDQ/I_70;3&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#E^Z_P!/
MZBDQ/I_70;3&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#E^Z_P!/
MZBDQ/I_70;3&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#E^Z_P!/
MZBDQ/I_70;3&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#E^Z_P!/
DZBDQ/I_70;3&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`/_9
`

#End
