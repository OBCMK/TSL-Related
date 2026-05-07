#Version 8
#BeginDescription
/// Version 1.62   27.09.2004     th@hsbCAD.de
///    - Toleranz bei Bohrtiefe ergänzt






























































#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 62
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL  erzeugt eine Wandverschraubung an 90° Ecken.
/// </summary>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>
/// Version 1.62   27.09.2004     th@hsbCAD.de
///    - Toleranz bei Bohrtiefe ergänzt
/// Version 1.61   08.01.2009   AL
///    - ToolIndex von 0 auf 3 geä. Zeile 75   --> Maschinenoptimierung
/// Version 1.60   14.08.2008   AL
///    - Bohrtiefen an neue längere Bohrer angepasst!
/// Version 1.59   23.04.2007   AL
///    - Absand unten von 30 auf 34 cm geä.
///    - Bohrabstand bei IW 101,7, bei AW 67,8 cm
/// Version 1.58   23.01.2006   AL
///    - GH wird rot dargestellt wenn GH=ja und AW  Z.824-839
/// Version 1.57   16.01.2006    AL
///    - Bohrung 16 mm (ohne GT) a.d.S/geg. werden nun auch von der "Anbohr-Seite" gebohrt. Z636
///      Vorteil: An der MFB werden beide Bohr. von einer Seite gebohrt - dadurch keine Maßtolleranen mehr.
/// Version 1.56   16.12.2004    th@hsb-systems.de
///    - Abstandsmaß unten wird bei Giebelverbindungen erhöht
///    - Wände unterschiedlicher Erhebung (Giebel) können nun
///      verbunden werden
/// Version 1.55   08.11.2004     AL
///    - neuen Innenwandtyp "M" erzeugt
/// Version 1.54   27.09.2004     th@hsb-systems.de
///    - Fehlermeldung erscheint nicht mehr bei: Konstruktion löschen, neu berechnen etc
/// Version 1.53   27.09.2004     th@hsb-systems.de
///    - Fehlermeldung um Elementnamen erweitert
/// Version 1.52   27.09.2004     AL
///    - WBZ-Bohrungen verbessert
/// Version 1.51   17.09.2004     th@hsb-systems.de
///    - Fehlermeldung mit Angabe TSL-Name und Elementnummer
/// Version 1.50   08.09.2004     AL
///    bei GT-Größe = 0 werden keine Fräslinien erzeugt; Zeile 613
/// Version 1.49   13.08.2004     AL
///    Bohrungen für AW ohne GT optimiert
/// Version 1.48   25.07.2004     th@hsb-systems.de
///    Darstellung von "GH" nur bei betreffender Wand
/// Version 1.47   14.07.2004     AL
///    neu Option "GH"  Ja/Nein  
///    neu Option "Bohrung 1 Durchmesser"  für GH (21mm)
///    AW-Innenecken verbessert
/// Version 1.46   30.06.2004     th@hsb-systems.de
///    WBZ Bohrungen verbessert
/// Version 1.45   30.06.2004     th@hsb-systems.de
///    Fangradius verbessert
/// Version 1.44   23.06.2004     th@hsb-systems.de
///    WBZ Bohrungen festgelegt
/// Version 1.43   23.06.2004     th@hsb-systems.de
///    Eigenschaft Fangradius für Verschneidungen zwischen IW und AW ergänzt
/// Version 1.42     Datum: 21.06.2004   AL
///    CNC: bei AW-Innenecke ohne GT entfällt die innere (halbe Tiefe) Bohrung - wird mit Hand gebohrt!
/// Version 1.41     Datum: 18.06.2004   th@hsb-systems.de
///    Grifftaschen im Bereich von Öffnungen werden nicht erzeugt
/// Version 1.40     Datum: 20.04.2004   AL
///    CNC: bei AW ohne GT wird nur noch max. Frästiefe gefräst (Sacklochtiefe)
/// Version 1.39     Datum: 18.04.2004   AL
///    CNC neue Option 'vollständige Fräsung', Vorgabe 'nein'. Über diese Option wird entschieden, ob die
///    Grifftasche vollständig ausgefräst wird oder ein Steg erhalten bleibt. 
/// Version 1.38     Datum: 07.04.2004   th@hsb-systems.de
///    Bemassung der Bohrungen in Planansicht bei Wandtyp 'K' und 'L' ergänzt
///    Bemassung kann über Griff verschoben werden
/// Version 1.37     Datum: 02.04.2004   th@hsb-systems.de
///    Visualisierung der Grifftaschen verbessert
///    Layerzuordnung auf E0 geändert
/// Version 1.36     Datum: 31.03.2004   A.L.
///    -Bohrungen mit Abstand = 678 als Standard
/// Version 1.35     Datum: 28.03.2004   A.L.
///    - Darstellung Sackloch bei IW-IW mit GT entfernt 
///    - CNC:Verb. AW-AW ohne GT - Sackloch wird jetzt der richtigen Seite zugeordnet
///    - CNC:Verb IW-IW ohne GT - Bohrung 16 mm Tiefe abzüglich 2 mm wegen Weinman-Fehlermeldung
/// Version 1.34     Datum: 28.03.2004   th@hsb-systems.de
///    CNC: Bohrung ohne GT nun bei überschreiten der Werkzeugparameter beidseitig
/// Version 1.33     Datum: 28.03.2004   th@hsb-systems.de
///    CNC überarbeitet
///    Grifftaschenvisualisierung überarbeitet
/// Version 1.32     Datum: 26.03.2004   A.L
///    CNC: Werkzeugradiuskorrektur geä.
/// Version 1.31     Datum: 26.03.2004   A.L
///    CNC: Zone von Bohrung kerrigiert
/// Version 1.30     Datum: 26.03.2004   th@hsb-systems.de
///    CNC: Bohrung in _Wand mit Grifftasche auf max. Fräserlänge begrenzt
/// Version 1.29     Datum: 19.03.2004   A.L.
///    Grifftasche mit Falz Maschinenübergabe Falztiefe korrigiert
/// Version 1.28     Datum: 19.03.2004   A.L.
///    bei Wandtyp K + L Abstand aus mitte von 30 auf 42 mm geä.
/// Version 1.27     Datum: 15.03.2004   th@hsb-systems.de
///    Maschinenbearbeitung: Bohrung der durchlaufenden Wand, Tiefe geändert
/// Version 1.26     Datum: 15.03.2004   th@hsb-systems.de
///    Maschinenbearbeitung: Bohrung der durchlaufenden Wand bei GT=ja ergänzt
/// Version 1.25     Datum: 13.03.2004   A.L.
///    Bohrungen an Außenecken und Innenwänden berichtigt!
/// Version 1.24     Datum: 09.03.2004   th@hsb-systems.de
///    Bohrungen an Außenecken und Innenwänden optimiert
/// # Version 1.23     Datum: 09.03.2004   th@hsb-systems.de
///    Volumenkörperberechnungen aktualisiert
/// # Version 1.22     Datum: 08.03.2004   th@hsb-systems.de
/// Maschinenbearbeitungen verbessert
/// # Version 1.21     Datum: 02.03.2004   th@hsb-systems.de
/// Bohrung und Fräsungen in Abhängigkeit der verfügbaren Werkzeuge
/// # Version 1.20     Datum: 26.02.2004   th@hsb-systems.de
/// Weinmannbohrung ergänzt
/// # Version 1.19     Datum: 26.02.2004   th@hsb-systems.de
/// Weinmannbearbeitung ergänzt
/// # Version 1.18     Datum: 17.12.2003   Author: TH geä. AL
/// erzeugt Wandverschraubung an 90° Ecken
/// Vorraussetzung ist die Definition der Schlüsselwörter "*E90" in dem Eigenschaftsfeld "Stabcode" der gewünschten Bauteile. Diese Eigenschaften können in der Detailbibliothek vordefiniert werden.
/// 
/// Auswahl: Wand 1 wählen <ENTER>, Wand 2 wählen <ENTER>
/// 
/// Eigenschaften:
/// mit Grifftasche: <nein>, ja
/// Extratext: <>
/// Abstand unten: <300mm>
/// Abstand oben: <256mm>
/// Abstand von Mitte: <30mm> bei IW <0mm>
/// Durchmesser Bohrung: <13mm>
/// Durchmesser Sackloch: <60mm>
/// Tiefe 1 anbohren: <40mm>
/// Griffloch Höhe: <135mm>
/// Griffloch Breite: <235mm>
/// Griffloch Abstand: <0mm>

