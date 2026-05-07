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
String NaamStr[] = {"23" , "24" , "25" , "30" , "33" , "34" , "42" , "43" , "44" , "50" , "51" , "52" , "53" , "54" , "55" , "56" , "57" };

PropString Naam	(0, NaamStr, "Naam", 0);
PropString Tekst	(1, "", "Tekst");
PropInt Hoogte	(2, U(0), "Basis hoogte");
PropInt Grootte      (3, U(25),"Symbool grootte");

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

//Vaste variabelen 
int ToolIndex	= 111;
int nSideRight = 0;
int nTurningDirectionWith = 0;
int nOverShoot = 0;

// een Array maken die de pijp positie en diameter opslaat
int PypDia[0];
Point3d PypPos[0];
String PypRic[0];	//"A" = Beide, "B" = Boven, "O" = Onder

// een Array maken die de Klos positie  opslaat
int KlosP[0];	// Klos Positite Hoogte
int KlosW[0];	// KlosDiepte (Breedte)
int KlosH[0];	// KlosHoogte
int KlosO[0];	// Klos Diepte Offset

// een Array maken die de Luik positie  opslaat
int LuikBreedte[0];	// Luik Breedte
int LuikHoogte[0];	// Luik Hoogte
int LuikOffSet[0]; // Luik Positie in hoogte

// een Array maken voor de componenten
int CDia[0];			// Diameter van de frezing
int CHoogte[0];		// Hoogte van de frezing
int COffSet[0];		// Offset tov invoerpunt
int CPijp[0];		// pijpdiameter
String CPijpR[0];	// pijprichting

// Variabelen definieren voor de componenten, Alle genoemde variabelen moeten een waarde krijgen,
// ze mogen nooit weggehaald worden !!!!!!

if (Naam =="23"){
  // Variabelen definieren voor de toe te passen componenten
  //FreesDiameter		Freeshoogte				Frees offset				pijpdiameter			pijprichting
  CDia.append(76);		CHoogte.append(1250);	COffSet.append(-100);		CPijp.append(16);		CPijpR.append("O");	//Doos
  CDia.append(34);		CHoogte.append(1200);	COffSet.append(0);		CPijp.append(16);		CPijpR.append("O");		//Wateraansluiting

  //Luikje definieren
  LuikBreedte.append(300);	LuikHoogte.append(180);	LuikOffSet.append(0);

  // Klos Positie, Hoogte en Dikte definieren
  //KlosPositiehoogte	klosbreedte			kloshoogte				klos offset naar achteren
  KlosP.append(219);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(699);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(1178);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
}

if (Naam =="24"){
  // Variabelen definieren voor de toe te passen componenten
  //FreesDiameter		Freeshoogte				Frees offset				pijpdiameter			pijprichting
  CDia.append(76);		CHoogte.append(1900);	COffSet.append(-50);		CPijp.append(16);		CPijpR.append("A");	//Doos
  CDia.append(34);		CHoogte.append(1200);	COffSet.append(0);		CPijp.append(16);		CPijpR.append("O");		//Wateraansluiting

  //Luikje definieren
  LuikBreedte.append(300);	LuikHoogte.append(180);	LuikOffSet.append(0);

  // Klos Positie, Hoogte en Dikte definieren
  //KlosPositiehoogte	klosbreedte			kloshoogte				klos offset naar achteren
  KlosP.append(219);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(699);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(1178);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
}

if (Naam =="25"){
  // Variabelen definieren voor de toe te passen componenten
  //FreesDiameter		Freeshoogte				Frees offset				pijpdiameter			pijprichting
  CDia.append(76);		CHoogte.append(1250);	COffSet.append(-50);		CPijp.append(16);		CPijpR.append("O");	//Doos
  CDia.append(34);		CHoogte.append(1200);	COffSet.append(0);		CPijp.append(16);		CPijpR.append("O");		//Wateraansluiting

  //Luikje definieren
  LuikBreedte.append(300);	LuikHoogte.append(180);	LuikOffSet.append(0);

  // Klos Positie, Hoogte en Dikte definieren
  //KlosPositiehoogte	klosbreedte			kloshoogte				klos offset naar achteren
  KlosP.append(219);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(699);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(1178);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
}

