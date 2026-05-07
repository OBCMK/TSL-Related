#Version 8
#BeginDescription
/// Version 1.30   21.05.2010   th@hsbCAD.de
///    - Lage Bohrung angepaßt für Wände ohne GKB 


















































#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 30
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine 90° Wandverschraubung.
/// </summary>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// <History Lang=de>
/// Version 1.30   21.05.2010   th@hsbCAD.de
///    - Lage Bohrung angepaßt für Wände ohne GKB 
/// Version 1.29   06.04.2010   th@hsbCAD.de
///    Seite und Grifftasche auch über Kontextbefehle veränderbar
/// Version 1.28   12.03.2010   AL
///  Vorgabe für lange GT geä.  
/// Version 1.27   16.07.2009   th@hsbCAD.de
///    Zuordnung GH Zeitmanagement korrigiert
/// Version 1.26   22.04.2009   th@hsbCAD.de
/// bugfix volumendarstellung
/// Version 1.25   29.01.2009   th@hsbCAD.de
///    - Schraffur Montageplatten erneuert
/// Version 1.24   07.11.2008   th@hsbCAD.de
///    - Datenexport Zeitvorgabe
/// Version 1.23   14.08.2008   AL
///    - max. Bohrtiefen an neue längere Bohrer angepasst!
/// Version 1.22   10.06.2008   AL
///    - Bei Wandtyp "F" werden GT 287 mm breit und GT-Abstand auf 50 mm gesetzt!
/// Version 1.21   21.05.2008   AL
///    - Wandtyp "F" Bohrung mittig
/// Version 1.20   15.02.2008   AL
///    - Wandtyp "F" hinzu
/// Version 1.19   29.11.2007   AL
///    - max. Bohrtiefe bei 21 mm Bohrer von 200 auf 203 geä.
/// Version 1.18   29.05.2007   AL
///    - max. Bohrtiefe bei 21 mm Bohrer von 200 auf 203 geä.
///    - Achse Bohrung auf 18er Rahmen (Typ C) abgestimmt Z.338
/// Version 1.17   23.04.2007   AL
///    - Abstand unten von 30 auf 34 cm geä.
///    - Bohrabstand bei IW 101,7, bei AW 67,8 cm
/// Version 1.16   12.04.2007   AL
///    - Bohrungen für "AW Innenecke" ohne GKB - ohne GT und mit GH optimiert; Z. 596 "dZoneThicknessi " ergänzt!
/// Version 1.16   27.01.2007   AL
///    - Bohrungen für "AW ohne GT und OHNE GH optimiert
/// Version 1.15   27.10.2006   AL
///    - Bohrungen für "AW ohne GT und OHNE GH" werden jetzt richtig erzeugt.
///    - Bohrungen für "AW ohne GT aber MIT GH" werden jetzt in der richtigen Zone (mit/ohne GKB) erzeugt
/// Version 1.14   09.08.2006   AL
///    - Inthermobohrung ohne GT wird nur noch als Volumennngezeigt, um eventuelle Modellierungsfehler
///      der Platte zur Nagelreihen-Erzeugung auszuschließen --> Z.823-825
/// Version 1.13   05.05.2005   th@hsbCAD.de
///    - Sperrfläche in GKB Zone des durchlaufenden Elements
/// Version 1.12   30.03.2006   AL
///    - AW-Innenecke mit GT mit GKB --> Bohrtiefe 21 mm mit GKB!
/// Version 1.11   10.03.2006   AL
///    - Eigenschaft "maximale Montageplattenbreite" ergänzt.
/// Version 1.10   07.02.2006   AL
///    - Die Schraffur wird nur der Zone -2 zugeordnet.  Z.1114
/// Version 1.9   23.01.2006   AL
///    - GH wird rot dargestellt wenn GH=ja und AW  Z.796-811
/// Version 1.8   19.12.2005   AL
///    - Schraffierung der Montageplatte GKB ist nur im aufstoßendem Element [0] sichtbar Z1087
///    - Bohrungen bei AW-Innenecken mit GT, mit GKB werden zur Zone -2  hinzugefügt Z.600
///    - Bohrungen bei AW-Außenecken ohne GT, mit GKB werden zur Zone -2  hinzugefügt Z.668
/// Version 1.7   15.12.2005   th@hsbCAD.de
///    - Montageplatte GKB wird schraffiert
/// Version 1.6   07.12.2005   AL
///    - Fehleranzeige (roter Kreis) bei Montagepl. < 400 nur wenn GT=ja Z1069
/// Version 1.5   24.11.2005   th@hsbCAD.de
///    - Bohrungen der durchlaufenden Wand werden bei GKB Zone -2 zugeordnet
/// Version 1.4   03.11.2005   th@hsbCAD.de
///    - Bohrungen in allen betreffenden Stäben
///    - Vorgabefarbe für Montageplatte geändert
/// Version 1.3   14.10.2005   th@hsbCAD.de
///    - Lage Verschraubungsbohrung korrigiert
/// Version 1.2   14.10.2005   th@hsbCAD.de
///    - Montageplatte implementiert
///    - die erste Platte an der Ecke wird als Montageplatte farblich gekennzeichnet
///      und das Material wird als Montageplatte ausgegeben
///     - die Farbe und da Material der ersten Platte können nicht manuell verändert
///       werden
///     - bei geänderten TSL Eigenschaften (mit/ohne GT etc) werden diese Eigenschaften
///       automatisch angepasst
///    - unterschreitet die Breite der ersten Platte den Wert von 400mm, so wird
///      in der Element- und Draufsicht ein roter Kreis gezeichnet, welcher nur durch
///     das Anpassen der Platte auf ein gültiges Maß ausgeschaltet werden kann.
/// Version 1.1   02.09.2005   th@hsbCAD.de
///    - Modus ohne GT wird unterstützt
/// Version 1.0   01.09.2005   th@hsbCAD.de
///    - abgeleitet von Wandverschraubung90° Version 1.56


// basics and props
	U(1,"mm");
	double dEps = U(0.01);
	
	String sArNY[]={T("No"),T("Yes")};
	double dTxtH = U(90);
	PropString sExtraTxt(1,"",T("Extratext"));
	PropString s5T(3,sArNY,T("5cm tiefer"),0);
//	PropInt iDrills ( 0, 4, T("Anzahl Bohrungen"));
	PropDouble dDM0 ( 0, U(16), T("Bohrung 1 Durchmesser"));
	PropDouble dDM1 ( 1, U(21), T("Bohrung 2 Durchmesser"));
	PropDouble dSDM1 ( 2, U(63), T("Sackloch 2 Durchmesser"));
	PropDouble dSDepth1 (3, U(25), T("Sackloch 2 Tiefe"));
	double dSDepth = dSDepth1;
	double dAnbohrT0 = U(50);
	double dAnbohrDM =U(6);//, T("Durchmesser anbohren"));
	PropDouble dAbstandU ( 5, U(340), T("Abstand unten"));// AL Maß geä.
