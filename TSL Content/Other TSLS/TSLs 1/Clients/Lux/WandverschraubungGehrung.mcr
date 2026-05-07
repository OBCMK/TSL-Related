#Version 8
#BeginDescription
/// Version 2.7   06.11.2009   th@hsb-systems.de
///    - Datenexport Zeitvorgabe bei dwgOpen korrigiert


















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 7
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine Wandverschraubung an Gehrungen
/// </summary>

/// <remark Lang=de>
/// Vorraussetzung ist die Definition der Schlüsselwörter "*E" (z.B. AE) in dem Eigenschaftsfeld "Stabcode" der gewünschten Bauteile. Diese Eigenschaften können in der Detailbibliothek vordefiniert werden.
/// Innenwände werden nur einseitig verschraubt
/// </remark>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>
/// Version 2.7   06.11.2009   th@hsb-systems.de
///    - Datenexport Zeitvorgabe bei dwgOpen korrigiert
/// Version 2.6   04.12.2008   th@hsb-systems.de
///    - Datenexport Zeitvorgabe
/// Version 2.5    24.03.2006   th@hsb-systems.de
///    - Vermassung des Gehrungsmasses abhängig von Zonenstärke
/// Version 2.4    03.09.2004   th@hsb-systems.de
///    - Sperrfläche nur auf Inthermoseite
/// Version 2.3    03.09.2004   th@hsb-systems.de
///    - Größe der Sperrfläche an Gehrung abhängig vom Gehrungswinkel
/// Version 2.2    01.09.2004   th@hsb-systems.de
///    - Sperrfläche an Gehrung ergänzt, Breite optional über Eigenschaft zu steuern
/// Version 2.1    20.08.2004   th@hsb-systems.de
///    - neue Option 'Gehrung schneiden'  Ja/<Nein>
///    - Visualisierung des Gehrungsschnittes in der Planansicht
/// History
/// Version 2.0    12.08.2004   th@hsb-systems.de
///    Visualisierung bei nicht berechneten Wänden
/// Version 1.9 vom 02.04.2004
///    CNC Gehrungsschnitt als Option, Vorgabe = Nein
/// Version 1.8 vom 19.03.2004
///    Teile aus "altem Stand" eingepflegt
/// Version 1.7 vom 01.09.2003
/// 
/// 
/// 
/// Auswahl: Wand 1 wählen <ENTER>, Wand 2 wählen <ENTER>
/// 
/// Eigenschaften:
/// Durchmesser Bohrung: <13mm>
/// Durchmesser Sackloch: <60mm>
/// Sackloch 1 Tiefe : <40mm>
/// Sackloch 2 Tiefe : <40mm>
/// Tiefe 1 anbohren: <40>
/// Tiefe 2 anbohren: <40>
/// 
/// Abstand unten: <300mm>
/// Abstand oben: <300mm>
/// Abstand von Mitte: <30mm>
/// 
/// Durchmesser Bohrung: <14mm>
/// Durchmesser Sackloch: <60mm>
/// Griffloch Höhe: <100mm>
/// Griffloch Breite: <200mm>
/// Griffloch Abstand: <0mm>
/// Anzahl Bohrungen: <4>
/// 
/// 
/// Version: 1.3
/// Datum: 11.04.03
/// Autor: Thorsten Huck


U(1,"mm");
//assign array for valid beams
double dTxtH = U(80);
String arCodes[]={"AE","BE","CE", "IE","JE","KE","LE","IE90","JE90","KE90","LE90"};//codes for valid beams
String arCodesIW[]={"IE","JE","KE","LE","IE90","JE90","KE90","LE90"};//code for interior walls
String arCodesH[]={"O","U", "OS"};// code for upper and lower beams
String sElType[]={"A","B","C","I","J","K","L"};
//offsets for sectional display
int nSectOffset0[] = {U(664),U(664),U(684),U(712),U(712),U(712),U(712)};
int nSectOffset1[] = {U(760),U(760),U(740),U(712),U(712),U(712),U(712)};
PropDouble dDM0 ( 0, U(13), "Bohrung Durchmesser");
PropDouble dSDM0 ( 1, U(60), "Sackloch Durchmesser");
PropDouble dST0 ( 2, U(40), "Sackloch 1 Tiefe");
PropDouble dST1 ( 3, U(40), "Sackloch 2 Tiefe");
PropDouble dAnbohrT0 ( 4, U(40), "Tiefe 1 anbohren");
PropDouble dAnbohrT1 ( 5, U(40), "Tiefe 2 anbohren");
double dSDepth = U(25);
PropDouble dAbstandM ( 8, U(0), "Abstand aus Mitte");
PropDouble dNNExtensionProp(11,U(20), T("NoNail Extension"));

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

String sYN[] = { T("No"), T("Yes")};
PropString sWithMitreCut(5, sYN, T("cut mitre"),0);
PropString sWithMitreCutCNC(7, sYN, T("cut mitre with CNC"),0);

// side determined by orientation
//String arSLeftRight[]= {T("Left"),T("Right")};
//int arNLeftRight[]={_kLeft, _kRight};
//PropString strLeftRight(7,arSLeftRight,T("Seite"),1);
//int nSideRight = arNLeftRight[arSLeftRight.find(strLeftRight,1)];


