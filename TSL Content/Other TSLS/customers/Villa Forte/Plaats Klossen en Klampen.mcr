#Version 7
#BeginDescription
Routine voor het plaatsen van Klossen en Klampen

Auteur : H.D. van Aarsen
Bedrijf : Fort AVAbouw b.v.


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 1
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm");

// Definieer op welk element het component toegepast moet worden en waar in de X richting
// de Y en Z postitie worden gecorigeerd mbv de maten van het element

// Propertie instellingen van het component
String MateriaalStr[] = { "Multiplex" , "OSB" , "Balk" };

PropString Materiaal		(0,MateriaalStr,0);
PropInt HoogteInWand	(1,U(1200),"Hoogte in Wand");
PropInt Hoogte			(2,U(200),"Hoogte");
PropInt Dikte				(3,U(15),"Dikte");

if (_bOnInsert) {
  _Element.append(getElement("Selecteer Element"));
  _Pt0 = getPoint("Geef begin punt");
  _PtG.append(getPoint("Geef eind punt"));
  _Beam = _Element[0].beam();
  showDialog();
  return;
}

// Zeker stellen dat het geselecteerde element ook het _element0 is.
if (_Element.length()>1) {
  for (int i=1; i<_Element.length(); i++) {
    if (_Element[i].bIsValid()) {
      _Element[0] = _Element[i]; // take last element as THE reference
      _Element0 = _Element[0];
      _Element[i] = Element(); // set to no reference
    }
  }
}

// Zeker stellen dat het geselecteerde PtG ook het _PtG[0] is.
if (_PtG.length()>1) {
  for (int i=1; i<_PtG.length(); i++) {
    _PtG[0] = _PtG[i]; // take last element as THE reference
    _PtG[i] = Point3d(); // set to no reference
  }
}

if (_Element.length() == 0) return;
Element elToUse = _Element[0];

if (_bOnElementConstructed || _bOnElementRecalc || _bOnRecalc ) {
//  // assign the array of beams of the element to _Beam
  _Beam = elToUse.beam();
}

if (_bOnElementDeleted){
  _Beam.setLength(0);
}

// Use the stored array of beams instead of requery the element
Beam arBeam[0]; 
arBeam = _Beam;

//Display instellingen
int Grootte = 25;
Display disp0(0);  // Zwart
Display disp1(1);  // Rood
Display disp2(2);  // Geel
Display disp3(3);  // Groen
Display disp4(4);  // Licht blauw
Display disp5(5);  // Blauw
Display disp6(6);  // Magenta
Display disp7(7);  // Wit
Display disp8(8);  // Grijs

// Bepaal het insertpunt van het element en ontleed deze
Element el = _Element0;
Vector3d VecElX = el.vecX();
Vector3d VecElY = el.vecY();
Vector3d VecElZ = el.vecZ();
Point3d PtEl = el.ptOrg() - (el.dBeamWidth() * 0.5 * VecElZ);

// Definieer het snijpunt tussen de X as van het element en het punt Pt0 loodrecht hierop
Plane plS0(_Pt0,VecElX );
Line lnS0(PtEl,VecElX);
Point3d PtS0 = lnS0.intersect(plS0,0);
Point3d PtS0pos = PtS0 + (el.dBeamWidth() * 0.5 * VecElZ);
Point3d PtS0neg = PtS0 - (el.dBeamWidth() * 0.5 * VecElZ);

// Definieer het snijpunt tussen de X as van het element en het punt PtG[0] loodrecht hierop
Plane plS1(_PtG[0],VecElX );
Line lnS1(PtEl,VecElX);
Point3d PtS1 = lnS1.intersect(plS1,0);
Point3d PtS1pos = PtS1 + (el.dBeamWidth() * 0.5 * VecElZ);
Point3d PtS1neg = PtS1 - (el.dBeamWidth() * 0.5 * VecElZ);

// Bepaal of het punt _Pt0 aan de positieve of negatieve zijde van de centeras van het 
// element ligt en corrigeer de weergave aan de hand hiervan 
double dPt0 = VecElZ.dotProduct( _Pt0 - PtEl);
double dPt1 = VecElZ.dotProduct( _PtG[0] - PtEl);
int Zijde;

