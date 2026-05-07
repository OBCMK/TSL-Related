#Version 7
#BeginDescription
-= version 1.02 -===- as@hsb-cad.com -===- 23-08-07 =-
//Pijp naar boven toegevoegd bij schuine elementen
-= version 1.01 -===- as@hsb-cad.com -===- 07-07-04 =-
//milling removed
//text in Element-XY-Plane
-= version 1.00 -===- as@hsb-cad.com -===- 29-06-04 =-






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
String Pvatxt[] = {"VOOR" , "VOOR OVAAL" , "ACHTER" , "ACHTER OVAAL" , "LOZE LEIDING", "UIT"};
String AansluitingStr[] = { "Boven" , "Onder" , "Onder en Boven" , "Geen" };
String NaamStr[] = {"Stopcontact" , "Stopcontact Dubbel" , "Schakelaar" , "Schakelaar Dubbel" , "Schakelaar Hotel" , "Trek Schakelaar" , "Trek Schakelaar Hotel" , "Lichtpunt" , "Water", "Aardedoos", "Overig Open", "Overig Dicht"};
String TweeStr[] = {"Enkel" , "Dubbel" , "Drie dubbel" , "Ovaal" , "Geen"};
String DoosStr[] = {"Normaal" , "Bocht", "Afwijkend"};

//String ToolStr[] = {"Frees" , "Boor" };

PropString Naam	(0, NaamStr, "Naam", 0);
PropString Tekst	(1, Pvatxt, "Tekst ",0);
PropString Aantal (2, TweeStr, "Aantal dozen",0);
PropInt Hoogte	(3, U(1050), "Hoogte tot hart doos");
PropString Doos	(4, DoosStr, "Type doos", 0);
PropInt Diameter	(5, U(90), "Diameter van de doos");
PropInt PijpDia	(6, U(16), "Pijpdiameter in mm");
PropString PijpRicht	(7, AansluitingStr, "Pijp richting", 0);
//PropString Tool	(8, ToolStr, "Soort Gereedschap",1);
PropInt Grootte      (9, U(40),"Symbool grootte");

PropInt Mschuin      (10, U(100),"Afstand schuine buis");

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
Display disp3(4);  // Groen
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
_PtG.setLength(0);
_PtG.append(PtFr);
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


if (Aantal == "Enkel"){
Point3d ptC1 = PtFr - 0.5 * Diameter * VecElX ;
Point3d ptC2 = PtFr + 0.5 * Diameter * VecElX ;

PLine plC( VecElZ );
plC.addVertex(ptC1);
plC.addVertex(ptC2,1);
plC.addVertex(ptC1,1);

disp5.draw(plC);
}

if (Aantal == "Ovaal"){
Point3d ptC1 = PtFr - 0.5 * Diameter * VecElX ;
Point3d ptC2 = PtFr +  0.5 * Diameter * VecElX ;

//Point3d Pva1 = PtFr - 0.5 * Diameter * VecElX;
//Point3d Pva2 = PtFr - 1 * Diameter * VecElY;

PLine plC( VecElZ );
plC.addVertex(ptC1);
plC.addVertex(ptC2,1.5);
plC.addVertex(ptC1,1.5);

//PLine Pva( VecElZ );
//Pva.addVertex(Pva1);
//Pva.addVertex(Pva2,1);
//Pva.addVertex(Pva1,1);

disp5.draw(plC);
//disp5.draw(Pva);
}

if (Aantal == "Dubbel"){
Point3d ptC1 = PtFr - 0.5 * Diameter * VecElX ;
Point3d ptC2 = PtFr + 0.5 * Diameter * VecElX ;

Point3d Pva1 = PtFr + 1.5 * Diameter * VecElX;
Point3d Pva2 = PtFr + 0.5 * Diameter * VecElX;

PLine plC( VecElZ );
plC.addVertex(ptC1);
plC.addVertex(ptC2,1);
plC.addVertex(ptC1,1);

PLine Pva( VecElZ );
Pva.addVertex(Pva1);
Pva.addVertex(Pva2,1);
Pva.addVertex(Pva1,1);

disp5.draw(plC);
disp5.draw(Pva);
}

