#Version 7
#BeginDescription
Routine voor het plaatsen van Elektra

Auteur : H.D. van Aarsen
Bedrijf : Fort AVAbouw b.v.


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

// Propertie instellingen van het component
String AansluitingStr[] = { "Boven" , "Onder" , "Onder en Boven" , "Geen" };
String NaamStr[] = {"Stopcontact" , "Stopcontact Dubbel" , "Schakelaar" , "Schakelaar Dubbel" , "Schakelaar Hotel" , "Trek Schakelaar" , "Trek Schakelaar Hotel" , "Lichtpunt" , "Water", "Aardedoos", "Overig Open", "Overig Dicht"};
String DoosStr[] = {"Normaal" , "Bocht", "Afwijkend"};
//String ToolStr[] = {"Frees" , "Boor" };

PropString Naam	(0, NaamStr, "Naam", 0);
PropString Tekst	(1, "", "Tekst");
PropInt Hoogte	(2, U(200), "Hoogte tot hart doos");
PropString Doos	(3, DoosStr, "Type doos", 0);
PropInt Diameter	(4, U(76), "Diameter van de doos");
PropInt PijpDia	(5, U(16), "Pijpdiameter in mm");
PropString PijpRicht	(6, AansluitingStr, "Pijp richting", 2);
//PropString Tool	(7, ToolStr, "Soort Gereedschap",1);
PropInt Grootte      (8, U(25),"Symbool grootte");


// Definieer op welk element het component toegepast moet worden en waar in de X richting
// de Y en Z postitie worden gecorigeerd mbv de maten van het element

if (_bOnInsert) {
  _Element.append(getElement("Selecteer Element"));
  _Pt0 = getPoint("Geef insert punt");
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
//int Grootte = 50;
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
Plane plS(_Pt0,VecElX );
Line lnS(PtEl,VecElX);
Point3d PtS = lnS.intersect(plS,0);
Point3d PtSpos = PtS + (el.dBeamWidth() * 0.5 * VecElZ);
Point3d PtSneg = PtS - (el.dBeamWidth() * 0.5 * VecElZ);

// Bepaal of het punt _Pt0 aan de positieve of negatieve zijde van de centeras van het 
// element ligt en corrigeer de weergave aan de hand hiervan 
double dz = VecElZ.dotProduct( _Pt0 - PtEl);
Point3d Pt0;
int Zijde;
int Richting;

if (dz >= 0 ) {
  _Pt0 = PtSpos;
  Pt0 = PtSpos;
  Zijde = 1;
  Richting = 1;
}
else {
  _Pt0 = PtSneg;
  Pt0 = PtSneg;
  Zijde = -1;
  Richting = 0;
}

// Definieer de variabelen voor de Plaat Freezing
Point3d PtFr = Pt0 + (Hoogte * VecElY);
double FreesDiepte = 0 ;
int Zone;

if (Zijde == 1 ) {
  FreesDiepte = el.zone(1).dH() + el.zone(2).dH() + el.zone(3).dH() + el.zone(4).dH() + el.zone(5).dH() ;
  if (el.zone(1).dH() > 0 ) { Zone = 1;}
  if (el.zone(2).dH() > 0 ) { Zone = 2;}
  if (el.zone(3).dH() > 0 ) { Zone = 3;}
  if (el.zone(4).dH() > 0 ) { Zone = 4;}
  if (el.zone(5).dH() > 0 ) { Zone = 5;}
}
else {
  FreesDiepte = el.zone(-1).dH() + el.zone(-2).dH() + el.zone(-3).dH() + el.zone(-4).dH() + el.zone(-5).dH() ;
  if (el.zone(-1).dH() > 0 ) { Zone = -1;}
  if (el.zone(-2).dH() > 0 ) { Zone = -2;}
  if (el.zone(-3).dH() > 0 ) { Zone = -3;}
  if (el.zone(-4).dH() > 0 ) { Zone = -4;}
  if (el.zone(-5).dH() > 0 ) { Zone = -5;}
}

// Teken een cirkel gebaseerd op een punt met een diameter 
Point3d ptC1 = PtFr - 0.5 * Diameter * VecElX ;
Point3d ptC2 = PtFr + 0.5 * Diameter * VecElX ;
PLine plC( VecElZ );
plC.addVertex(ptC1);
plC.addVertex(ptC2,1);
plC.addVertex(ptC1,1);

disp5.draw(plC);

//Vaste variabelen 
int ToolIndex	= 111;
int nSideRight = 0;
int nTurningDirectionWith = 0;
int nOverShoot = 0;

// Maak de Plaat Freezing en voeg het toe aan de database
//if (Tool == "Boor"){
  ElemDrill Frees(Zone, PtFr, (VecElZ * Zijde), FreesDiepte, Diameter, ToolIndex);
  el.addTool(Frees);
//}
//else {
//  ElemMill Frees(Zone, plC, FreesDiepte, ToolIndex, nSideRight, nTurningDirectionWith, nOverShoot);
//  el.addTool(Frees);
//}

//Teken het symbool
if (Naam == "Stopcontact") {
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 2.5 * VecElZ * Zijde) ;
  Point3d PtY2 = PtY1 -  (Grootte * VecElX) ;
  Point3d PtY3 = PtY1 + (Grootte * VecElX) ;
  Point3d PtY4 = PtY2 + (Grootte * VecElZ * Zijde) ;
  Point3d PtY5 = PtY3 + (Grootte * VecElZ * Zijde) ;

  PLine Lijn1(PtY0,PtY1);
  PLine Lijn2(PtY2,PtY3);
  PLine Lijn3(VecElY);
  Lijn3.addVertex(PtY4); 
  Lijn3.addVertex(PtY5, Grootte,Richting); 

  disp3.draw(Lijn1);
  disp3.draw(Lijn2);
  disp3.draw(Lijn3);
}

if (Naam == "Stopcontact Dubbel") {
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 2.5 * VecElZ * Zijde) ;
  Point3d PtY2 = PtY1 -  (Grootte * VecElX) ;
  Point3d PtY3 = PtY1 + (Grootte * VecElX) ;
  Point3d PtY4 = PtY2 + (Grootte * VecElZ * Zijde) ;
  Point3d PtY5 = PtY3 + (Grootte * VecElZ * Zijde) ;

  Point3d PtY6 = PtY4 + (Grootte * VecElZ * Zijde) ;
  Point3d PtY7 = PtY5 + (Grootte * VecElZ * Zijde) ;

  PLine Lijn1(PtY0,PtY1);
  PLine Lijn2(PtY2,PtY3);
  PLine Lijn3(VecElY);
  Lijn3.addVertex(PtY4); 
  Lijn3.addVertex(PtY5, Grootte,Richting); 

  PLine Lijn4(VecElY);
  Lijn4.addVertex(PtY6); 
  Lijn4.addVertex(PtY7, Grootte,Richting); 

  disp3.draw(Lijn1);
  disp3.draw(Lijn2);
  disp3.draw(Lijn3);
  disp3.draw(Lijn4);
}

