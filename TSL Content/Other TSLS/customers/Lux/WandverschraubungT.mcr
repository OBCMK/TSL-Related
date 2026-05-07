#Version 8
#BeginDescription
/// Version 1.37   21.05.2010     th@hsbCAD.de
///    - Lage Bohrung bei IW verbindungen angepaßt für wände ohne GKB

erzeugt Wandverschraubung an T-Stössen
Vorraussetzung ist die Definition der Schlüsselwörter "*T" in dem Eigenschaftsfeld "Stabcode" der gewünschten Bauteile. Diese Eigenschaften können in der Detailbibliothek vordefiniert werden.







































#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 37
#KeyWords 
#BeginContents
/// Version 1.37   21.05.2010     th@hsbCAD.de
///    - Lage Bohrung bei IW verbindungen angepaßt für wände ohne GKB
/// Version 1.36   12.03.2010     AL
///    - Vorgaben für lange GT auf 287 mm geä.
/// Version 1.35   08.01.2009     AL
///    - ToolIingndex von 0 auf 3 geä. Zeile 11   --> Maschinenoptimierung
/// Version 1.34   14.08.2008     AL
///    - Max. Bohrtiefen der neuen längeren Bohrer angepasst!
/// Version 1.33   08.03.2008     AL
///    - AW31,2 hinzu
/// Version 1.32   08.10.2007     AL
///    - Änderung V 1.30 optimiert --> Verlängerung nur bei GT=nein
/// Version 1.31   24.04.2007     AL
///    - Abstand untern von 30 auf 34 cm geä.
///    - Bohrabstand von 67,8 auf 101,7 cm geä.
/// Version 1.30   03.04.2007     th@hsbCAD.de
///    - visuelle Bohrtiefe 16mm Bohrungen um 1mm verlängert um zu komplexe Volumenkörper zu vermeiden
/// Version 1.29   21.01.2007   AL
///    - Stab-Bohrung 16 mm in aufstoßendem Stiel - mit GT- berichtigt! Z.378
/// Version 1.28   09.08.2006   th@hsbCAD.de
///    - Inthermobohrung ohne GT wird nur noch als Volumen angezeigt, um eventuelle Modellierungsfehler
///      der Platte zur Nagelreihen-Erzeugung auszuschließen. Z.610
/// Version 1.27   13.03.2006     AL
///    - Bei Verb IW-AW (ohne GT) wird die Bohrung 16 mm nur noch von einer Seite (innen) gebohrt.   Z. 560
///    - Die "max. CNC-Bohrtiefe" wird nicht mehr benötigt!
/// Version 1.26   23.01.2006     AL
///    - Bei Verb IW-AW (ohne GT) mit GKB wird die Bohrung 16 mm der Zone -2 (GKB) zugeordnet.   Z. 548
/// Version 1.25   08.12.2005     AL
///    - Bei Verb IW-AW (mit GT) mit GKB wird die Ermittlung  der Lage der Stabbohrung (16 mm) die GKB berücksichtigt.   Z. 373 u. 433
/// Version 1.24   11.11.2005     th@hsbCAD.de
///    - Sperrfläche des T-Stoßes für 'Nageln auf Platten' veröffentlicht
/// Version 1.23   27.10.2005     th@hsbCAD.de
///    - Anbohren bei GKB-Elementen erfolgt in Zone -2
/// Version 1.22   27.10.2005     th@hsbCAD.de
///    - Sperrfläche in GKB Zone des durchlaufenden Elements
/// Version 1.21   06.07.2005     th@hsb-systems.de
///    - Raumbemassung für Giebelwände integriert
/// Version 1.21   04.03.2004     th@hsb-systems.de
///    - Infodarstellung bei nicht berechneten Wänden
/// Version 1.20   16.12.2004     th@hsb-systems.de
///    - Wände unterschiedlicher Erhebung (Giebel) können nun
///      verbunden werden
/// Version 1.100   08.11.2004     AL
///    - neuen Innenwandtyp "M" erzeugt
/// Version 1.99   08.10.2004     th@hsb-systems.de
///    - GT im Bereich vobn Öffnungen verbessert
/// Version 1.98   04.10.2004     AL
///     - Vorgabe "Abstand aus Mitte" von 40 auf neu 42 mm geä.!
/// Version 1.97   27.09.2004     AL
///    WBZ Bohrungen verbessert!
/// Version 1.96   08.09.2004     AL
///    bei GT-Größe = 0 werden keine Fräslinien erzeugt; Zeile 525
/// Version 1.95   02.08.2004   AL
///    Bohrungsbeschreibung wird im A-Fenster "Höhenschnitt" (Layout) nicht mehr angezeigt!
/// Version 1.94   08.07.2004   AL
///    Grifflochabstand wird jetzt übernommen!  Zeile 522-523
/// Version 1.93   30.06.2004   th@hsb-systems.de
///    WBZ Bohrungen verbessert
/// Version 1.92   23.06.2004   th@hsb-systems.de
///    WBZ Bohrungen festgelegt
/// Version 1.91   13.05.2004   th@hsb-systems.de
///       Grifftaschen im Bereich von Öffnungen werden nicht erzeugt
/// Version 1.90   11.06.2004   AL
///    Anbohrtiefe bei Verschr. AW-IW ohne GT auf 60 mm geä. + max.Tiefe (bei 16mm) auf 191 mm geä.
/// Version 1.89   13.05.2004   th@hsb-systems.de
///    Visualisierung der Grifftaschen unabhängig von der Auswahlreihenfolge der Elemente
/// Version 1.88   13.05.2004   th@hsb-systems.de
///    CNC Bohrtiefen unabhängig von der Auswahlreihenfolge der Elemente
/// Version 1.87     Datum: 18.04.2004   AL
///    CNC neue Option 'vollständige Fräsung', Vorgabe 'nein'. Über diese Option wird entschieden, ob die
///    Grifftasche vollständig ausgefräst wird oder ein Steg erhalten bleibt. 
/// Version 1.86     Datum: 12.04.2004   AL
///    Bohrungen jetzt auch bei Wandtyp K+L gegenüber!
/// Version 1.85     Datum: 07.04.2004   th@hsb-systems.de
///    Grifftaschenvisualisierung überarbeitet
/// Version 1.84     Datum: 07.04.2004   th@hsb-systems.de
///    Bemassung der Bohrungen in Planansicht bei Wandtyp 'K' und 'L' ergänzt
///    Bemassung kann über Griff verschoben werden
/// Version 1.83     Datum: 30.03.2004   AL
///    -Daten für außenliegende Bohrung werden nicht mehr erzeugt Zeile 490 !
///    -Bohrungen mit Abstand = 678 als Standard von unten berechnet
/// Version 1.82     Datum: 29.03.2004   AL
///    Minus vor bIsOnInside gesetzt - Zeile 459
/// Version 1.81     Datum: 28.03.2004   th@hsb-systems.de
///    CNC: Bohrung ohne GT nun bei überschreiten der Werkzeugparameter beidseitig
/// Version 1.80    28.03.04    th@hsb-systems.de
///    CNC überarbeitet
///    Grifftaschenvisualisierung überarbeitet
/// Version 1.79    26.03.04    th@hsb-systems.de
///   CNC bugFix Grifftasche
/// Version 1.78    23.03.04    th@hsb-systems.de
///    Maschinenübergabe der Bohrungen in durchlaufender Wand korrigiert
/// Version 1.77    22.03.04    th@hsb-systems.de
///    Darstellung der Ansichtspfeile verbessert
/// Version 1.76    15.03.04    th@hsb-systems.de
///    Maschinenbearbeitung Anbohren ergänzt
/// Version 1.75    15.03.04    th@hsb-systems.de
///    Ausrichtung bei Wandtypen K und L und Sacklochtiefe angepasst
/// Version 1.74    09.03.04    th@hsb-systems.de
///    Volumenkörperbearbeitung verbessert
/// Version 1.73    26.02.04    th@hsb-systems.de
/// Zonenzuordnung ergänzt, Elemdrill ergänzt
/// Version 1.73    26.02.04    th@hsb-systems.de
/// vorgabeseite ergänzt, Sackloch Tiefe = 60mm
/// Version 1.72    25.02.04    th@hsb-systems.de
/// Falzfräsung und Elementwerkzeuge ergänzt
/// Version 1.71    18.02.04 AL
/// Version 1.70    07.05.03    th@hsb-systems.de
/// 