// Define which zone needs to be sawed.
int arZones[] = {1,2,3,4,5};//,6,7,8,9,10};

PropInt nZone(1,arZones,T("Zone"),0);
PropInt nToolingIndex(2,0,T("Tooling index"));
// Convert zones from -5 - 5 to 0 - 10. 
int nZn = nZone;
if (nZone>5)nZn = -nZone+5;

// select 2 elements
if (_bOnInsert){
   _Element.append(getElement("erste Wand wählen oder <ENTER> um zu beenden"));
   _Element.append(getElement("zweite Wand wählen"));
   return;
}

// do nothing if only one element available ---------------------------
if (_Element.length()<2) return; // 0 and 1 are valid indices

//Koordinatensysteme der elemente
CoordSys cs[0]; // all are refered to the element[0] its orientation
Point3d ptO[0]; // keep list of all origin points

cs.append(_Element[0].coordSys());
ptO.append(cs[0].ptOrg()); 

Vector3d vecZ0 = cs[0].vecZ(); // outher normal of element[0]
// find the zoneindex of element[1] that is on the same side as zone 1 of element[0]    
int nZoneInd1 = _Element[1].zoneIndex(1,vecZ0); 
cs.append(_Element[1].zone(nZoneInd1).coordSys());
ptO.append(cs[1].ptOrg()); 


// get outline in planview of wall 0 and 1
PLine pl0 = _Element[0].plOutlineWall();
PLine pl1 = _Element[1].plOutlineWall();

// collect points of polyline 0
Point3d pntsPl0[] = pl0.vertexPoints(TRUE);
Point3d pntsPl1[] = pl1.vertexPoints(TRUE);

// collect the points of pl0 which are on pl1
Point3d pntsCommon[0];
for (int i=0; i<pntsPl0.length(); i++) {
	if (pl1.isOn(pntsPl0[i])) pntsCommon.append(pntsPl0[i]);
}

// only continue if 2 common points are found -------------------------
if (pntsCommon.length()!=2) return; // 0 and 1 are valid indices

// keep pntsCommon[0] as pntCommon, also define lnCommon
Point3d pntCommon = pntsCommon[0]; 
Line lnCommon(pntsCommon[0],(pntsCommon[1]-pntsCommon[0]));
	// pntCommon.vis(5);

// calculate the average point for each polylines
Point3d ptCenPl0(0,0,0);
for (int i=0; i<pntsPl0.length(); i++) { ptCenPl0 += pntsPl0[i]; }
ptCenPl0 /=pntsPl0.length();
Point3d ptCenPl1(0,0,0);
for (int i=0; i<pntsPl1.length(); i++) { ptCenPl1 += pntsPl1[i]; }
ptCenPl1 /=pntsPl1.length();
	ptCenPl0.vis(5);
	ptCenPl1.vis(5);

// calculate X vectors of elements pointing towards the connection
Vector3d var0[0];
var0.append(cs[0].vecX());
if (var0[0].dotProduct(pntCommon-ptCenPl0)<0) var0[0] = -var0[0];
var0.append(cs[1].vecX());
if (var0[1].dotProduct(pntCommon-ptCenPl1)<0) var0[1] = -var0[1];
	// var0[0].vis(ptCenPl0,5);
	// var0[1].vis(ptCenPl1,5);

// only continue if the 2 elements are not parallel -------------------------
if (var0[0].isParallelTo(var0[1])) return; // now the sum will not be 0;

// vector pointing outward of intersection
Vector3d vz=var0[0]+var0[1]; 
vz.normalize();
	// vz.vis(pntCommon,5);

// find out the pntCommonInner and pntCommonOuther
Point3d pntCommonInner = pntsCommon[0];
Point3d pntCommonOuther = pntsCommon[1];
if (vz.dotProduct(pntCommonOuther-pntCommonInner)<0) { // wrong assumption
  pntCommonInner = pntsCommon[1];
  pntCommonOuther = pntsCommon[0];
}
	pntCommonInner.vis(5);
	pntCommonOuther.vis(5);
_Pt0=pntCommonOuther;

// build the coordSys with the vz vectors
CoordSys csOutside[0];
int nZInd0 = _Element[0].zoneIndex(1,vz); 
csOutside.append(_Element[0].zone(nZInd0).coordSys());
int nZInd1 = _Element[1].zoneIndex(1,vz); 
csOutside.append(_Element[1].zone(nZInd1).coordSys());

// find the intersection point of outside surface0 with a lnCommon
Plane pl0SurfaceZ0( csOutside[0].ptOrg(),csOutside[0].vecZ());
Plane pl1SurfaceZ0( csOutside[1].ptOrg(),csOutside[1].vecZ());
Point3d p0Outside=lnCommon.intersect(pl0SurfaceZ0,0);
p0Outside.vis(3);
	vz.vis(p0Outside,3);
	var0[0].vis(p0Outside,0);
	var0[1].vis(p0Outside,1);