//	PropDouble dDrillAbstand ( 6, U(678), "Bohrabstand vert.");// Maß geä.//PropDouble dAbstandO ( 6, U(356), T("Abstand oben"));// AL Maß geä.
	//PropDouble 6 is near line 180 


	PropDouble dMaxMB ( 17, U(350), T("Maximale Montageplattenbreite"));


	int bIsIW = 0;
	//assign array for valid beams
	String arCodes[]={"AE90","BE90","CE90","FE90","IE90","JE90","KE90","LE90","ME90","SE90"};
	// SE90 = Doppelhausanschluß
	String arCodesIW[]={"IE90","JE90","KE90","LE90","ME90"};//only interior walls

	String sArSide[] = {T("Opposite Iconside"), T("Iconside")};
	PropString sSide(2,sArSide,T("Side"));
	int nArOnIcon[] = {-1,1};
	int nOnIcon= nArOnIcon[sArSide.find(sSide,0)];
	

	String arSTurn[]= {T("Against course"),T("With course")};
	int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
	PropString strTurn(9,arSTurn,T("Turning direction"));
	int nTurn = arNTurn[arSTurn.find(strTurn,0)];

	int arNOShoot[]={_kNo, _kYes};
	PropString strOShoot(5,sArNY,T("Overshoot"),0);
	int nOShoot = arNOShoot[sArNY.find(strOShoot,0)];

	int arNVacuum[]={_kNo, _kYes};
	PropString strVacuum(6,sArNY,T("Vacuum"),1);
	int nVacuum = arNVacuum[sArNY.find(strVacuum,1)];

	//PropString's
	PropString strRabbit(7,sArNY,T("With")+" "+T("Rabbit"),1);

	// Width of milling, opening should be like this: '''''''|----,          ,----|'''''''
	PropDouble dMillingWidth(12,U(10),T("Milling width"));
	// Depth of milling
	PropDouble dMillingDepth(13,U(8),T("Milling depth"));

	PropInt nToolingIndex(2,0,T("Tooling index"));


	//declare values for holes which will be done by a drill, non matching diams will be millings
	double dArCNCDrillDiam[] = {U(6), U(16), U(21)};
	double dArCNCDrillDepth[] = {U(50), U(262), U(262)};//max. Bohrtiefe
	double dArCNCMillDepth[] = {U(60), U(72)}; // Inthermo, OSB 
	double dCNCDiam;
	int bCNCasDrill = FALSE;

	PropDouble dSnapRadius (16, 0.8, "Fangradius (in % Elementdicke 1");
	PropString strCompleteMill(8,sArNY,T("complete midlling"),0);
	double dCompleteMillOffset = U(0);
	if (strCompleteMill == sArNY[0]) dCompleteMillOffset = U(45);
		
		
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
//_____________________________________________________________________________________________________________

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