// © 2003 - 2005 Thorsten Huck hsb-Systems gmbh

U(1,"mm");
//String sYN[]={T("nein"),T("ja")};
String sYN[]={T("nein"),T("ja")};
double dTxtH = U(90);
PropInt iDrills ( 0, 3, "Anzahl Bohrungen");
// Define which zone needs to be sawed.
int arZones[] = {1,2,3,4,5};//,6,7,8,9,10};
PropInt nZone(1,arZones,T("Zone"),0);
PropInt nToolingIndex(2,3,T("Tooling index"));

PropString s5T(3,sYN,T("5cm tiefer"),0);
PropString sExtraTxt(1,"","Extratext");

String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString strTurn(4,arSTurn,T("Turning direction"));
int nTurn = arNTurn[arSTurn.find(strTurn,0)];

String arSOShoot[]= {T("No"),T("Yes")};
int arNOShoot[]={_kNo, _kYes};
PropString strOShoot(5,arSOShoot,T("Overshoot"),0);
int nOShoot = arNOShoot[arSOShoot.find(strOShoot,0)];

String arSVacuum[]= {T("No"),T("Yes")};
int arNVacuum[]={_kNo, _kYes};
PropString strVacuum(6,arSVacuum,T("Vacuum"),1);
int nVacuum = arNVacuum[arSVacuum.find(strVacuum,1)];

//PropString's
String arSRabbit[] = {T("Yes"),T("No")};
PropString strRabbit(7,arSRabbit,T("With")+" "+T("Rabbit"),0);






PropDouble dDM0 ( 0, U(16), "Bohrung Durchmesser");
PropDouble dTS ( 1, U(25), "Sackloch Tiefe");
double dTSAW = U(0) ;
PropDouble dSDM1 ( 3, U(63), "Sackloch Durchmesser");
double dSDepth = U(15);
PropDouble dAnbohrT0 ( 4, U(50), "Tiefe anbohren");
double dAnbohrDM = U(6);//, "Durchmesser anbohren");
PropDouble dAbstandU ( 6, U(340), "Abstand unten");// Maß geä.
PropDouble dDrDist ( 7, U(1017), "Bohrabstand vert.");// Maß geä.
PropDouble dHGL ( 9, U(137), "Griffloch Höhe");
PropDouble dBGL ( 10, U(287), "Griffloch Breite");
PropDouble dOffsetGL ( 11, U(0), "Griffloch Abstand");
// Width of milling, opening should be like this: '''''''|----,          ,----|'''''''
PropDouble dMillingWidth(12,U(10),T("Milling width"));
// Depth of milling
PropDouble dMillingDepth(13,U(8),T("Milling depth"));

//declare values for holes which will be done by a drill, non matching diams will be millings
double dArCNCDrillDiam[] = {U(6), U(16), U(21)};
double dArCNCDrillDepth[] = {U(50), U(262), U(262)};//max. Bohrtiefe
double dArCNCMillDepth[] = {U(60), U(72)}; // Inthermo, OSB 

// Convert zones from -5 - 5 to 0 - 10. 
int nZn = nZone;
if (nZone>5)nZn = -nZone+5;






//assign array for valid beams
// alt String arCodes[]={"AT","BT","IT","JT","KT","LT","AE","BE","IE","JE","KE","LE"};//valid beamcodes
String arCodes[]={"AT","BT","CT","FT","IT","JT","KT","LT","MT","AE","BE","CE","FE","IE","JE","KE","LE","ME"};//valid beamcodes
String arCodesIW[]={"IT","JT","KT","LT","MT","IE","JE","KE","LE","ME"};//only interior walls
Beam bmTAn[0];




int sSeiteDefault = 1;
// select 2 elements
if (_bOnInsert){
   _Element.append(getElement("erste Wand wählen oder <ENTER> um zu beenden"));
   _Element.append(getElement("zweite Wand wählen"));
   if (!_Element[0].coordSys().vecX().isPerpendicularTo(_Element[1].coordSys().vecX())) {
	_Beam.append(getBeam("Anschlußstiel wählen oder <ENTER> um zu beenden"));
   }
// bei Typ K + L Bohrung/GT adS.!!!
//   if(_Element[0].code() == "K" || _Element[0].code() == "L"){
//		sSeiteDefault =0;}
//   if(_Element[1].code() == "K" || _Element[1].code() == "L"){
//		sSeiteDefault =0;}
   return;
}

// bei Typ K + L Bohrung/GT adS.!!!
/*   if(_Element[0].code() == "K" || _Element[0].code() == "L"){
		sSeiteDefault =0;}
   if(_Element[1].code() == "K" || _Element[1].code() == "L"){
		sSeiteDefault =0;}
*/
int iFlipSide = -1; // -1 = gegenüber ; 1 = adS
String s1[] = {"Iconseite","Gegenseite"};
PropString sSeite ( 2, s1, "Seite",sSeiteDefault);
if (sSeite == "Iconseite") iFlipSide = 1;




// erase entity if only one element available
if (_Element.length()<1) {
	reportWarning("\nEs wurde nur ein Element gewählt oder das zweite Element wurde gelöscht..\nDie Bearbeitung wird automatisch wieder entfernt.");
	eraseEntity();
	return;
}

_Pt0 = _Element0.coordSys().ptOrg();

//Koordinatensysteme der elemente
CoordSys cs[0]; // all are refered to the element[0] its orientation
cs.append(_Element[0].coordSys());
cs.append(_Element[1].coordSys());

// get outline in planview of wall 0 and 1
PLine pl0 = _Element[0].plOutlineWall();
PLine pl1 = _Element[1].plOutlineWall();