U(1,"mm");
double dEps =U(0.01);
String sYN[]={T("nein"),T("ja")};
double dTxtH = U(90);
PropString sExtraTxt(1,"",T("Extratext"));
PropString s5T(3,sYN,T("5cm tiefer"),0);
//PropInt iDrills ( 0, 4, T("Anzahl Bohrungen"));
PropDouble dDM0 ( 0, U(16), T("Bohrung 1 Durchmesser"));
PropDouble dDM1 ( 1, U(21), T("Bohrung 2 Durchmesser"));
PropDouble dSDM1 ( 2, U(63), T("Sackloch 2 Durchmesser"));
PropDouble dSDepth1 (3, U(25), T("Sackloch 2 Tiefe"));
double dSDepth = dSDepth1;
double dAnbohrT0 = U(50);
double dAnbohrDM =U(6);//, T("Durchmesser anbohren"));
PropDouble dAbstandU ( 5, U(340), T("Abstand unten"));// AL Maß geä.
//PropDouble dDrillAbstand ( 6, U(678), "Bohrabstand vert.");// Maß geä.
//PropDouble dAbstandO ( 6, U(356), T("Abstand oben"));// AL Maß geä.
//PropDouble 6 is near line 180 
PropDouble dHGL ( 8, U(137), T("Griffloch Höhe"));
PropDouble dBGL ( 9, U(237), T("Griffloch Breite"));
PropDouble dOffsetGL ( 10, U(0), T("Griffloch Abstand"));



int bIsIW = 0;
//assign array for valid beams
String arCodes[]={"AE90","BE90","CE90","IE90","JE90","KE90","LE90","ME90","SE90"};
// SE90 = Doppelhausanschluß
String arCodesIW[]={"IE90","JE90","KE90","LE90","ME90"};//only interior walls



String s1[] = {T("Iconseite"),T("Gegenseite")};
PropString sSeite ( 2, s1, T("Seite"),1);
int iFlipSide = 1;
if (sSeite == "Iconseite") iFlipSide = -1;


String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString strTurn(9,arSTurn,T("Turning direction"));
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

//String arSYN[] = {T("No"),T("Yes")};
//PropString strCompleteMill(8,arSYN,T("complete midlling"),0);
//double dCompleteMillOffset = U(0);
//if (strCompleteMill == arSYN[0]) dCompleteMillOffset = U(60);


// Width of milling, opening should be like this: '''''''|----,          ,----|'''''''
PropDouble dMillingWidth(12,U(10),T("Milling width"));
// Depth of milling
PropDouble dMillingDepth(13,U(8),T("Milling depth"));

// Define which zone needs to be sawed.
int arZones[] = {1,2,3,4,5};//,6,7,8,9,10};

PropInt nZone(1,arZones,T("Zone"),0);
PropInt nToolingIndex(2,3,T("Tooling index"));
// Convert zones from -5 - 5 to 0 - 10. 
int nZn = nZone;
if (nZone>5)nZn = -nZone+5;

//declare values for holes which will be done by a drill, non matching diams will be millings
double dArCNCDrillDiam[] = {U(6), U(16), U(21)};
double dArCNCDrillDepth[] = {U(50), U(262), U(262)};//max. Bohrtiefe
double dArCNCMillDepth[] = {U(60), U(72)}; // Inthermo, OSB 
double dCNCDiam;
int bCNCasDrill = FALSE;


PropDouble dSnapRadius (16, 0.8, "Fangradius (in % Elementdicke 1");
// select 2 elements
if (_bOnInsert){
   _Element.append(getElement(T("erste Wand wählen oder <ENTER> um zu beenden")));
   _Element.append(getElement(T("zweite Wand wählen")));

	// loop all linked tsls and set gable offset if found
	double dElemOffset;
	for(int i = 0; i < _Element.length(); i++){
		TslInst tslList[] = _Element[i].tslInst();
		for (int j = 0; j < tslList.length(); j++){
			String sTSLName = tslList[j].scriptName();
			sTSLName.makeUpper();
			if (sTSLName == "LUX-GIEBELDEFINITION"){
				Map mapGable = tslList[j].map();
				if (mapGable.hasDouble("dElemOffset"))
					dElemOffset= mapGable.getDouble("dElemOffset");
			}
		}
	}
	dAbstandU.set(dAbstandU + dElemOffset);
   return;
}

// erase entity if only one element available
if (_Element.length()<2) {
	reportWarning("\n" + T("Es wurde nur ein Element gewählt oder das zweite Element wurde gelöscht..\nDie Bearbeitung wird automatisch wieder entfernt."));
	eraseEntity();
	return;
}
//Koordinatensysteme der elemente
CoordSys cs[0]; // all are refered to the element[0] its orientation
cs.append(_Element[0].coordSys());
cs.append(_Element[1].coordSys());

/*
//check 90°, otherwise delete entit
if (cs[0].vecX().dotProduct(cs[1].vecX()) != 0) {
	reportWarning("\nDie gewählten Elemente stehen nicht im Winkel 90° zueinander.\nDie Bearbeitung wird automatisch wieder entfernt.");
	eraseEntity();
	return;
}
*/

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
int iEX[0];//Elementindex of element with parallel drill axis

double inh=pntsCommon0.length();
double ind=pntsCommon1.length();
if (pntsCommon0.length()==pntsCommon1.length()) {
	//reportWarning("\nDie Art der Eckverbindung wurde nicht korrekt gewählt.\nDie Bearbeitung wird automatisch wieder entfernt.");
	//eraseEntity();
	return;
}°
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
	//reportWarning("\nDie gewählten Elemente berühren sich nicht oder die Art der Eckverbindung wurde nicht korrekt gewählt.\nDie Bearbeitung wird automatisch wieder entfernt.");
	//eraseEntity();
	return;
}
p0.vis(iEX[0]);
p1.vis(iEX[0]);	
_Pt0=p0;



double dElemD[0];
dElemD.append(_Element[iEX[0]].dPosZOutlineFront() - _Element[iEX[0]].dPosZOutlineBack());
dElemD.append(_Element[iEX[1]].dPosZOutlineFront() - _Element[iEX[1]].dPosZOutlineBack());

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
pCen[1].vis(iEX[0]);

// calculate vector towards connection
Vector3d vx=p0-pCen[iEX[0]];
vx=vx.dotProduct(cs[iEX[0]].vecX())*cs[iEX[0]].vecX();
vx.normalize();
vx.vis(pCen[iEX[0]],2);