if (Aantal == "Drie dubbel"){
Point3d ptC1 = PtFr - 0.5 * Diameter * VecElX ;
Point3d ptC2 = PtFr + 0.5 * Diameter * VecElX ;

Point3d Pva1 = PtFr + 1.5 * Diameter * VecElX;
Point3d Pva2 = PtFr + 0.5 * Diameter * VecElX;

Point3d PVa1 = PtFr + 2.5 * Diameter * VecElX;
Point3d PVa2 = PtFr + 1.5 * Diameter * VecElX;



PLine plC( VecElZ );
plC.addVertex(ptC1);
plC.addVertex(ptC2,1);
plC.addVertex(ptC1,1);

PLine Pva( VecElZ );
Pva.addVertex(Pva1);
Pva.addVertex(Pva2,1);
Pva.addVertex(Pva1,1);

PLine PVa( VecElZ );
PVa.addVertex(PVa1);
PVa.addVertex(PVa2,1);
PVa.addVertex(PVa1,1);

disp5.draw(plC);
disp5.draw(Pva);
disp5.draw(PVa);
}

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
if (Tekst == "VOOR"){
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 5 * VecElZ * Zijde );
  Point3d PtY2 = PtY1 - (Grootte * 1 * VecElX * Zijde * -1);
  disp3.textHeight(Grootte);
  disp3.draw(Tekst, PtY2, VecElZ * Zijde, VecElX * Zijde, 1, 0);
  Point3d PtY3 = PtFr  + 0.5*VecElX*Diameter*-Zijde;
  Point3d PtY4 = PtY3 + 3*VecElY*Diameter*-Zijde;
  disp3.draw(Tekst, PtY4, VecElY * +Zijde, VecElX * -Zijde, 1, 0);
}

if (Tekst == "VOOR OVAAL"){
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 5 * VecElZ * Zijde );
  Point3d PtY2 = PtY1 - (Grootte * 1 * VecElX * Zijde * -1);
  disp3.textHeight(Grootte);
  disp3.draw(Tekst, PtY2, VecElZ * Zijde, VecElX * Zijde, 1, 0);
  Point3d PtY3 = PtFr  + 0.5*VecElX*Diameter*-Zijde;
  Point3d PtY4 = PtY3 + 7*VecElY*Diameter*-Zijde;
  disp3.draw(Tekst, PtY4, VecElY * +Zijde, VecElX * -Zijde, 1, 0);
}

if (Tekst == "ACHTER"){
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 5 * VecElZ * Zijde );
  Point3d PtY2 = PtY1 - (Grootte * 1 * VecElX * Zijde * -1);
  disp3.textHeight(Grootte);
  disp3.draw(Tekst, PtY2, VecElZ * Zijde, VecElX * Zijde, 1, 0);
  Point3d PtY3 = PtFr  + 0.5*VecElX*Diameter*-Zijde;
  Point3d PtY4 = PtY3 + 4*VecElY*Diameter*-Zijde;
  disp3.draw(Tekst, PtY4, VecElY * +Zijde, VecElX * -Zijde, 1, 0);


}

if (Tekst == "ACHTER OVAAL"){
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 5 * VecElZ * Zijde );
  Point3d PtY2 = PtY1 - (Grootte * 1 * VecElX * Zijde * -1);
  disp3.textHeight(Grootte);
  disp3.draw(Tekst, PtY2, VecElZ * Zijde, VecElX * Zijde, 1, 0);
  Point3d PtY3 = PtFr  + 0.5*VecElX*Diameter*-Zijde;
  Point3d PtY4 = PtY3 + -1*VecElY*Diameter*-Zijde;
  disp3.draw(Tekst, PtY4, VecElY * +Zijde, VecElX * -Zijde, 1, 0);
}

if (Tekst == "LOZE LEIDING"){
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 5 * VecElZ * Zijde );
  Point3d PtY2 = PtY1 - (Grootte * 1 * VecElX * Zijde * -1);
  disp3.textHeight(Grootte);
  disp3.draw(Tekst, PtY2, VecElZ * Zijde, VecElX * Zijde, 1, 0);
  Point3d PtY3 = PtFr  + 0.5*VecElX*Diameter*-Zijde;
  Point3d PtY4 = PtY3 + 5*VecElY*Diameter*-Zijde;
  disp3.draw(Tekst, PtY4, VecElY * +Zijde, VecElX * -Zijde, 1, 0);
}


// Plaats de hoogte als tekst
if (Tekst == "VOOR"){
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 5 * VecElZ * Zijde);
  Point3d PtY2 = PtY1 + (Grootte * 1 * VecElX * Zijde * -1);
  disp3.textHeight(Grootte);
  disp3.draw(Hoogte, PtY2, VecElZ * Zijde, VecElX * Zijde, 1, 0);
  Point3d PtY3 = PtFr  + 0.5*VecElX*Diameter*-Zijde;
  Point3d PtY4 = PtY3 - 0.25*VecElY*Diameter*-Zijde;
  disp3.draw(Hoogte, PtY4, VecElY* +Zijde, VecElX * -Zijde, 2, 0);
}

if (Tekst == "VOOR OVAAL"){
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 5 * VecElZ * Zijde);
  Point3d PtY2 = PtY1 + (Grootte * 1 * VecElX * Zijde * -1);
  disp3.textHeight(Grootte);
  disp3.draw(Hoogte, PtY2, VecElZ * Zijde, VecElX * Zijde, 1, 0);
  Point3d PtY3 = PtFr  + -0.5*VecElX*Diameter*-Zijde;
  Point3d PtY4 = PtY3 - 0.5*VecElY*Diameter*-Zijde;
  disp3.draw(Hoogte, PtY4, VecElY* +Zijde, VecElX * -Zijde, 2, 0);
}