// check if connection is left on element 0
int b0IsLeftConnection=-1;
if (_Element0.coordSys().vecX().isCodirectionalTo(var0[0]))   b0IsLeftConnection=1;

// find out if the coordinate systems are on the inner or outer side of the intersection
int b0IsOnInnerSide = 1;//TRUE; 
if (vecZ0.dotProduct(var0[1])>0) b0IsOnInnerSide =-1;// FALSE;

//find element index_____________________________________________________________
int iElIndex[0];
for (int j=0;j <= 1;j++)
	for (int i=0;i<sElType.length();i++)//find type of element0
   		if(sElType[i]==_Element[j].code()) iElIndex.append(i);


Display dpY(0),dpZ0(0),dpZ1(0);



// store all beams and sheets
Beam bmAll0[]=_Element[0].beam();	
Beam bmAll1[]=_Element[1].beam();
Sheet shAll0[] =_Element[0].sheet();
Sheet shAll1[] =_Element[1].sheet();
Sheet sh1All0[] =_Element[0].sheet(1);
Sheet sh1All1[] =_Element[1].sheet(1);
Sheet sh6All0[] =_Element[0].sheet(-1);
Sheet sh6All1[] =_Element[1].sheet(-1);

_Beam.append(bmAll0);
_Beam.append(bmAll1);
_Sheet.append(shAll0);
_Sheet.append(shAll1);



// evaluate all valid beams
Beam bmV0[0];
Beam bmH0[0];
Beam bmV1[0];
Beam bmH1[0];
Line lnAxis0;
Line lnAxis1;
int iVIndex0[0], iHIndex0[0];
int iVIndex1[0], iHIndex1[0];
int iVfound=0;
int bIsIW = 0; //FALSE

for (int i = 0; i<bmAll0.length();i++) {
	String strTokenM = bmAll0[i].name("beamcode").token(0);
	if (arCodes.find(strTokenM)>=0) {// found
		if (arCodesIW.find(strTokenM)>=0) bIsIW=1;// found, it is IW
		iVfound=1;
		bmV0.append(bmAll0[i]);
		iVIndex0.append(0);
		lnAxis0 = Line (bmAll0[i].ptCen()+cs[0].vecZ()*dAbstandM,var0[0]);//set lines in axis of element 0
	}		
	else if (arCodesH.find(strTokenM)>=0) {// found
		bmH0.append(bmAll0[i]);
		iHIndex0.append(0);
	}
}

if (iVfound==0) {
	//reportWarning("\nEs wurden keine gültigen Bauteile (Stabcode = *E) gefunden.\nDie Bearbeitung wird automatisch wieder entfernt.");
	//eraseEntity();
	dpY.color(242);
	dpY.textHeight(U(15));
	dpY.draw(scriptName(), _Pt0, vz.crossProduct(_ZW), vz,0,-2);
	dpY.draw(_Element[0].number() + " & " + _Element[1].number(), _Pt0, vz.crossProduct(_ZW), vz,0,-6);
	return;
}

iVfound=0;
for (int i = 0; i<bmAll1.length();i++) {
	String strTokenM = bmAll1[i].name("beamcode").token(0);
	if (arCodes.find(strTokenM)>=0) {// found
		if (arCodesIW.find(strTokenM)>=0) bIsIW=1;// found, it is IW
		iVfound=1;
		bmV1.append(bmAll1[i]);
		iVIndex1.append(1);
		lnAxis1 = Line (bmAll1[i].ptCen()+cs[1].vecZ()*dAbstandM,var0[1]); //set lines in axis of element1
	}	
	else if (arCodesH.find(strTokenM)>=0) {// found
		bmH1.append(bmAll1[i]);
		iHIndex1.append(1);
	}
}
if (iVfound==0) {
	dpY.color(242);
	dpY.textHeight(U(15));
	dpY.draw(scriptName(), _Pt0, vz.crossProduct(_ZW), vz,0,-2);
	dpY.draw(_Element[0].number() + " & " + _Element[1].number(), _Pt0, vz.crossProduct(_ZW), vz,0,-6);
	return;
}

//Define cuts for beams and sheets
Cut ct0(pntCommonOuther,vz.crossProduct(_ZW) * b0IsLeftConnection * b0IsOnInnerSide);
if ( sWithMitreCut == sYN[1]) {
	for (int i = 0; i<bmV0.length();i++) bmV0[i].addTool(ct0,0);
	for (int i = 0; i<bmH0.length();i++) bmH0[i].addTool(ct0,0);
	if (bIsIW == 1) 
		for (int i = 0; i<shAll0.length();i++) shAll0[i].addTool(ct0,0);
}

Cut ct1(pntCommonOuther,-vz.crossProduct(_ZW) * b0IsLeftConnection * b0IsOnInnerSide);
if ( sWithMitreCut == sYN[1]) {
	for (int i = 0; i<bmV1.length();i++) bmV1[i].addTool(ct1,0);
	for (int i = 0; i<bmH1.length();i++) bmH1[i].addTool(ct1,0);
	if (bIsIW == 1) 
		for (int i = 0; i<shAll1.length();i++) shAll1[i].addTool(ct1,0);
}
Cut ct0Inner(pntCommonInner,_Element[0].vecX() * b0IsLeftConnection);
Cut ct1Inner(pntCommonInner,_Element[1].vecX() * -b0IsLeftConnection);