if (Naam =="30"){
  // Variabelen definieren voor de toe te passen componenten
  //FreesDiameter		Freeshoogte				Frees offset				pijpdiameter			pijprichting
  CDia.append(76);		CHoogte.append(1000);	COffSet.append(0);		CPijp.append(16);		CPijpR.append("B");	//Doos
  CDia.append(76);		CHoogte.append(1800);	COffSet.append(0);		CPijp.append(16);		CPijpR.append("G");		//Wateraansluiting
}

if (Naam =="33"){
  // Variabelen definieren voor de toe te passen componenten
  //FreesDiameter		Freeshoogte				Frees offset				pijpdiameter			pijprichting
  CDia.append(76);		CHoogte.append(1000);	COffSet.append(0);		CPijp.append(16);		CPijpR.append("A");	//Doos

  //Luikje definieren
  LuikBreedte.append(300);	LuikHoogte.append(180);	LuikOffSet.append(0);

}

if (Naam =="34"){
  // Variabelen definieren voor de toe te passen componenten
  //FreesDiameter		Freeshoogte				Frees offset				pijpdiameter			pijprichting
  CDia.append(34);		CHoogte.append(650);	COffSet.append(0);		CPijp.append(16);		CPijpR.append("B");		//Wateraansluiting

  //Luikje definieren
  LuikBreedte.append(300);	LuikHoogte.append(180);	LuikOffSet.append(2487);

  // Klos Positie, Hoogte en Dikte definieren
  //KlosPositiehoogte	klosbreedte			kloshoogte				klos offset naar achteren
  KlosP.append(627);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(1210);	KlosW.append(41);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(2210);	KlosW.append(41);	KlosH.append(45);		KlosO.append(20);
}

if (Naam =="42"){
  // Variabelen definieren voor de toe te passen componenten
  //FreesDiameter		Freeshoogte				Frees offset				pijpdiameter			pijprichting
  CDia.append(76);		CHoogte.append(550);		COffSet.append(-250);		CPijp.append(16);		CPijpR.append("O");	//Doos
  CDia.append(76);		CHoogte.append(1910);	COffSet.append(0);		CPijp.append(16);		CPijpR.append("B");	//Wateraansluiting
  CDia.append(34);		CHoogte.append(650);		COffSet.append(60);		CPijp.append(16);		CPijpR.append("O");	//Wateraansluiting
  CDia.append(34);		CHoogte.append(650);		COffSet.append(-60);		CPijp.append(16);		CPijpR.append("O");	//Wateraansluiting

  //Luikje definieren
  LuikBreedte.append(600);	LuikHoogte.append(180);	LuikOffSet.append(0);

  // Klos Positie, Hoogte en Dikte definieren
  //KlosPositiehoogte	klosbreedte			kloshoogte				klos offset naar achteren
  KlosP.append(219);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(628);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(673);	KlosW.append(15);	KlosH.append(550);	KlosO.append(10);
}

if (Naam =="43"){
  // Variabelen definieren voor de toe te passen componenten
  //FreesDiameter		Freeshoogte				Frees offset				pijpdiameter			pijprichting
  CDia.append(76);		CHoogte.append(550);		COffSet.append(-250);		CPijp.append(16);		CPijpR.append("O");	//Doos
  CDia.append(76);		CHoogte.append(1850);	COffSet.append(0);		CPijp.append(16);		CPijpR.append("B");	//Wateraansluiting
  CDia.append(34);		CHoogte.append(650);		COffSet.append(60);		CPijp.append(16);		CPijpR.append("O");	//Wateraansluiting
  CDia.append(34);		CHoogte.append(650);		COffSet.append(-60);		CPijp.append(16);		CPijpR.append("O");	//Wateraansluiting

  //Luikje definieren
  LuikBreedte.append(600);	LuikHoogte.append(180);	LuikOffSet.append(0);

  // Klos Positie, Hoogte en Dikte definieren
  //KlosPositiehoogte	klosbreedte			kloshoogte				klos offset naar achteren
  KlosP.append(219);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(628);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(673);	KlosW.append(15);	KlosH.append(550);	KlosO.append(10);
}