if (Naam == "Schakelaar") {
  Point3d PtY0 = Pt0 +    ((FreesDiepte + Grootte ) * VecElZ * Zijde);
  Point3d PtY1 = PtY0 -  (Grootte * VecElZ * Zijde );
  Point3d PtY2 = PtY0 + (Grootte * VecElZ * Zijde );
  PLine Lijn1( VecElY );
  Lijn1.addVertex(PtY1);
  Lijn1.addVertex(PtY2,1);
  Lijn1.addVertex(PtY1,1);

  Point3d PtY3 = PtY2 + (Grootte * 2 * VecElZ * Zijde );
  Point3d PtY4 = PtY3 + (0.5 * Grootte * VecElX * Zijde );
  PLine Lijn2(PtY2, PtY4);
  
  Point3d PtY5 = PtY4 - (Grootte * 0.25 * VecElZ * Zijde );
  Point3d PtY6 = PtY5 + (Grootte  * VecElX * Zijde );
  PLine Lijn3(PtY4, PtY6);

  disp3.draw(Lijn1);
  disp3.draw(Lijn2);
  disp3.draw(Lijn3);
}

if (Naam == "Schakelaar Dubbel") {
  Point3d PtY0 = Pt0 +    ((FreesDiepte + Grootte ) * VecElZ * Zijde);
  Point3d PtY1 = PtY0 -  (Grootte * VecElZ * Zijde );
  Point3d PtY2 = PtY0 + (Grootte * VecElZ * Zijde );
  PLine Lijn1( VecElY );
  Lijn1.addVertex(PtY1);
  Lijn1.addVertex(PtY2,1);
  Lijn1.addVertex(PtY1,1);

  Point3d PtY3 = PtY2 + (Grootte * 2 * VecElZ * Zijde );
  Point3d PtY4 = PtY3 + (0.5 * Grootte * VecElX * Zijde );
  PLine Lijn2(PtY2, PtY4);
  
  Point3d PtY5 = PtY4 - (Grootte * 0.25 * VecElZ * Zijde );
  Point3d PtY6 = PtY5 + (Grootte  * VecElX * Zijde );
  PLine Lijn3(PtY4, PtY6);

  Point3d PtY7 = PtY2 + (Grootte * 2 * VecElZ * Zijde );
  Point3d PtY8 = PtY7 - (0.5 * Grootte * VecElX * Zijde );
  PLine Lijn4(PtY2, PtY8);

  Point3d PtY9 = PtY8 - (Grootte * 0.25 * VecElZ * Zijde );
  Point3d PtY10 = PtY9 - (Grootte  * VecElX * Zijde );
  PLine Lijn5(PtY8, PtY10);

  disp3.draw(Lijn1);
  disp3.draw(Lijn2);
  disp3.draw(Lijn3);
  disp3.draw(Lijn4);
  disp3.draw(Lijn5);
}

if (Naam == "Schakelaar Hotel") {
  Point3d PtY0 = Pt0 +    ((FreesDiepte + Grootte ) * VecElZ * Zijde);
  Point3d PtY1 = PtY0 -  (Grootte * VecElZ * Zijde );
  Point3d PtY2 = PtY0 + (Grootte * VecElZ * Zijde );
  PLine Lijn1( VecElY );
  Lijn1.addVertex(PtY1);
  Lijn1.addVertex(PtY2,1);
  Lijn1.addVertex(PtY1,1);

  Point3d PtY3 = PtY2 + (Grootte * 2 * VecElZ * Zijde );
  Point3d PtY4 = PtY3 + (0.5 * Grootte * VecElX * Zijde );
  PLine Lijn2(PtY2, PtY4);
  
  Point3d PtY5 = PtY4 - (Grootte * 0.25 * VecElZ * Zijde );
  Point3d PtY6 = PtY5 + (Grootte  * VecElX * Zijde );
  PLine Lijn3(PtY4, PtY6);

  Point3d PtY12 = PtY1;
  Point3d PtY13 = PtY12 + (Grootte * 2 * VecElZ *  Zijde * -1);
  Point3d PtY14 = PtY13 + (0.5 * Grootte * VecElX  * Zijde * -1 );
  PLine Lijn4(PtY1, PtY14);
  
  Point3d PtY15 = PtY14 + (Grootte * 0.25 * VecElZ * Zijde );
  Point3d PtY16 = PtY15 - (Grootte  * VecElX * Zijde );
  PLine Lijn5(PtY14, PtY16);

  disp3.draw(Lijn1);
  disp3.draw(Lijn2);
  disp3.draw(Lijn3);
  disp3.draw(Lijn4);
  disp3.draw(Lijn5);
}

if (Naam == "Trek Schakelaar") {
  Point3d PtY0 = Pt0 +    ((FreesDiepte + Grootte ) * VecElZ * Zijde);
  Point3d PtY1 = PtY0 -  (Grootte * VecElZ * Zijde );
  Point3d PtY2 = PtY0 + (Grootte * VecElZ * Zijde );
  PLine Lijn1( VecElY );
  Lijn1.addVertex(PtY1);
  Lijn1.addVertex(PtY2,1);
  Lijn1.addVertex(PtY1,1);

  Point3d PtY3 = PtY2 + (Grootte * 2 * VecElZ * Zijde );
  Point3d PtY4 = PtY3 + (0.5 * Grootte * VecElX * Zijde );
  PLine Lijn2(PtY2, PtY4);
  
  Point3d PtY5 = PtY4 - (Grootte * 0.25 * VecElZ * Zijde );
  Point3d PtY6 = PtY5 + (Grootte  * VecElX * Zijde );
  PLine Lijn3(PtY4, PtY6);

  Point3d PtY11 = PtY2 + ( Grootte * VecElX * Zijde );
  Point3d PtY12 = PtY11 + ( Grootte * 0.5  * VecElZ * Zijde );
  Point3d PtY13 = PtY11 + ( Grootte * 0.25  * VecElZ * Zijde );
  Point3d PtY14 = PtY13 + (0.25 * Grootte * VecElX * Zijde );
  Point3d PtY15 = PtY13 - (0.25 * Grootte * VecElX * Zijde );
  PLine Lijn4(PtY4, PtY12);
  PLine Lijn5(PtY12, PtY14);
  PLine Lijn6(PtY12, PtY15);

  disp3.draw(Lijn1);
  disp3.draw(Lijn2);
  disp3.draw(Lijn3);
  disp3.draw(Lijn4);
  disp3.draw(Lijn5);
  disp3.draw(Lijn6);
}