//check if elements are on different Z
	Point3d ptElOrg[0];
	ptElOrg.append(cs[0].ptOrg());
	ptElOrg.append(cs[1].ptOrg());
	if (ptElOrg[0].Z() < ptElOrg[1].Z())
		pl0.transformBy(cs[0].vecY() * (ptElOrg[1].Z() - ptElOrg[0].Z()));
	else if (ptElOrg[0].Z() > ptElOrg[1].Z())
		pl1.transformBy(cs[0].vecY() * (ptElOrg[0].Z() - ptElOrg[1].Z()));



// collect points of polyline 0
Point3d pntsPl0[] = pl0.vertexPoints(TRUE);
Point3d pntsPl1[] = pl1.vertexPoints(TRUE);

// collect the points of pl0 which are on pl1
Point3d pntsCommon0[0];
for (int i=0; i<pntsPl0.length(); i++) {
	if (pl1.isOn(pntsPl0[i])) pntsCommon0.append(pntsPl0[i]);
}

// collect the points of pl1 which are on pl0
Point3d pntsCommon1[0];
for (int i=0; i<pntsPl1.length(); i++) {
	if (pl0.isOn(pntsPl1[i])) pntsCommon1.append(pntsPl1[i]);
}



// determine element with parallel drill axis -------------------------
Point3d p0,p1;
int iEX[0];//Elementindex 0  = element parallel drill axis

if (pntsCommon0.length()==pntsCommon1.length()) {
	reportMessage("\nDie Art der Eckverbindung konnte nicht eindeutig erkannt werden. Bitte überprüfen Sie die Verbindung zwischen Element" + _Element0.number() + " und Element " + _Element1.number() + "!");
	//eraseEntity();
	return;
}
else if (pntsCommon0.length()==2) {
	p0=pntsCommon0[0];
	p1=pntsCommon0[1];
	iEX.append(0);
	iEX.append(1);	
}
else if (pntsCommon1.length()==2) {
	p0=pntsCommon1[0];
	p1=pntsCommon1[1];
	iEX.append(1);
	iEX.append(0);
}
else if ((pntsCommon0.length()<2) && (pntsCommon1.length()<2)) {
	reportMessage("\nDie gewählten Elemente berühren sich nicht oder die Art der Eckverbindung wurde nicht korrekt gewählt. Bitte überprüfen Sie die Verbindung zwischen Element" + _Element0.number() + " und Element " + _Element1.number() + "!");
	//eraseEntity();
	return;
}




//assign array of mid-offsets
double dMidOffset[]={U(54),U(34),U(24),U(0),U(0),U(42),U(42),U(22)};
String sElType[]={"A","B","C","I","J","K","L","M"};
int iElIndex=0;
for (int i=0;i<sElType.length();i++)//find type of element0
   if(sElType[i]==_Element[0].code()) iElIndex=i;

// collect real thickness of each element
	double dElemD[2];
	for (int i=-5;i<6;i++)
	{
		dElemD[0] += _Element[iEX[0]].zone(i).dH();	
		dElemD[1] += _Element[iEX[1]].zone(i).dH();			
	}
	//dElemD.append(_Element[iEX[0]].dPosZOutlineFront() - _Element[iEX[0]].dPosZOutlineBack());
	//dElemD.append(_Element[iEX[1]].dPosZOutlineFront() - _Element[iEX[1]].dPosZOutlineBack());

//bring p0 always to iconside of elem0
Point3d pM = (p0 + p1)/2;


Point3d pTemp;
if (Vector3d(pM-p1).isCodirectionalTo(cs[iEX[0]].vecZ()) ) {
	pTemp=p0;
	p0 = p1;
	p1 = pTemp;
}

//get grip for textdisplay
if (_PtG.length() <= 0) {
   _PtG.append(pM + cs[iEX[0]].vecZ() * dElemD[0] + _ZW * U(150));
}

p0.vis(iEX[0]);
p1.vis(iEX[1]);

// define lnCommon
Line lnCommon(p0,p1-p0);
_Pt0=p0;



// calculate the average point for each polylines
Point3d ptCenPl0(0,0,0);
for (int i=0; i<pntsPl0.length(); i++) { ptCenPl0 += pntsPl0[i]; }
ptCenPl0 /=pntsPl0.length();
Point3d ptCenPl1(0,0,0);
for (int i=0; i<pntsPl1.length(); i++) { ptCenPl1 += pntsPl1[i]; }
ptCenPl1 /=pntsPl1.length();
Point3d pCen[0];
pCen.append(ptCenPl0);
pCen.append(ptCenPl1);
pCen[0].vis(iEX[0]);
pCen[1].vis(iEX[1]);

// calculate vector towards connection
Vector3d vx=p0-pCen[iEX[0]];
vx=vx.dotProduct(cs[iEX[0]].vecX())*cs[iEX[0]].vecX();
vx.normalize();
vx.vis(pCen[iEX[0]],2);

// check if connection is left on element 0, -1 if left, 1 if right
int b0IsLeft=-1;
if (cs[iEX[0]].vecX().isCodirectionalTo(vx))   b0IsLeft=1;

// if T-connection is not perpendicular assign connecting beam and set flag
int bIsSlopedT=-1;
if (!cs[iEX[0]].vecX().isPerpendicularTo(cs[iEX[1]].vecX())) {
	bIsSlopedT=1;
	if (_Beam.length()<=0) {
		//reportWarning("\nEs konnte kein Anschlußstiel gefunden werden.\nDie Bearbeitung wird automatisch entfernt.");
		//eraseEntity();
		return;	
	}
	bmTAn.append(_Beam[0]);//connecting beam of T-conn
}




//collect all beams of element0
Beam bmAll[]=_Element[iEX[0]].beam();

// Display on elem not constructed
	if (bmAll.length()<=0){
		Display dpErr(14);
		dpErr.textHeight(U(20));
		dpErr.draw(scriptName() + ": " +  _Element[iEX[0]].number() + "/" + _Element[iEX[1]].number(),_Pt0,cs[iEX[0]].vecX(),cs[iEX[0]].vecZ(),0,0,_kDeviceX);


	return;
	}
Beam bm0[0];
String sElemType[0];
int bNoValidCode = FALSE;
// find all connecting beams of element 0
for (int i = 0; i <bmAll.length(); i++) {
	String strTokenM = bmAll[i].name("beamcode").token(0);
	if (arCodes.find(strTokenM)>=0) {// found
		// assign type of element0
		if (sElemType.length()<=0) sElemType.append(strTokenM);
		bNoValidCode=TRUE;
		Vector3d vT = bmAll[i].ptCen()-pCen[iEX[0]];
		vT=vT.dotProduct(cs[iEX[0]].vecX())*cs[iEX[0]].vecX();
		vT.normalize();	
		if (vT.isCodirectionalTo(vx)){
			bm0.append(bmAll[i]);
			vT.vis(bmAll[i].ptCen(),1);
		}
	}
}