if (Naam =="44"){
  // Variabelen definieren voor de toe te passen componenten
  //FreesDiameter		Freeshoogte				Frees offset				pijpdiameter			pijprichting
  CDia.append(34);		CHoogte.append(650);		COffSet.append(60);		CPijp.append(16);		CPijpR.append("O");	//Wateraansluiting
  CDia.append(34);		CHoogte.append(650);		COffSet.append(-60);		CPijp.append(16);		CPijpR.append("O");	//Wateraansluiting

  //Luikje definieren
  LuikBreedte.append(300);	LuikHoogte.append(180);	LuikOffSet.append(0);

  // Klos Positie, Hoogte en Dikte definieren
  //KlosPositiehoogte	klosbreedte			kloshoogte				klos offset naar achteren
  KlosP.append(219);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(628);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(673);	KlosW.append(15);	KlosH.append(550);	KlosO.append(20);
}

if (Naam =="50"){
  // Variabelen definieren voor de toe te passen componenten
  //FreesDiameter		Freeshoogte				Frees offset				pijpdiameter			pijprichting
  CDia.append(34);		CHoogte.append(800);		COffSet.append(76.5);		CPijp.append(16);		CPijpR.append("O");	//Doos
  CDia.append(34);		CHoogte.append(800);		COffSet.append(-76.5);	CPijp.append(16);		CPijpR.append("O");		//Wateraansluiting

  //Luikje definieren
  LuikBreedte.append(300);	LuikHoogte.append(180);	LuikOffSet.append(0);

  // Klos Positie, Hoogte en Dikte definieren
  //KlosPositiehoogte	klosbreedte			kloshoogte				klos offset naar achteren
  KlosP.append(219);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(778);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
}

if (Naam =="51"){
  // Variabelen definieren voor de toe te passen componenten
  //FreesDiameter		Freeshoogte				Frees offset				pijpdiameter			pijprichting
  CDia.append(34);		CHoogte.append(950);		COffSet.append(0);		CPijp.append(16);		CPijpR.append("O");

  //Luikje definieren
  LuikBreedte.append(300);	LuikHoogte.append(180);	LuikOffSet.append(0);

  // Klos Positie, Hoogte en Dikte definieren
  //KlosPositiehoogte	klosbreedte			kloshoogte				klos offset naar achteren
  KlosP.append(219);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(537);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(928);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
}

if (Naam =="52"){
  // Variabelen definieren voor de toe te passen componenten
  //FreesDiameter		Freeshoogte				Frees offset				pijpdiameter			pijprichting
  CDia.append(34);		CHoogte.append(650);		COffSet.append(0);		CPijp.append(16);		CPijpR.append("O");		//Wateraansluiting

  //Luikje definieren
  LuikBreedte.append(300);	LuikHoogte.append(180);	LuikOffSet.append(0);

  // Klos Positie, Hoogte en Dikte definieren
  //KlosPositiehoogte	klosbreedte			kloshoogte				klos offset naar achteren
  KlosP.append(219);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(628);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(673);	KlosW.append(15);	KlosH.append(200);	KlosO.append(10);
}

if (Naam =="53"){
  // Variabelen definieren voor de toe te passen componenten
  //FreesDiameter		Freeshoogte				Frees offset				pijpdiameter			pijprichting
  CDia.append(34);		CHoogte.append(750);		COffSet.append(0);		CPijp.append(16);		CPijpR.append("O");		//Wateraansluiting

  //Luikje definieren
  LuikBreedte.append(300);	LuikHoogte.append(180);	LuikOffSet.append(0);

  // Klos Positie, Hoogte en Dikte definieren
  //KlosPositiehoogte	klosbreedte			kloshoogte				klos offset naar achteren
  KlosP.append(219);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(728);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(773);	KlosW.append(15);	KlosH.append(200);	KlosO.append(10);
}