if (Naam == "Trek Schakelaar Hotel") {
  Point3d PtY0 = Pt0 +    ((FreesDiepte + Grootte ) * VecElZ * Zijde);
  Point3d PtY1 = PtY0 -  (Grootte * VecElZ * Zijde );
  Point3d PtY2 = PtY0 + (Grootte * VecElZ * Zijde );
  PLine Lijn1( VecElY );
  Lijn1.addVertex(PtY1);
  Lijn1.addVertex(PtY2,1);
  Lijn1.addVertex(PtY1,1);

  Point3d PtY3 = PtY2 + (Grootte * 2 * VecElZ * Zijde );
  Point3d PtY4 = PtY3 + (0.5 * Grootte * VecElX * Zijde );
  PLine Lijn2(PtY2, PtY4);
  
  Point3d PtY5 = PtY4 - (Grootte * 0.25 * VecElZ * Zijde );
  Point3d PtY6 = PtY5 + (Grootte  * VecElX * Zijde );
  PLine Lijn3(PtY4, PtY6);

  Point3d PtY11 = PtY2 + ( Grootte * VecElX * Zijde );
  Point3d PtY12 = PtY11 + ( Grootte * 0.5  * VecElZ * Zijde );
  Point3d PtY13 = PtY11 + ( Grootte * 0.25  * VecElZ * Zijde );
  Point3d PtY14 = PtY13 + (0.25 * Grootte * VecElX * Zijde );
  Point3d PtY15 = PtY13 - (0.25 * Grootte * VecElX * Zijde );
  PLine Lijn4(PtY4, PtY12);
  PLine Lijn5(PtY12, PtY14);
  PLine Lijn6(PtY12, PtY15);

  Point3d PtY22 = PtY1;
  Point3d PtY23 = PtY22 + (Grootte * 2 * VecElZ *  Zijde * -1);
  Point3d PtY24 = PtY23 + (0.5 * Grootte * VecElX  * Zijde * -1 );
  PLine Lijn7(PtY1, PtY24);
  
  Point3d PtY25 = PtY24 + (Grootte * 0.25 * VecElZ * Zijde );
  Point3d PtY26 = PtY25 - (Grootte  * VecElX * Zijde );
  PLine Lijn8(PtY24, PtY26);

  //PtY16.vis();

  disp3.draw(Lijn1);
  disp3.draw(Lijn2);
  disp3.draw(Lijn3);
  disp3.draw(Lijn4);
  disp3.draw(Lijn5);
  disp3.draw(Lijn6);
  disp3.draw(Lijn7);
  disp3.draw(Lijn8);
}

if (Naam == "Lichtpunt") {
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 2.5 * VecElZ * Zijde);
  Point3d PtY2 = PtY1 + (Grootte * VecElZ * Zijde );
  Point3d PtY3 = PtY2 + (Grootte * VecElZ * Zijde );
  PLine Lijn1(PtY0, PtY2);

  Point3d PtY4 = PtY1 + (Grootte * VecElX );
  Point3d PtY5 = PtY3 + (Grootte * VecElX );
  Point3d PtY6 = PtY1 - (Grootte * VecElX );
  Point3d PtY7 = PtY3 - (Grootte * VecElX );
  
  PLine Lijn2(PtY5, PtY6);
  PLine Lijn3(PtY4, PtY7);

  disp3.draw(Lijn1);
  disp3.draw(Lijn2);
  disp3.draw(Lijn3);
}

if (Naam == "Water") {
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 2.5 * VecElZ * Zijde);
  PLine Lijn1(PtY0, PtY1);

  Point3d PtY2 = PtY1 + (Grootte * VecElZ * Zijde );
  Point3d PtY3 = PtY2 -  (Grootte * VecElZ * Zijde );
  Point3d PtY4 = PtY2 + (Grootte * VecElZ * Zijde );
  PLine Lijn2( VecElY );
  Lijn2.addVertex(PtY3);
  Lijn2.addVertex(PtY4,1);
  Lijn2.addVertex(PtY3,1);

  disp3.textHeight(Grootte);
  disp3.draw("W", PtY2, VecElZ * Zijde, VecElX * Zijde, 0, 0);

  disp3.draw(Lijn1);
  disp3.draw(Lijn2);
}

if (Naam == "Aardedoos") {
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 2.5 * VecElZ * Zijde);
  PLine Lijn1(PtY0, PtY1);

  Point3d PtY2 = PtY1 + (Grootte * VecElZ * Zijde );
  Point3d PtY3 = PtY2 -  (Grootte * VecElZ * Zijde );
  Point3d PtY4 = PtY2 + (Grootte * VecElZ * Zijde );
  PLine Lijn2( VecElY );
  Lijn2.addVertex(PtY3);
  Lijn2.addVertex(PtY4,1);
  Lijn2.addVertex(PtY3,1);

  disp3.textHeight(Grootte);
  disp3.draw("A", PtY2, VecElZ * Zijde, VecElX * Zijde, 0, 0);

  disp3.draw(Lijn1);
  disp3.draw(Lijn2);
}

if (Naam == "Overig Open") {
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 2.5 * VecElZ * Zijde);
  PLine Lijn1(PtY0, PtY1);

  Point3d PtY2 = PtY1 + (Grootte * VecElZ * Zijde );
  Point3d PtY3 = PtY2 -  (Grootte * VecElZ * Zijde );
  Point3d PtY4 = PtY2 + (Grootte * VecElZ * Zijde );
  PLine Lijn2( VecElY );
  Lijn2.addVertex(PtY3);
  Lijn2.addVertex(PtY4,1);
  Lijn2.addVertex(PtY3,1);
  
  disp3.draw(Lijn1);
  disp3.draw(Lijn2);
}

if (Naam == "Overig Dicht") {
// uit te voeren in nieuwe versie
// 
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 2.5 * VecElZ * Zijde);
  PLine Lijn1(PtY0, PtY1);

  Point3d PtY2 = PtY1 + (Grootte * VecElZ * Zijde );
  Point3d PtY3 = PtY2 -  (Grootte * VecElZ * Zijde );
  Point3d PtY4 = PtY2 + (Grootte * VecElZ * Zijde );
  PLine Lijn2( VecElY );
  Lijn2.addVertex(PtY3);
  Lijn2.addVertex(PtY4,1);
  Lijn2.addVertex(PtY3,1);
  
  disp3.draw(Lijn1);
  disp3.draw(Lijn2);
}

// Plaats de gewenste tekst
if (Tekst !=""){
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 5 * VecElZ * Zijde );
  Point3d PtY2 = PtY1 - (Grootte * 1 * VecElX * Zijde * -1);
  disp3.textHeight(Grootte);
  disp3.draw(Tekst, PtY2, VecElZ * Zijde, VecElX * Zijde, 1, 0);
}