// collect real thickness of each element
	double dElemD[2];
	for (int i=-5;i<6;i++)
	{
		dElemD[0] += _Element[iEX[0]].zone(i).dH();	
		dElemD[1] += _Element[iEX[1]].zone(i).dH();			
	}
	//dElemD.append(_Element[iEX[0]].dPosZOutlineFront() - _Element[iEX[0]].dPosZOutlineBack());
	//dElemD.append(_Element[iEX[1]].dPosZOutlineFront() - _Element[iEX[1]].dPosZOutlineBack());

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
_Beam.append(bmAll);// TH 03.1..2005
Beam bm0[0];
String sElemType;
// find all connecting beams of element 0
for (int i = 0; i <bmAll.length(); i++) {
	String strTokenM = bmAll[i].name("beamcode").token(0);
//	if (_bOnDebug) reportNotice("\n Anzahl: " + bmAll.length() + "  Token: " + strTokenM );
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
//			if (_bOnDebug) reportNotice("\n appended to Element 0");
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
/*if (bm0.length()==0){
	if (!(_bOnElementConstructed || _bOnElementRecalc || _bOnElementDeleted))
		reportNotice("\n\n" + scriptName() + ": " +  _Element[iEX[0]].number() + "/" + _Element[iEX[1]].number() + 
			"\nKeine gültigen Stabcodes gefunden. \nBitte überprüfen Sie den Stabcode der aufstoßenden Wand!");
	Display dpErr(14);
	dpErr.textHeight(U(20));
	dpErr.draw(scriptName() + ": ", _Pt0, _XW, _YW,0,0,_kDeviceX);
	dpErr.draw(_Element[0].number() + "/" + _Element[1].number(), _Pt0 - _YW * U(25), _XW, _YW,0,0,_kDeviceX);
	return;
}*/


// find all connecting beams of element 1
Beam bmAll1[]=_Element[iEX[1]].beam();
_Beam.append(bmAll1);
Beam bm1[0];
int bReportRadius = FALSE;
for (int i = 0; i <bmAll1.length(); i++) {
	String strTokenM = bmAll1[i].name("beamcode").token(0);
//	if (_bOnDebug) reportNotice("\n Element 1 Anzahl: " + bmAll.length() + "  Token: " + strTokenM );
	if (arCodes.find(strTokenM)>=0) {// found
		Point3d pR1 = (p0 + p1) / 2;
		pR1.setZ( bmAll1[i].ptCen().Z());
		if (_bOnDebug) {
			double dIst = Vector3d (bmAll1[i].ptCen() - pR1).length();
// 			reportNotice("\n Sollentfernung: " + 0.8 * dElemD[1] + "   Istentfernung: " + dIst);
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
else if (sElemType == "CE90") dMoffset = U(-40) * bIsInteriorCorner;
else if (sElemType == "FE90") dMoffset = U(0) * bIsInteriorCorner;
else if (sElemType == "IE90") dMoffset = U(0) * bIsInteriorCorner;
else if (sElemType == "JE90") dMoffset = U(0) * bIsInteriorCorner;
else if (sElemType == "KE90") dMoffset = U(-42) * bIsInteriorCorner;
else if (sElemType == "LE90") dMoffset = U(-42) * bIsInteriorCorner;
else if (sElemType == "ME90") dMoffset = U(-22) * bIsInteriorCorner;
else dMoffset = U(30);

int iGTDefault = 0;
if (sElemType == "AE90" || sElemType == "BE90" || sElemType == "CE90"|| sElemType == "FE90" || sElemType == "SE90") iGTDefault = 1;

PropDouble dAbstandM ( 7, dMoffset, T("Abstand aus Mitte"));
PropString sPropGT(0,sArNY,"mit Grifftasche",iGTDefault);
String sGT=sPropGT;

// trigger array for mounting hole
	String sArMounting[] = {"mit Grifftasche","ohne Grifftasche"};
	int nPropGT = sArNY.find(sPropGT);
	
// add triggers
	String sTrigger[] = {T("|Flip Side|"), sArMounting[nPropGT]};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	

// trigger 0 flip side
	if ((_bOnRecalc && _kExecuteKey==sTrigger[0]))
	{
		if (nOnIcon==1)
			sSide.set(sArSide[0]);
		else
			sSide.set(sArSide[1]);		
		nOnIcon= nArOnIcon[sArSide.find(sSide,0)];
		setExecutionLoops(2);
	}
// trigger 1 mit/ohne Grifftasche
	else if ((_bOnRecalc && _kExecuteKey==sTrigger[1]))
	{
		if (nPropGT==1)
			sPropGT.set(sArNY[0]);
		else
			sPropGT.set(sArNY[1]);
		setExecutionLoops(2);
	}


// get the outline of outer zone 
	Element el = _Element[iEX[0]];
	Element el1 = _Element[iEX[1]];
	int nOuterZone;
	Point3d ptOuterZone=el1.ptOrg();
	int ni = bIsInteriorCorner;
	for (int i = 1 ; i < 6; i++){	
		if (el1.zone(ni * i).dH()> 0)
		{
			nOuterZone = ni * i;
			ptOuterZone	=el1.zone(-ni * i).ptOrg()+el1.zone(-ni * i).vecZ()*el1.zone(-ni * i).dH();
		}
	}
	ptOuterZone.vis(6);

double dGLAb = U(0);
double dBGL2 = U(287);
if (sElemType == "FE90"){
	dGLAb = U(50);
	//dBGL2 = U(287);
}



	PropString sGH(4,sArNY,T("GH"),1);
	PropDouble dHGL ( 8, U(137), T("Griffloch Höhe"));
	PropDouble dBGL ( 9, dBGL2, T("Griffloch Breite"));//237 mm breit
	PropDouble dOffsetGL ( 10, dGLAb, T("Griffloch Abstand"));


	int bHasThreadedSleeve = sArNY.find(sGH,0);
	Element elWithThreadedSleeve;


//20.10
//if (bIsIW == 0 && sGH == sArNY[0]) {
//	bIsIW=1;
//}




// find drill depth of element 0 in relation to relevant corner beams
//pdr0 is calculated for sGT = yes 
double dTmin= U(200000);
double dTmax= U(0);
double dMaxDist = U(20000);
Point3d pDr0;
double dBeamD;
double d5T = 0;
if (s5T == sArNY[1]) d5T = U(50);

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
			dAbstandM * cs[iEX[0]].vecZ()  * b0IsOnInnerSide; // bring pDr0 to startposition of drills // * nOnIconTH 14.10.2005
	}
	if ( dLCen+0.5*dBeamD > dTmax) dTmax=dLCen +0.5*dBeamD;			
}










// relocate from bottom
pDr0.setZ(cs[iEX[0]].ptOrg().Z());
pDr0 = pDr0 + (dAbstandU - d5T )* _ZW;
 
//find outer surface of relevant beams of element 1
Point3d pDr1=bm1[0].ptCen()+0.5*vx*bm1[0].dD(vx);
Plane pnOuterSurface (ptOuterZone,vx);
Line lnVx (pDr0,vx);
pDr1=lnVx.intersect(pnOuterSurface,0);


//relocate the pdr0 and pdr1 if sGT = no
if (sGT==sArNY[0]   ){// (bIsIW == 1|| && bIsInteriorCorner == 1) _____________________________________
	
	Plane pnP0P1 (p0,vx);
	// TH 1.30   
	// pDr1= lnVx.intersect(pnP0P1,el1Thick);
	if ( (bIsIW == 1) || (bIsIW == 0 && sGH == sArNY[0])) //IW oder AW
		if (bIsIW == 0 && b0IsOnInnerSide ==1)
			pDr0= lnVx.intersect(pnP0P1,0);//AL bei AW-Innenecken
		else
			pDr0= lnVx.intersect(pnP0P1,-dAnbohrT0);
	// orig	pDr0= lnVx.intersect(pnP0P1,-dAnbohrT0);
	else{
		if (bIsIW == 0 && b0IsOnInnerSide ==1)
			pDr0= lnVx.intersect(pnP0P1,-dBeamD+60);//AL bei AW-Innenecken
		else
			pDr0= lnVx.intersect(pnP0P1,-dBeamD);//AL sonst
	}
}

//relocate the pdr1 if (IW mit GT)interior wall_____________________________________
if (sGT==sArNY[1] && bIsIW == 1) {//
	Plane pnP0P1 (p0,vx);
	pDr1= lnVx.intersect(pnP0P1,dAnbohrT0);
}
//relocate the pdr1 if AW mit GT und OHNE GH_________________________
if (bIsIW == 0 && sGT == sArNY[1] && sGH == sArNY[0]) {
	Plane pnP0P1 (p0,vx);
	//pDr1= lnVx.intersect(pnP0P1,dAnbohrT0);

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
if (sGT == sArNY[0]){ // && _Element[iEX[1]].code() != "A" &&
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

//if (bIsIW == 0 && sGT == sArNY[0]) {

if (bIsIW == 0 && sGT == sArNY[0] || sGH == sArNY[0]) {
  dSDepth = U(25) + dZoneThickness;
  if (dSDepth > dArCNCMillDepth[0]) dSDepth = dArCNCMillDepth[0];
}


// find outmost zone on GT side Elem0
	int nZn = 1;
	for (int i = 1; i < 6; i++){
		if (_Element[iEX[0]].zone(i * nOnIcon).dH() > 0)
			nZn = i;			
	}
	
// find outmost zone Elem1
	int nZn2 = 1;
	for (int i = 1; i < 6; i++){
		if (_Element[iEX[1]].zone(i * nOnIcon).dH() > 0)
			nZn2 = i;			
	}

// find outmost zone on female element
	int nZn1 = b0IsOnInnerSide;
	for (int i = 1; i < 6; i++){
		if (_Element[iEX[1]].zone(i * b0IsOnInnerSide).dH() > 0)
			nZn1 = i * b0IsOnInnerSide;			
	}	

// declare tsl props
	TslInst tsl;
	String sScriptName = "LUX-GT";
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Vector3d vecUcsZ = _ZW;
	GenBeam lstGenBeams[0];
	Entity lstEnts[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

	lstEnts.append(_Element[iEX[0]]);
	
	lstPropDouble.append(dBGL);//			0	dWidth
	lstPropDouble.append(dHGL);//			1	dHeight
	lstPropDouble.append(0);//			2	dRotation
	lstPropDouble.append(dMillingWidth);//			3	dMillingWidth
	lstPropDouble.append(dMillingDepth);//			4	dMillingDepth
	lstPropDouble.append(0);//			5	dMillWidth2
	lstPropDouble.append(0);//			6	dMillWidth3
	lstPropDouble.append(0);//			7	dMillWidth4
	lstPropDouble.append(0);//			8	dMillWidth5

	lstPropString.append(sArNY[1]);//				0		sRabbet
	lstPropString.append(T("Middle"));//			1		sHorAlign
	lstPropString.append(T("Middle"));//			2		sVerAlign
	lstPropString.append(strTurn);//					3		sTurn	
	lstPropString.append(strOShoot);//				4		sOShoot
	lstPropString.append(T("Yes"));//				5		sVacuum
	lstPropString.append(strCompleteMill);//		6		sCompleteMill
	lstPropString.append(sSide);//					7		sSide
	
	lstPropInt.append(nZn);//						0		nZone
	lstPropInt.append(1);//						1		nTI1
	lstPropInt.append(1);//						2		nTI2
	lstPropInt.append(1);//						3		nTI3
	lstPropInt.append(1);//						4		nTI4
	lstPropInt.append(1);//						5		nTI5


for ( int i = 1; i <= iDrills; i++) {
	Drill dr1, dr2, dr0;
	ElemDrill elemDr0,elemDr1, elemDr2;
	//Drill element0 and element1 beams

//AW ohne GT aber MIT GH
	if (sGT == sArNY[0] && bIsIW == 0 && sGH == sArNY[1])
	{

		//orig   dr0 = Drill(pDr0,pDr0 + vx * dBeamD,dDM1/2);		//AL Bohrung 21 mm (GH), aufstoß.
		dr0 = Drill(pDr0,pDr0 + vx * (dBeamD + 10),dDM1/2);		//AL Bohrung 21 mm (GH), aufstoß.
		dr2 = Drill(pDr1,pDr1-vx * dSDepth ,dSDM1/2);	//AL Anbohren 60 mm, 	durchl.	
		dr1 = Drill(pDr0 + vx * dBeamD,pDr1 -vx * dSDepth,dDM1/2);	//AL Bohrung 21 mm, durchl.

		dr1.excludeMachineForCNC(_kAnyMachine);
		dr2.excludeMachineForCNC(_kAnyMachine);

		//Anbohren 60 mm: restrict max depth of drill to length of tool[2]
//		double  dElemDrOffset = abs(vx.dotProduct(pDr1-p0));
		double dElemDrOffset =_Element[iEX[1]].zone(0).dH() +_Element[iEX[1]].zone(1).dH() +_Element[iEX[1]].zone(-1).dH() + _Element[iEX[1]].zone(-2).dH();// + GKB-Dicke
		double dMaxDrillDepth = dElemDrOffset;
		if (dElemDrOffset > dArCNCDrillDepth[2]) dMaxDrillDepth = dArCNCDrillDepth[2] ;
		
		//Bohrung 21 mm: 
		if(cs[iEX[1]].vecZ().isCodirectionalTo(vx)){ // für AW-Außenecke
			dMaxDrillDepth = dElemDrOffset - dSDepth - U(2);
//  orig	 	elemDr1 = ElemDrill(b0IsOnInnerSide , pDr1 - vx *dElemDrOffset  , vx, dMaxDrillDepth, dDM1 , nToolingIndex);
			elemDr1 = ElemDrill(nZn1 , pDr1 - vx *dElemDrOffset  , vx, dMaxDrillDepth, dDM1 , nToolingIndex);
			elemDr0 = ElemDrill(-b0IsOnInnerSide, pDr1  , -vx, dSDepth , dSDM1, nToolingIndex); //Anbohren 60 mm, 	durchl.	
			}
			else	// für AW-Innenecken
			{
			double dZoneThicknessi = _Element[iEX[1]].zone(-1).dH() + _Element[iEX[1]].zone(-2).dH();// + GKB-Dicke
			dMaxDrillDepth = _Element[iEX[1]].zone(0).dH() + dZoneThicknessi - U(2) ;// wegen Weinmann 2 mm kürzer!			
// orig		elemDr1 = ElemDrill(-b0IsOnInnerSide, pDr1 , -vx, dMaxDrillDepth , dDM1 , nToolingIndex);// Bohrung 16mm
			elemDr1 = ElemDrill(-nZn2, pDr1 , -vx, dMaxDrillDepth , dDM1 , nToolingIndex);// Bohrung 16mm
			elemDr0 = ElemDrill(-nZn2, pDr1  , -vx, dSDepth , dSDM1, nToolingIndex); //Anbohren 60 mm, 	durchl.	
		}
		_Element[iEX[1]].addTool(elemDr1);
		_Element[iEX[1]].addTool(elemDr0);

	}// endif AW ohne GT aber MIT GH


	if (sGT == sArNY[0] && bIsIW == 0 && sGH == sArNY[0]) {//AW ohne GT und OHNE GH
		dr0 = Drill(pDr0 + vx * 10,pDr0 + vx * (dAnbohrT0+U(10)), dAnbohrDM/2);	//AL anbohren 6 mm, aufstoß.
		dr2 = Drill(pDr1,pDr1-vx * dSDepth ,dSDM1/2);	//AL Anbohren 60 mm, 	durchl.	
		dr1 = Drill(pDr0 + vx * (dAnbohrT0 + U(10)),pDr1,dDM0/2);		//AL Bohrung 16 mm, durchl.
		dr1.excludeMachineForCNC(_kAnyMachine);
		dr2.excludeMachineForCNC(_kAnyMachine);
		//Anbohren 60 mm: restrict max depth of drill to length of tool[2]
//		double  dElemDrOffset = abs(vx.dotProduct(pDr1-p0));
		double  dElemDrOffset =_Element[iEX[1]].zone(0).dH() +_Element[iEX[1]].zone(1).dH() +_Element[iEX[1]].zone(-1).dH() + _Element[iEX[1]].zone(-2).dH();// + GKB-Dicke
		double dMaxDrillDepth = dElemDrOffset;
		if (dElemDrOffset > dArCNCDrillDepth[2]) dMaxDrillDepth = dArCNCDrillDepth[2] ;
		
		//Bohrung 21 mm: 
		if(cs[iEX[1]].vecZ().isCodirectionalTo(vx)){ // für AW-Außenecke
			dMaxDrillDepth = dElemDrOffset - dSDepth - U(2);
			elemDr1 = ElemDrill(nZn1 , pDr1 - vx *dElemDrOffset  , vx, dMaxDrillDepth, dDM1 , nToolingIndex);
			elemDr0 = ElemDrill(-b0IsOnInnerSide, pDr1  , -vx, dSDepth , dSDM1, nToolingIndex); //Anbohren 60 mm, 	durchl.	
			}
			else	// für AW-Innenecken
			{
			dMaxDrillDepth = _Element[iEX[1]].zone(0).dH() + +_Element[iEX[1]].zone(-1).dH() + _Element[iEX[1]].zone(-2).dH() - U(2) ;// wegen Weinmann 2 mm kürzer!			
// orig		elemDr1 = ElemDrill(-b0IsOnInnerSide, pDr1 , -vx, dMaxDrillDepth , dDM1 , nToolingIndex);// Bohrung 16mm
			elemDr1 = ElemDrill(-nZn2, pDr1 , -vx, dMaxDrillDepth , dDM1 , nToolingIndex);// Bohrung 16mm
			elemDr0 = ElemDrill(-nZn2, pDr1  , -vx, dSDepth , dSDM1, nToolingIndex); //Anbohren 60 mm, 	durchl.	
		}
		_Element[iEX[1]].addTool(elemDr1);
		_Element[iEX[1]].addTool(elemDr0);

	}// endif AW ohne GT und OHNE GH

//AW mit GT und Mit GH
	if (sGT == sArNY[1] && bIsIW == 0 &&  sGH == sArNY[1]) 
	{
		// assign the reference to the element with the threaded sleeve
		elWithThreadedSleeve=_Element[iEX[1]];		
		
		dr0 = Drill(pDr0,pDr0 + vx * dBeamD,dDM1/2);	//AL Bohrung 21 mm, 			aufstoß.

		dr1 = Drill(pDr0 + vx * dBeamD,pDr1- vx *2,dDM1/2);//AL Bohrung 21 mm (GH), durchl.
		dr1.excludeMachineForCNC(_kAnyMachine);

	//	el1Thick - _Element[iEX[1]].zone(0).dH() + 12
	//original	double  dElemDrOffset = abs(vx.dotProduct(pDr1-p0));
		double  dElemDrOffset =_Element[iEX[1]].zone(0).dH() +_Element[iEX[1]].zone(-1).dH() + _Element[iEX[1]].zone(-2).dH();// + GKB-Dicke
		double dMaxDrillDepth = dElemDrOffset;
		// restrict max depth of drill to length of tool[2]
		if (dElemDrOffset > dArCNCDrillDepth[2]) dMaxDrillDepth = dArCNCDrillDepth[2] ;
		
		if(cs[iEX[1]].vecZ().isCodirectionalTo(vx)){ // für AW-Außenecke			
			elemDr0 = ElemDrill(nZn1, pDr1 - vx *dElemDrOffset  , vx, dMaxDrillDepth-2 , dDM1, nToolingIndex);//b0IsOnInnerSide 24.11.2005
			}
			else	// für AW-Innenecken
			{
			double dZoneThicknessi = _Element[iEX[1]].zone(-1).dH() + _Element[iEX[1]].zone(-2).dH();// + GKB-Dicke
			dMaxDrillDepth = _Element[iEX[1]].zone(0).dH() + dZoneThicknessi - U(2) ;// wegen Weinmann 2 mm kürzer!			
// orig			elemDr0 = ElemDrill(-b0IsOnInnerSide, pDr1  + vx *dZoneThicknessi, -vx, dMaxDrillDepth , dDM1 , nToolingIndex);// Bohrung 16mm
			elemDr0 = ElemDrill(-nZn, pDr1  + vx *dZoneThicknessi, -vx, dMaxDrillDepth , dDM1 , nToolingIndex);// Bohrung 16mm
			elemDr1 = ElemDrill(-nZn, pDr1 + vx *dZoneThicknessi, -vx, dSDepth + dZoneThicknessi  , dSDM1, nToolingIndex); //Anbohren 60 mm, 	durchl.		
			_Element[iEX[1]].addTool(elemDr1);
		}
		_Element[iEX[1]].addTool(elemDr0);
		PLine plDebug = _Element[iEX[1]].plOutlineWall();
		plDebug.transformBy(_ZW*U(111));
		plDebug.vis(1);
	}


	if (sGT == sArNY[0] && bIsIW == 1) {//IW ohne GT    
		dr0 = Drill(pDr0,pDr1-vx*dElemD[1],dAnbohrDM/2);	//AL anbohren 6 mm, aufstoß.
		dr1 = Drill(pDr1,pDr1-vx*dElemD[1],dDM0/2);		//AL Bohrung 16 mm, durchl.
		dr2 = Drill(pDr1,pDr1-vx * dSDepth ,dSDM1/2);			//Anbohren 60 mm, durchl.	
		dr0.cuttingBody().vis(4);
		

		dr1.excludeMachineForCNC(_kAnyMachine);
		dr2.excludeMachineForCNC(_kAnyMachine);

		double  dElemDrOffset = abs(vx.dotProduct(pDr1-p0));
		double dMaxDrillDepth = dElemD[1];//TH 1.3 dElemDrOffset;

		if (dElemDrOffset > dArCNCDrillDepth[1]){ 		// restrict max depth of drill to length of tool[1] = 16mm
/*20.10			if (sGH == sArNY[0]) {  //wenn AW ohne GT und ohne GH
				dMaxDrillDepth = dElemDrOffset / 2;
				// Test  Test dMaxDrillDepth = dElemDrOffset - dSDepth - U(2);
				//elemDr1 = ElemDrill(-b0IsOnInnerSide, pDr1 - vx * dElemDrOffset  ,- vx, dMaxDrillDepth , dDM0 , nToolingIndex);
				elemDr1 = ElemDrill(-b0IsOnInnerSide, pDr1,- vx, dMaxDrillDepth , dDM0 , nToolingIndex);
				}
				else  // sonst - IW ohne GT
20.10*/			{
				dMaxDrillDepth = dArCNCDrillDepth[1] / 2;		//Diam = 16mm
				elemDr1 = ElemDrill(-b0IsOnInnerSide, pDr1 - vx * dElemDrOffset  , - vx, dMaxDrillDepth , dDM0 , nToolingIndex);
			}
			_Element[iEX[1]].addTool(elemDr1);
		}
		else
		dMaxDrillDepth = dMaxDrillDepth -2; // wegen Weinmann 2 mm kürzer bei z.B. IW-Stärke 100 mm
		// Bohrung 16mm
//orig		elemDr1 = ElemDrill(b0IsOnInnerSide, pDr1 - vx * dElemDrOffset, vx, dMaxDrillDepth , dDM0 , nToolingIndex);
		elemDr1 = ElemDrill(-b0IsOnInnerSide, pDr1 , -vx, dMaxDrillDepth , dDM0 , nToolingIndex);
		_Element[iEX[1]].addTool(elemDr1);
		// Sacklochbohrung 60mm
		elemDr2 = ElemDrill(-b0IsOnInnerSide, pDr1  , -vx, dSDepth , dSDM1 , nToolingIndex);
		_Element[iEX[1]].addTool(elemDr2);
	}


	if (sGT==sArNY[1] && bIsIW == 1) {//IW mit GT
		dr0 = Drill(pDr0,pDr0 + vx * dBeamD,dDM0/2);			//AL Bohrung 16 mm, aufstoß.
		dr1 = Drill(pDr1 - vx * dAnbohrT0,pDr1,dAnbohrDM/2);	//AL anbohren 6 mm, durchl.

		dr1.excludeMachineForCNC(_kAnyMachine);

		double  dElemDrOffset = abs(vx.dotProduct(pDr1-p0));
		elemDr0 = ElemDrill(b0IsOnInnerSide, pDr1 - vx *dElemDrOffset  , vx, dElemDrOffset  , dAnbohrDM, nToolingIndex);
		_Element[iEX[1]].addTool(elemDr0);
	}
	
	if (bIsIW == 0 && sGT == sArNY[1] && sGH == sArNY[0]) {//AW mit GT und OHNE GH
		dr0 = Drill(pDr0,pDr0 + vx * dBeamD,dDM0/2);			//AL Bohrung 16 mm, aufstoß.
		dr1 = Drill(pDr1 - vx * dAnbohrT0,pDr1,dAnbohrDM/2);	//AL anbohren 6 mm, durchl.

		dr1.excludeMachineForCNC(_kAnyMachine);

		double  dElemDrOffset = abs(vx.dotProduct(pDr1-p0));
		elemDr0 = ElemDrill(-nZn, pDr1 - vx *dElemDrOffset  , vx, dElemDrOffset  , dAnbohrDM, nToolingIndex);
		_Element[iEX[1]].addTool(elemDr0);
	}


	dr0.addMeToGenBeamsIntersect(_Beam);
	dr1.addMeToGenBeamsIntersect(_Beam);	//bmAll1	
	
	dr2 = Drill(pDr1,pDr1-vx * dSDepth ,dSDM1/2);			//Anbohren 60 mm durchl.
	dr2.excludeMachineForCNC(_kAnyMachine);
	if (bIsIW !=1 && sGT == sArNY[0] || (bIsIW !=0 && sGT == sArNY[0])) 
		dr2.addMeToGenBeamsIntersect(_Beam);//bmAll			


	for ( int j = 0; j < bm1.length(); j++) {				
		if (bIsIW==0 || sGT == sArNY[0]) {	// Aussenwand ohne GT
			if (sGT == sArNY[0]) {//keine GT
				//no nail areas on drills
				ElemNoNail elemNoNail1;
				PLine plNoNail1(vx);
				plNoNail1.addVertex(pDr1 + 0.5 * (vx.crossProduct(_ZW) * nOnIcon *dSDM1 + _ZW *  dSDM1)); 
				plNoNail1.addVertex(pDr1 + 0.5 * (vx.crossProduct(_ZW) * nOnIcon *dSDM1 - _ZW *  dSDM1)); 
				plNoNail1.addVertex(pDr1 - 0.5 * (vx.crossProduct(_ZW) * nOnIcon *dSDM1 + _ZW *  dSDM1)); 
				plNoNail1.addVertex(pDr1 - 0.5 * (vx.crossProduct(_ZW) * nOnIcon *dSDM1 - _ZW *  dSDM1)); 
				plNoNail1.close();
				elemNoNail1 = ElemNoNail(nZoneElem1,plNoNail1);// * nZone
				if  (j == 0)
					 _Element[iEX[1]].addTool(elemNoNail1); // do only once
			}	//end if sGT	
		} // END Aussenwand ohne GT
	} // end j


	//add mounting hole to all sheets
	pBc0=pDr0-vx*(dOffsetGL + 0.5 * dBGL);
	int bIsInsideOp = FALSE;// flag if pBc is inside opening
	if (sGT == sArNY[1] && dHGL > 0){ 
		if (sSide == T("Iconside")) nOnIcon = 1;
		Vector3d vy = vx.crossProduct(_ZW) * nOnIcon;
		if (_Element[iEX[1]].code() != "A" && _Element[iEX[1]].code() != "B" && _Element[iEX[1]].code() != "C" && _Element[iEX[1]].code() != "F" ){
			vy = vx.crossProduct(_ZW) * -nOnIcon;
		}
//orig	Vector3d vy = vx.crossProduct(_ZW) * -nOnIcon ;
		vy.normalize();	vy.vis(pBc0,2);

		double dAbstand0 =  vy.dotProduct(p0 - pBc0);
		double dAbstand1 =  vy.dotProduct(p1 - pBc0);
		Point3d pBc;
		pBc = pBc0 + vy * dAbstand0;
		if (nOnIcon == -1) pBc = pBc0 + vy * dAbstand1;
	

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

		// add inner milling if desired
		if ( bIsInsideOp == FALSE){     
			lstPoints.setLength(0);
			lstPoints.append(pBc);
			TslInst tsl;
			// set keep link to satellite
			if (_Map.hasEntity("Drill" + i)) {
				Entity ent;
				ent = _Map.getEntity("Drill"+i);
				tsl = (TslInst)ent;
				// write properties to map to link master/slave relation
				Map mapGT;
				mapGT.setString("sSide", sSide);
				mapGT.setString("sOShoot", strOShoot);
				mapGT.setString("sTurn", strTurn);				
				mapGT.setString("sVacuum", strVacuum);	
				mapGT.setString("sRabbet", strRabbit);		
				mapGT.setString("sCompleteMill", strCompleteMill);					
				mapGT.setDouble("dHeight", dHGL);
				mapGT.setDouble("dWidth", dBGL);	
				mapGT.setDouble("dMillingDepth", dMillingDepth);
				mapGT.setDouble("dMillingWidth", dMillingWidth);					
				mapGT.setInt("nZone", nZn);								
				tsl.setMap(mapGT);
				tsl.setPtOrg(pBc);

			}
			// write link			
			else{
				tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstGenBeams, lstEnts,lstPoints,
							lstPropInt, lstPropDouble,lstPropString );
				_Map.setEntity("Drill"+i,tsl);
			}
		}//end bIsInsideOp 
	}// END sGT == sArNY[1]
	
	
	//Gewindehülsen (GH) werden rot dargestellt - durchlaufende Wand
	if (sGH == sArNY[1] && bIsIW == 0 && sGT == sArNY[1]) {
		Display dpElGH1(1);
		dpElGH1.elemZone(_Element[iEX[1]],0,'I');
		dpElGH1.addViewDirection( cs[iEX[1]].vecZ());
		PLine plCircle;
		plCircle.createCircle(pDr1, vx, 30);
		dpElGH1.draw(PlaneProfile(plCircle),_kDrawFilled);
	}

	//Gewindehülsen (GH) werden rot dargestellt - aufstoßende Wand
	if (sGH == sArNY[1] && bIsIW == 0 && sGT == sArNY[0]) {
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
		//shAll1[j].addTool(dr2);
		Display dpSL(40);	
		dpSL.elemZone(_Element[iEX[1]],0,'C');
		dpSL.addViewDirection( cs[iEX[1]].vecY());
		if ( sGT == sArNY[0]) {
			dpSL.draw(dr2.cuttingBody());
		}
	}
	if ( i < iDrills) {
		pDr0=pDr0+dDrillAbstand *cs[iEX[0]].vecY();
		pDr1=pDr1+dDrillAbstand *cs[iEX[0]].vecY();
	}
}


// remove tsl's which arenot valid anymore
	for ( int i = 1; i <=_Map.length(); i++) {
		if (_Map.hasEntity("Drill" + i) && i > iDrills ){
			Entity ent;
			ent = _Map.getEntity("Drill"+i);
			ent.dbErase();
			_Map.removeAt("Drill" + i, FALSE);
		}
	}
// remove tsl's in case of no GT
	if (sGT == sArNY[0]){
		for ( int i = 1; i <=_Map.length(); i++) {
			if (_Map.hasEntity("Drill" + i)){
				Entity ent;
				ent = _Map.getEntity("Drill"+i);
				ent.dbErase();
			}
		}	
		_Map = Map();		
	}




// block visualization and description
	Point3d pBl=pDr0 - vx * dOffsetGL + cs[iEX[0]].vecZ() * nOnIcon * (0.7 * Vector3d (p0-p1).length() + dMoffset) ;
	Point3d pTxt=pDr1-vx * 2 * dSDepth- cs[iEX[0]].vecZ() * 0.5 * Vector3d (p0-p1).length();
	pBl.vis(1);
	//define grip if not exist
	if (_PtG.length() <= 0) _PtG.append(pBl);

	Block blSymbol ("APfeil");
	int iFlipText=1;
	if (sGT==sArNY[0] ) {  //  (bIsIW == 1 || && bIsInteriorCorner == 1)____________________________________
		vx=-vx;
		pBl = pDr1;
		iFlipText=-1;
	}
	pBl.vis(99);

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
if (s5T == sArNY[1]) sIs5T = "" + T("5tiefer") + "";
if (bIsIW == 1 && sGT == sArNY[0]) {	//Innenwand ohne Grifftasche____________________________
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

else if (bIsIW == 1 && sGT == sArNY[1]) { 	//Innenwand mit Grifftasche_____________________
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
	//Text am Pfeil - aufstoßende Wand
	dpElement0.draw(iDrills + "x" + sIs5T + T("") + sExtraTxt,_PtG[0],
	cs[iEX[0]].vecY()* b0IsLeftConnection,
	-cs[iEX[0]].vecX()* b0IsLeftConnection*iFlipText,
	-b0IsLeftConnection,1);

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

else if (bIsIW == 0 && sGT == sArNY[0] && sGH == sArNY[1]) {	//AW ohne GT aber mit GH______________________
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
	// assign the reference to the element with the threaded sleeve
	elWithThreadedSleeve=_Element[iEX[0]];



	dpPlan0.draw(T("GH") + sExtraTxt,pBl   - vx.crossProduct(_ZW) * U(100) * b0IsLeftConnection,_XW,_YW,1,0);//pDr0
	//Draufsicht AW
	dpPlan.draw( iDrills + "x" + sIs5T + sExtraTxt,pBl - vx * U(200)  - vx.crossProduct(_ZW) * U(100) * b0IsLeftConnection,
	vx, -vx.crossProduct(_ZW),
	-b0IsLeftConnection, 0);
}
else if (bIsIW == 0 && sGT == sArNY[0] && sGH == sArNY[0]) {	//AW ohne GT und ohne GH______________________
	if(cs[iEX[1]].vecZ().isCodirectionalTo(vx)) {
	dpElement1.draw(iDrills + "x" + sIs5T + T(" Ydurchbohren geg.") + sExtraTxt,_PtG[0],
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

	dpElement0.draw(iDrills + "x" + sIs5T + T(" anbohren ") + sExtraTxt,_PtG[0],
	cs[iEX[0]].vecY()* b0IsLeftConnection,
	cs[iEX[0]].vecX()* b0IsLeftConnection*iFlipText,
	-b0IsLeftConnection,-5);

	//dpPlan0.draw(T("YYYYYYGH") + sExtraTxt,pBl   - vx.crossProduct(_ZW) * U(100) * b0IsLeftConnection,_XW,_YW,1,0);//pDr0
	//Draufsicht AW
	dpPlan.draw( iDrills + "x" + sIs5T + sExtraTxt,pBl - vx * U(200)  - vx.crossProduct(_ZW) * U(100) * b0IsLeftConnection,
	vx, -vx.crossProduct(_ZW),
	-b0IsLeftConnection, 0);
}

else if (bIsIW == 0 && sGT == sArNY[1] && sGH == sArNY[0]) {	//AW mit GT und ohne GH______________________
	if(cs[iEX[1]].vecZ().isCodirectionalTo(vx)) {
	dpElement1.draw(iDrills + "x" + sIs5T + T(" anbohren geg.") + sExtraTxt,_PtG[0],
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

	//dpElement0.draw(iDrills + "x" + sIs5T + T("") + sExtraTxt,_PtG[0],
	//cs[iEX[0]].vecY()* b0IsLeftConnection,
	//cs[iEX[0]].vecX()* b0IsLeftConnection*iFlipText,
	//-b0IsLeftConnection,-5);

	//dpPlan0.draw(T("YYYYYYGH") + sExtraTxt,pBl   - vx.crossProduct(_ZW) * U(100) * b0IsLeftConnection,_XW,_YW,1,0);//pDr0
	//Draufsicht AW
	dpPlan.draw( iDrills + "x" + sIs5T + sExtraTxt,pBl - vx * U(200)  - vx.crossProduct(_ZW) * U(100) * b0IsLeftConnection,
	vx, -vx.crossProduct(_ZW),
	-b0IsLeftConnection, 0);
}


else if (bIsIW == 0 && sGT == sArNY[1]) {		//Aussenwand mit Grifftasche_____________________
	dpElement1.draw(iDrills + "x" + sIs5T + T(" GH einbauen") + sExtraTxt,_PtG[0],
	cs[iEX[1]].vecY()* b0IsLeftConnection,
	-cs[iEX[1]].vecX()* b0IsLeftConnection*iFlipText,
	-b0IsLeftConnection,1.5);

	dpPlan1.draw( T("GH") + sExtraTxt,pDr1,	_XW,_YW,	-1,0);
	dpPlan.draw( iDrills + "x" + sIs5T + sExtraTxt,pBl - vx * U(200) - vx.crossProduct(_ZW) * U(20) * b0IsLeftConnection,
	b0IsLeftConnection * vx, b0IsLeftConnection * -vx.crossProduct(_ZW),
	-b0IsLeftConnection, 1);
	
	// assign the reference to the element with the threaded sleeve
	elWithThreadedSleeve=_Element[iEX[1]];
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


//element

	Vector3d vy = el.coordSys().vecY();
	Vector3d vz = el.coordSys().vecZ();
		
// elements average midpoint
	Point3d ptOL[] = el.plOutlineWall().vertexPoints(TRUE);
	Point3d ptMid;
	ptMid.setToAverage(ptOL);
	ptMid.vis(2);

// check if connection is on left side
	int bIsLeft;
	Vector3d vxToCorner = vx;
	if (vx.dotProduct(_Pt0 - ptMid) < 0)
		vxToCorner = -vxToCorner ;		
	if(vx.isCodirectionalTo(vxToCorner))
		bIsLeft = FALSE;
	else
		bIsLeft = TRUE;



	
// no GT but modify first sheeting as mounting sheet
	
	if (abs(nOuterZone) > 1){
		// collect sheets on mounting side, but not in zone 1/-1
		for (int z = 2 ; z <= abs(nOuterZone); z++){
			Sheet sh[0];
			double dHZone = el.zone(z*nOnIcon).dH();
			if (dHZone  > 0){
				sh = el.sheet(z*nOnIcon);
				//sort them from connection
				for (int s = 0; s < sh.length();s++){
					for (int t = 0; t < sh.length()-1;t++){
						double dDist0 = vxToCorner.dotProduct(_Pt0 - sh[t].ptCen());	
						double dDist1 = vxToCorner.dotProduct(_Pt0 - sh[t+1].ptCen())	;
						if (dDist0 > dDist1){
							Sheet shTmp = sh[t];
							sh[t] = sh[t+1];
							sh[t+1] = shTmp;	
						}			
					}//next t										
				}//next s
				
				if (sh.length() > 0){
					Sheet mySh = sh[0];
					_Sheet.append(mySh);
					//Store sheet in map to control material if TSL Properties change
					String sShZone = z;
					if (nOnIcon < 0)
						sShZone = "_" + z;
					_Map.setEntity("sh"+ sShZone, mySh);
					
					//draw warning if sheeting size is smaller than 400 = dMaxMB
					Display dpSh(1);
					if (mySh.solidWidth() <= dMaxMB && (sGT == sArNY[1])){
						PLine plCircle;
						plCircle.createCircle(mySh.ptCen(), vz, mySh.solidWidth()/2);
						//dpSh.draw(mySh.profShape(),_kDrawFilled);
						dpSh.draw(PlaneProfile(plCircle),_kDrawFilled);
						plCircle.createCircle(mySh.ptCen(), vy, mySh.solidWidth()/2);
						dpSh.draw(PlaneProfile(plCircle),_kDrawFilled);
						}
					
					ElemZone ez = el.zone(nOnIcon * z);

					if (sGT == sArNY[1])
					{
						mySh.setColor(60);
						mySh.setMaterial("Montage " + ez.material());

						//hatch mounting sheet
						Display dpHatch(60);		
						dpHatch.elemZone(_Element[iEX[0]],-2,'Z');				
						PlaneProfile pp;
						pp = mySh.profShape();		


					// hatch
						double dHatchDensity = U(200);
						Hatch hatch ("ANSI31",dHatchDensity/10);
						dpHatch.draw(pp,hatch);

					}
					
					else{
						mySh.setColor(ez.color());
						mySh.setMaterial(ez.material());	
					}
				}//end if sh>0					
			}// end if
		}
	}

// control colors and materials of opposite zones
	for (int z = 2 ; z < 6; z++){	
		String sShName = "sh" + z;
		ElemZone ez= el.zone(z);
		if (nOnIcon == 1){
			sShName = "sh_" + z;
		 	ez = el.zone(-z);	
		}

		if (_Map.hasEntity(sShName)){
			Entity ent;
			ent =  _Map.getEntity(sShName);
			Sheet mySh = (Sheet)ent;
			mySh.setColor(ez.color());
			mySh.setMaterial(ez.material());	
		}			
	}//next z

// create nonail area on el1 if gkb exists
	
	if (el.zone(-2).dH() > 0){
		PLine plNN(el.coordSys().vecZ());
		plNN.addVertex(p0);
		plNN.addVertex(p0 + el.coordSys().vecY() * dMaxDist);
		plNN.addVertex(p1 + el.coordSys().vecY() * dMaxDist);
		plNN.addVertex(p1);
		plNN.close();	
		
		if (_bOnDebug)
		{
			Display dpPl(1);
			dpPl.draw(PlaneProfile(plNN),_kDrawFilled);				
		}
		ElemNoNail elemNN(	-2,plNN);
		el.addTool(elemNN);
		
		//publish nonail area to map (needed for LUX-Nageln auf Platten)
		_Map.setPLine("plNN", plNN);
		_Map.setVector3d("vNN", el.coordSys().vecZ());		
	}

//data export time management
	if (elWithThreadedSleeve.bIsValid() && bHasThreadedSleeve) 
	{
		Map mapItem;
		mapItem.setInt("Quantity",iDrills);
		ElemItem item(0,"Threaded Sleeve",_Pt0,elWithThreadedSleeve.vecX(),mapItem );
		item.setShow(_kNo);
		elWithThreadedSleeve.addTool(item);
		exportWithElementDxa(elWithThreadedSleeve);
		
		// dxaout
		dxaout("Quantity", iDrills);
		dxaout("Group", elWithThreadedSleeve.elementGroup());
		dxaout("Name",  T("|Threaded Sleeve|"));	
		dxaout("Diameter",  dDM0);		
	}

















































#End
#BeginThumbnail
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
;T44,:#6-2L)?)\N]MGQNSME4XZ>]%%%(&?_9
`




#End