if (Naam =="54"){
  // Variabelen definieren voor de toe te passen componenten
  //FreesDiameter		Freeshoogte				Frees offset				pijpdiameter			pijprichting
  CDia.append(34);		CHoogte.append(1200);	COffSet.append(-60);		CPijp.append(16);		CPijpR.append("O");	//Doos
  CDia.append(34);		CHoogte.append(1200);	COffSet.append(60);		CPijp.append(16);		CPijpR.append("O");		//Wateraansluiting

  //Luikje definieren
  LuikBreedte.append(300);	LuikHoogte.append(180);	LuikOffSet.append(0);

  // Klos Positie, Hoogte en Dikte definieren
  //KlosPositiehoogte	klosbreedte			kloshoogte				klos offset naar achteren
  KlosP.append(219);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(699);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(1178);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
}

if (Naam =="55"){
  // Variabelen definieren voor de toe te passen componenten
  //FreesDiameter		Freeshoogte				Frees offset				pijpdiameter			pijprichting
  CDia.append(34);		CHoogte.append(1200);	COffSet.append(-60);		CPijp.append(16);		CPijpR.append("O");	//Doos
  CDia.append(34);		CHoogte.append(1200);	COffSet.append(60);		CPijp.append(16);		CPijpR.append("O");		//Wateraansluiting

  //Luikje definieren
  LuikBreedte.append(300);	LuikHoogte.append(180);	LuikOffSet.append(0);

  // Klos Positie, Hoogte en Dikte definieren
  //KlosPositiehoogte	klosbreedte			kloshoogte				klos offset naar achteren
  KlosP.append(219);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(699);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(1178);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
}

if (Naam =="56"){
  // Variabelen definieren voor de toe te passen componenten
  //FreesDiameter		Freeshoogte				Frees offset				pijpdiameter			pijprichting
  CDia.append(34);		CHoogte.append(900);		COffSet.append(76.5);		CPijp.append(16);		CPijpR.append("O");	//Doos
  CDia.append(34);		CHoogte.append(900);		COffSet.append(-76.5);	CPijp.append(16);		CPijpR.append("O");		//Wateraansluiting

  //Luikje definieren
  LuikBreedte.append(300);	LuikHoogte.append(180);	LuikOffSet.append(0);

  // Klos Positie, Hoogte en Dikte definieren
  //KlosPositiehoogte	klosbreedte			kloshoogte				klos offset naar achteren
  KlosP.append(219);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(549);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(594);	KlosW.append(15);	KlosH.append(284);	KlosO.append(20);
  KlosP.append(878);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
}

if (Naam =="57"){
  // Variabelen definieren voor de toe te passen componenten
  //FreesDiameter		Freeshoogte				Frees offset				pijpdiameter			pijprichting
  CDia.append(34);		CHoogte.append(900);		COffSet.append(0);		CPijp.append(16);		CPijpR.append("O");		//Wateraansluiting

  //Luikje definieren
  LuikBreedte.append(300);	LuikHoogte.append(180);	LuikOffSet.append(0);

  // Klos Positie, Hoogte en Dikte definieren
  //KlosPositiehoogte	klosbreedte			kloshoogte				klos offset naar achteren
  KlosP.append(219);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(549);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
  KlosP.append(594);	KlosW.append(15);	KlosH.append(284);	KlosO.append(20);
  KlosP.append(878);	KlosW.append(20);	KlosH.append(45);		KlosO.append(20);
}

// Als er componenten gedefinieerd zijn dan toe passen
// Teken een cirkel gebaseerd op een punt met een diameter en
// maak de Plaat Freezing en voeg het toe aan de database
if (CDia.length()>0){
  for (int c=0; c<CDia.length(); c++) {
    Point3d PtY0 = Pt0 ;
    Point3d PtY1= PtY0 + ((CHoogte[c] + Hoogte) * VecElY) + (COffSet[c] * VecElX);

    PLine pl1( VecElZ );	pl1.createCircle(PtY1, VecElZ , 0.5 * CDia[c] );	disp5.draw(pl1);
    ElemDrill Frees1(Zone, PtY1, (VecElZ * Zijde), FreesDiepte, CDia[c], ToolIndex);	el.addTool(Frees1);

    PypPos.append(PtY1);
    PypDia.append(CPijp[c]);
    PypRic.append(CPijpR[c]);
  } // end of  for (int l=0; l<CDia.length(); l++) {
}  // end of if (CDia.length()>0){ 