Beam bmAll[]=_Element[iEX[0]].beam();
Beam bm0[0];
String sElemType;
// find all connecting beams of element 0
for (int i = 0; i <bmAll.length(); i++) {
	String strTokenM = bmAll[i].name("beamcode").token(0);
	if (_bOnDebug) reportNotice("\n Anzahl: " + bmAll.length() + "  Token: " + strTokenM );
	if (arCodes.find(strTokenM)>=0) {// found
		sElemType = strTokenM; 
		if (arCodesIW.find(strTokenM)>=0) {
 			bIsIW=1;// found, it is IW
		}
		Vector3d vT = bmAll[i].ptCen()-pCen[iEX[0]];
		vT=vT.dotProduct(cs[iEX[0]].vecX())*cs[iEX[0]].vecX();
		vT.normalize();	
		if (vT.isCodirectionalTo(vx)){
			bm0.append(bmAll[i]);
			if (_bOnDebug) reportNotice("\n appended to Element 0");
			vT.vis(bmAll[i].ptCen(),1);
		}
	}
}


double dDrDist0 = U(678);//Bohrabstand bei AW
int idrills0 = 4;//Anzahl Bohr bei AW
if (bIsIW==1){//Wenn IW
	dDrDist0 = U(1017);
	idrills0 = 3;
}
PropDouble dDrillAbstand ( 6, dDrDist0 , T("Bohrabstand vert."));
PropInt iDrills ( 0, idrills0, T("Anzahl Bohrungen"));






// just return if no beams are attached to element yet, or if "contruction is deleted"
if (bm0.length()==0){
	if (!(_bOnElementConstructed || _bOnElementRecalc || _bOnElementDeleted))
		reportNotice("\n\n" + scriptName() + ": " +  _Element[iEX[0]].number() + "/" + _Element[iEX[1]].number() + 
			"\nKeine gültigen Stabcodes gefunden. \nBitte überprüfen Sie den Stabcode der aufstoßenden Wand!");
	Display dpErr(14);
	dpErr.textHeight(U(20));
	dpErr.draw(scriptName() + ": ", _Pt0, _XW, _YW,0,0,_kDeviceX);
	dpErr.draw(_Element[0].number() + "/" + _Element[1].number(), _Pt0 - _YW * U(25), _XW, _YW,0,0,_kDeviceX);
	return;
}

// find all connecting beams of element 1
Beam bmAll1[]=_Element[iEX[1]].beam();
Beam bm1[0];
int bReportRadius = FALSE;
for (int i = 0; i <bmAll1.length(); i++) {
	String strTokenM = bmAll1[i].name("beamcode").token(0);
	if (_bOnDebug) reportNotice("\n Element 1 Anzahl: " + bmAll.length() + "  Token: " + strTokenM );
	if (arCodes.find(strTokenM)>=0) {// found
		Point3d pR1 = (p0 + p1) / 2;
		pR1.setZ( bmAll1[i].ptCen().Z());
		if (_bOnDebug) {
			double dIst = Vector3d (bmAll1[i].ptCen() - pR1).length();
 			reportNotice("\n Sollentfernung: " + 0.8 * dElemD[1] + "   Istentfernung: " + dIst);
		}
		//check radius to mid of element0__________________________

		if (dSnapRadius * dElemD[1]>= Vector3d ( bmAll1[i].ptCen() - pR1).length()) {
			bm1.append(bmAll1[i]);
			
			bm1[bm1.length()-1].ptCen().vis(bm1.length());
		}
		else
			bReportRadius = TRUE;
	
	}
}

// just return if no beams are attached to element yet, or if "contruction is deleted"
if (bm1.length()==0) {
	if (bReportRadius == TRUE)
		reportNotice("\n" + scriptName() + "\n" + _Element[0].number() + "/" +  _Element[1].number() + ": " +"Der Abstand zwischen den Verbindungsstäben ist größer als die Standardvorgabe.\n Verändern Sie bei Bedarf den Fangradius in den hsbEigenschaften. \n Verwenden Sie dazu die erweiterten hsbEigenschaften (rechte Maustaste)!");
	return;
}


// check if connection is left on element 0, -1 if left, 1 if right
int b0IsLeftConnection=-1;
if (cs[iEX[0]].vecX().isCodirectionalTo(vx))   b0IsLeftConnection=1;

// find out if corner is an inside or outside
int b0IsOnInnerSide;
if (b0IsLeftConnection==-1) {
	if (cs[iEX[0]].vecX().isCodirectionalTo(cs[iEX[1]].vecZ())){
		b0IsOnInnerSide =1;// TRUE; 
		cs[1].vecX().vis(pCen[1],1);	
	}
	else{
		b0IsOnInnerSide =-1;// FALSE; 
		cs[1].vecX().vis(pCen[1],0);
	}
}
else if (b0IsLeftConnection==1) {
	if (cs[iEX[0]].vecX().isCodirectionalTo(-cs[iEX[1]].vecZ())){
		b0IsOnInnerSide =1;// TRUE; 
		cs[1].vecX().vis(pCen[1],1);	
	}
	else{
		b0IsOnInnerSide =-1;// FALSE; 
		cs[1].vecX().vis(pCen[1],0);
	}
}

//check if connection is interior/exterior corner
int bIsInteriorCorner = -1;
if (vx.isCodirectionalTo(-cs[iEX[1]].vecZ())) bIsInteriorCorner= 1;

//thickness of element 1
double el1Thick = _Element[iEX[1]].dPosZOutlineFront() - _Element[iEX[1]].dPosZOutlineBack();

// assign different defaults for interior / exterior walls
double dMoffset;
if (sElemType == "AE90") dMoffset = U(-30) * bIsInteriorCorner;
else if (sElemType == "BE90") dMoffset = U(-10)* bIsInteriorCorner;
else if (sElemType == "CE90") dMoffset = U(-10) * bIsInteriorCorner;
else if (sElemType == "IE90") dMoffset = U(0) * bIsInteriorCorner;
else if (sElemType == "JE90") dMoffset = U(0) * bIsInteriorCorner;
else if (sElemType == "KE90") dMoffset = U(-42) * bIsInteriorCorner;
else if (sElemType == "LE90") dMoffset = U(-42) * bIsInteriorCorner;
else if (sElemType == "ME90") dMoffset = U(-22) * bIsInteriorCorner;
else dMoffset = U(30);

int iGTDefault = 0;
if (sElemType == "AE90" || sElemType == "BE90" || sElemType == "CE90"|| sElemType == "SE90") iGTDefault = 1;

PropDouble dAbstandM ( 7, dMoffset, T("Abstand aus Mitte"));
PropString sPropGT(0,sYN,T("mit Grifftasche"),iGTDefault);
String sGT=sPropGT;

PropString sGH(4,sYN,T("GH"),1);
if (bIsIW == 0 && sGH == sYN[0]) {
	bIsIW=1;
}




// find drill depth of element 0 in relation to relevant corner beams
//pdr0 is calculated for sGT = yes 
double dTmin= U(200000);
double dTmax= U(0);
double dMaxDist = U(20000);
Point3d pDr0;
double dBeamD;
double d5T = 0;
if (s5T == sYN[1]) d5T = U(50);