if (Tekst == "ACHTER"){
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 5 * VecElZ * Zijde);
  Point3d PtY2 = PtY1 + (Grootte * 1 * VecElX * Zijde * -1);
  disp3.textHeight(Grootte);
  disp3.draw(Hoogte, PtY2, VecElZ * Zijde, VecElX * Zijde, 1, 0);
  Point3d PtY3 = PtFr  + 0.5*VecElX*Diameter*-Zijde;
  Point3d PtY4 = PtY3 - 0.25*VecElY*Diameter*-Zijde;
  disp3.draw(Hoogte, PtY4, VecElY* +Zijde, VecElX * -Zijde, 2, 0);
}

if (Tekst == "ACHTER OVAAL"){
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 5 * VecElZ * Zijde);
  Point3d PtY2 = PtY1 + (Grootte * 1 * VecElX * Zijde * -1);
  disp3.textHeight(Grootte);
  disp3.draw(Hoogte, PtY2, VecElZ * Zijde, VecElX * Zijde, 1, 0);
  Point3d PtY3 = PtFr  + -0.5*VecElX*Diameter*-Zijde;
  Point3d PtY4 = PtY3 - 1*VecElY*Diameter*-Zijde;
  disp3.draw(Hoogte, PtY4, VecElY* +Zijde, VecElX * -Zijde, 2, 0);
}
// Definieer de balkfrezingen en voer uit
if (PijpRicht != "Geen") {
//  arBeam = _ZW.filterBeamsPerpendicular(arBeam);		// deze functie heeft als argument een lijst van balken, en geeft een andere lijst van balken terug. 
  Beam arBeamHit[0];							// declareer een nieuwe lege lijst
  double dXPunt =  VecElX.dotProduct(_Pt0-PtEl);			// bepaal de afstand tussen het invoerpunt van het element en het electra component
  for (int b=0; b<arBeam.length(); b++) {
	
	if( arBeam[b].vecX().isParallelTo(VecElY) )continue;
	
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
    if (arBeamHit[i].bIsValid()) { 				// check if beam is realy a beam
	int bBmIsAngled = FALSE;
	if( !arBeamHit[i].vecX().isParallelTo(VecElX) ){
		bBmIsAngled = TRUE;
	}
      double BmH = arBeamHit[i].dH();					// Balk breedte
      double BmW = arBeamHit[i].dW();				// Balk dikte
      Point3d ptBm = arBeamHit[i].ptCen();				// center punt balk
  
      // bepaal het snijpunt van Pt0 t.o.v. de balk en de afstand in de Z richting
      Plane plB(ptBm,VecElZ.crossProduct(arBeamHit[i].vecX()) );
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

//            FreeProfile fpB(plB, ptBclose);			// Het freesprofiel definieren
//            fpB.setCncMode(_kFingerMill);			// Type frees bepalen
//            arBeamHit[i].addTool(fpB);				// Freesing toevoegen aan de balk

		Point3d PVA11 = PtFr - 0.5 * Diameter * VecElY ;
		ptB.vis(1);
		PVA11.vis(3);
            PLine PlPijp(VecElZ);				// Een lijn in de tekening plaatsen die de pijp weergeeft
		if( bBmIsAngled ){
			PlPijp.addVertex(PVA11);
			PlPijp.addVertex(ptB - VecElY * Mschuin);
			
			Line lnPipe(ptB - VecElY * Mschuin, abs(VecElY.dotProduct(arBeamHit[i].vecX()))/VecElY.dotProduct(arBeamHit[i].vecX()) * arBeamHit[i].vecX());
			Body bdEl(el.plEnvelope(), U(500) * VecElZ, 0 );
			Point3d arPtPipe[] = bdEl.intersectPoints(lnPipe);
			if( arPtPipe.length() == 0 )return;
			PlPijp.addVertex(arPtPipe[arPtPipe.length() - 1]);
		}
		else{
			PlPijp.addVertex(PVA11);
			PlPijp.addVertex(ptB);
		}
            disp5.draw(PlPijp);





// uitgangspijp

if (Aantal == "Geen"){
Point3d ptC1 = ptB - 0.5 * PijpDia * VecElX ;
Point3d ptC2 = ptB + 0.5 * PijpDia * VecElX ;

PLine plC( VecElZ );
plC.addVertex(ptC1);
plC.addVertex(ptC2,1);
plC.addVertex(ptC1,1);


disp5.draw(plC);
}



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

		if( !bBmIsAngled ){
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`#$^])_O?T%4]E_75@/J0"@`H`*`"@`H`
M*`"@`H`IS_ZYJSEN6MAE(84`%`!0!%+VJHB9'5$A0`4`%`!0`4`%`!0!L4Q!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`,3[TG^]_053V7]
M=6`^I`*`"@`H`*`"@`H`*`"@"G/_`*YJSEN6MAE(84`%`!0!%+VJHB9'5$A0
M`4`%`!0`4`%`!0!L4Q!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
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
5@`H`*`"@`H`*`"@`H`*`"@`H`/_9
`








#End