if (b0IsOnInnerSide == 1 && bIsIW != 1 &&  sWithMitreCutCNC == sYN[1]){
	for (int i = 0; i<sh1All0.length();i++) sh1All0[i].addTool(ct0Inner,0);
	for (int i = 0; i<sh6All0.length();i++) sh6All0[i].addTool(ct0,0);
	for (int i = 0; i<sh1All1.length();i++) sh1All1[i].addTool(ct1Inner,0);
	for (int i = 0; i<sh6All1.length();i++) sh6All1[i].addTool(ct1,0);
}
else if (b0IsOnInnerSide != 1 && bIsIW != 1 &&  sWithMitreCut == sYN[1]){
	for (int i = 0; i<sh6All0.length();i++) sh6All0[i].addTool(ct0Inner,0);
	for (int i = 0; i<sh1All0.length();i++) sh1All0[i].addTool(ct0,0);
	for (int i = 0; i<sh6All1.length();i++) sh6All1[i].addTool(ct1Inner,0);
	for (int i = 0; i<sh1All1.length();i++) sh1All1[i].addTool(ct1,0);
}
// evaluate the shortest beam on intersection
double dShortest=U(20000);
for (int i = 0; i<bmV0.length();i++) {
	if (bmV0[i].solidLength()<dShortest) dShortest=bmV0[i].solidLength();
}
for (int i = 0; i<bmV1.length();i++) {
	if (bmV1[i].solidLength()<dShortest) dShortest=bmV1[i].solidLength();
}

//Define Drills, max distance of drills
int iAutoDrill;
double dAutoAbstandU,dAutoAbstandO;
if (bIsIW==1) {
	iAutoDrill = 5;
	dAutoAbstandU = U(200);
	dAutoAbstandO = U(215);
}
else{
	iAutoDrill = 4;
	dAutoAbstandU = U(300);
	dAutoAbstandO = U(356);
}
PropInt iDrills ( 0, iAutoDrill, "Anzahl Bohrungen");
PropDouble dAbstandU ( 6, dAutoAbstandU, "Abstand unten");
PropDouble dAbstandO ( 7, dAutoAbstandO, "Abstand oben");
PropDouble dAbstandU1 ( 9, U(700), "Abstand 2 unten");
PropDouble dAbstandO1( 10, U(565), "Abstand 2 oben");
// calculate drill distance 
double dDrillAbstand;
if (iDrills > 1 ) dDrillAbstand = (dShortest + bmH0[0].dD(cs[0].vecY())*2- dAbstandU -
				dAbstandO) / (iDrills-1);
else dDrillAbstand=0;


Point3d pDr0,pDr01,pDr1,pDr11;
double dBohrT0,dBohrT1;
Plane pnOut0 (pntCommonOuther,cs[0].vecZ());
Plane pnOut1 (pntCommonOuther,cs[1].vecZ());
pDr0=lnAxis0.intersect(pnOut1,0);
pDr1=lnAxis1.intersect(pnOut0,0);
Plane pnCut (pntCommonOuther,vz.crossProduct(_ZW));
pDr01=lnAxis0.intersect(pnCut,0);
pDr11=lnAxis1.intersect(pnCut,0);
dBohrT0=Vector3d(pDr0-pDr01).length()+dAnbohrT0;
dBohrT1=Vector3d(pDr1-pDr11).length()+dAnbohrT1;

//bring points to level of first drill
pDr0=pDr0-Vector3d (pDr0-pntCommonOuther).dotProduct(cs[0].vecY())*cs[0].vecY() +
	cs[0].vecY()*dAbstandU;
pDr1=pDr1-Vector3d (pDr1-pntCommonOuther).dotProduct(cs[1].vecY())*cs[1].vecY()+
	cs[0].vecY()*dAbstandU1;

pDr1.vis(0);
pDr1.vis(1);

for ( int i = 1; i <= iDrills; i++) {
	//Drill element0 beams
	Drill dr0 ( pDr0, pDr0- var0[0]*dBohrT0, dDM0/2);
	dr0.excludeMachineForCNC(_kAnyMachine);
	Drill drS0 ( pDr0+ var0[0] * dST0, pDr0- var0[0] * dST0, dSDM0/2);
	drS0.excludeMachineForCNC(_kAnyMachine);
	for ( int j = 0; j < bmV0.length(); j++) {
		bmV0[j].addTool(dr0);
	}
	for ( int j = 0; j < bmV1.length(); j++) {
		bmV1[j].addTool(dr0);
		bmV1[j].addTool(drS0);
	}
	for ( int j = 0; j < shAll1.length(); j++) {
		shAll1[j].addTool(dr0);
		shAll1[j].addTool(drS0);
	}
	if ( i < iDrills) {
		if (bIsIW==0) { // drill second element only if not interior wall
			//Drill element1 beams
			Drill dr1 ( pDr1, pDr1- var0[1]*dBohrT1, dDM0/2);
			dr1.excludeMachineForCNC(_kAnyMachine);
			Drill drS1 ( pDr1+ var0[1] * dST1, pDr1- var0[1] * dST1, dSDM0/2);
			drS1.excludeMachineForCNC(_kAnyMachine);
			for ( int j = 0; j < bmV1.length(); j++) {
				bmV1[j].addTool(dr1);
			}
			for ( int j = 0; j < bmV0.length(); j++) {
				bmV0[j].addTool(dr1);
				bmV0[j].addTool(drS1);
			}
			for ( int j = 0; j < shAll0.length(); j++) {
				shAll0[j].addTool(dr1);
				shAll0[j].addTool(drS1);
			}
			// shift point to next level 
			if ( i < iDrills-1) pDr1=pDr1+dDrillAbstand *cs[0].vecY();	
		}
		pDr0=pDr0+dDrillAbstand *cs[0].vecY();
	}
}