for ( int i = 0; i < bm0.length(); i++) {
	Vector3d vT = bm0[i].ptCen()-pCen[iEX[0]];
	vT=vT.dotProduct(cs[iEX[0]].vecX())*cs[iEX[0]].vecX();
	double dLCen = vT.length();
	dBeamD = bm0[i].dD(vx);
	if ( dLCen - 0.5 * dBeamD < dTmin) {
		dTmin=dLCen - 0.5 * dBeamD; //min distance to center of element 0
		pDr0 = bm0[i].ptCen()-vx*0.5* dBeamD; // point on inner beam surface
		vT = Vector3d(pDr0-p0).dotProduct(cs[iEX[0]].vecY())*cs[iEX[0]].vecY();
		//dMaxDist=bm0[i].solidLength();
		for (int j = 0 ; j< bm0.length();j++)
			if ((bm0[j].ptCen().Z() - cs[iEX[0]].ptOrg().Z()) <= dMaxDist) {
				dMaxDist = bm0[j].ptCen().Z() - cs[iEX[0]].ptOrg().Z();
			}
		for (int j = 0 ; j< bm1.length();j++){
			if ((bm1[j].ptCen().Z() - cs[iEX[1]].ptOrg().Z()) <= dMaxDist) {
				dMaxDist = bm1[j].ptCen().Z() - cs[iEX[1]].ptOrg().Z();	
				
			}
		}
		dMaxDist = dMaxDist * 2;
		pDr0 = pDr0-cs[iEX[0]].vecY()* (0.5*dMaxDist - dAbstandU + d5T) +
			dAbstandM * cs[iEX[0]].vecZ() * iFlipSide * b0IsOnInnerSide; // bring pDr0 to startposition of drills
	}
	if ( dLCen+0.5*dBeamD > dTmax) dTmax=dLCen +0.5*dBeamD;			
}










// relocate from bottom
pDr0.setZ(cs[iEX[0]].ptOrg().Z());
pDr0 = pDr0 + (dAbstandU - d5T )* _ZW;
 
//find outer surface of relevant beams of element 1
Point3d pDr1=bm1[0].ptCen()+0.5*vx*bm1[0].dD(vx);
pDr1.vis(3);
Plane pnOuterSurface (pDr1,vx);
Line lnVx (pDr0,vx);
pDr1=lnVx.intersect(pnOuterSurface,0);


//relocate the pdr0 and pdr1 if sGT = no
if (sGT==sYN[0]   ){// (bIsIW == 1|| && bIsInteriorCorner == 1) _____________________________________
	Plane pnP0P1 (p0,vx);
	pDr1= lnVx.intersect(pnP0P1,el1Thick);
	if ( bIsIW == 1)
		pDr0= lnVx.intersect(pnP0P1,-dAnbohrT0);
	else{
		if (bIsIW == 0 && b0IsOnInnerSide ==1)
			pDr0= lnVx.intersect(pnP0P1,-dBeamD+60);//AL bei AW-Innenecken
		else
			pDr0= lnVx.intersect(pnP0P1,-dBeamD);//AL sonst
	}
}
//relocate the pdr1 if interior wall___________________________________________________________
if (sGT==T("ja") && bIsIW == 1) {//
	Plane pnP0P1 (p0,vx);
	pDr1= lnVx.intersect(pnP0P1,dAnbohrT0);
}

pDr0.vis(2);
pDr1.vis(2);









// calculate drill distance 
//double dDrillAbstand;
//if (iDrills > 1 ) dDrillAbstand = (dMaxDist- dAbstandU-dAbstandO) / (iDrills-1);
//else dDrillAbstand=0;

// add tools for sheets and beams
Point3d pBc0;
Sheet shAll[]=_Element[iEX[0]].sheet();
Sheet shAll1[]=_Element[iEX[1]].sheet();


int nZoneElem1 = 1;
// find zone thickness if gt == nein and icon of el1 is opposite to connection
double dZoneThickness = 0; 
// do only for IW
if (sGT == sYN[0]){ // && _Element[iEX[1]].code() != "A" &&
						  //	 _Element[iEX[1]].code() != "B" &&
						  //	 _Element[iEX[1]].code() != "C" ){
	if (abs(vx.dotProduct(_Element[iEX[1]].ptOrg() - pDr1)) < abs(vx.dotProduct(_Element[iEX[1]].ptOrg() - p0))){
		dZoneThickness = abs(vx.dotProduct(_Element[iEX[1]].ptOrg() - pDr1));
		nZoneElem1 = 1;
	}
	else{
		dZoneThickness = dElemD[iEX[1]] - abs(vx.dotProduct(_Element[iEX[1]].ptOrg() - p0)) - _Element[iEX[1]].zone(0).dH();
		nZoneElem1 = -1;
	}
	//elemDr1 = ElemDrill(nZoneElem1 * nZone, pDr0, -vx, dTS + dZoneThickness, nToolingIndex);
	//elemNoNail1 = ElemNoNail(nZoneElem1 * nZone, plNoNail1);
}





assignToElementGroup (_Element[iEX[0]],FALSE,0,'E');
assignToElementGroup (_Element[iEX[1]],FALSE,0,'E');

//Aw ohne GT von außen gebohrt!

//if (bIsIW == 0 && sGT == sYN[0]) {

if (bIsIW == 0 && sGT == sYN[0] || sGH == sYN[0]) {
  dSDepth = U(25) + dZoneThickness;
  if (dSDepth > dArCNCMillDepth[0]) dSDepth = dArCNCMillDepth[0];
}