// just return if no beams are attached to element yet, or if "contruction is deleted"
if (bNoValidCode==FALSE) {
	//reportWarning("\nDie Bauteile der aufstossenden Wand sind nicht korrekt codiert.\nBitte ergänzen Sie den Stabcode *T (* = Wandtyp, z.B. Stabcode = AT)\nund aktualisieren Sie die Verbindung mit dem Befehl 'Balken/Werkzeug neu berechnen' !");	
	return;}
bNoValidCode=FALSE;





// find all connecting beams of element 1
Beam bmAll1[]=_Element[iEX[1]].beam();
Beam bm1[0];


if (bIsSlopedT == 1) {
	bm1.append(bmTAn[0]);
	// assign type of element1 if not done yet
	if (sElemType.length()<=1) sElemType.append(bm1[0].name("beamcode").token(0));
	bNoValidCode=TRUE;
}
else {
	for (int i = 0; i <bmAll1.length(); i++) {
		String strTokenM = bmAll1[i].name("beamcode").token(0);
		if (arCodes.find(strTokenM)>=0) {// found
			Point3d pR1 = (p0 + p1) / 2;
			pR1.setZ( bmAll1[i].ptCen().Z());
			//check radius to mid of element0__________________________
			if (0.8 * dElemD[1]>= Vector3d ( bmAll1[i].ptCen() - pR1).length()) {
				// assign type of element1 if not done yet
				if (sElemType.length()<=1) sElemType.append(strTokenM);
				bNoValidCode=TRUE;
				bm1.append(bmAll1[i]);
				bm1[bm1.length()-1].ptCen().vis(bm1.length());
			}
		
		}
	}
}



int bIsIW = 1;
if (sElemType[0] == "AE") bIsIW = -1;
else if (sElemType[0] == "AE") bIsIW = -1;
else if (sElemType[0] == "BE") bIsIW = -1;
else if (sElemType[0] == "CE") bIsIW = -1;
else if (sElemType[0] == "FE") bIsIW = -1;
else if (sElemType[0] == "IE") bIsIW = 1;
else if (sElemType[0] == "JE") bIsIW = 1;
else if (sElemType[0] == "KE") bIsIW = 1;
else if (sElemType[0] == "LE") bIsIW = 1;

// just return if no beams are attached to element yet, or if "contruction is deleted"
if (bNoValidCode==FALSE) {
	//reportWarning("\nDie Bauteile der durchlaufenden Wand sind nicht korrekt codiert.\nBitte ergänzen Sie den Stabcode *T (* = Wandtyp, z.B. Stabcode = AT)\nund aktualisieren Sie die Verbindung mit dem Befehl 'Balken/Werkzeug neu berechnen' !");	
	return;
}

//get connection side inside/outside
int bIsOnInside = 1;
if (vx.dotProduct(cs[iEX[1]].vecZ()) >= 0) bIsOnInside = -1;

// define default drill direction and insertion of mounting hole
int bThroughIsAW = 1;// _Wall is an outside wall
double dArrowOffset = U(90);
if (arCodesIW.find(sElemType[1])>=0) {// is the _Wall an outside wall ?
	bThroughIsAW = -1;
}

// new standard declarations
	Element el1 = _Element[iEX[1]];
	int nOnIcon = bIsOnInside;

// get the outline of outer zone 
	int nOuterZone;
	Point3d ptOuterZone=el1.ptOrg();
	for (int i = 1 ; i < 6; i++){	
		if (el1.zone(nOnIcon * i).dH()> 0)
		{
			nOuterZone = nOnIcon * i;
			ptOuterZone	=el1.zone(-nOnIcon * i).ptOrg()+el1.zone(-nOnIcon * i).vecZ()*el1.zone(-nOnIcon * i).dH();
		}
	}
	ptOuterZone.vis(6);
	

// wenn GKB auf AW 
	double GKBd = U(0);
//	if (el1.zone(-2).dH() > 0){
//		GKBd = el1.zone(-2).dH(); 
// 	 }
	if (el1.zone(-2).material() == "GKB") {
		GKBd = U(10); 
 	 }



// view direction of _ wall
//int bThroughIconOnConnection = 1;
//if (cs[iEX[1]].ptOrg

//some declarations for the calculation of tooling directions
Plane pnElem0X (bm0[0].ptCen(), cs[iEX[0]].vecZ());
Point3d pDr0,pDr1,pDr2,pB;
int iFlipDir = 1;
double dDr1Offset,dDr2Offset,dBlockOffsetX,dBlockOffsetY;double dMOffset = -U(30) ;
Vector3d vDr1 = vx;
int iGTDefault = 0;
dBlockOffsetX = U(30);
dBlockOffsetY = 0;

 // _wall is outside wall and not sloped connected
if (bThroughIsAW == 1 && bIsSlopedT == -1) {
	pDr0 = lnCommon.intersect(pnElem0X,0) - vx * bm0[0].dD(vx);
	dDr1Offset = bm0[0].dD(vx);
	dDr2Offset = bm0[0].dD(vx) + dAnbohrT0;
	dBlockOffsetY = dElemD[0];
	dBlockOffsetX = 0;
	iGTDefault = 1;
}
PropString sPropGT(0,sYN,"mit Grifftasche",iGTDefault);
String sGT = sPropGT;


// _wall is outside wall but sloped connected
if (bThroughIsAW == 1 && bIsSlopedT == 1) { 
	pDr0 = p0 - vx * (U(50) );
	vDr1 = -cs[iEX[0]].vecZ();
	Plane pnDr0 (pDr0,vx);
	dDr1Offset = Vector3d((lnCommon.intersect(pnDr0,0)) - pDr0).length();
	dDr2Offset = Vector3d((lnCommon.intersect(pnDr0,0)) - pDr0).length() + dAnbohrT0;

}


// I and _ are perpendicular and no mountinghole required
//  original //else if (sGT == "nein" && bThroughIsAW == -1) {
else if (sGT == sYN[0]) {  // GT = nein
	
	// TH 1.37: get ref point according to real zone thicknesses
	pDr0 = lnCommon.intersect(pnElem0X,0) + vx * abs(vx.dotProduct(ptOuterZone-p0));//(dElemD[1]);
	iFlipDir = -1;
	dDr1Offset = dElemD[1] ;
	dDr2Offset = dElemD[1] + dAnbohrT0;
	dMOffset = 0;
	if (bThroughIsAW == 1) dTSAW = U(35);
   //PropDouble dTS ( 2, U(60), "Sackloch Tiefe");
	//bereits in Zeile 37 doppelt deklariert, das geht nicht !!!!

}

// I and _ are perpendicular and mountinghole required
else if (sGT == sYN[1] ) {  // GT = ja
	pDr0 = lnCommon.intersect(pnElem0X,0) - vx * (bm0[0].dD(vx) - GKBd);
	pDr0.vis(3);
	dDr1Offset = bm0[0].dD(vx);
	dDr2Offset = bm0[0].dD(vx) + dAnbohrT0;
	dBlockOffsetY = dElemD[0];
	dBlockOffsetX = 0;
}