int Lengte = VecElX.dotProduct(_PtG[0] - _Pt0 );

if (dPt0 >= 0 ) {
  _Pt0 = PtS0pos;
  _PtG[0] = PtS1pos;
  Zijde = -1;
}
else {
  _Pt0 = PtS0neg;
  _PtG[0] = PtS1neg;
  Zijde = 1;
}

//Definieer de object punten
  Point3d Pt0 = _Pt0 + (HoogteInWand * VecElY);		// punt links onder tegen de plaat
  Point3d Pt1 = Pt0 + (Lengte * VecElX);				// punt rechts onder tegen de plaat
  Point3d Pt2 = Pt0 + (Hoogte * VecElY);				// punt links boven tegen de plaat
  Point3d Pt3 = Pt1 + (Hoogte * VecElY);				// punt rechts boven tegen de plaat

  Point3d PtA0 = _Pt0 + (HoogteInWand * VecElY);	// punt links onder tegen de plaat
  Point3d PtA1 = Pt0 + (Lengte * VecElX);				// punt rechts onder tegen de plaat
  Point3d PtA2 = PtA0 + (Dikte * VecElZ * Zijde);		// punt links onder van de plaat
  Point3d PtA3 = PtA1 + (Dikte * VecElZ * Zijde);		// punt rechts onder van de plaat

// Teken de voorstelling van waar de klos moet komen
  PLine KlosLijn1( VecElY );
  KlosLijn1.addVertex(Pt0);
  KlosLijn1.addVertex(Pt1);
  KlosLijn1.addVertex(Pt3);
  KlosLijn1.addVertex(Pt2);
  KlosLijn1.addVertex(Pt0);
  disp4.draw(KlosLijn1);
  PLine KlosLijn2( VecElZ );
  //KlosLijn2.addVertex(PtA0);
  //KlosLijn2.addVertex(PtA1);
  KlosLijn2.addVertex(PtA3);
  KlosLijn2.addVertex(PtA2);
  KlosLijn2.addVertex(PtA0);
  disp4.draw(KlosLijn2);