// Plaats de hoogte als tekst
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 5 * VecElZ * Zijde);
  Point3d PtY2 = PtY1 + (Grootte * 1 * VecElX * Zijde * -1);
  disp3.textHeight(Grootte);
  disp3.draw(Hoogte, PtY2, VecElZ * Zijde, VecElX * Zijde, 1, 0);


// Definieer de balkfrezingen en voer uit
if (PijpRicht != "Geen") {
  arBeam = _ZW.filterBeamsPerpendicular(arBeam);		// deze functie heeft als argument een lijst van balken, en geeft een andere lijst van balken terug. 
  Beam arBeamHit[0];							// declareer een nieuwe lege lijst
  double dXPunt =  VecElX.dotProduct(_Pt0-PtEl);			// bepaal de afstand tussen het invoerpunt van het element en het electra component
  for (int b=0; b<arBeam.length(); b++) {
    double dLen = arBeam[b].dL();					// bepaal de lengte van de balk
    Vector3d vecBm = arBeam[b].vecX();				// bepaal de richting van de balk
    Point3d ptBeamBegin = arBeam[b].ptCen() - 0.5 * dLen * vecBm;	// bepaal het beginpunt van de balk
    double dXBeamBegin = VecElX.dotProduct(ptBeamBegin - PtEl);	// bepaal de afstand van het  beginpunt van de balk en het invoerpunt van het element
    Point3d ptBeamEnd = arBeam[b].ptCen() + 0.5 * dLen * vecBm;	// bepaal het eindpunt van de balk
    double dXBeamEnd = VecElX.dotProduct(ptBeamEnd - PtEl);	// bepaal de afstand van het  eindpunt van de balk en het invoerpunt van het element
    if ( (dXBeamBegin - dXPunt ) * (dXPunt - dXBeamEnd  )>0 ) {
      arBeamHit.append( arBeam[b]);
    }
  }

  for (int i=0; i<arBeamHit.length(); i++) {				// loop for as many beams are selected
    if (arBeamHit[i].bIsValid()) { 					// check if beam is realy a beam
      double BmH = arBeamHit[i].dH();					// Balk breedte
      double BmW = arBeamHit[i].dW();				// Balk dikte
      Point3d ptBm = arBeamHit[i].ptCen();				// center punt balk
  
      // bepaal het snijpunt van Pt0 t.o.v. de balk en de afstand in de Z richting
      Plane plB(ptBm,VecElY );
      Line lnB(_Pt0,VecElY);
      Point3d ptB = lnB.intersect(plB,0);
      double dBz = VecElZ.dotProduct( ptB - ptBm);
      double dBy = VecElY.dotProduct( ptBm - PtFr);
      if ((dBz * Zijde) >= 0) {						// Als de Z richting goed is dan
        if (((dBz * Zijde) - (0.5 * BmH))<PijpDia) {			// als de balk dichter bij Pt0 ligt dan de pijp diameter dan

          int Uitvoeren = 0;
          if (PijpRicht == "Onder" && dBy <0) { Uitvoeren = 1; }
          if (PijpRicht == "Boven" && dBy >0) { Uitvoeren = 1; }
          if (PijpRicht == "Onder en Boven") { Uitvoeren = 1; }

          if (Uitvoeren ==1) {
            Point3d ptB1;
            Point3d ptB2;
            Point3d ptB3;
            Point3d ptB4;
            // punten samenstellen voor Polylijn
            ptB1 = (ptB - (0.5 * BmW * VecElY));
            ptB1 = (ptB1 - (0.5 * PijpDia * VecElX));
            if (Zijde == 1){ ptB2 = (ptB1 - (PijpDia * VecElZ)); } else { ptB2 = (ptB1 + (PijpDia * VecElZ)); }
            ptB3 = (ptB2 + (PijpDia * VecElX));
            if (Zijde == 1){ ptB4 = (ptB3 + (PijpDia * VecElZ)); } else { ptB4 = (ptB3 - (PijpDia * VecElZ)); }
            // De offset van de polylijn bepalen
            Point3d ptBclose = (ptB1 + (BmW * VecElY));
            // De polylijn maken
            PLine plB(VecElZ);
            plB.addVertex(ptB1);
            plB.addVertex(ptB2);
            plB.addVertex(ptB3);
            plB.addVertex(ptB4);

            FreeProfile fpB(plB, ptBclose);			// Het freesprofiel definieren
            fpB.setCncMode(_kFingerMill);			// Type frees bepalen
            arBeamHit[i].addTool(fpB);				// Freesing toevoegen aan de balk

            PLine PlPijp(PtFr , ptB );				// Een lijn in de tekening plaatsen die de pijp weergeeft
            disp5.draw(PlPijp);

		//Punten voor de nonailzone bepalen
		Point3d ptNNa = (ptB - (0.5 * BmW * VecElY));
		Point3d ptNNb = (ptB + (0.5 * BmW * VecElY));
		Point3d ptNN1 = (ptNNa - (0.5 * PijpDia * VecElX));
		Point3d ptNN2 = (ptNNa + (0.5 * PijpDia * VecElX));
		Point3d ptNN3 = (ptNNb + (0.5 * PijpDia * VecElX));
		Point3d ptNN4 = (ptNNb - (0.5 * PijpDia * VecElX));

            PLine plNN(VecElX);
            plNN.addVertex(ptNN1);
            plNN.addVertex(ptNN2);
            plNN.addVertex(ptNN3);
            plNN.addVertex(ptNN4);
            plNN.addVertex(ptNN1);

			//nonail zone toewijzen
			if (Zijde == 1 ) {
			  if (el.zone(1).dH() > 0 ) {ElemNoNail NoNailZone(1, plNN); el.addTool(NoNailZone);}
			  if (el.zone(2).dH() > 0 ) {ElemNoNail NoNailZone(2, plNN); el.addTool(NoNailZone);}
			  if (el.zone(3).dH() > 0 ) {ElemNoNail NoNailZone(3, plNN); el.addTool(NoNailZone);}
			  if (el.zone(4).dH() > 0 ) {ElemNoNail NoNailZone(4, plNN); el.addTool(NoNailZone);}
			  if (el.zone(5).dH() > 0 ) {ElemNoNail NoNailZone(5, plNN); el.addTool(NoNailZone);}
			}
			else {
			  if (el.zone(-1).dH() > 0 ) {ElemNoNail NoNailZone(-1, plNN); el.addTool(NoNailZone);}
			  if (el.zone(-2).dH() > 0 ) {ElemNoNail NoNailZone(-2, plNN); el.addTool(NoNailZone);}
			  if (el.zone(-3).dH() > 0 ) {ElemNoNail NoNailZone(-3, plNN); el.addTool(NoNailZone);}
			  if (el.zone(-4).dH() > 0 ) {ElemNoNail NoNailZone(-4, plNN); el.addTool(NoNailZone);}
			  if (el.zone(-5).dH() > 0 ) {ElemNoNail NoNailZone(-5, plNN); el.addTool(NoNailZone);}
			}

		//Polylijn voor nonailzone tekenen
		//disp4.draw(plNN);

          } // end if (Uitvoeren ==1) 
        } // end if ((dBz - (0.5 * BmH))<BmFreesDiepte) 
      } // end if (dBz => 0)
    } // end if (_Beam[i].bIsValid())
  } // end for  i<_Beam.length()
} // end if (PijpRicht != "Geen")