if (sElemType[0] == "BT" || sElemType[0] == "CT") dMOffset = -U(10);
else if (sElemType[0] == "IT" || sElemType[0] == "JT" || sElemType[0] == "JE" || sElemType[0] == "IE") dMOffset = U(0);
else if (sElemType[0] == "LT" || sElemType[0] == "KT" || sElemType[0] == "LE" || sElemType[0] == "KE") dMOffset = U(42);
else if (sElemType[0] == "MT" || sElemType[0] == "MT" || sElemType[0] == "ME" || sElemType[0] == "ME") dMOffset = U(22);
PropDouble dAbstandM ( 8, dMOffset, "Abstand aus Mitte");


//bring to bottom level and median offset
pDr0 = pDr0 - _ZW * (pDr0.Z() - cs[iEX[0]].ptOrg().Z()) + cs[iEX[0]].vecZ() * dAbstandM * iFlipSide;
pDr1 = pDr0 + vDr1 * dDr1Offset * iFlipDir;
pDr2 = pDr0 + vDr1 * dDr2Offset * iFlipDir;



pDr0.vis(3);
pDr1.vis(3);
pDr2.vis(3);



// Define drill coordSys
CoordSys csDr (pDr0, vDr1, vDr1.crossProduct(_ZW), _ZW);
CoordSys csBc (p1- vx * bm0[0].dD(vx), vx, vx.crossProduct(_ZW), _ZW);
Sheet sh0[]=_Element[iEX[0]].sheet();
Sheet sh1[]=_Element[iEX[1]].sheet();

// find shortest connection beam and drill distance______________________________________
double dMaxDist;
Line lnZ((p0 + p1)/2, _ZW);
PLine plelzo= _Element[0].plEnvelope((p0 + p1)/2);
Point3d pTmp[] = plelzo.intersectPoints(lnZ);
pTmp = lnZ.orderPoints(pTmp);
dMaxDist = pTmp[1].Z() - _Pt0.Z();




// 5 cm tiefer
double d5T = 0;	//ALn
if (s5T == sYN[1]) d5T = U(50);	//ALn
String sIs5T;
if (s5T == sYN[1]) sIs5T = "" + T("5tiefer") + "";

//double dDrDist = (dMaxDist - dAbstandU - dAbstandO) / (iDrills-1);



// declare the elemtool for el1
ElemDrill elemDr0, elemDr1,elemDr11, elemDr2;
ElemNoNail elemNoNail1;
PLine plNoNail1(vx);
plNoNail1.addVertex(pDr0 + 0.5 * (vx.crossProduct(_ZW) * iFlipSide *dSDM1 + _ZW *  dSDM1)); 
plNoNail1.addVertex(pDr0 + 0.5 * (vx.crossProduct(_ZW) * iFlipSide *dSDM1 - _ZW *  dSDM1)); 
plNoNail1.addVertex(pDr0 - 0.5 * (vx.crossProduct(_ZW) * iFlipSide *dSDM1 + _ZW *  dSDM1)); 
plNoNail1.addVertex(pDr0 - 0.5 * (vx.crossProduct(_ZW) * iFlipSide *dSDM1 - _ZW *  dSDM1)); 
plNoNail1.close();

int nZoneElem1 = 1;
// find zone thickness if gt == nein and icon of el1 is opposite to connection
double dZoneThickness = 0;
// do only for IW
if (sGT == sYN[0] && (_Element[iEX[1]].code() != "A" &&
							 _Element[iEX[1]].code() != "B" &&
							 _Element[iEX[1]].code() != "C" &&
							 _Element[iEX[1]].code() != "F" )){
	if (abs(vx.dotProduct(_Element[iEX[1]].ptOrg() - pDr0)) < abs(vx.dotProduct(_Element[iEX[1]].ptOrg() - pDr1))){
		dZoneThickness = abs(vx.dotProduct(_Element[iEX[1]].ptOrg() - pDr0));
		nZoneElem1 = 1;
	}
	else{
		dZoneThickness = dElemD[iEX[1]] - abs(vx.dotProduct(_Element[iEX[1]].ptOrg() - pDr1)) - _Element[iEX[1]].zone(0).dH();
		nZoneElem1 = -1;
	}
	elemNoNail1 = ElemNoNail(nZoneElem1 * nZone, plNoNail1);
}

// Wenn GT = nein --> Bohrung dr1 1 mm länger
double dZ = U(0);
if (sGT == sYN[0]) { //GT nein
	dZ = U(1);
}

// add Drills
Drill dr0 (pDr1,pDr2,dAnbohrDM/2);	// 6 mm
Drill dr1 (pDr0,pDr1 - vx * dZ,dDM0/2);			// 16 mm	
Drill dr2 (pDr0,pDr0 - vx * (dTS + dTSAW),dSDM1/2);		// 60 mm

// keine Bohrungen durch WBZ 
if (sGT == sYN[1]) { //GT ja
	dr0.excludeMachineForCNC(_kAnyMachine);//durchbohren 6 mm
}
if (sGT == sYN[0]) { //GT nein
	dr1.excludeMachineForCNC(_kAnyMachine);//durchbohren 16 mm
}
dr2.excludeMachineForCNC(_kAnyMachine);//Sackloch 60 mm

/* Original hat dArCNCDrillDepth(max. CNC-Bohrtiefe) berücksichtigt
double elemDr11ja = 0;
if (sGT == sYN[0]) { //GT nein
	//Bohrung 16 mm: restrict max depth of drill to length of tool[1]
	double dMaxDrillDepth = dElemD[1] - U(2);//AL Bohrtiefe - 2 mm

	if (dElemD[1] > dArCNCDrillDepth[1]){ 		// drill from both sides if depth > tool[1]
		if (dElemD[1] >= dArCNCDrillDepth[1] * 2)
			dMaxDrillDepth = dArCNCDrillDepth[1] / 2;		//Diam = 16mm
		else
	   	dMaxDrillDepth = dElemD[1] / 2;	
		elemDr11 = ElemDrill(-bIsOnInside , pDr1  , vx, dMaxDrillDepth , dDM0 , nToolingIndex);
		elemDr11ja = 1;
	}

	// Bohrung 16mm
	elemDr1 = ElemDrill(nOuterZone , pDr0, -vx, dMaxDrillDepth , dDM0 , nToolingIndex);// durchbohren 16 mm
	elemDr2 = ElemDrill(-bIsOnInside , pDr0, -vx, dTS + dTSAW ,dSDM1, nToolingIndex);//Sackloch 60 mm  //AL Minus vor bIsOnInside gesetzt
}

else {			// with GT
	//Anbohr
	elemDr0 = ElemDrill(nOuterZone , pDr1, vx, abs(Vector3d(pDr1-pDr2).length()) , dAnbohrDM, nToolingIndex);
}
*/