for ( int i = 1; i <= iDrills; i++) {
	Drill dr1, dr2, dr0;
	ElemDrill elemDr0,elemDr1, elemDr2;
	//Drill element0 and element1 beams


	if (sGT == sYN[0] && bIsIW == 0) {//AW ohne GT
		dr0 = Drill(pDr0,pDr0 + vx * dBeamD,dDM1/2);		//AL Bohrung 21 mm (GH), aufstoß.
		dr2 = Drill(pDr1,pDr1-vx * dSDepth ,dSDM1/2);	//AL Anbohren 60 mm, 	durchl.	
		dr1 = Drill(pDr0 + vx * dBeamD,pDr1 -vx * dSDepth,dDM1/2);	//AL Bohrung 21 mm, durchl.

		dr1.excludeMachineForCNC(_kAnyMachine);
		dr2.excludeMachineForCNC(_kAnyMachine);

		//Anbohren 60 mm: restrict max depth of drill to length of tool[2]
		double  dElemDrOffset = abs(vx.dotProduct(pDr1-p0));
		double dMaxDrillDepth = dElemDrOffset;
		if (dElemDrOffset > dArCNCDrillDepth[2]) dMaxDrillDepth = dArCNCDrillDepth[2] ;
		elemDr0 = ElemDrill(-b0IsOnInnerSide, pDr1  , -vx, dSDepth , dSDM1, nToolingIndex); //Anbohren 60 mm, 	durchl.		
		_Element[iEX[1]].addTool(elemDr0);
				
		//Bohrung 21 mm: 
		if(cs[iEX[1]].vecZ().isCodirectionalTo(vx)){ // für AW-Außenecke
			dMaxDrillDepth = dElemDrOffset - dSDepth - U(2);
			elemDr1 = ElemDrill(b0IsOnInnerSide, pDr1 - vx *dElemDrOffset  , vx, dMaxDrillDepth, dDM1 , nToolingIndex);
			}
			else	// für AW-Innenecken
			{
			dMaxDrillDepth = _Element[iEX[1]].zone(0).dH() + dZoneThickness - U(2) ;// wegen Weinmann 2 mm kürzer!			
			elemDr1 = ElemDrill(-b0IsOnInnerSide, pDr1 , -vx, dMaxDrillDepth , dDM1 , nToolingIndex);// Bohrung 16mm
		}
		_Element[iEX[1]].addTool(elemDr1);
			
	}// endif AW ohne GT

/*		//Bohrung 21 mm: restrict max depth of drill to length of tool[1]
		dMaxDrillDepth = dElemDrOffset;
		if (dElemDrOffset > dArCNCDrillDepth[1]){ 		// drill from both sides if depth > tool[1]
			if (dElemDrOffset >= dArCNCDrillDepth[1] * 2)
				dMaxDrillDepth = dArCNCDrillDepth[1] / 2;		//Diam = 21mm
			else
				if(cs[iEX[1]].vecZ().isCodirectionalTo(vx)){ // nicht für AW-Innenecke
				dMaxDrillDepth = dElemDrOffset / 2;
				}
				else	// für AW-Innenecken
				{
				dMaxDrillDepth = _Element[iEX[1]].zone(0).dH() + dZoneThickness - U(2) ;// wegen Weinmann 2 mm kürzer!			
			}	
			//elemDr1 = ElemDrill(-b0IsOnInnerSide, pDr1 , -vx, dMaxDrillDepth, dDM1 , nToolingIndex);// Bohrung 16mm
			elemDr1 = ElemDrill(-b0IsOnInnerSide, pDr1 , -vx, dMaxDrillDepth , dDM1 , nToolingIndex);// Bohrung 16mm
			_Element[iEX[1]].addTool(elemDr1);			
		}


		// Bohrung 21 mm
		if(cs[iEX[1]].vecZ().isCodirectionalTo(vx)) {  //nicht für AW-Innenecke
			elemDr1 = ElemDrill(b0IsOnInnerSide, pDr1 - vx *dElemDrOffset  , vx, dMaxDrillDepth, dDM1 , nToolingIndex);
			_Element[iEX[1]].addTool(elemDr1);
		}
*/

		//elemDr1 = ElemDrill(b0IsOnInnerSide, pDr1 - vx *dElemDrOffset  , vx, dMaxDrillDepth , dDM1 , nToolingIndex);
		//_Element[iEX[1]].addTool(elemDr1);

	if (sGT == sYN[1] && bIsIW == 0) {//AW mit GT
		dr0 = Drill(pDr0,pDr0 + vx * (dBeamD+dEps),dDM1/2);	//AL Bohrung 21 mm, 			aufstoß.
		dr1 = Drill(pDr0 + vx * dBeamD,pDr1- vx *2,dDM1/2);//AL Bohrung 21 mm (GH), durchl.
		dr1.excludeMachineForCNC(_kAnyMachine);

	//	el1Thick - _Element[iEX[1]].zone(0).dH() + 12
		double  dElemDrOffset = abs(vx.dotProduct(pDr1-p0));
		double dMaxDrillDepth = dElemDrOffset;
		// restrict max depth of drill to length of tool[2]
		if (dElemDrOffset > dArCNCDrillDepth[2]) dMaxDrillDepth = dArCNCDrillDepth[2] ;
		
		if(cs[iEX[1]].vecZ().isCodirectionalTo(vx)){ // für AW-Außenecke			
			elemDr0 = ElemDrill(b0IsOnInnerSide, pDr1 - vx *dElemDrOffset  , vx, dMaxDrillDepth-2 , dDM1, nToolingIndex);
			}
			else	// für AW-Innenecken
			{
			double dZoneThicknessi = _Element[iEX[1]].zone(-1).dH();
			dMaxDrillDepth = _Element[iEX[1]].zone(0).dH() + dZoneThicknessi - U(2) ;// wegen Weinmann 2 mm kürzer!			
			elemDr0 = ElemDrill(-b0IsOnInnerSide, pDr1  + vx *dZoneThicknessi, -vx, dMaxDrillDepth , dDM1 , nToolingIndex);// Bohrung 16mm
			elemDr1 = ElemDrill(-b0IsOnInnerSide, pDr1 + vx *dZoneThicknessi, -vx, dSDepth + dZoneThicknessi  , dSDM1, nToolingIndex); //Anbohren 60 mm, 	durchl.		
			_Element[iEX[1]].addTool(elemDr1);
		}

		_Element[iEX[1]].addTool(elemDr0);


/*		double  dElemDrOffset = abs(vx.dotProduct(pDr1-p0));
		double dMaxDrillDepth = dElemDrOffset;
		// restrict max depth of drill to length of tool[2]
		if (dElemDrOffset > dArCNCDrillDepth[2]) dMaxDrillDepth = dArCNCDrillDepth[2] ;
		elemDr0 = ElemDrill(b0IsOnInnerSide, pDr1 - vx *dElemDrOffset  , vx, dMaxDrillDepth-2 , dDM1, nToolingIndex);
		_Element[iEX[1]].addTool(elemDr0);
*/
	}


	if (sGT == sYN[0] && bIsIW == 1) {//IW ohne GT     und   (AW ohne GT und ohne GH)
		dr0 = Drill(pDr0,pDr0 + vx * (dAnbohrT0+dEps),dAnbohrDM/2);	//AL anbohren 6 mm, aufstoß.
		dr1 = Drill(pDr0 + vx * dAnbohrT0,pDr1,dDM0/2);		//AL Bohrung 16 mm, durchl.
		dr2 = Drill(pDr1,pDr1-vx * dSDepth ,dSDM1/2);			//Anbohren 60 mm, durchl.	

//		dr0.addMeToGenBeamsIntersect(_Beam);
		dr1.excludeMachineForCNC(_kAnyMachine);
		dr2.excludeMachineForCNC(_kAnyMachine);

		double  dElemDrOffset = abs(vx.dotProduct(pDr1-p0));
		double dMaxDrillDepth = dElemDrOffset;

		if (dElemDrOffset > dArCNCDrillDepth[1]){ 		// restrict max depth of drill to length of tool[1] = 16mm
			if (sGH == sYN[0]) {  //wenn AW ohne GT und ohne GH
				dMaxDrillDepth = dElemDrOffset / 2;
				//elemDr1 = ElemDrill(-b0IsOnInnerSide, pDr1 - vx * dElemDrOffset  ,- vx, dMaxDrillDepth , dDM0 , nToolingIndex);
				elemDr1 = ElemDrill(-b0IsOnInnerSide, pDr1,- vx, dMaxDrillDepth , dDM0 , nToolingIndex);
				}
				else  // sonst - IW ohne GT
				{
				dMaxDrillDepth = dArCNCDrillDepth[1] / 2;		//Diam = 16mm
				elemDr1 = ElemDrill(-b0IsOnInnerSide, pDr1 - vx * dElemDrOffset  , - vx, dMaxDrillDepth , dDM0 , nToolingIndex);
			}
			_Element[iEX[1]].addTool(elemDr1);
		}
		else
		dMaxDrillDepth = dMaxDrillDepth -2; // wegen Weinmann 2 mm kürzer bei z.B. IW-Stärke 100 mm
		// Bohrung 16mm
//orig		elemDr1 = ElemDrill(b0IsOnInnerSide, pDr1 - vx * dElemDrOffset, vx, dMaxDrillDepth , dDM0 , nToolingIndex);
		elemDr1 = ElemDrill(-b0IsOnInnerSide, pDr1, -vx, dMaxDrillDepth , dDM0 , nToolingIndex);
		_Element[iEX[1]].addTool(elemDr1);
		// Sacklochbohrung 60mm
		elemDr2 = ElemDrill(-b0IsOnInnerSide, pDr1, -vx, dSDepth , dSDM1 , nToolingIndex);
		_Element[iEX[1]].addTool(elemDr2);
	}


	if (sGT==sYN[1] && bIsIW == 1) {//IW mit GT
		dr0 = Drill(pDr0,pDr0 + vx * (dBeamD+dEps),dDM0/2);			//AL Bohrung 16 mm, aufstoß.
		dr1 = Drill(pDr1 - vx * dAnbohrT0,pDr1,dAnbohrDM/2);	//AL anbohren 6 mm, durchl.

		dr1.excludeMachineForCNC(_kAnyMachine);

		double  dElemDrOffset = abs(vx.dotProduct(pDr1-p0));
		elemDr0 = ElemDrill(b0IsOnInnerSide, pDr1 - vx *dElemDrOffset  , vx, dElemDrOffset  , dAnbohrDM, nToolingIndex);
		_Element[iEX[1]].addTool(elemDr0);
	}
	


	for ( int j = 0; j < bm0.length(); j++) {
		bm0[j].addTool(dr0);
	}

	//Drill element1 beams
				//orig.	dr2 = Drill(pDr1,pDr1-vx * (dSDepth + dZoneThickness) ,dSDM1/2);			//Anbohren 60 mm durchl.
	dr2 = Drill(pDr1,pDr1-vx * dSDepth ,dSDM1/2);			//Anbohren 60 mm durchl.
	//if (sGT ==sYN[1]) dr2.excludeMachineForCNC(_kAnyMachine);
	dr2.excludeMachineForCNC(_kAnyMachine);


	for ( int j = 0; j < bm1.length(); j++) {				
		if (bIsIW==0 || sGT == sYN[0]) {	// Aussenwand ohne GT
			if (sGT == sYN[0]) {//keine GT
				//no nail areas on drills
				ElemNoNail elemNoNail1;
				PLine plNoNail1(vx);
				plNoNail1.addVertex(pDr1 + 0.5 * (vx.crossProduct(_ZW) * iFlipSide *dSDM1 + _ZW *  dSDM1)); 
				plNoNail1.addVertex(pDr1 + 0.5 * (vx.crossProduct(_ZW) * iFlipSide *dSDM1 - _ZW *  dSDM1)); 
				plNoNail1.addVertex(pDr1 - 0.5 * (vx.crossProduct(_ZW) * iFlipSide *dSDM1 + _ZW *  dSDM1)); 
				plNoNail1.addVertex(pDr1 - 0.5 * (vx.crossProduct(_ZW) * iFlipSide *dSDM1 - _ZW *  dSDM1)); 
				plNoNail1.close();
				elemNoNail1 = ElemNoNail(nZoneElem1 * nZone,plNoNail1);
				if  (j == 0)
					 _Element[iEX[1]].addTool(elemNoNail1 ); // do only once
			}	//end if sGT	
		} // END Aussenwand ohne GT
		bm1[j].addTool(dr0);
		if (bIsIW !=1 || (bIsIW !=0 && sGT == sYN[0])) bm1[j].addTool(dr2);
		bm1[j].addTool(dr1);
	} // end j


	//add mounting hole to all sheets
	pBc0=pDr0-vx*(dOffsetGL + 0.5 * dBGL);
	int bIsInsideOp = FALSE;// flag if pBc is inside opening
	if (sGT == T("ja") && dHGL > 0){ 
		if (sSeite == T("Iconseite")) iFlipSide = -1;

		pBc0.vis(3);

		Vector3d vy = vx.crossProduct(_ZW) * iFlipSide;
		if (_Element[iEX[1]].code() != "A" && _Element[iEX[1]].code() != "B" && _Element[iEX[1]].code() != "C" ){
			vy = vx.crossProduct(_ZW) * -iFlipSide;
		}
//orig	Vector3d vy = vx.crossProduct(_ZW) * -iFlipSide ;
		vy.normalize();	vy.vis(pBc0,2);

		double dAbstand0 =  vy.dotProduct(p0 - pBc0);
		double dAbstand1 =  vy.dotProduct(p1 - pBc0);
		Point3d pBc;
		pBc = pBc0 + vy * dAbstand0;
		if (iFlipSide == 1) pBc = pBc0 + vy * dAbstand1;
		//if (dAbstand0 > dAbstand1) pBc = pBc0 - vy * dAbstand0 * b0IsLeftConnection ;
		//else pBc = pBc0 - vy * dAbstand1 * b0IsLeftConnection;
		

		// collectall openings of element
		Opening op[0];
		op = _Element[iEX[0]].opening();

		// check if GT is inside Opening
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
				if (op[m].headHeight() > pBc.Z() - _Element[iEX[0]].coordSys().ptOrg().Z() &&
					 op[m].sillHeight() < pBc.Z() - _Element[iEX[0]].coordSys().ptOrg().Z())
					bIsInsideOp = TRUE;
			}
		}

	   pBc.vis(bIsInsideOp );


		String arSYN[] = {T("No"),T("Yes")};
		PropString strCompleteMill(8,arSYN,T("complete midlling"),0);
		double dCompleteMillOffset = U(0);
		if (strCompleteMill == arSYN[0]) dCompleteMillOffset = U(45);


		// Parameters used for the inner part of the opening. Milled completely through the sheeting.
		double dWInside = dBGL -2 * dMillingWidth;
		double dHInside = dHGL- 2 * dMillingDepth;

		// Define the corners of the element, rotated vectors are used.
		Point3d ptULInside = pBc - 0.5 * dWInside * vx + 0.5 * dHInside * _ZW; 
		Point3d ptURInside = pBc + 0.5 * dWInside * vx + 0.5 * dHInside * _ZW;
		Point3d ptLLInside = pBc - 0.5 * dWInside * vx - 0.5 * dHInside * _ZW;
		Point3d ptLRInside = pBc + 0.5 * dWInside * vx - 0.5 * dHInside * _ZW;

		// Create a polyline for the subtraction and milling of the opening.
		PLine plInside(cs[iEX[0]].vecZ());
		plInside.addVertex(ptURInside - vx * U(1) - vx * dCompleteMillOffset);
		plInside.addVertex(ptULInside);
		plInside.addVertex(ptLLInside);
		plInside.addVertex(ptLRInside);
		plInside.addVertex(ptURInside);//temporarly workaround for cnc output as PAF requires 5 points
		//plInside.addVertex(ptURInside + vx * U(0.001));//temporarly workaround for cnc output as PAF requires 5 points
		//plInside.close();

		if(strRabbit == arSRabbit[0])//equals: with rabbit
			dCompleteMillOffset = 0; // reset offset as only interior gap is desired

		// Define the corners of the element, rotated vectors are used.
		Point3d ptULOutside = pBc - 0.5 * dBGL * vx + 0.5 * dHGL * _ZW;
		Point3d ptUROutside = pBc + 0.5 * dBGL * vx + 0.5 * dHGL*_ZW; 
		Point3d ptLLOutside = pBc - 0.5 * dBGL * vx - 0.5*dHGL*_ZW; 
		Point3d ptLROutside = pBc + 0.5 * dBGL * vx - 0.5 * dHGL*_ZW ; 

		// Create a polyline for the subtraction and milling of the opening.
		PLine plOutside(cs[iEX[0]].vecZ());
		//  plOutside.addVertex(ptUROutside);
		plOutside.addVertex(ptUROutside - vx * U(1) - vx * dCompleteMillOffset);
		plOutside.addVertex(ptULOutside);
		plOutside.addVertex(ptLLOutside);
		plOutside.addVertex(ptLROutside);
		plOutside.addVertex(ptUROutside);//temporarly workaround for cnc output as PAF requires 5 points
		//plOutside.close();  		

		// add inner milling if desired
		if ( bIsInsideOp == FALSE){     
			double dMillDepthOutside = _Element[iEX[0]].zone(-iFlipSide).dH()* 1.0;//due to Amodeler tolerances
			if(strRabbit == arSRabbit[0]){//equals: with rabbit
				// add inner mill if with rabbet / falz
  				ElemMill elMillInside(nZn * -iFlipSide, plInside, dMillDepthOutside, nToolingIndex, -b0IsLeftConnection, nTurn, nOShoot);
  				elMillInside.setVacuum(nVacuum);
  				_Element[iEX[0]].addTool(elMillInside);
		
				// Extraoffset U(1)  due to Amodeler tolerances
				BeamCut bcInside (pBc - b0IsLeftConnection * vy * U(1), iFlipSide * cs[iEX[0]].vecZ(), cs[iEX[0]].vecX(), cs[iEX[0]].vecY(),
					 dMillDepthOutside + U(1), dBGL - dMillingWidth * 2,dHGL - dMillingWidth * 2,1,0,0);
				if(_bOnDebug){
					Body bdInside (pBc - b0IsLeftConnection * vy * U(1), iFlipSide * cs[iEX[0]].vecZ(), cs[iEX[0]].vecX(), cs[iEX[0]].vecY(),
					 dMillDepthOutside + U(1), dBGL - dMillingWidth * 2,dHGL - dMillingWidth * 2,1,0,0);
					bdInside.vis(6);
				}
				for ( int j = 0; j < shAll.length(); j++)
					shAll[j].addTool(bcInside);
				dMillDepthOutside = dMillingDepth;
			}

			ElemMill elMillOutside(nZn* -iFlipSide, plOutside, dMillDepthOutside, nToolingIndex, -b0IsLeftConnection, nTurn, nOShoot);
			elMillOutside.setVacuum(nVacuum);
	
			ElemNoNail elNoNailOutside(nZn * -iFlipSide,plOutside);
			_Element[iEX[0]].addTool(elMillOutside);
			_Element[iEX[0]].addTool(elNoNailOutside);
			
			// Extraoffset U(1) due to Amodeler tolerances
			BeamCut bcOutside (pBc - b0IsLeftConnection * vy * U(1), iFlipSide * cs[iEX[0]].vecZ(), cs[iEX[0]].vecX(), cs[iEX[0]].vecY(),
				 dMillDepthOutside + U(1), dBGL,dHGL,1,0,0);		

			//BeamCut bc0 (pBc0 + vy * U(1), cs[iEX[0]].vecZ(), cs[iEX[0]].vecX(), cs[iEX[0]].vecY(),
			//		 Vector3d(p0-p1).length(), dBGL,dHGL,-1 * iFlipSide,0,0);
			for ( int j = 0; j < shAll.length(); j++)
				shAll[j].addTool(bcOutside );

		}//end bIsInsideOp 
	}// END sGT == T("ja")

	//Gewindehülsen (GH) werden rot dargestellt!
	if (sGH == sYN[1] && bIsIW == 0 && sGT == T("ja") ) {//
	Display dpElGH1(1);
	dpElGH1.elemZone(_Element[iEX[1]],0,'I');
	dpElGH1.addViewDirection( cs[iEX[1]].vecZ());
	PLine plCircle;
	plCircle.createCircle(pDr1, vx, 30);
	dpElGH1.draw(PlaneProfile(plCircle),_kDrawFilled);
	}

	//Gewindehülsen (GH) werden rot dargestellt - aufstoßende Wand
	if (sGH == sYN[1] && bIsIW == 0 && sGT == T("nein") ) {//
	Vector3d vy = vx.crossProduct(_ZW);
	Display dpElGHO(1);
	dpElGHO.elemZone(_Element[iEX[0]],0,'I');
	dpElGHO.addViewDirection( cs[iEX[0]].vecZ());
	PLine plCircle;
	plCircle.createCircle(pDr0, vy, 30);
	dpElGHO.draw(PlaneProfile(plCircle),_kDrawFilled);
	}


	//drill sheets in element1
	for ( int j = 0; j < shAll1.length(); j++) {
		shAll1[j].addTool(dr0);
		shAll1[j].addTool(dr1);//AL hinzu
		shAll1[j].addTool(dr2);
	}
	if ( i < iDrills) {
		pDr0=pDr0+dDrillAbstand *cs[iEX[0]].vecY();
		pDr1=pDr1+dDrillAbstand *cs[iEX[0]].vecY();
	}
}