if (bIsIW != 1 && sWithMitreCutCNC == sYN[1]) {
	//evaluate height on zone 1-5
	Line lnZn(pntCommonOuther, _ZW);
	Point3d pShAtMitre[0];
	double dValidRange = Vector3d(pntCommonOuther - pntCommonInner).length();
	int lll= shAll0.length();

	for (int i = 0; i < shAll0.length(); i++) {
		Point3d pAllShVertices[0];
		Body bdSh;
		bdSh = shAll0[i].realBody();
		pAllShVertices = bdSh.allVertices();
		for (int j = 0; j < pAllShVertices.length(); j++) {
			Point3d pAtLine = lnZn.closestPointTo(pAllShVertices[j]);
			if (Vector3d(pAtLine - pAllShVertices[j]).length() < dValidRange)
				pShAtMitre.append(pAllShVertices[j]);
		}
	}

	pShAtMitre=lnZn.orderPoints(pShAtMitre);
	double dMaxShHeight = pShAtMitre[pShAtMitre.length()-1].Z()- pntCommonOuther.Z();
	
	double dSawDepth;
	if (b0IsOnInnerSide == 1) _Element[0].zone(-1).dH();
	else dSawDepth = _Element[0].zone(1).dH();

	//Element saw
	Vector3d vSaw = pntCommonOuther - pntCommonInner;
	vSaw.normalize();

	//SAW Element 0 outer
	PLine plElemSawOut0(_Element[0].coordSys().vecZ());
	plElemSawOut0.addVertex(pntCommonOuther);
	plElemSawOut0.addVertex(pntCommonOuther + _ZW * dMaxShHeight);
	ElemSaw elemSawOut0(nZn * -b0IsOnInnerSide, plElemSawOut0,  dSawDepth, nToolingIndex, b0IsLeftConnection * b0IsOnInnerSide, nTurn, nOShoot);
	elemSawOut0.setAngle(vSaw);
	_Element[0].addTool(elemSawOut0);

	//SAW Element 1 outer	
	PLine plElemSawOut1(_Element[1].coordSys().vecZ());
	plElemSawOut1.addVertex(pntCommonOuther);
	plElemSawOut1.addVertex(pntCommonOuther + _ZW * dMaxShHeight);
	ElemSaw elemSawOut1(nZn * -b0IsOnInnerSide, plElemSawOut1,  dSawDepth, nToolingIndex, b0IsLeftConnection * b0IsOnInnerSide, nTurn, nOShoot);
	elemSawOut1.setAngle(vSaw);
	_Element[1].addTool(elemSawOut1);

	if (b0IsOnInnerSide == -1) _Element[0].zone(-1).dH();
	else dSawDepth = _Element[0].zone(1).dH();

	//SAW Element 0 inner
	PLine plElemSawIn0(-_Element[0].coordSys().vecZ());
	plElemSawIn0.addVertex(pntCommonInner);
	plElemSawIn0.addVertex(pntCommonInner + _ZW * dMaxShHeight);
	ElemSaw elemSawIn0(nZn * b0IsOnInnerSide, plElemSawIn0,  dSawDepth, nToolingIndex, b0IsLeftConnection * b0IsOnInnerSide, nTurn, nOShoot);
	_Element[0].addTool(elemSawIn0);

	//SAW Element 1 inner	
	PLine plElemSawIn1(-_Element[1].coordSys().vecZ());
	plElemSawIn1.addVertex(pntCommonInner);
	plElemSawIn1.addVertex(pntCommonInner + _ZW * dMaxShHeight);
	ElemSaw elemSawIn1(nZn * b0IsOnInnerSide, plElemSawIn1,  dSawDepth, nToolingIndex, b0IsLeftConnection * b0IsOnInnerSide, nTurn, nOShoot);
	_Element[1].addTool(elemSawIn1);

}// END (bIsIW != 1)

//b0IsLeftConnection
//b0IsOnInnerSide

assignToElementGroup(_Element[1],FALSE,0,'E');
assignToElementGroup(_Element[0],FALSE,0,'E');


//----------------------------------------------------------------------------------------------------------------------
//***VISUALISATION******VISUALISATION******VISUALISATION******VISUALISATION***
CoordSys dcs[0];//coordinate system relative to each element
dcs.append(_Element[0].coordSys());
dcs.append(_Element[1].coordSys());