double elemDr11ja = 0;
if (sGT == sYN[0]) { //GT nein
	//Bohrung 16 mm: restrict max depth of drill to length of tool[1]
	double dMaxDrillDepth = dElemD[1] - U(2);//AL Bohrtiefe - 2 mm
	
	if (bThroughIsAW == 1){ //wenn AW
	 dMaxDrillDepth  = dMaxDrillDepth - (el1.zone(1).dH());	
	 elemDr1 = ElemDrill(nOuterZone , pDr1, -vx, -dMaxDrillDepth , dDM0 , nToolingIndex);// durchbohren 16 mm in AW von geg.
	}
	else {// wenn IW
	elemDr1 = ElemDrill(-bIsOnInside , pDr0, vx, -dMaxDrillDepth , dDM0 , nToolingIndex);// durchbohren 16 mm in IW
	}
		
	elemDr2 = ElemDrill(-bIsOnInside , pDr0, -vx, dTS + dTSAW ,dSDM1, nToolingIndex);//Sackloch 60 mm  //AL Minus vor bIsOnInside gesetzt
}

else {	// with GT
	//Anbohr
	elemDr0 = ElemDrill(nOuterZone , pDr1, vx, abs(Vector3d(pDr1-pDr2).length()) , dAnbohrDM, nToolingIndex);
}

csDr.setToTranslation(_ZW * (dAbstandU - d5T));
dr0.transformBy(csDr);
dr1.transformBy(csDr);
dr2.transformBy(csDr);
elemDr0.transformBy(csDr);
elemDr1.transformBy(csDr);
elemDr11.transformBy(csDr);
elemDr2.transformBy(csDr);
elemNoNail1.transformBy(csDr);



for ( int j = 1; j <= iDrills; j++) {
	for ( int i = 0; i < bm0.length(); i++) bm0[i].addTool(dr0);
	for ( int i = 0; i < bm0.length(); i++) bm0[i].addTool(dr1);
	for ( int i = 0; i < bm1.length(); i++) bm1[i].addTool(dr0);
	for ( int i = 0; i < bm1.length(); i++) bm1[i].addTool(dr1);
	for ( int i = 0; i < sh1.length(); i++) sh1[i].addTool(dr0);
	for ( int i = 0; i < sh1.length(); i++) sh1[i].addTool(dr1);

	if (sGT == sYN[0]) {//&& (_Element[iEX[1]].code() != "A" &&
								// _Element[iEX[1]].code() != "B" &&
							 	// _Element[iEX[1]].code() != "C" )){
		_Element[iEX[1]].addTool(elemDr1);
		if (elemDr11ja == 1)_Element[iEX[1]].addTool(elemDr11);
		_Element[iEX[1]].addTool(elemDr2);
		_Element[iEX[1]].addTool(elemNoNail1);
		for ( int i = 0; i < bm1.length(); i++) bm1[i].addTool(dr2);
		
		// sackloch visualisation
		Display dpSL(40);
		dpSL.elemZone(_Element[iEX[1]],0,'C');
		dpSL.addViewDirection( cs[iEX[1]].vecY());
		dpSL.draw(dr2.cuttingBody());
		//for ( int i = 0; i < sh1.length(); i++) sh1[i].addTool(dr2);
	}
	else {
		_Element[iEX[1]].addTool(elemDr0);}

	csDr.setToTranslation(_ZW * dDrDist);
	elemDr0.transformBy(csDr);
	elemDr1.transformBy(csDr);
	elemDr11.transformBy(csDr);
	elemDr2.transformBy(csDr);
	elemNoNail1.transformBy(csDr);
	dr0.transformBy(csDr);
	dr1.transformBy(csDr);
	dr2.transformBy(csDr);
}



// assign to both elems
assignToElementGroup(_Element[iEX[0]],FALSE,0,'E');
assignToElementGroup(_Element[iEX[1]],FALSE,0,'E');


int bIsInsideOp = FALSE;// flag if pBc is inside opening