// block visualization and description
Point3d pBl=pDr0 - vx * dOffsetGL - cs[iEX[0]].vecZ() * (0.7 * Vector3d (p0-p1).length() +dMoffset) * iFlipSide;
Point3d pTxt=pDr1-vx * 2 * dSDepth- cs[iEX[0]].vecZ() * 0.5 * Vector3d (p0-p1).length();

//define grip if not exist
if (_PtG.length() <= 0) _PtG.append(pBl);

Block blSymbol ("APfeil");
int iFlipText=1;
if (sGT==T("nein") ) {  //  (bIsIW == 1 || && bIsInteriorCorner == 1)____________________________________
	vx=-vx;
	pBl = pDr1;
	iFlipText=-1;
}

double dOffsetIW=0;
//Vector for textalignment
Vector3d vTxt=-vx.crossProduct(_ZW) * b0IsLeftConnection;

if (bIsIW == 1) dOffsetIW = U(130);

PLine plAPfeil(vx.crossProduct(_ZW));
plAPfeil.addVertex(pBl);
plAPfeil.addVertex(pBl - vx * U(91) - _ZW * U(19.5));
plAPfeil.addVertex(pBl - vx * U(91) - _ZW * U(1.3));
plAPfeil.addVertex(pBl - vx * U(221) - _ZW * U(1.3));
plAPfeil.addVertex(pBl - vx * U(221) + _ZW * U(1.3));
plAPfeil.addVertex(pBl - vx * U(91) + _ZW * U(1.3));
plAPfeil.addVertex(pBl - vx * U(91) + _ZW * U(19.5));
plAPfeil.addVertex(pBl);