Block blSymbol("APfeil");
blSymbol.vis(pDr0,-var0[0],cs[0].vecY(),cs[0].vecZ());
if (bIsIW==0) blSymbol.vis(pDr1,-var0[1],cs[1].vecY(),cs[1].vecZ());



//display in element plan view
dpZ0.addViewDirection(dcs[0].vecZ());
dpZ1.addViewDirection(dcs[1].vecZ());

dpZ0.textHeight(dTxtH);
if (bIsIW == 0) { //draw only if interior element
	dpZ0.draw((iDrills-1) + "x",pDr1 +cs[0].vecX() * U(70) + _ZW * U(20),cs[0].vecX(),_ZW,1,1);
}
dpZ0.draw( iDrills + "x",     pDr0 - cs[0].vecX() * U(180) + _ZW * U(20),cs[0].vecX(),_ZW,1,1);

dpZ1.addViewDirection(cs[1].vecZ());
dpZ1.textHeight(dTxtH);
if (bIsIW == 0) { //draw only if interior element
	dpZ1.draw((iDrills-1) + "x",pDr1 + var0[1] * U(120) + _ZW * U(20) , cs[1].vecX(), _ZW,0,1);
}

// AL 06.10.03
if (bIsIW == 1) { //bei IW
    if (nZoneInd1 > 0) {
	dpZ1.draw(iDrills + "x",pDr0 - var0[1] * U(120) + _ZW * U(20),cs[1].vecX(), _ZW,b0IsLeftConnection,1.2);
        	}
   else{
       dpZ1.draw(iDrills + "x",pDr0 - var0[1] * U(120) + _ZW * U(20),-cs[1].vecX(), _ZW,b0IsLeftConnection,1.2);
	}

}



//display in  plan view
dpY.addViewDirection(_ZW);
dpY.textHeight(dTxtH);
dpY.draw(iDrills + "x ",pDr0 + var0[0] * U(180),
	var0[0] * b0IsLeftConnection,
	b0IsLeftConnection *  -var0[0].crossProduct(_ZW),b0IsLeftConnection,0);
if (bIsIW==0) {
dpY.draw((iDrills-1) + "x ",pDr1 + var0[1] * U(180),
	-var0[1]*b0IsLeftConnection,
	b0IsLeftConnection * var0[1].crossProduct(_ZW),b0IsLeftConnection * -1,0);
}


//create reduced horizontal section through element
//fdefine 4 corner points
Point3d pBem0,pBem1;
Plane pnBem0 (pntCommonInner, -var0[0]);
Plane pnBem1 (pntCommonInner, -var0[1]);
pBem0 = (Line(pntCommonOuther, -var0[0])).intersect(pnBem0,0);
pBem1 = (Line(pntCommonOuther, -var0[1])).intersect(pnBem1,0);
Point3d pDim[0];
pDim.append(pBem0 - var0[0] * U(100));
pDim.append(pntCommonOuther);
pDim.append(pntCommonInner);
pDim.append(pntCommonInner- var0[0] * U(100));

pDim.append(pBem1 - var0[1] * U(100));
pDim.append(pntCommonOuther);
pDim.append(pntCommonInner);
pDim.append(pntCommonInner- var0[1] * U(100));

pDim.append(pBem0 - var0[0] * U(100));
pDim.append(pntCommonInner);
pDim.append(pntCommonOuther);
pDim.append(pntCommonInner- var0[0] * U(100));

pDim.append(pBem1 - var0[1] * U(100));
pDim.append(pntCommonOuther);
pDim.append(pntCommonInner);
pDim.append(pntCommonInner- var0[1] * U(100));
//define rotation and transformation
CoordSys csDimR[0],csDimT[0];
for (int i = 0 ; i<=1;i++) {
	csDimR.append(_Element[i].coordSys());
	csDimT.append(_Element[i].coordSys());
	csDimR[i].setToRotation(90,cs[i].vecX(),cs[i].ptOrg());
	csDimT[i].setToTranslation( (U(76) + nSectOffset0[iElIndex[0]]) * -cs[i].vecY());//740
}
//points iconside element 0
for (int j = 0 ; j<4;j++) {//transform points for element0
	pDim[j].transformBy(csDimR[0]);
	pDim[j].transformBy(csDimT[0]);
	//pDim[j].vis(j);
}
//points iconside element 1
for (int j = 4 ; j<8;j++) {//transform points for element0
	pDim[j].transformBy(csDimR[1]);
	pDim[j].transformBy(csDimT[1]);
	//pDim[j].vis(j);
}