// add mountingholes
if (sGT == sYN[1]  && dHGL > 0) {
	Point3d pBc = p1 - dOffsetGL*vx;	//AL
	if (iFlipSide == -1) pBc = p0 - dOffsetGL*vx;	//AL

	Vector3d vy = vx.crossProduct(_ZW) * iFlipSide ;
	vy.vis(pBc,2);

	//AL
	String arSYN[] = {T("No"),T("Yes")};
	PropString strCompleteMill(8,arSYN,T("complete milling"),0);
	double dCompleteMillOffset = U(0);
	if (strCompleteMill == arSYN[0]) dCompleteMillOffset = U(45);



	// Parameters used for the inner part of the opening. Milled completely through the sheeting.
	double dWInside = dBGL -2 * dMillingWidth;
	double dHInside = dHGL- 2 * dMillingWidth;

	// Define the corners of the element, rotated vectors are used.
	Point3d ptULInside = pBc - (dWInside + dMillingWidth) * vx + 0.5 * dHInside * _ZW- vx * bm0[0].dD(vx); 
	Point3d ptURInside = pBc - dMillingWidth * vx + 0.5 * dHInside * _ZW- vx * bm0[0].dD(vx);
	Point3d ptLLInside = pBc -  (dWInside + dMillingWidth) * vx- 0.5 * dHInside * _ZW- vx * bm0[0].dD(vx);
	Point3d ptLRInside = pBc  - dMillingWidth * vx - 0.5 * dHInside * _ZW- vx * bm0[0].dD(vx);
	
	// Create a polyline for the subtraction and milling of the opening.
		PLine plInside(cs[iEX[0]].vecZ());
		// orig plInside.addVertex(ptURInside);		
		plInside.addVertex(ptURInside - vx * U(1) - vx * dCompleteMillOffset);
		plInside.addVertex(ptULInside);
		plInside.addVertex(ptLLInside);
		plInside.addVertex(ptLRInside);
		plInside.addVertex(ptURInside);//temporarly workaround for cnc output as PAF requires 5 points
		// orig	plInside.addVertex(ptURInside - vx * U(1) - vy * dCompleteMillOffset);//temporarly workaround for cnc output as PAF requires 5 points
		//orig plInside.addVertex(ptURInside + vx * U(0.001));//temporarly workaround for cnc output as PAF requires 5 points
		//plInside.close();

//AL
	if(strRabbit == arSRabbit[0])//equals: with rabbit
		dCompleteMillOffset = 0; // reset offset as only interior gap is desired


	// Define the corners of the element, rotated vectors are used.
		Point3d ptULOutside = pBc - dBGL * vx + 0.5 * dHGL * _ZW - vx * bm0[0].dD(vx);
		Point3d ptUROutside = pBc  + 0.5 * dHGL*_ZW - vx * bm0[0].dD(vx); 
		Point3d ptLLOutside = pBc - dBGL * vx - 0.5*dHGL*_ZW - vx * bm0[0].dD(vx); 
		Point3d ptLROutside = pBc  - 0.5 * dHGL*_ZW - vx * bm0[0].dD(vx); 

	// Create a polyline for the subtraction and milling of the opening.
		PLine plOutside(cs[iEX[0]].vecZ());
		// orig	plOutside.addVertex(ptUROutside);
		plOutside.addVertex(ptUROutside  - vx * U(1) - vx * dCompleteMillOffset);
		plOutside.addVertex(ptULOutside);
		plOutside.addVertex(ptLLOutside);
		plOutside.addVertex(ptLROutside);
		plOutside.addVertex(ptUROutside);//temporarly workaround for cnc output as PAF requires 5 points
		//plOutside.addVertex(ptUROutside - vx * U(1) - vy * dCompleteMillOffset);//temporarly workaround for cnc output as PAF requires 5 points
		// orig	plOutside.addVertex(ptUROutside + vx * U(0.001));//temporarly workaround for cnc output as PAF requires 5 points
		//plOutside.close();  		

	//milling


	// collectall openings of element
	Opening op[0];
	op = _Element[iEX[0]].opening();


	csBc.setToTranslation(_ZW * (dAbstandU - d5T));
	plOutside.transformBy(csBc);
	plInside.transformBy(csBc);

	Point3d ptMill = pBc - vx * bm0[0].dD(vx)+ vy * U(1)* b0IsLeft ;// Extraoffset U(1) due to Amodeler tolerances
	ptMill.transformBy(csBc);

	// loop over amount of mountingholes
	for ( int j = 1; j <= iDrills; j++) {

		// check if GT is inside Opening
		pBc = ptMill - dBGL * vx * 0.5;
		int bIsInsideOp = FALSE;	
		for (int m = 0; m < op.length() ; m++) {
			Point3d pOp[] = op[m].plShape().vertexPoints(TRUE);
			double dDistBc = abs(_Element[iEX[0]].coordSys().vecX().dotProduct(pBc - _Element[iEX[0]].coordSys().ptOrg()));
			double dDist0 = abs(_Element[iEX[0]].coordSys().vecX().dotProduct(pOp[0] - _Element[iEX[0]].coordSys().ptOrg()));
			double dDist1 = abs(_Element[iEX[0]].coordSys().vecX().dotProduct(pOp[1] - _Element[iEX[0]].coordSys().ptOrg()));
			// check if X-Coordinate is within opening
			if ( (dDistBc > dDist0 && dDistBc < dDist1) ||
				  (dDistBc < dDist0 && dDistBc > dDist1)){
				// check if Y-coordinate is within opening

	
				// unexpecting that headHeight gives absolute coordinates
				if (op[m].headHeight() > pBc.Z() &&
					 op[m].sillHeight() < pBc.Z() )
				//if (op[m].headHeight() > pBc.Z() - _Element[iEX[0]].coordSys().ptOrg().Z() &&
				//	 op[m].sillHeight() < pBc.Z() - _Element[iEX[0]].coordSys().ptOrg().Z())
					bIsInsideOp = TRUE;
			}
		}

		
		if ( bIsInsideOp == FALSE){ 
 
			// add inner milling if desired
			double dMillDepthOutside = _Element[iEX[0]].zone(nZn * iFlipSide).dH();
			
			if(strRabbit == arSRabbit[0]){//equals: with rabbit
  				ElemMill elMillInside(nZn * iFlipSide,plInside,dMillDepthOutside ,nToolingIndex,-b0IsLeft,nTurn,nOShoot);
  				elMillInside.setVacuum(nVacuum);
  				_Element[iEX[0]].addTool(elMillInside);

				BeamCut bcInside(ptMill - vx *dMillingWidth , vx, -cs[iEX[0]].vecZ() * b0IsLeft * iFlipSide, _ZW,
					dBGL - dMillingWidth * 2,dElemD[0]* 0.5,dHGL - dMillingWidth * 2, -1,b0IsLeft,0);
				bcInside.excludeMachineForCNC(_kAnyMachine);
				if (_bOnDebug) {
					Body bdInside(ptMill - vx *dMillingWidth , vx, -cs[iEX[0]].vecZ() * b0IsLeft * iFlipSide, _ZW,
						dBGL - dMillingWidth * 2,dElemD[0]* 0.5,dHGL - dMillingWidth * 2, -1,b0IsLeft,0);
					bdInside.vis(5);
				}
				for ( int i = 0; i < sh0.length(); i++)
					sh0[i].addTool(bcInside);		
				dMillDepthOutside = dMillingDepth;
			}


			ElemMill elMillOutside(nZn* iFlipSide,plOutside,dMillDepthOutside ,nToolingIndex,-b0IsLeft,nTurn,nOShoot);
			elMillOutside.setVacuum(nVacuum);
			ElemNoNail elNoNailOutside(nZn * iFlipSide,plOutside);
			_Element[iEX[0]].addTool(elMillOutside);
			_Element[iEX[0]].addTool(elNoNailOutside);

		
			BeamCut bcOutside (ptMill , vx, -cs[iEX[0]].vecZ() * b0IsLeft * iFlipSide, _ZW,
				dBGL,dMillDepthOutside + U(1),dHGL, -1,b0IsLeft,0);

			if (_bOnDebug) {
					Body bdOutside (ptMill , vx, -cs[iEX[0]].vecZ() * b0IsLeft * iFlipSide, _ZW,
						dBGL,dMillDepthOutside + U(1),dHGL, -1,b0IsLeft,0);
					bdOutside .vis(5);
				}
			for ( int j = 0; j < sh0.length(); j++)
				sh0[j].addTool(bcOutside );

		}// END bIsInsideOp 


		//set transformations for coordinates as plines
		csBc.setToTranslation(_ZW * dDrDist);
		plOutside.transformBy(csBc);
		plInside.transformBy(csBc);
		ptMill.transformBy(csBc);
	}// END loop over amount of mountingholes
}// END add mountingholes





Block blSymbol ("APfeil");
Display dp(0),dpZW(0), dpZE0(0),dpXE0(92),dpXE1(92);
Vector3d vDrY = vDr1.crossProduct(_ZW);

Vector3d vxTxt, vyTxt;
vxTxt = -vDr1 * b0IsLeft;
vyTxt = _ZW * b0IsLeft;
String sTxtX0,sTxtX1, sTxtZE0, sTxtZE1;
int iTxtDirX,iTxtDirY;
iTxtDirX=1;
iTxtDirY=1;
// AL Elementansicht
if (sGT == sYN[1] && bIsOnInside==1){
	vxTxt = vDr1 * b0IsLeft ;
	vyTxt = _ZW  ;
	iTxtDirX=-1 * b0IsLeft;
	iTxtDirY= 0 * b0IsLeft;
	sTxtX0 = "x"+ sIs5T;
	sTxtZE1 = "x anbohren v.d.S." + sIs5T;}
else if (sGT == sYN[1] && bIsOnInside==-1){// AL Ansicht war gespiegelt
	vxTxt = -vxTxt;
	vyTxt = _ZW  ;
	iTxtDirX= 1;
	iTxtDirY= -.5;
	sTxtX0 = "x"+ sIs5T;
	sTxtZE1 = "x anbohren geg."+ sIs5T;}