Display  dpModel(1);
dpModel.draw(blSymbol, pBl, vx, vx.crossProduct(_ZW),_ZW);
Display dpElement0(92);
dpElement0.elemZone(_Element[iEX[0]],0,'I');
dpElement0.addViewDirection( cs[iEX[0]].vecZ());
dpElement0.textHeight(dTxtH);
dpElement0.draw(plAPfeil);
Display dpElement1(92);
dpElement1.elemZone(_Element[iEX[1]],0,'I');
dpElement1.addViewDirection( cs[iEX[1]].vecZ());
dpElement1.textHeight(dTxtH);
Display dpPlan(7);
dpPlan.addViewDirection( _ZW);
dpPlan.textHeight(dTxtH);

Display dpPlan0(7);
dpPlan0.elemZone(_Element[iEX[0]],0,'C');
dpPlan0.addViewDirection( _ZW);
dpPlan0.textHeight(dTxtH);
Display dpPlan1(7);
dpPlan1.elemZone(_Element[iEX[1]],0,'C');
dpPlan1.addViewDirection( _ZW);
dpPlan1.textHeight(dTxtH);




String sIs5T;
if (s5T == sYN[1]) sIs5T = "" + T("5tiefer") + "";
if (bIsIW == 1 && sGT == T("nein")) {	//Innenwand ohne Grifftasche____________________________
	if(cs[iEX[1]].vecZ().isCodirectionalTo(vx)) {
	dpElement1.draw(iDrills + "x" + sIs5T + T(" durchbohren geg.") + sExtraTxt,_PtG[0],
	cs[iEX[1]].vecY()* b0IsLeftConnection,
	cs[iEX[1]].vecX()* b0IsLeftConnection*iFlipText,
	-b0IsLeftConnection,2);
	}
	else{
	dpElement1.draw(iDrills + "x" + sIs5T + T(" durchbohren v.d.S") + sExtraTxt,_PtG[0],
	cs[iEX[1]].vecY()* b0IsLeftConnection,
	cs[iEX[1]].vecX()* b0IsLeftConnection*iFlipText,
	-b0IsLeftConnection,-1);
	}
	dpElement0.draw(iDrills + "x"+ sIs5T + T(" anbohren") + " " + sExtraTxt,
	pBl + cs[iEX[0]].vecX() * dOffsetIW* b0IsLeftConnection,
	cs[iEX[0]].vecY()* b0IsLeftConnection,
	cs[iEX[0]].vecX()* b0IsLeftConnection*iFlipText,
	-b0IsLeftConnection,2);
	//Draufsicht IW
	dpPlan.draw( iDrills + "x" + sIs5T+ sExtraTxt,pBl - vx * U(200)  - vx.crossProduct(_ZW) * U(20) * b0IsLeftConnection,
	vx, -vx.crossProduct(_ZW),
	-b0IsLeftConnection, 2);
}
else if (bIsIW == 0 && sGT == T("nein")) {	//Aussenwand ohne Grifftasche______________________
	if(cs[iEX[1]].vecZ().isCodirectionalTo(vx)) {
	dpElement1.draw(iDrills + "x" + sIs5T + T(" durchbohren geg.") + sExtraTxt,_PtG[0],
	cs[iEX[1]].vecY(),
	-cs[iEX[1]].vecX(),
	-1,0);
	}
	else{
	dpElement1.draw(iDrills + "x" + sIs5T + T(" durchbohren v.d.S") + sExtraTxt,_PtG[0],
	cs[iEX[1]].vecY(),
	-cs[iEX[1]].vecX(),
	-1,0);
	}

	dpElement0.draw(iDrills + "x" + sIs5T + T(" GH einbauen") + sExtraTxt,_PtG[0],
	cs[iEX[0]].vecY()* b0IsLeftConnection,
	cs[iEX[0]].vecX()* b0IsLeftConnection*iFlipText,
	-b0IsLeftConnection,-5);

	dpPlan0.draw(T("GH") + sExtraTxt,pBl   - vx.crossProduct(_ZW) * U(100) * b0IsLeftConnection,_XW,_YW,1,0);//pDr0
	//Draufsicht AW
	dpPlan.draw( iDrills + "x" + sIs5T + sExtraTxt,pBl - vx * U(200)  - vx.crossProduct(_ZW) * U(100) * b0IsLeftConnection,
	vx, -vx.crossProduct(_ZW),
	-b0IsLeftConnection, 0);
}
else if (bIsIW == 0 && sGT == T("ja")) {		//Aussenwand mit Grifftasche_____________________
	dpElement1.draw(iDrills + "x" + sIs5T + T(" GH einbauen") + sExtraTxt,_PtG[0],
	cs[iEX[1]].vecY()* b0IsLeftConnection,
	-cs[iEX[1]].vecX()* b0IsLeftConnection*iFlipText,
	-b0IsLeftConnection,1.5);
	// neu 
//orig	dpElement0.draw(iDrills + "x" + T("") + sExtraTxt,_PtG[0],
 //     dpElement0.draw(sIs5T,_PtG[0],
 //	cs[iEX[0]].vecX() * b0IsLeftConnection,
 //	-cs[iEX[0]].vecY()* b0IsLeftConnection*iFlipText,
 //	-b0IsLeftConnection,1);      

	dpPlan1.draw( T("GH") + sExtraTxt,pDr1,	_XW,_YW,	-1,0);
	dpPlan.draw( iDrills + "x" + sIs5T + sExtraTxt,pBl - vx * U(200) - vx.crossProduct(_ZW) * U(20) * b0IsLeftConnection,
	b0IsLeftConnection * vx, b0IsLeftConnection * -vx.crossProduct(_ZW),
	-b0IsLeftConnection, 1);
}
else if (bIsIW == 1 && sGT == T("ja")) { 	//Innenwand mit Grifftasche_____________________
	if(cs[iEX[1]].vecZ().isCodirectionalTo(vx)) {
	dpElement1.draw(iDrills + "x" + sIs5T + T(" anbohren geg.") + sExtraTxt,_PtG[0],
	cs[iEX[1]].vecY()* b0IsLeftConnection,
	-cs[iEX[1]].vecX()* b0IsLeftConnection*iFlipText,
	-b0IsLeftConnection,-1);
	}
	else{
	dpElement1.draw(iDrills + "x" + sIs5T + T(" anbohren v.d.S") + sExtraTxt,_PtG[0],
	cs[iEX[1]].vecY()* b0IsLeftConnection,
	-cs[iEX[1]].vecX()* b0IsLeftConnection*iFlipText,
	-b0IsLeftConnection,1);
	}
	/*dpElement0.draw(iDrills + " "+ T("x GH einbauen IM") + " " + sExtraTxt,
	pBl + cs[iEX[0]].vecX() * dOffsetIW* b0IsLeftConnection,
	cs[iEX[0]].vecY(),
	cs[iEX[0]].vecX()* b0IsLeftConnection*iFlipText,
	-1,0);
	*/
	//Draufsicht IW
	dpPlan.draw( iDrills + "x" + sIs5T + sExtraTxt,pBl - vx * U(200)  - vx.crossProduct(_ZW) * U(20) * b0IsLeftConnection,
	vx, -vx.crossProduct(_ZW),
	-b0IsLeftConnection, 1);

}