CoordSys csDimRO[0],csDimTO[0];
for (int i = 0 ; i<=1;i++) {
	csDimRO.append(_Element[i].coordSys());
	csDimTO.append(_Element[i].coordSys());
	csDimRO[i].setToRotation(270,cs[i].vecX(),cs[i].ptOrg());
	csDimTO[i].setToTranslation( nSectOffset1[iElIndex[0]] * -cs[i].vecY());
}
//points opposite iconside element 0
for (int j = 8 ; j<12;j++) {//transform points for element0
	pDim[j].transformBy(csDimRO[0]);
	pDim[j].transformBy(csDimTO[0]);
	//pDim[j].vis(j-8);
}
//points opposite iconside element 1
for (int j = 12 ; j<16;j++) {//transform points for element0
	pDim[j].transformBy(csDimRO[1]);
	pDim[j].transformBy(csDimTO[1]);
	pDim[j].vis(j-12);
}
//pBem0.vis(3);
// Define polylines
PLine plDim0 (pDim[0],pDim[1],pDim[2],pDim[3]);
PLine plDim1 (pDim[4],pDim[5],pDim[6],pDim[7]);
PLine plDim2 (pDim[8],pDim[9],pDim[10],pDim[11]);
PLine plDim3 (pDim[12],pDim[13],pDim[14],pDim[15]);
dpZ0.color(4);
dpZ1.color(4);

/* taken out with new layout
// switch transformed pline if icons on different sides
if (nZoneInd1 > 0) { //same
	dpZ0.draw(plDim0);
	dpZ1.draw(plDim1);
}
else{ 		//opposite
	dpZ0.draw(plDim2);
	dpZ1.draw(plDim3);
}
if (nZoneInd1 > 0) { //same
	dpZ1.draw(plDim1);
}
else{ 		//opposite
	dpZ1.draw(plDim3);
}
if (nZoneInd0 > 0) { //same
	dpZ0.draw(plDim0);
}
else{ 		//opposite
	dpZ0.draw(plDim2);
}
*/


dpZ0.color(0);
dpZ1.color(0);

//mitre saw dimlines
	DimLine dl;
	Dim dim;
	dl=DimLine(dcs[0].ptOrg() - dcs[0].vecY() * U(400),dcs[0].vecX(),dcs[0].vecY());
	dim=Dim(dl,pDim[2] ,pDim[1]);
	dpZ0.dimStyle("HSB25");
	// element 0
	Element elM = _Element[0];
	Plane pn(elM.ptOrg(), elM.vecZ());
	Line ln(pntCommonOuther, vz);
	double dOff1, dOff2;
	dOff2 = elM.zone(0).dH();
	
	for (int i = 1; i < 6; i++)
	{
		if(elM.zone(i).dH() > 0)
			dOff1 = dOff1 + elM.zone(i).dH();	
		if(elM.zone(-i).dH() > 0)
			dOff2 = dOff2 + elM.zone(-i).dH();						
	}

	Point3d ptDimInt1, ptDimExt1;
	ptDimExt1= ln.intersect(pn, dOff1);
	ptDimInt1= ln.intersect(pn, -dOff2);	
	dim=Dim(dl,ptDimExt1 ,ptDimInt1);	
	dpZ0.draw(dim);

	// element 1
	dl=DimLine(dcs[1].ptOrg() - dcs[1].vecY() * U(400),dcs[1].vecX(),dcs[1].vecY());
	elM= _Element[1];
	pn = Plane (elM.ptOrg(), elM.vecZ());
	dOff1 = 0;
	dOff2 = elM.zone(0).dH();
	
	for (int i = 1; i < 6; i++)
	{
		if(elM.zone(i).dH() > 0)
			dOff1 = dOff1 + elM.zone(i).dH();	
		if(elM.zone(-i).dH() > 0)
			dOff2 = dOff2 + elM.zone(-i).dH();						
	}

	ptDimExt1= ln.intersect(pn, dOff1);
	ptDimInt1= ln.intersect(pn, -dOff2);	
	dim=Dim(dl,ptDimExt1 ,ptDimInt1);	
	
	dpZ1.dimStyle("HSB25");
	dpZ1.draw(dim);

//define display of tsl in the layout
	dpZ0.elemZone(_Element[0],0,'Z'); 
	dpZ1.elemZone(_Element[1],0,'Z'); 

// draw cutting line at mitre in planview
	PLine plMitreCut(_ZW);
	Vector3d vx = vz.crossProduct(_ZW);
	plMitreCut.addVertex(pntCommonInner - vx * U(3) - vz * U(100));
	plMitreCut.addVertex(pntCommonInner + vx * U(3) - vz * U(100));
	plMitreCut.addVertex(pntCommonOuther + vx * U(3) + vz * U(100));
	plMitreCut.addVertex(pntCommonOuther - vx * U(3) + vz * U(100));
	plMitreCut.close();
	PlaneProfile ppMitreCut(plMitreCut);
	dpY.color(170);
	Hatch hatch ("SOLID", U(1));
	dpY.draw(ppMitreCut, hatch);



//Datenexport Zeitvorgabe
	for (int i=0;i<_Element.length();i++)
	{
	// get the intersecting height at from element
		PlaneProfile pp(_Element[0].plEnvelope());
		pp.transformBy(var0[0]*U(100));
		PlaneProfile pp2(_Element[1].plEnvelope());
		pp2.transformBy(var0[1]*U(100));

		pp.intersectWith(pp2);
		pp.vis(2);		
		LineSeg ls = pp.extentInDir(_ZW);
	

		double dL =abs(_ZW.dotProduct(ls.ptStart()-ls.ptEnd()));//abs(_Element[i].vecY().dotProduct(ptExtr[0]-ptExtr[1]));

		Map mapItem;
		mapItem.setDouble("Length",dL);
		mapItem.setInt("Quantity",1);
		ElemItem item(0,"Mitre Element Cut",_Pt0,_Element[i].vecX(),mapItem);
		item.setShow(_kNo);
		_Element[i].addTool(item);
		exportWithElementDxa(_Element[i]);

	}

		