// Als er een luik gedefinieerd is dan toe passen incl Nonailzone en zaaglijnen
if (LuikBreedte.length()>0){
  for (int l=0; l<LuikBreedte.length(); l++) {
    Point3d ptNN0 = (Pt0 + (LuikOffSet[l] * VecElY));
    Point3d ptNN1 = (ptNN0 - (0.5 * LuikBreedte[l] * VecElX));
    Point3d ptNN2 = (ptNN0 + (0.5 * LuikBreedte[l] * VecElX));
    Point3d ptNN3 = (ptNN0 + (0.5 * LuikBreedte[l] * VecElX)  + (LuikHoogte[l] * VecElY));
    Point3d ptNN4 = (ptNN0 - (0.5 * LuikBreedte[l] * VecElX)  + (LuikHoogte[l] * VecElY));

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

    //Zaaglijn maken
    ElemSaw LuikZaag(Zone, plNN, FreesDiepte, 121, _kRight, _kTurnAgainstCourse, _kYes);
    el.addTool(LuikZaag);
  }  //  end of for (int l=0; l<LuikBreedte.length(); l++) {
}  //  end of if (LuikBreedte.length()>0){

// Als er klossen zijn deze toevoegen aan het element en de Array van Balken voor de Frezingen
if (KlosP.length()>0){															//Klossen Toevoegen als de Array Kloshoogte > 0
  if (_bOnElementConstructed || _bOnElementRecalc || _bOnRecalc ) {		// alleen als element of component gemaakt wordt
    int KlosL = 500;			// initiele kloslengte
    int OffSetMax =0;			// Maximale offset van de balk naar rechts
    int OffSetMin = 0;			// Maximale offset van de balk naar links
 
    if (COffSet.length()>0){ 
      for (int s=0; s<COffSet.length(); s++) {
        if (COffSet[s]>OffSetMax) {OffSetMax = COffSet[s];}  
        if (COffSet[s]<OffSetMin) {OffSetMin = COffSet[s];}  
      }
    }
    Point3d PtL = Pt0 + (OffSetMin * VecElX);
    Point3d PtR = Pt0 + (OffSetMax * VecElX);
    int KlosStijl[0];
    int KlosStijlCounter = 0;

    Beam klosBeam[0];
    klosBeam = VecElX.filterBeamsPerpendicularSort(arBeam);					// deze functie heeft als argument een lijst van balken, en geeft een andere lijst van balken terug. 
    for (int b=0; b<klosBeam.length(); b++) {
      double dLen = klosBeam[b].dL();										// bepaal de lengte van de balk
      Vector3d vecBm = klosBeam[b].vecX();									// bepaal de richting van de balk
      Point3d ptBeamBegin = klosBeam[b].ptCen() - 0.5 * dLen * vecBm;	// bepaal het beginpunt van de balk
      double dXBeamBegin = VecElX.dotProduct(ptBeamBegin - Pt0);		// bepaal de afstand van het  beginpunt van de balk en het invoerpunt van het component

      double RefL = VecElX.dotProduct(ptBeamBegin - PtL);
      double RefR = VecElX.dotProduct(ptBeamBegin - PtR);

      if (RefL>=0 && RefR<=0){ 
        KlosStijl.append(b);
      }
      if (RefL>=0 && RefR>=0 && KlosStijlCounter==0){ 
        KlosStijl.append(b); 
        KlosStijlCounter=1;
      }
    }

    for (int k=0; k<KlosStijl.length(); k++) {
      for (int p=0; p<KlosP.length(); p++) {
        double lenL = klosBeam[KlosStijl[k]-1].dL();
        Vector3d vecL = klosBeam[KlosStijl[k]-1].vecX();
        Point3d ptSl(klosBeam[KlosStijl[k]-1].ptCen() - (0.5 * lenL * vecL));
        double XposL = VecElX.dotProduct(ptSl-PtEl);

        double lenR = klosBeam[KlosStijl[k]].dL();
        Vector3d vecR = klosBeam[KlosStijl[k]].vecX();
        Point3d ptSr(klosBeam[KlosStijl[k]].ptCen() - (0.5 * lenR * vecR));
        double XposR = VecElX.dotProduct(ptSr-PtEl);
      
        double PtSAfstand = VecElY.dotProduct( ptSl - _Pt0 );

        double dikte =  klosBeam[KlosStijl[k]-1].dH();
        Point3d ptSc(klosBeam[KlosStijl[k]].ptCen() - (0.5 * lenR * vecR) - ((XposR - XposL) * 0.5 * VecElX) + (dikte * 0.5 * Zijde * VecElZ));
        ptSc = ptSc - (PtSAfstand * VecElY);

        Beam Klos;
        Point3d KlosPos = ptSc + (KlosP[p] * VecElY) + (0.5 * KlosH[p] * VecElY) - (KlosW[p] * 0.5 * Zijde * VecElZ) - (KlosO[p] * Zijde * VecElZ);
        Klos.dbCreate(KlosPos, el.vecX(), el.vecY(), el.vecZ(), KlosL, KlosH[p], KlosW[p]);
        Klos.setColor(3);
        Klos.assignToElementGroup(el,TRUE);
        Klos.stretchDynamicTo(klosBeam[KlosStijl[k]-1]); 
        Klos.stretchDynamicTo(klosBeam[KlosStijl[k]]);
        arBeam.append(Klos);
      }  //  end of for (int p=0; p<KlosP.length(); p++) {
    }  // end of for (int k=0; k<KlosP.length(); k++) {
  }  // end of if (_bOnElementConstructed || _bOnInsert) {
}  // end of if (KlosP.length()>0){