// Teken de properties van de TSL
  Point3d PtT = Pt0 + (0.5 * Lengte * VecElX);
  Point3d PtT0 = PtT + (-100 * Zijde * VecElZ);
  Point3d PtT1 = PtT + (-150 * Zijde * VecElZ);
  Point3d PtT2 = PtT + (-200 * Zijde * VecElZ);
  Point3d PtT3 = PtT + (-250 * Zijde * VecElZ);
  Point3d PtT4 = PtT + (-300 * Zijde * VecElZ);
  Point3d PtT5 = PtT + (-350 * Zijde * VecElZ);

  String Tekst0 = "Klossen";
  String Tekst1 = "Mat:    " +Materiaal;
  String Tekst2 = "Pos:    " + HoogteInWand;
  String Tekst3 = "Hoogte: " + Hoogte;
  String Tekst4 = "Dikte:   " + Dikte;
  String Tekst5 = "Gegenereerd";
 
  disp4.textHeight(25);
  disp4.draw(Tekst0, PtT0, VecElX, VecElY, 1, 0, 1);
  disp4.draw(Tekst1, PtT1, VecElX, VecElY, 1, 0, 1);
  disp4.draw(Tekst2, PtT2, VecElX, VecElY, 1, 0, 1);
  disp4.draw(Tekst3, PtT3, VecElX, VecElY, 1, 0, 1);
  disp4.draw(Tekst4, PtT4, VecElX, VecElY, 1, 0, 1);

  if (_bOnElementConstructed || _bOnElementRecalc || _bOnRecalc ) {		// alleen als element of component gemaakt wordt

    disp4.draw(Tekst5, PtT5, VecElZ * Zijde, VecElX * Zijde, 1, 0, 2);
    int KlosL = 50;				// initiele kloslengte
    int KlosStijl[0];
    int KlosStijlCounter = 0;

// Maak een array met alle verticale balken
    Beam klosBeam[0];
    klosBeam = VecElX.filterBeamsPerpendicularSort(arBeam);				// deze functie heeft als argument een lijst van balken, en geeft een andere lijst van balken terug. 
    for (int b=0; b<klosBeam.length(); b++) {
      double dLen = klosBeam[b].dL();											// bepaal de lengte van de balk
      Vector3d vecBm = klosBeam[b].vecX();									// bepaal de richting van de balk
      Point3d ptBeamBegin = klosBeam[b].ptCen() - 0.5 * dLen * vecBm;		// bepaal het beginpunt van de balk
      double dXBeamBegin = VecElX.dotProduct(ptBeamBegin - Pt0);		// bepaal de afstand van het  beginpunt van de balk en het invoerpunt van het component

      double RefL = VecElX.dotProduct(ptBeamBegin - Pt0);
      double RefR = VecElX.dotProduct(ptBeamBegin - Pt1);

      if (RefL>=0 && RefR<=0){ 
        KlosStijl.append(b);
      }
      if (RefL>=0 && RefR>=0 && KlosStijlCounter==0){ 
        KlosStijl.append(b); 
        KlosStijlCounter=1;
      }
    }  //  end of for (int b=0; b<klosBeam.length(); b++) {

    for (int k=0; k<KlosStijl.length(); k++) {
      double lenL = klosBeam[KlosStijl[k]-1].dL();
      Vector3d vecL = klosBeam[KlosStijl[k]-1].vecX();
      Point3d ptSl(klosBeam[KlosStijl[k]-1].ptCen() - (0.5 * lenL * vecL));
      double XposL = VecElX.dotProduct(ptSl-PtEl);

      double lenR = klosBeam[KlosStijl[k]].dL();
      Vector3d vecR = klosBeam[KlosStijl[k]].vecX();
      Point3d ptSr(klosBeam[KlosStijl[k]].ptCen() - (0.5 * lenR * vecR));
      double XposR = VecElX.dotProduct(ptSr-PtEl);
      
      double StijlDikte =  klosBeam[KlosStijl[k]-1].dH();
      double PtSAfstand = VecElY.dotProduct( ptSl - _Pt0 );
      ptSl = ptSl - (PtSAfstand * VecElY);

      Beam Klos;
      Point3d KlosPos = ptSl + (( HoogteInWand * VecElY) + (0.5 * Hoogte * VecElY)) + (0.5 * Dikte * VecElZ * Zijde) - (0.5 * StijlDikte * VecElZ * Zijde);

      Klos.dbCreate(KlosPos, el.vecX(), el.vecY(), el.vecZ(), KlosL, Hoogte, Dikte);
      Klos.setColor(3);
      Klos.assignToElementGroup(el,TRUE);
      Klos.stretchDynamicTo(klosBeam[KlosStijl[k]-1]); 
      Klos.stretchDynamicTo(klosBeam[KlosStijl[k]]);
      arBeam.append(Klos);
    }  // end of for (int k=0; k<KlosStijl.length(); k++) {
  }  // end of if (_bOnElementConstructed || _bOnInsert) {
// Ken de TSL toe aan het element
assignToElementGroup(el);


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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`*J
MEC@?J<4`282/K\S?I^7^/Y'K2OV'8:69R?3O_G_/M0`G`]SZ]J`#'=C^%'H`
MA/&`,"BP#@/D)/`R.?SHZAT),!-H/)Q]T=?_`*W\^QI6[COV$)S]W`P?NC_'
MO_/THN%A.IZ8]../R_S]*0#<]\X]SU/^?\FF(3..!^=,!M,04`%`!0`4`./W
M!]3_`$I=1]`7HWT_J*&"&TQ#G^^WUI+8;W!NB_3^IH0,;3$%`!0`4`%`!0`Y
M.OX'^5)C0#[A^H_K1U#H-IB''[@^I_I2ZCZ`_7\!_*A`QM,04`%`!0`4`%`!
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
2"@`H`*`"@`H`*`"@`H`*`/_9
`


#End