else if (sGT == sYN[0] && bIsOnInside==1){
	vxTxt = _ZW* b0IsLeft;
	vyTxt = -vDr1;
	iTxtDirX=-1* b0IsLeft;
	iTxtDirY= 0;
	sTxtX0 = "x anbohren"+ sIs5T;
 	sTxtZE1 = "x durchbohren geg."+ sIs5T;}
else if (sGT == sYN[0] && bIsOnInside==-1){// AL Ansicht war gespiegelt
	vxTxt = _ZW* b0IsLeft;
	vyTxt = -vDr1;
	iTxtDirX= -1* b0IsLeft;
	iTxtDirY=  0;
	sTxtX0 = "x anbohren"+ sIs5T;
	sTxtZE1 = "x durchbohren v.d.S."+ sIs5T;}

dpZW.addViewDirection(_ZW);
dpZW.textHeight(dTxtH);
pB = pDr0 + vDr1 * dBlockOffsetX + (dBlockOffsetY+dAbstandM) * cs[iEX[0]].vecZ() * iFlipSide + _ZW * (dAbstandU - d5T + (iDrills-1)  * dDrDist);
pB.vis(2);

//get grip for textdisplay
//if (_bOnInsert){
//	_PtG[0]=pB - _ZW * U(100)- iFlipDir * vDr1 * U(200);
//}

//AL Element von oben betrachtet
dp.draw(blSymbol,pB, iFlipDir * vDr1, vDrY, _ZW);
//dpZW.draw(blSymbol,pB, iFlipDir * vDr1, vDrY, _ZW);
dpZW.draw(iDrills + "x" + sIs5T + sExtraTxt, pB - iFlipDir * vDr1 * U(200),vDr1 * b0IsLeft, -cs[iEX[0]].vecZ(),iFlipDir * b0IsLeft,-1);

//Z-View Element 0
dpZE0.addViewDirection(cs[iEX[0]].vecZ());
dpZE0.elemZone(_Element[iEX[0]],0,'Z');
dpZE0.textHeight(dTxtH);
//dpZE0.draw(blSymbol,pB, iFlipDir * vDr1, _ZW, vDrY);
dpZE0.draw(iDrills + sTxtX0 + sExtraTxt,
		 pB - iFlipDir * vDr1 * U(200),
		 vxTxt, vyTxt,
		 iTxtDirX,iTxtDirY);

PLine plAPfeil(cs[iEX[0]].vecZ());
plAPfeil.addVertex(pB);
plAPfeil.addVertex(pB - iFlipDir * vDr1 * U(91) - _ZW * U(19.5));
plAPfeil.addVertex(pB -iFlipDir * vDr1 * U(91) - _ZW * U(1.3));
plAPfeil.addVertex(pB - iFlipDir * vDr1 * U(221) - _ZW * U(1.3));
plAPfeil.addVertex(pB - iFlipDir * vDr1* U(221) + _ZW * U(1.3));
plAPfeil.addVertex(pB - iFlipDir * vDr1* U(91) + _ZW * U(1.3));
plAPfeil.addVertex(pB - iFlipDir * vDr1* U(91) + _ZW * U(19.5));
plAPfeil.addVertex(pB);
dpZE0.draw(plAPfeil);


//Z-View Element 1 neu AL
dpXE1.addViewDirection(cs[iEX[1]].vecZ());
dpXE1.elemZone(_Element[iEX[1]],0,'Z');
dpXE1.textHeight(dTxtH);
dpXE1.draw(iDrills + sTxtZE1 + " " + sExtraTxt,_PtG[0],_ZW, -cs[iEX[1]].vecX(),1,1);//-b0IsLeft ,0);


//define display of tsl in the layout
dpXE0.elemZone(_Element[iEX[0]],0,'Z'); 
_PtG[0].vis(6);


if (_Element[iEX[0]].code() == "K" || _Element[iEX[0]].code() == "L" || _Element[iEX[0]].code() == "M"){
	dpZW.color(94);
	if (_PtG.length() <= 1) _PtG.append(pDr1 + vx * (dElemD[iEX[1]] + U(300)));
	DimLine dlKLPlan(_PtG[1], -cs[iEX[0]].vecZ(),-cs[iEX[0]].vecX());
	Dim dimKLPlan(	dlKLPlan, p1,p0);
	dimKLPlan.append(pDr0);
	dpZW.elemZone(_Element[iEX[0]],0,'D');
	dpZW.draw(dimKLPlan);


}


// create nonail area on el1 if gkb exists
	
	if (el1.zone(-2).dH() > 0){
		PLine plNN(el1.coordSys().vecZ());
		plNN.addVertex(p0);
		plNN.addVertex(p0 + el1.coordSys().vecY() * dMaxDist);
		plNN.addVertex(p1 + el1.coordSys().vecY() * dMaxDist);
		plNN.addVertex(p1);
		plNN.close();					
		ElemNoNail elemNN(	-2,plNN);
		el1.addTool(elemNN);
		
		//publish nonail area to map (needed for LUX-Nageln auf Platten)
		_Map.setPLine("plNN", plNN);
		_Map.setVector3d("vNN", el1.coordSys().vecZ());		
	}



	/*if (_bOnDebug){
		for (int k = 0; k < 2; k++){
			Display dpDebug(-1);
			Beam bmDebug[0];
			bmDebug = _Element[iEX[1]].beam();
			Sheet shDebug[0];
			shDebug = _Element[iEX[1]].sheet(1);

			dpDebug.color(40+k);
			for (int i = 0; i < shDebug .length(); i++){
				Body bdDebug = shDebug [i].realBody();
				dpDebug.draw(bdDebug);
			}
			dpDebug.color(32);
			for (int i = 0; i < bmDebug .length(); i++) {
				Body bdDebug = bmDebug [i].realBody();
				dpDebug.draw(bdDebug);
			}

			bmDebug = _Element[iEX[0]].beam();
			dpDebug.color(32);
			for (int i = 0; i < bmDebug .length(); i++) {
				Body bdDebug = bmDebug [i].realBody();
				dpDebug.draw(bdDebug);
			}
		}
	}*/


_Map.setPoint3d("ptExtraDim0", p0);
_Map.setPoint3d("ptExtraDim1", p1);












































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
M!0`4`%`!0`4`%`!0`4`31V[R<XVKZFDW8=BS';1IR1N/O4ML+$U2,*`"@!C2
M*.G-`[$;.Q[_`)4BK#:`"@`H`*`"@`H`*`$H`:7';FG85QA8FJL*X@&>E,0[
M;C[QQ[46%<-V/NC%4(;UH`*`"@`H`*`"@`H`*`(J`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@!0"3@<F@"9+5VP6PH_6IYAV+4<*1_='/J>M2W<9)2`*`#IUH`
MC:4#H,T#L1LQ;J:10E`!0`4`%`!0`4`%`"$@=30`UG]*I(5QA)/6F2(!DX%,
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
FH`*`"@`H`*`"@":@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H``_]F@
`




















#End