if (_Element[iEX[0]].code() == "K" || _Element[iEX[0]].code() == "L" || _Element[iEX[0]].code() == "M"){
	Vector3d vKLPlan = pDr1 - pDr0;
 	vKLPlan.normalize();
	dpPlan.color(94);
	if (_PtG.length() <= 1) _PtG.append(pDr1 + vKLPlan *  U(300));//dElemD[iEX[1]] +
	DimLine dlKLPlan(_PtG[1], -cs[iEX[0]].vecZ(),-cs[iEX[0]].vecX());
	Dim dimKLPlan(	dlKLPlan, p1,p0);
	dimKLPlan.append(pDr0);
	dpPlan.elemZone(_Element[iEX[0]],0,'D');
	dpPlan.draw(dimKLPlan);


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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`$@AD)QL8?48J>9=P'+:R'T'XY_EFDZB'
M8>+4#[TG/<?Y/]*GVG9!8<(H%YR6]C_D4<TG_7_#@*/*7[L8/U'^.:7O/K_7
MX`+YIQA0`*7*`GF-ZX^G%.R`:23U)/UI@)0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0!6K404`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#Q%(<81L'OBES
M+N`];:0GH!^.?Y9J7-#L/%KC[\@!_P`^N*7M.R"PHAA7JQ8C]?\`/UI<TF`X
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
D*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*``/_9
`





























#End