// Ken de TSL toe aan het element
assignToElementGroup(el);
//assignToElementGroup(el,TRUE,0,'E');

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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`.;HOT_J:2&QM,04`
M.7HWT_J*3&AM,04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*.M5'=>H"5(!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`./W!]3_2EU'T&TQ!0`4`%`#GZ
M_@/Y4D-C:8@H`<W1?I_4TD-C:8@H`<O1OI_44F-#:8@H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`4=:J.Z]0$J0"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`<?N#ZG^E+J/H-IB"@`H`*`'/U_`?RI(;&TQ!0`YNB_3^II(;&TQ!0`Y>
MC?3^HI,:&TQ!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`HZU4=UZ@)4@%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`X_<'U/]*74?0;3$%`!0`4`.?K^`
M_E20V-IB"@!S=%^G]320V-IB"@!R]&^G]128T-IB"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@!1UJH[KU`2I`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@!Q^X/J?Z4NH^@VF(*`"@`H`<_7\!_*DAL;3$%`#FZ+]/ZFDAL;3$%`#EZ-]
M/ZBDQH;3$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"CK51W7J`E2`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#C]P?4_P!*74?0;3$%`!0`4`.?K^`_
ME20V-IB"@!S=%^G]320V-IB"@!R]&^G]128T-IB"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@!1UJH[KU`2I`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M!Q^X/J?Z4NH^@VF(*`"@`H`<P);CT'\J2&-IB"@!S=%^G]320V-IB"@!R]&^
MG]128T-IB"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!1UJH[KU`2I`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!Q^X/J?Z4NH^@VF(*`%`).`,T`.PJ_
M>Y/H*6^P]@+;A@\?2BU@N,IB"@!S=%^G]320V-IB"@!R]&^G]128T-IB"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@!1UJH[KU`2I`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@!Q^X/J?Z4NH^@VF(=MQ][CV[TK]AV[@6[*,"BP7&TQ!
M0`4`%`#FZ+]/ZFDAL;3$%`#EZ-]/ZBDQH;3$%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`"CK51W7J`E2`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#\9
MC!Z#)_I2ZCZ"9`^[U]30`VF(*`%`R<"@!<!?O')]!_C_`(?I3%=O8;2&%`#F
MZ+]/ZFDAL;3$%`#EZ-]/ZBDQH;3$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"C
MK51W7J`E2`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`H!/2@!>![G]*0PW
M'UHL%PX/L?3M0`A&#S3$*%XRQQ_/_/UH%?L!?C"C:/;O_G\O:@+=Q`"?H.IH
MN,2@`H`<W1?I_4TD-C:8@H`<O1OI_44F-#:8@H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`4=:J.Z]0$J0"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`=@#KS["D,
M0DGCMZ4["$H`*`'!<C.0!ZF@38N\+@+R!W/7\/2@->OW"8W'@Y)['K2OW*MV
M#@=>3Z?Y_P`^]`"$D]:8A*`"@!S=%^G]320V-IB"@!R]&^G]128T-IB"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@!1UJH[KU`2I`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`=CN3BE<8;NPX%%@N-IB"@!0"QXH$W87Y5Z?,?T_S_GFF&K$)+'DYI`E
M87;M^]Q[=Z5^Q5NX%L\`8'H*+!<-V?O<^_>BW8+B$<9'(HN`E,04`.;HOT_J
M:2&QM,04`.7HWT_J*3&AM,04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*.M5'=>
MH"5(!0`4`%`!0`4`%`!0`4`%`!0`H&>>@]Z`%R!]W\S2&-IB"@!0"3@#)]J`
MV%P%^\<GT'^/^'Z4Q7;V`L2,=!Z"D"5@"\9/`I7*L&[`PHQ[]Z+=PN-IB"@`
MH`4$@Y'%`"4`%`#FZ+]/ZFDAL;3$%`#EZ-]/ZBDQH;3$%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`"CK51W7J`[RR/OD+['K^77\\#WJ0#$9X!*GU/(/Y=/UH`1
MD9<9'!Z'L?QH`;0`4`%`!0`4`%`"@$]*`%X'N?TI#$))ZTQ"4`%`#MN/O\>W
M?_ZWX_K3%>^P%N,`8'^?\^E(+"*I;I^9I-V*L+D+T&3ZFC<!"23D\TQ"4`%`
M!0`4`."\9/`I7'8;3$%`#FZ+]/ZFDAL;3$%`#EZ-]/ZBDQH;3$%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`*`6.!UH`>'V'$9^K=_P]!_/OZ!QW0#%4L<#]3BD`[$
M:]6+>RC'ZG_"@!\;@AEV+@C..>HYZYSTSWH`:%1^$RI]#SG\?7VQ^-`$=`!0
M`4`%`#L`=3D^@I#$))X[>E.PA*`"@!P4D9/`]30*X;@OW1^)Z_\`UOY^],+7
MW_K^OZ0@!)P.M(8N`O7YCZ#I2W&(23_A3L(2@`H`*`"@!0"?\:+@+D+TY/O_
M`)_SZ4MQB$DG)YIB$H`*`'-T7Z?U-)#8VF(*`'+T;Z?U%)C0VF(*`"@`H`*`
M"@`H`*`"@`H`*`"@!0"3@#)-`#B0BE0<D_>/]/\`Z_Y<=0!$4LX`[TUN`,PQ
MM7[O\_\`/Z?F2@&T`.1MCAL9P>GK0`IS%-QR4;^5`"2*%<@=.WT[?I0`V@!V
M.Y.*5QAN[#@46"XVF(*`%"EN@_&@3=A<JO3YCZ]O\_YQ3#5B$DG)I#%V[?O<
M>W>E?L.W<"V>`,#T%%@N-IB"@`H`*`%`).`,T`+P.O)]O\_Y]:0Q"2?\*=A"
M4`%`!0`4`.;HOT_J:2&QM,04`.7HWT_J*3&AM,04`%`!0`4`%`!0`4`%`!0`
M4`%`#T^52_<<+]?_`*WZ'%`#*`)&^0[!U_B/OZ?A^O7TQ4=UZ@1U(!0`^'_6
M@_W?F_+F@!E`$LBG"$\':,D_I^F.GXTKCL,R!]W\S1Z@-IB"@!0"3@#)]J`V
M%P%^]R?0'_/Z?I3%J]A"Q/L/04@2L*%XR>!2N58-V!A1CW[T6[A<;3$%`!0`
M4`%`#L8^]Q[=Z5^PQ"W&!P*+!<2F(*`"@`H`*`"@!S=%^G]320V-IB"@!R]&
M^G]128T-IB"@`H`*`"@`H`*`"@`H`*`"@`H`?)\N(_[O7Z]_\/PS0`1<$O\`
MW1D?7M^O/T!H`:.M5'=>H"5(!0!)&#L=O;'TS_\`6!'XT`-&,X`W&D,68YE;
M&,9P,>@Z4Q#*`"@!VW'W^/;O_P#6_']:8KWV`MQ@#`_S_GTI!815+=/S-)NQ
M5A<A>@R?4T;@(22<GFF(2@`H`*`"@!0.,G@4KC%W8^[Q[]Z+=PN-IB"@`H`*
M`"@`H`*`"@!S=%^G]320V-IB"@!R]&^G]128T-IB"@`H`*`"@`H`*`"@`H`*
M`"@!\/\`KX_]X?SH`90`]OE0)W/S'^GZ<_C[4`-'6JCNO4``).`,U("@<X^\
M3T`I#'2-T08POIW/^?Y9IB$BX?=_<&[_``_7%`#*`'!21D\#U-`KAN"_='XG
MK_\`6_G[TPM??^OZ_I"`$G`ZTABX"]?F/H.E+<8A)/\`A3L(2@`H`*`"@!0"
M?IZT`+D#IR?4TAB$DG)YIB$H`*`"@`H`*`"@`H`*`"@!S=%^G]320V-IB"@!
MR]&^G]128T-IB"@`H`*`"@`H`*`"@`H`*`"@!\/^OC_WA_.@!E`#Y?OC_=7^
M0H`3;CKQ[4XO5>H6$)XP!@5-ACD^1=_?.%_Q_#^?TIB&4`2E2%V`>A8^_P#]
M;^>?:@3=AF57I\Q]>W^?\XIAJQ"23DTAB[=OWN/;O2OV';N!;/`&!Z"BP7&T
MQ!0`4`%`"@$G`&:`%X'7D^W^?\^M(8A)/6F(2@`H`*`"@`H`*`"@!VWN>!2N
M.P9[`8HL`VF(*`'-T7Z?U-)#8VF(*`'+T;Z?U%)C0VF(*`"@`H`*`"@`H`*`
M"@`H`*`%4E6##J#D4`/9,C>O"'U['_/3V_&E<=A93AQC^ZO/X"@",=:N.Z]1
M#MH3[_7^[_CZ?3K]*D!"6=O4]@!0&P]4$8WO@_W1V)_K^'T.*!7N,9BQR:`2
ML`7C)X%*Y5@W8&%&/?O1;N%QM,04`%`!0`4`.QC[W'MWI7[#$+<8'`HL%Q*8
M@H`*`"@`H`*`"@!0">>WK1<!<@=!D^II#&TQ!0`4`%`#FZ+]/ZFDAL;3$%`#
MEZ-]/ZBDQH;3$%`!0`4`%`!0`4`%`!0`4`*`3TH`7@>Y]>U(8*^"<\@C!%,1
M(&C(V[#D?=W-Q].`/_U_C0`W?M.`BHP^N1^9./YTX[H!`AS\W7^[W/\`GW_6
M@5[[#B508*\_W?\`$]<^PP/Y4@L,^9R2?Q/I2;L58,A>@R?4T;@(22<GFF(2
M@`H`*`"@!0.,G@4KC%W8^[Q[]Z+=PN-IB"@`H`*`"@`H`*`%`)Z4`+P/<_I2
M&(23UIB$H`*`"@`H`*`'-T7Z?U-)#8VF(*`'+T;Z?U%)C0VF(*`"@`H`*`"@
M`H`*`%`).`,T`+@#KR?04AB$YIB$H`*`'!21D\#U-`KCQ.Z@*C,!TY/^<?YY
MJH[H5GU$\R5OEWN<]LU)0W`7K\Q]!TI;C$))_P`*=A"4`%`!0`4`*`3]/6@!
M<@=.3ZFD,0DDY/-,0E`!0`4`%`!0`4`%`#L`?>_(4AB$YXZ#VIB$H`*`"@`H
M`*`"@`H`<W1?I_4TD-C:8@H`<O1OI_44F-#:8@H`*`"@`H`*`"@!VW'WN/;O
M2OV&(3Q@<"BP"4Q!0`H4MT'XT";L+E5Z?,?7M_G_`#BF&K$)).32&+MQ]XX/
MI3B_>7J-H"V>`,#T%38+C:8@H`*`"@!0"3@#-`"\#KR?;_/^?6D,0DGK3$)0
M`4`%`!0`4`%`!0`[;W/`I7'8,]@,46`;3$%`!0`4`%`#MO<\"E<=@SV`Q18!
MM,04`.;HOT_J:2&QM,04`.7HWT_J*3&AM,04`%`!0`4`*%XR>!2N,7./N\>_
M>BW<!M,04`*`2<`9/M0&PN`OWN3Z`_Y_3]*8M7L(6)]AZ"D"5A0O&3P*5RK!
MNP,*,>_>BW<+B#K5QW7J(2I`*`"@`H`=C'WN/;O2OV&(6XP.!18+B4Q!0`4`
M%`!0`4`%`"@$\]O6BX"Y`Z#)]32&-IB"@`H`*`"@!0">>WK1<!<@=!D^II#$
M`+'C))IB;[BX"_>Y/H#_`)_3]*8M7L-I#"@!S=%^G]320V-IB"@!R]&^G]12
M8T-IB"@`H`4`GI0`O`Z<GW_S_GTI#$)).3S3$)0`4`.VX^_Q[=__`*WX_K3%
M>^P%N,`8'^?\^E(+"*I;I^9I-V*L+D+T&3ZFC<!"23D\TQ"4`*.M5'=>H"5(
M!0`H'&3P*5QB[L?=X]^]%NX7&TQ!0`4`%`!0`4`%`"@$]*`%X'N?TI#$))ZT
MQ"4`%`!0`4`*`3TH`7@>Y_2D,0DGK3$+MQ]_CV[_`/UOQ_6F*]]@+<8`P/\`
M/^?2D%AM`PH`*`'-T7Z?U-)#8VF(*`'+T;Z?U%)C0VF(4`DX`S0`N`.O)]!2
M&(23]/2F(2@`H`<%)&3P/4T"N&X+]T?B>O\`];^?O3"U]_Z_K^D(`2<#K2&+
M@+U^8^@Z4MQB$D_X4["$H`*`"@!1UJH[KU``"?IZU("Y`Z<GU-(8A))R>:8A
M*`"@`H`*`"@`H`*`'8`^]^0I#$)SQT'M3$)0`4`%`!0`4`.P!][\A2&(3GCH
M/:F(4*2,G@>IH%<-P7[H_$]?_K?S]Z86OO\`U_7](;2&%`"@9/%`"4`%`#FZ
M+]/ZFDAL;3$%`#EZ-]/ZBDQH-N/O<>W>B_8!">,#@46`2F(*`%"EN@_&@3=A
M<JO3YCZ]O\_YQ3#5B$DG)I#%V[?O<>W>E?L.W<"V>`,#T%%@N-IB"@`H`*`%
M`).`,T`+@#J<GV_S_GUIQW7J`A)/6D`E`!0`4`%`!0`4`%`#MO<\"E<=@SV`
MQ18!M,04`%`!0`4`.V]SP*5QV#/8#%%@$"EN@_&F2W87*KT^8^O;_/\`G%,-
M6(22<FD,2@`H`=@#[Q_`4KC$+'&!P/046"XE,04`.;HOT_J:2&QM,0H7C)X%
M*XQRD`-MXXZ_C0_,!E,04`*`2<`9/M0&PN`OWN3Z`_Y_3]*8M7L(6)]AZ"D"
M5A0O&3P*5RK!NP,*,>_>BW<+C:8@H`*`"@`H`=C'WN/;O2OV&(6XP.!18+@.
MM7'=>HA*D`H`*`"@`H`*`%`)Y[>M%P%R!T&3ZFD,;3$%`!0`4`%`"@$\]O6B
MX"Y`Z#)]32&(`6/&233$WW%P%^]R?0'_`#^GZ4Q:O80L3[#T%($K"4#"@!0.
M,DX%*XQ=V/N\>_>BW<+C:8@H`*`"@!Y!(7'I_4TAB<#IR??_`#_GTH`0DDY/
M-,0J]&^G]128T-IB';<??X]N_P#];\?UIBO?8"W&`,#_`#_GTI!815+=/S-)
MNQ5A<A>@R?4T;@(22<GFF(2@`H`*`"@!0.,G@4KC%W8^[Q[]Z+=PN-IB"@!1
MUJH[KU`2I`*`"@`H`4`GI0`O`]S^E(8A)/6F(2@`H`*`"@!0">E`"\#W/Z4A
MB$D]:8A=N/O\>W?_`.M^/ZTQ7OL!;C`&!_G_`#Z4@L-H&%`"@9H`7('3D^II
M#$)).3S3$)0`4`%`"@$G`&:`%P!UY/H*0P<Y"_3^M"!C:8@H`>JG:2>`1U/U
MH"XFX+]T?B>O_P!;^?O3%:^_]?U_2$`).!UI#%P%Z_,?0=*6XQ"2?\*=A"4`
M%`!0`4`*`3]/6@!<@=.3ZFD,0DDY/-,0E`!0`4`*.M5'=>H"5(!0`4`.P!][
M\A2&(3GCH/:F(2@`H`*`"@`H`=@#[WY"D,0G/'0>U,0H4D9/`]30*X;@OW1^
M)Z__`%OY^],+7W_K^OZ0VD,*`%`R>*`%X'N?3M2&(23UIB$H`*`"@`H`*`%)
MXP.!2L,2F(<W1?I_4TD-B!2W0?C3);L+E5Z?,?7M_G_.*8:L`2=Q/I_45+&M
M@V[?O<>W>B_8=NX%L\`8'H*+!<;3$%`!0`4`*`2<`9H`7@=>3[?Y_P`^M(8A
M)/6F(2@`H`*`"@!0">E`"[<8(8'O3B_>7J-H;2$.V]SP*5QV#/8#%%@&TQ!0
M`4`%`!0`[;W/`I7'8,]@,46`0*6Z#\:9+=A<JO3YCZ]O\_YQ3#5B$DG)I#$H
M`*`'8`^\?P%*XQ"QQ@<#T%%@N)3$%`!0`4`%`!0`4`%`"@$G`&3[4!L/("A=
MW)QT!]_\_P#UJ$)W>PPL3[#T%`)6%"\9/`I7*L*&`5MHQQU[]:5NX7&50@H`
M*`"@`H`=C'WN/;O2OV&(6XP.!18+B4Q!0`4`%`!0`4`/;!)4'&#T[?Y_SFI7
M<;`J?ER,<=_K51>OS!H7(VD=2!U-3U&1U1(4`%`!0`4`*`3SV]:+@+D#H,GU
M-(8@!8\9)-,3?<7`7[W)]`?\_I^E,6KV$+$^P]!2!*PE`PH`4#C).!2N,7=C
M[O'OWHMW"XVF(*`"@`H`*`"@`H`*`"@!VW'W^/;O_P#6_']:8KWV`MQ@#`_S
M_GTI!87:6"X].I^II7L583(7H,GU-&X"$DG)YIB%7HWT_J*3&AM,04`%`"@<
M9/`I7&+NQ]WCW[T6[A<;3$%`!0`4`%`!0`4`*`3TH`<^`[=SFDMAO<1CG;]/
MZU4/B^8,5!G<,@<=Z5A"JNS+.N,<`$=__K=?R]:M-7T_K^OZ8$=0`4`*`3TH
M`7@>Y_2D,0DGK3$+MQ]_CV[_`/UOQ_6F*]]@+<8`P/\`/^?2D%AM`PH`4#-`
M"Y`Z<GU-(8A))R>:8A*`"@`H`*`"@`H`*`"@`H`*`%`).!UH`7`7K\Q]!TI;
MC%<Y"_3H/K0@8RF(*`'+T;Z?U%)C0VF(4`GZ>M`"Y`Z<GU-(8A))R>:8A*`"
M@`H`*`"@`H`*`'8`^]^0I#$)SQT'M3$*_P!]OK26PWN!Z)]/ZFJA\7S$QT:[
MMP)P,<GTYHZ?-?DP#>#A2ORC@>H_Q_'\,41W0$=(!V`/O?D*0Q"<\=![4Q"A
M21D\#U-`KAN"_='XGK_];^?O3"U]_P"OZ_I#:0PH`4#)XH`7@>Y].U(8A)/6
MF(2@`H`*`"@`H`*`"@`H`*`"@`H`*`'%L\`8'H*5AW&TQ#FZ+]/ZFDAL;3$%
M`#E!(8`9X_J*3&@X'7D^W^?\^M`"$D]:8A*`"@`H`*`"@`H`*`';>YX%*X[!
MGL!BBP#:8@H`>PR['H,]:2>@WN!`PN#V[CWIP^+Y@]@`(5P>./ZT[Z?-?DP$
M"GJ>/K1%^\O45@SV`Q4V&(%+=!^-,ENPN57I\Q]>W^?\XIAJQ"23DTAB4`%`
M#L`?>/X"E<8A8XP.!Z"BP7$IB"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M'-T7Z?U-)#8VF(=C'WN/;O2OV&*#E6`X&/ZB@!E,04`%`!0`4`%`!0`H!//;
MUHN`N0.@R?4TAC:8@H`*`"@![D,YSP0>M2M$-[B[#A3D``=<^].+][Y@UH`(
M"L%YP.I_"GTU[K\F`P9)]33CNA,7`7[W)]`?\_I^E`M7L(6)]AZ"D"5A*!A0
M`H'&2<"E<8N['W>/?O1;N%QM,04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`#R/E4DX&/ZFD,3=C[O'OWHMW"XVF(<O1OI_44F-#:8@H`*`"@`H`4`G
MI0`O`]S^E(8A)/6F(2@`H`*`"@!0">E`#GP';N<TEL-[B,<[?I_6JA\7S!C@
MI56W<<=.]/IKW7ZDIWV%CP%W'`P<<]S_`/6[CGM23=]/^#_7W"=]R,@CK2*O
M<2@!0,T`+D#IR?4TAB$DG)YIB$H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`'`!NV/?M2V'N*1M[9]^U&X;",20I//']30@8VF(*`'+T;Z?U%)C0VF(
M*`"@`H`=@#[WY"D,0G/'0>U,0E`!0`4`%`!0`[`'WOR%(8A.>.@]J8AS*2S$
M\#)Y-"V!O44L%"[1VZGKU_S[^].+28FK[_U_7](6'!W!@-N.3Z<_Y^OH:.GS
M_P`QB2<X*G*#@>WU]_T].E..Z]0&J3T'(]#4,5KBX7L1GT[?G_GZFE=AMO\`
MU_7D-;.<-QCM30[W$I@%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`*23UH``<4`.8`A<<<=#]:2&-((.",4Q"4`.7HWT_J*3&AM,04`.V]SP*5QV
M#/8#%%@&TQ!0`4`%`!0`[;W/`I7'8,]@,46`0*6Z#\:9+=A<JO3YCZ]O\_YQ
M3#5BN"SL3TSU-3<JP,`0N#V[_6A``RJ./4#^=/I\_P!&`*2ASNP?0?U_S^%.
M.K0AI8XP.!Z"IL.XE,0X-Q@C(I6%8-N?N\^W>B_<+VW$`).`,FF,?Y97[V,^
MF<?Y_"IYK[$<U]A"K'^[CT!%.Z&FO/\`$38WIGZ<T70[H;3&%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`.;HOT_J:2&Q`>,$9%%@%QW!S1<`7HWT_J*&"$
M`)Y[>M.XA<@=!D^II#&TQ!0`4`%`!0`H!//;UHN`N0.@R?4TAB`%CQDDTQ-]
MQ<!?O<GT!_S^GZ4Q:O80L3[#T%($K"4#'$[_`+QP?6E:P]Q67A<D#C^M"86$
MW8&%R/>JMIKW7ZA?L(.M..XA*D`H`*`'A.,L<"E<EOL!D;L<?S/XT<J#E0RF
M4%`!TZ4`*6)Z\T6$E82@84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#FZ+]/Z
MFDAL;3$*`2>*`';@`<@,3_G_`#_.IL.XTDGK5"$H`*`"@`H`4`GI0`O`]S^E
M(8A)/6F(7;C[_'MW_P#K?C^M,5[[`6XP!@?Y_P`^E(+#:!A0`H&:`%R!TY/J
M:0Q"23D\TQ!5)JP"4F[@%(`H`<&P.!SZTK"M<.J-ZY!_G1U#J-IC"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`=G/WN??O2MV&(1QD<BBX"GHOT_J:
M`#`'WNOH*`$)SQT'M3$)0`4`%`!0`4`.P!][\A2&(3GCH/:F(4*2,G@>IH%<
M-P7[H_$]?_K?S]Z86OO_`%_7](;2&%`"@9/%`"\#W/IVI#$))ZTQ"4`%`!0`
M4`%`!0`4`*#@Y%``<=J`$H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@!P!'.=M(8I<D8`P*+!<93$%`!0`4`%`#MO<\"E<=@SV`Q18!`I;H/QIDMV
M%RJ]/F/KV_S_`)Q3#5B$DG)I#$H`*`'8`^\?P%*XQ"QQ@<#T%%@N)3$%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`#MC'HI_*E="NAM,84`%`!0`4`%`!0`4`%`!
M0`4`%`!0`[('09/J:0QM,04`%`!0`4`*`3SV]:+@+D#H,GU-(8@!8\9)-,3?
M<7`7[W)]`?\`/Z?I3%J]A"Q/L/04@2L)0,*`%`XR3@4KC%W8^[Q[]Z+=PN-I
MB"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!0N><@#U-*XKBX3^\?R_^O1J&H;&[
M#(]1S1=!="MG;\_WL]^O^?K0O(2WT&4R@H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@!0">E`"\#W/Z4AB$D]:8A=N/O\>W?_P"M^/ZTQ7OL!;C`&!_G_/I2
M"PV@84`*!F@!<@=.3ZFD,0DDY/-,0E`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`*&(Z46$U<7Y3[']*6H:B`9.!3&+A1UY/H.G^?\YI:BU?]?U_704,2<`+
M^0HL*R$?&[BA#6PVF,*`"@`H`*`"@`H`*`"@`H`*`"@`H`=@#[WY"D,0G/'0
M>U,0H4D9/`]30*X;@OW1^)Z__6_G[TPM??\`K^OZ0VD,*`%`R>*`%X'N?3M2
M&(23UIB$H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`53@YH8FK
MB_)ZM],?Y_E2U#47)88'"_Y_/_.*!;"9"_=Z^IHMW':^XY2Q^\25[Y_SU_6D
M[=!-);;D=44%`!0`4`%`!0`4`%`!0`4`.V]SP*5QV#/8#%%@$"EN@_&F2W87
M*KT^8^O;_/\`G%,-6(22<FD,2@`H`=@#[Q_`4KC$+'&!P/046"XE,04`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.!P"",@TK":#*CH
MO/N<T:A9B$D]33':PE`!0`4`%`!0`4`%`!0`4`.R!T&3ZFD,0`L>,DFF)ON+
M@+][D^@/^?T_2F+5["%B?8>@I`E82@84`*!QDG`I7&+NQ]WCW[T6[A<;3$%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`.VX^_Q[=__`*WX_K3%>^P%N,`8'^?\^E(+#:!A
M0`H&:`%R!TY/J:0Q"23D\TQ"4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#
MXP&<`]*3T0UN-))ZTQ"4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
J`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4``/_9
`

#End