// Definieer de balkfrezingen en voer uit aan de handvan de hierboven gedefinieerde pijp maten
for (int p=0; p<PypDia.length(); p++) {
  Beam arBeamHit[0];														// declareer een nieuwe lege lijst
  arBeam = _ZW.filterBeamsPerpendicular(arBeam);					// deze functie heeft als argument een lijst van balken, en geeft een andere lijst van balken terug. 
  double dXPunt =  VecElX.dotProduct(_Pt0-PtEl);							// bepaal de afstand tussen het invoerpunt van het element en het electra component
  for (int b=0; b<arBeam.length(); b++) {
    double dLen = arBeam[b].dL();											// bepaal de lengte van de balk
    Vector3d vecBm = arBeam[b].vecX();									// bepaal de richting van de balk
    Point3d ptBeamBegin = arBeam[b].ptCen() - 0.5 * dLen * vecBm;		// bepaal het beginpunt van de balk
    double dXBeamBegin = VecElX.dotProduct(ptBeamBegin - PtEl);		// bepaal de afstand van het  beginpunt van de balk en het invoerpunt van het element
    Point3d ptBeamEnd = arBeam[b].ptCen() + 0.5 * dLen * vecBm;		// bepaal het eindpunt van de balk
    double dXBeamEnd = VecElX.dotProduct(ptBeamEnd - PtEl);			// bepaal de afstand van het  eindpunt van de balk en het invoerpunt van het element
    if ( (dXBeamBegin - dXPunt ) * (dXPunt - dXBeamEnd  )>0 ) {
      arBeamHit.append( arBeam[b]);
    }
  }

  for (int i=0; i<arBeamHit.length(); i++) {				// loop for as many beams are selected
    if (arBeamHit[i].bIsValid()) { 						// check if beam is realy a beam
      double BmH = arBeamHit[i].dH();					// Balk breedte
      double BmW = arBeamHit[i].dW();				// Balk dikte
      Point3d ptBm = arBeamHit[i].ptCen();				// center punt balk
  
      // bepaal het snijpunt van Pt0 t.o.v. de balk en de afstand in de Z richting
      Plane plB(ptBm,VecElY );
      Line lnB(PypPos[p],VecElY);
      Point3d ptB = lnB.intersect(plB,0);

      double dBz = VecElZ.dotProduct( ptB - ptBm);
      double dBy = VecElY.dotProduct( ptBm - PypPos[p]);
      if ((dBz * Zijde) >= 0) {								// Als de Z richting goed is dan
        if (((dBz * Zijde) - (0.5 * BmH))<PypDia[p]) {		// als de balk dichter bij Pt0 ligt dan de pijp diameter dan

         int Uitvoeren = 0;
          if (PypRic[p] == "O" && dBy <0) { Uitvoeren = 1; }
          if (PypRic[p] == "B" && dBy >0) { Uitvoeren = 1; }
          if (PypRic[p] == "A") { Uitvoeren = 1; }

          if (Uitvoeren ==1) {
            Point3d ptB1;
            Point3d ptB2;
            Point3d ptB3;
            Point3d ptB4;
            // punten samenstellen voor Polylijn
            ptB1 = (ptB - (0.5 * BmW * VecElY));
            ptB1 = (ptB1 - (0.5 * PypDia[p]* VecElX));
            if (Zijde == 1){ ptB2 = (ptB1 - (PypDia[p]* VecElZ)); } else { ptB2 = (ptB1 + (PypDia[p]* VecElZ)); }
            ptB3 = (ptB2 + (PypDia[p]* VecElX));
            if (Zijde == 1){ ptB4 = (ptB3 + (PypDia[p]* VecElZ)); } else { ptB4 = (ptB3 - (PypDia[p]* VecElZ)); }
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

            PLine PlPijp(PypPos[p] , ptB );				// Een lijn in de tekening plaatsen die de pijp weergeeft
            disp5.draw(PlPijp);

		//Punten voor de nonailzone bepalen
		Point3d ptNNa = (ptB - (0.5 * BmW * VecElY));
		Point3d ptNNb = (ptB + (0.5 * BmW * VecElY));
		Point3d ptNN1 = (ptNNa - (0.5 * PypDia[p]* VecElX));
		Point3d ptNN2 = (ptNNa + (0.5 * PypDia[p]* VecElX));
		Point3d ptNN3 = (ptNNb + (0.5 * PypDia[p]* VecElX));
		Point3d ptNN4 = (ptNNb - (0.5 * PypDia[p]* VecElX));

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
          } // end if (Uitvoeren ==1) {
        } // end if ((dBz - (0.5 * BmH))<BmFreesDiepte) 
      } // end if (dBz => 0)
    } // end if (_Beam[i].bIsValid())
  } // end for  i<_Beam.length()
} // end for (int p=0; p<PypDia.length(); p++) {