// add noNails
	Vector3d vxEl[0], vyEl[0], vzEl[0];
	Element el[0];
	CoordSys csEl[0];
	for (int i = 0; i<2; i++) {
		el.append(_Element[i]);
		csEl.append(el[i].coordSys());
		vxEl.append(csEl[i].vecX());
		vyEl.append(csEl[i].vecY());
		vzEl.append(csEl[i].vecZ());
	}



	// create noNail for both Elements
		Beam bmToUse[0];
		bmToUse = bmAll0;

		for (int e = 0; e < 2; e++) {
		
		 // outside
			Point3d pNN[0];
			double dNNExtension = dNNExtensionProp;//var0[e].dotProduct(pntCommonOuther - pntCommonInner) + 
			pNN.append(p0Outside);
			pNN.append(p0Outside - dNNExtension *  var0[e]);
			pNN[0].vis(5);
			pNN[1].vis(6);

			// set a reference point somewhere far over the element
			Point3d pRef = pNN[1]+ vyEl[e] * U(20000);

			// loop for the two upper points
			for (int k = 0; k < 2; k++) {
				Point3d pAtRef[0];
				for (int i = 0; i<bmToUse.length(); i++) {
				// find intersection point
					LineBeamIntersect lbi(pRef ,vyEl[e], bmToUse[i]);
					if (lbi.bHasContact() && lbi.nNumPoints() > 0)
						pAtRef.append(lbi.pt1());
				}//next i

				// order all points and use only highest one
					pAtRef = Line(pRef ,-vyEl[e]).orderPoints(pAtRef);
					if (pAtRef.length() > 0)
						pNN.append(pAtRef[0]);

				// move ref point
			
					pRef = p0Outside + vyEl[e] * U(20000);
			}//next k
	
			// create polyline and noNail
			PLine plNN(vzEl[e]);
			for (int i = 0; i<pNN.length(); i++)
				plNN.addVertex(pNN[i]);
			plNN.close();
			plNN.vis(e);
			ElemNoNail elNN(1, plNN);
			if(b0IsOnInnerSide == -1) el[e].addTool(elNN);



		 // inside
			pNN.setLength(0);
			dNNExtension = var0[e].dotProduct(pntCommonOuther - pntCommonInner) + dNNExtensionProp;
			double dInsideOffset = el[e].zone(1).dH()* b0IsLeftConnection;
			if (b0IsOnInnerSide == -1) dInsideOffset  = el[e].zone(-1).dH() ;
			Vector3d vInsideOffset = var0[e].crossProduct(vyEl[e]) * dInsideOffset ;
			if (e == 1) vInsideOffset  = -vInsideOffset ;
			
			pNN.append(pntCommonInner - var0[e] * dNNExtensionProp - vInsideOffset);
			pNN.append(pNN[0] + dNNExtension *  var0[e]);
			pNN[0].vis(5);
			pNN[1].vis(6);

			// set a reference point somewhere far over the element
			pRef = pNN[1]+ vyEl[e] * U(20000);

			// loop for the two upper points
			for (int k = 0; k < 2; k++) {
				Point3d pAtRef[0];
				for (int i = 0; i<bmToUse.length(); i++) {
				// find intersection point
					LineBeamIntersect lbi(pRef ,vyEl[e], bmToUse[i]);
					if (lbi.bHasContact() && lbi.nNumPoints() > 0)
						pAtRef.append(lbi.pt1());
				}//next i

				// order all points and use only highest one
					pAtRef = Line(pRef ,-vyEl[e]).orderPoints(pAtRef);
					if (pAtRef.length() > 0)
						pNN.append(pAtRef[0]);

				// move ref point
			
					pRef = pntCommonInner - var0[e] * dNNExtensionProp - vInsideOffset + vyEl[e] * U(20000);
					pRef.vis(1);
			}//next k
	
			// create polyline and noNail
			PLine plNNInside(vzEl[e]);
			for (int i = 0; i<pNN.length(); i++)
				plNNInside.addVertex(pNN[i]);
			plNNInside.close();
			plNNInside.vis(e+3);
			ElemNoNail elNNInside(b0IsOnInnerSide, plNNInside);
			if(b0IsOnInnerSide == 1)el[e].addTool(elNNInside);



			bmToUse = bmAll1;
			
		}// next e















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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!(@XSW-2S
M6*LKD@&!4B%I`%`#&-4BEHAE42%`!0`4`%`!0`4`%`!0`RF9A0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*HR:
M3*BKLF4<Y]*EFC[#JDD*`$)P*:*2N1DY-4)NXE,04`%`!0`4`%`!0`4`%`#*
M9F%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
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
!V0*`
`


















#End