//Teken het symbool
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 2.5 * VecElZ * Zijde);
  Point3d PtY2 = PtY1 + (Grootte * 2 * VecElZ * Zijde );
  PLine Lijn1(PtY0, PtY1);
  PLine Lijn2( VecElY );
  Lijn2.createCircle(PtY2, VecElY , Grootte * 2 );
  disp3.textHeight(Grootte);
  disp3.draw( "  " + Naam , PtY1, VecElZ * Zijde, VecElX * Zijde, 0, 0);
  disp3.draw(Lijn1);
  disp3.draw(Lijn2);

// Plaats de gewenste tekst
if (Tekst !=""){
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 7.5 * VecElZ * Zijde );
  Point3d PtY2 = PtY1 - (Grootte * 1 * VecElX * Zijde * -1);
  disp3.textHeight(Grootte);
  disp3.draw(Tekst, PtY2, VecElZ * Zijde, VecElX * Zijde, 1, 0);
}

// Plaats de hoogte als tekst
if (Hoogte>0){
  Point3d PtY0 = Pt0 +   (FreesDiepte * VecElZ * Zijde);
  Point3d PtY1 = PtY0 + (Grootte * 7.5 * VecElZ * Zijde);
  Point3d PtY2 = PtY1 + (Grootte * 1 * VecElX * Zijde * -1);
  disp3.textHeight(Grootte);
  disp3.draw(Hoogte, PtY2, VecElZ * Zijde, VecElX * Zijde, 1, 0);
}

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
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
J`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4``/_9
`






#End
