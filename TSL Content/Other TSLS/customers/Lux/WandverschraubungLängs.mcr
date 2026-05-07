#Version 8
#BeginDescription
/// Version 1.61   AL   12.03.2010 
///  - Vorgaben für lange GT auf 287mm geä..



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 61
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL eine Wandverschraubung als Längsverbindung.
/// </summary>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// <History Lang=de>
/// Version 1.60   AL   12.05.2009
///   - Schraffur-Farbe auf "60" geä.
/// Version 1.59   th@hsbCAD.de   07.05.2009
///   - Bohrtiefe bei Elementwechsel korrigiert
/// Version 1.58   th@hsbCAD.de   07.05.2009
///   - Darstellung Montageplatte korrigiert
/// Version 1.57   th@hsbCAD.de   07.11.2008
///   - Datenexport Zeitvorgabe
/// Version 1.56   th@hsbCAD.de   06.11.2008
///    - Korrektur ungleiche Stielbreiten
/// Version 1.55   th@hsbCAD.de   26.08.2008
///    - Korrektur für ungleiche Wandstärken
///    - Korrektur für unterschiedliche Basishöhen
/// Version 1.54   20.06.2008   AL
///    - Eigenschaft "Abstand aus Mitte" ergänzt
/// Version 1.53   10.06.2008   AL
///    - Bei Wandtyp "F" werden GT 287 mm breit und GT-Abstand auf 50 mm gesetzt!
/// Version 1.52  08.03.08   AL
///    - Wandtyp "F" hinzu
/// Version 1.51  30.05.07   AL
///    - Lage der bohrung für geä. Wandtyp C (neue AW) von 29 auf 59 mm geä. Z.164.
/// Version 1.50  23.04.07   AL
///    - Abstand unten von 30 auf 34 cm geä.
///    - Bohrabstand bei IW 101,7, bei AW 67,8 cm
/// Version 1.49  20.03.07   AL
///    - Eigenschaft "max. Plattenbreite" ergänzt!
/// Version 1.48  01.06.06   AL
///    - Wandtypen D und E richtig ausgeführt!
/// Version 1.47  20.04.06   AL
///    - Schraffur wird im Layout in Zone -2 dargestellt Z. 754
/// Version 1.46  08.04.06   th@hsbCAD.de
///    - bugfix
/// Version 1.45  25.03.06   AL
///    - gegenüberliegende GKB wird beim wechseln der GT wieder auf GKB-Plattenfarbe gesetzt
/// Version 1.45  01.03.06   AL
///    - Befehl GKB-fähig gemacht
/// Version 1.44  04.10.04   AL
///    - Vorgabe "Abstand aus Mitte" von 40 auf neu 42 mm geä.!
/// Version 1.43  08.07.04   AL
///    - Bei der Grifftasche wird nun zw. Pkt1 u. Pkt2  1 mm Abstand vorgesehen --> GT werden somit nicht mehr komplett zerspant!
/// Version 1.42  23.06.04   AL
///    - Eigenschaft GH-Durchmesser hinzugefügt
///    - bei AW mit GH wird die Bohrung gegenüber der GH mit 21 mm Durchmesser gebohrt
/// Version 1.41  21.05.04   th@hsb-systems.de
///    Bohrabstand 678 mm
/// Version 1.4  14.05.04   th@hsb-systems.de
///    CNC Bearbeitungen ergänzt
///    Textvisualisierung verbessert
///    beliebiges Einfügen, sowie wechseln der Ausrichtungen möglich
///    erweiterte Eigenschaften über 'hsbDialog Eigenschaften'
/// Version 1.31   21.02.04 AL


U(1,"mm");
double dTxtH = U(90);
//PropInt iDrills ( 0, 4, T("Anzahl Bohrungen"));
PropDouble dDM0 ( 0, U(16), T("Bohrung 1 Durchmesser"));
PropDouble dDM1 ( 1, U(21), "Bohrung 2 für GH");
//PropDouble dTS ( 2, U(5), T("Sackloch Tiefe"));
//PropDouble dSDM1 ( 3, U(60), T("Sackloch 2 Durchmesser"));
PropDouble dAnbohrDM ( 4, U(6), T("Durchmesser anbohren"));
PropDouble dAbstandU ( 6, U(340), T("Abstand") + " " +T("unten"));
//PropDouble dDrDist ( 7, U(678), T("Bohrabstand vert."));// AL Maß geä.
String sYN[]={T("nein"),T("Ja")};
PropString s5T(4,sYN,T("5cm tiefer"),0);
PropString sExtraTxt(1,"",T("Extratext"));
String s1[] = {T("Iconseite"),T("Gegenseite")};
PropString sSeite ( 2, s1, T("Seite"),1);
int iFlipSide = -1;
if (sSeite == T("Iconseite")) iFlipSide = 1;

PropDouble dMaxMB ( 11, U(350), T("Maximale Montageplattenbreite"));


double d5T = 0;
if (s5T == sYN[1]) d5T = U(50);
String sIs5T;
if (s5T == sYN[1]) sIs5T = "" + T("5tiefer") + "";

String sMsg;
String sDelMsg="\n" + T("Die Bearbeitung wird automatisch entfernt");

// Define which zone needs to be sawed.
int arZones[] = {1,2,3,4,5};//,6,7,8,9,10};
PropInt nZone(1,arZones,T("Zone"),0);
int nnZone  = nZone;

//general string arrays
String sArNY[] = {T("No"), T("Yes")};
String sArCourse[] =  {T("against Course"), T("with Course")};
String sArSide[] = {T("Left"), T("Right")};

String arSRabbit[] = {T("Yes"),T("No")};
PropString strRabbit(7,arSRabbit,T("With")+" "+T("Rabbit"),0);

//Mill Props
PropInt nToolIndexMill(20,1,T("Toolindex") + " " + T("Mill"));
PropString sTurnMill(20,sArCourse,T("Turning Direction") + " " + T("Mill"));
int nTurnMill = _kTurnAgainstCourse; if (sTurnMill == sArCourse[1])nTurnMill = _kTurnWithCourse;
PropString sSideMill(21,sArSide ,T("Side") + " " + T("Mill"));
int nSideMill = _kLeft; if (sSideMill == sArSide[1])nSideMill = _kRight;
PropString sVacuumMill(22,sArNY,T("Vacuum") + " " + T("Mill"),1);
int nVacuumMill = _kNo; if (sVacuumMill == sArNY[1])nVacuumMill = _kYes;
PropString sOverShootMill(23,sArNY,T("Overshoot") + " " + T("Mill"),0);
int nOverShootMill = _kNo; if (sOverShootMill == sArNY[1])nOverShootMill = _kYes;

// Width of milling, opening should be like this: '''''''|----,          ,----|'''''''
PropDouble dMillingWidth(20,U(10),T("Milling width"));
// Depth of milling
PropDouble dMillingDepth(21,U(8),T("Milling depth"));
PropString strCompleteMill(24,sArNY,T("complete milling"),0);
double dCompleteMillOffset = U(0); if (strCompleteMill == sArNY[0]) dCompleteMillOffset = U(45);

int nToolingIndex = 3;
int nToolingIndexGKB = 2;// 2 für Formfräser

	double dHatchDensity = U(200);
	// select 2 elements
if (_bOnInsert){
   _Element.append(getElement(T("erste Wand wählen oder <ENTER> um zu beenden")));
   _Element.append(getElement(T("zweite Wand wählen")));
   _PtG.append(_Element0.coordSys().ptOrg());
   //return;
}

// erase entity if only one element available
if (_Element.length()<2) {
	sMsg="\n" + T("Es wurde nur ein Element gewählt oder das zweite Element wurde gelöscht.")
	   + sDelMsg;
	reportMessage(sMsg);
	eraseEntity();
	return;
}

String s2[] = {_Element[0].number(),_Element[1].number()};
PropString sRichtung ( 3, s2, T("Grifftasche in"),0);
int iEX[0];//Elementindex 0
if (sRichtung == _Element[0].number()) {
	iEX.append(0);
	iEX.append(1);
	}
else {
	iEX.append(1);
	iEX.append(0);
}

//Koordinatensysteme der elemente
CoordSys cs[0]; // all are refered to the element[0] its orientation
cs.append(_Element[0].coordSys());
cs.append(_Element[1].coordSys());



// get the outline of outer zone 
	int nOuterZone;
	for (int i = 1 ; i < 6; i++){	
		if ( _Element[iEX[0]].zone( iFlipSide * i).dH()> 0){
			nOuterZone = iFlipSide * i;
			nnZone   = iFlipSide * i;
		}
	}
	
	
	// find extremeZ-offset of element relative to zone 1/-1
	double dCncZOffset;
	for (int i = 2 ; i < 6; i++){
		dCncZOffset =  _Element[iEX[0]].zone(iFlipSide * i).dH()+dCncZOffset ;	
	}

	
	
/*	
	PlaneProfile ppGkbGlobal;
	if (abs(nOuterZone) > 1){
		Sheet shGkb[0];
		shGkb =  _Element[iEX[0]].sheet(nOuterZone);
		for(int s = 0; s < shGkb.length(); s++){
			// only add GKB sheets
			if (shGkb[s].material() == "GKB"){
				PlaneProfile ppSh = shGkb[s].profShape();	
				ppSh.shrink(-U(5));
				if (ppGkbGlobal.area() < U(100))
					ppGkbGlobal= ppSh;
				else
					ppGkbGlobal.unionWith(ppSh);
				}
		}
		ppGkbGlobal.shrink(U(5));		
	}	


// find extremeZ-offset of element relative to zone 1/-1
	double dCncZOffset;
	for (int i = 2 ; i < 6; i++){
		dCncZOffset =  _Element[iEX[0]].zone(-iFlipSide * i).dH() + dCncZOffset;	
		if ( _Element[iEX[0]].zone(-iFlipSide * i).dH()> 0)
			nnZone   = iFlipSide * i;
	}



	// Milling GKB
			if (abs(nOuterZone) > 1){
			 ElemMill elMill2(nnZone ,plMill2,el[0].zone(nnZone ).dH(),nToolingIndexGKB,_kLeft * nOnIcon ,nTurn,nOShoot);
			 el[0].addTool(elMill2);
			}
*/

//assign array of mid-offsets


double dMidOffset[]={U(49),U(39),U(59),U(27),U(7),U(19),U(0),U(0),U(30),U(30)};
String sElType[]={"A","B","C","D","E","F","I","J","K","L"};
int iElIndex[0];
for (int j=0;j <= 1;j++)
	for (int i=0;i<sElType.length();i++)//find type of element0
   		if(sElType[i]==_Element[j].code()) iElIndex.append(i);

//declare array of offsets
double dOffset = dMidOffset[iElIndex[iEX[0]]];
PropDouble dOffset1 ( 12, dOffset , T("Offset from center"));


double dDrDist0 = U(678);//Bohrabstand bei AW
int idrills0 = 4;//Anzahl Bohr bei AW
if (iElIndex[0] > 5){//Wenn IW
	dDrDist0 = U(1017);
	idrills0 = 3;
}

PropDouble dDrDist ( 7, dDrDist0 , T("Bohrabstand vert."));
PropInt iDrills ( 0, idrills0, T("Anzahl Bohrungen"));

double dGLAb = U(0);
double dBGL2 = U(287);
if (iElIndex[0] == 5){ // Wandtyp "F"
	dGLAb = U(50);
	//dBGL2 = U(287);
}

PropDouble dHGL ( 8, U(137), T("Griffloch") + T("Höhe"));
PropDouble dBGL ( 9, dBGL2, T("Griffloch") + T("Breite"));// 237 mm
PropDouble dOffsetGL ( 10, dGLAb , T("Griffloch") + T("Abstand"));


//get width of el's
double dElemD[0];
dElemD.append(_Element[iEX[0]].dPosZOutlineFront() - _Element[iEX[0]].dPosZOutlineBack());
dElemD.append(_Element[iEX[1]].dPosZOutlineFront() - _Element[iEX[1]].dPosZOutlineBack());

// get outline in planview of wall 0 and 1
PLine pl0 = _Element[0].plOutlineWall();
PLine pl1 = _Element[1].plOutlineWall();
// project points of 1 to 0
pl1.transformBy(_Element[0].vecY()*_Element[0].vecY().dotProduct(_Element[0].ptOrg()-_Element[1].ptOrg()));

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

/*
pntsCommon0[0].vis(0);
pntsCommon0[1].vis(1);
pntsCommon1[0].vis(2);
pntsCommon1[1].vis(3);
*/

Vector3d vX0, vY0, vZ0;
vX0 = _Element[iEX[0]].coordSys().vecX();
vY0 = _Element[iEX[0]].coordSys().vecY();
vZ0 = _Element[iEX[0]].coordSys().vecZ();
Point3d p00, p01;
p00 = _Element[iEX[0]].coordSys().ptOrg();
p01 = _Element[iEX[1]].coordSys().ptOrg();


// get connection vector 
	Point3d ptAr0[]= _Element[iEX[0]].plOutlineWall().vertexPoints(true);
	Point3d ptAr1[]= _Element[iEX[1]].plOutlineWall().vertexPoints(true);
	Point3d ptMid0, ptMid1;
	ptMid0.setToAverage(ptAr0);
	ptMid1.setToAverage(ptAr1);	
	Vector3d vxDir = vX0;
	if (vxDir.dotProduct(ptMid1-ptMid0)<0)
		vxDir*=-1;
	vxDir.vis(_Pt0,3);	

// determine element connection type
Point3d p0,p1;
int iThinElem=0;


if (pntsCommon0.length()!=pntsCommon1.length()) {
	if ( dElemD[0] < dElemD[1] ){
		//if (abs(vZ0.dotProduct(p00 - p01)) > U(0.1)){
			if (pntsCommon0.length() < pntsCommon1.length()) {
				p0=pntsCommon1[0];
				p1=pntsCommon1[1];
			}		
			else{
				p0=pntsCommon0[0];
				p1=pntsCommon0[1];
			}
		//}
		/*else {
			if (pntsCommon0.length() < pntsCommon1.length()) {
				p0=pntsCommon1[0];
				p1=pntsCommon1[1];
			}		
			else{
				p0=pntsCommon0[0];
				p1=pntsCommon0[1];
			}
		}*/
		iThinElem=0;		
	}	
	else if ( dElemD[0] > dElemD[1] ){
		//p0=pntsCommon1[0];
		//p1=pntsCommon1[1];	


			if (pntsCommon0.length() < pntsCommon1.length()) {
				p0=pntsCommon1[0];
				p1=pntsCommon1[1];
			}		
			else{
				p0=pntsCommon0[0];
				p1=pntsCommon0[1];
			}



		iThinElem=1;		
	}
	else{
		sMsg = "\n" + T("Ungültige Verbindung.") + sDelMsg;
		reportMessage(sMsg);
		//eraseEntity();
		return;
	}
}
else if (pntsCommon0.length()== 0 && pntsCommon1.length()==0){
	sMsg = "\n" + T("Die Elemente berühren sich nicht.") + sDelMsg;
	reportMessage(sMsg);
	eraseEntity();
	return;
}
else if (!cs[iEX[0]].vecX().isParallelTo(cs[iEX[1]].vecX())){
	sMsg = "\n" + T("Die Elemente sind nicht parallel.") + sDelMsg;
	reportMessage(sMsg);
	eraseEntity();
	return;
}
else {
	p0=pntsCommon0[0];
	p1=pntsCommon0[1];
	//bring p0 always to iconside of elem0
}
Point3d pM=(p0+p1)/2;
pM.vis(1);
Point3d pTemp;
if (Vector3d(p1-pM).isCodirectionalTo(cs[iEX[0]].vecZ()) ) {
	pTemp=p0;
	p0 = p1;
	p1 = pTemp;
}
_Pt0=p0;
p0.vis(0);
p1.vis(1);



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



double dT0 = 0;
if (iElIndex[0] > 5) dT0 = U(50);
PropDouble dAnbohrT0 ( 5, dT0, T("Tiefe 1 anbohren"));

//Point of tooling center
Point3d pM0;
//pM0 = (p0+p1)/2-dMidOffset[iElIndex[iEX[iThinElem]]] * cs[iEX[iThinElem]].vecZ() ;
pM0 = (p0+p1)/2-dOffset1 * cs[iEX[iThinElem]].vecZ() ;
pM0.vis(5);


	//double dValidRadius = dElemD[0];
//collect all beams of element0 which are valid for the connection
	Beam bmAll0[]=_Element[iEX[0]].beam();
	Beam bm0[0];
	bm0 = (-vxDir).filterBeamsPerpendicularSort(bmAll0);


	
	//interrupt if no beams found
	if (bm0.length()<=0)return;

//collect all beams of element1 which are valid for the connection
	//dValidRadius = dElemD[1];
	Beam bmAll1[]=_Element[iEX[1]].beam();
	Beam bm1[0];
	bm1 = (vxDir).filterBeamsPerpendicularSort(bmAll1);//vX0



//interrupt if no beams found
if (bm1.length()<=0)return;


//Define drill points
double dTDr1 = bm1[0].dD(vx);
if (dAnbohrT0 > 0) dTDr1 = dAnbohrT0;
bm0[0].realBody().vis(6);
// pDr0: erstgewählte ;   pDr1: zweitgewählte ;  pM0: Punkt auf Wandstoß  

Point3d pDr0 = pM0 + (dAbstandU - d5T) * _ZW -  bm0[0].dD(vx) * vx;
Point3d pDr1 = pM0 + (dAbstandU  - d5T) * _ZW +  dTDr1 * vx;
pM0 = pM0 + (dAbstandU - d5T) * _ZW;

double dDistp0p1 = Vector3d(p0-p1).length();
pDr0.vis(1); 
pDr1.vis(20);
pM0.vis(5);

//Define Drill
	Drill dr0,dr1;

	if (dAnbohrT0==0) {	// bei Aussenwänden
		dr0 = Drill (pDr0, pM0, dDM1/2);	// 21 mm
		dr1 = Drill (pM0, pDr1, dDM1/2);	// 21 mm f. GH
		}	
	else{		// Innenwände
		dr0 = Drill (pDr0, pM0, dDM0/2);		//16 mm
		dr1 = Drill (pM0, pDr1, dAnbohrDM/2);// 6 mm anbohren
		}
	dr0.addMeToGenBeamsIntersect(bm0);
	if (dAnbohrT0==0) dr1.addMeToGenBeamsIntersect(bm0);
	dr1.addMeToGenBeamsIntersect(bm1);
	if (dAnbohrT0==0) dr0.addMeToGenBeamsIntersect(bm1);



// find shortest connection beam and drill distance
double dMaxDist = U(20000);
for (int i = 0 ; i< bm0.length();i++)
	if ((bm0[i].ptCen().Z() - cs[iEX[0]].ptOrg().Z()) <= dMaxDist) 
		dMaxDist = bm0[i].ptCen().Z() - cs[iEX[0]].ptOrg().Z();
for (int i = 0 ; i< bm1.length();i++)
	if ((bm1[i].ptCen().Z() - cs[iEX[1]].ptOrg().Z()) <= dMaxDist) 
		dMaxDist = bm1[i].ptCen().Z() - cs[iEX[1]].ptOrg().Z();	
dMaxDist = dMaxDist * 2;
//double dDrDist = (dMaxDist - dAbstandU - dAbstandO - U(100)) / (iDrills-1);

// Define drill coordSys
//CoordSys csDr (pDr0, vDr1, vDr1.crossProduct(_ZW), _ZW);
CoordSys csBc (p1- vx * bm0[0].dD(vx), vx, vx.crossProduct(_ZW), _ZW);
Sheet sh0[]=_Element[iEX[0]].sheet();
Sheet sh1[]=_Element[iEX[1]].sheet();


//Mounting Holes
Point3d pBc = pDr0 -vx * dOffsetGL;
//if (iFlipSide == -1) pBc = p1;
pBc.vis(8);
BeamCut bc0(pBc, 
			vx, cs[iEX[0]].vecZ() * b0IsLeft, _ZW, 
			dBGL,dElemD[0],dHGL,
			-1,iFlipSide * b0IsLeft,0);

// declare the elemtools for el1
//ElemNoNail elemNoNail1;
ElemMill elemMill;
/*PLine plNoNail1(vx.crossProduct(_ZW));
plNoNail1.addVertex(pDr0  + 0.5 * _ZW *  dHGL); 
plNoNail1.addVertex(pDr0  - 0.5 *  _ZW *  dHGL); 
plNoNail1.addVertex(pDr0 -  vx * dBGL - 0.5 *  _ZW *  dHGL); 
plNoNail1.addVertex(pDr0 -  vx * dBGL + 0.5 *  _ZW *  dHGL); 
plNoNail1.close();*/


	// Parameters used for the inner part of the opening. Milled completely through the sheeting.
	double dWInside = dBGL -2 * dMillingWidth;
	double dHInside = dHGL- 2 * dMillingWidth;

	// Define the corners of the element, rotated vectors are used.
	Point3d ptULInside = pBc - (dWInside + dMillingWidth) * vx + 0.5 * dHInside * _ZW; 
	Point3d ptURInside = pBc - dMillingWidth * vx + 0.5 * dHInside * _ZW;
	Point3d ptLLInside = pBc -  (dWInside + dMillingWidth) * vx- 0.5 * dHInside * _ZW;
	Point3d ptLRInside = pBc  - dMillingWidth * vx - 0.5 * dHInside * _ZW;
	
	// Create a polyline for the subtraction and milling of the opening.
	PLine plInside(cs[iEX[0]].vecZ());		
	plInside.addVertex(ptURInside - vx * U(1) - vx * dCompleteMillOffset);
	plInside.addVertex(ptULInside);
	plInside.addVertex(ptLLInside);
	plInside.addVertex(ptLRInside);
	plInside.addVertex(ptURInside);
	


//plInside.vis(1);


	if(strRabbit == arSRabbit[0])//equals: with rabbit
		dCompleteMillOffset = 0; // reset offset as only interior gap is desired


		// Define the corners of the element, rotated vectors are used.
		Point3d ptULOutside = pBc - dBGL * vx + 0.5 * dHGL * _ZW;
		Point3d ptUROutside = pBc  + 0.5 * dHGL*_ZW ; 
		Point3d ptLLOutside = pBc - dBGL * vx - 0.5*dHGL*_ZW; 
		Point3d ptLROutside = pBc  - 0.5 * dHGL*_ZW; 

		// Create a polyline for the subtraction and milling of the opening.
		PLine plOutside(cs[iEX[0]].vecZ());
		// orig	plOutside.addVertex(ptUROutside);
		plOutside.addVertex(ptUROutside - vx * U(1) - vx * dCompleteMillOffset);
		plOutside.addVertex(ptULOutside);
		plOutside.addVertex(ptLLOutside);
		plOutside.addVertex(ptLROutside);
		plOutside.addVertex(ptUROutside);
		
/*		
		// calculate valid gkb area
		PlaneProfile ppAusfr(plOutside);
		ppAusfr.shrink(-U(50));
		PlaneProfile ppGkb = ppGkbGlobal;
		ppGkb.intersectWith(ppAusfr);
		ppGkb.vis(3);
*/		

//plOutside.vis(3);

//elemNoNail1 = ElemNoNail(nnZone  * iFlipSide, plNoNail1);
//elemMill = ElemMill(
//ElemMill elMillInside(nZn * iFlipSide,plInside,dMillDepthOutside ,nToolingIndex,-b0IsLeft,nTurn,nOShoot);

// point on outer surface
Point3d pOuterSurface = _Element[iEX[0]].zone(5 * iFlipSide).ptOrg();
double dZOffset = abs(vZ0.dotProduct(pOuterSurface-pBc));

Point3d ptMill = pBc + cs[iEX[0]].vecZ() * dZOffset * iFlipSide;//pBc + * vx.crossProduct(_ZW) * dZOffset;
ptMill.vis(55);
for ( int j = 1; j <= iDrills; j++) {

	//for ( int i = 0; i < sh0.length(); i++) sh0[i].addTool(bc0);
	for ( int i = 0; i < bm0.length(); i++) {
		bm0[i].addTool(dr0);
 		if (dAnbohrT0==0) bm0[i].addTool(dr1);
	}
	for ( int i = 0; i < bm1.length(); i++) {
		bm1[i].addTool(dr1);
 		if (dAnbohrT0==0) bm1[i].addTool(dr0);
	}

	//_Element[iEX[0]].addTool(elemNoNail1);
// orig double dMillDepthOutside = _Element[iEX[0]].zone(nnZone   * iFlipSide).dH();
	double dMillDepthOutside;
	if (nOuterZone < -1)
		dMillDepthOutside = _Element[iEX[0]].zone(nnZone   +1 ).dH();
	else
		dMillDepthOutside = _Element[iEX[0]].zone(nnZone   ).dH();
	
	if(strRabbit == arSRabbit[0]){//equals: with rabbit
// orig	ElemMill elMillInside(nnZone   * iFlipSide,plInside,dMillDepthOutside + dCncZOffset ,nToolIndexMill,-b0IsLeft,nTurnMill,nOverShootMill );
  		ElemMill elMillInside(nnZone  ,plInside,dMillDepthOutside + dCncZOffset ,nToolIndexMill,-b0IsLeft,nTurnMill,nOverShootMill );
  		elMillInside.setVacuum(nVacuumMill);
  		_Element[iEX[0]].addTool(elMillInside);

		BeamCut bcInside(ptMill - vx *dMillingWidth , vx, -cs[iEX[0]].vecZ() * b0IsLeft  * iFlipSide, _ZW,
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
	
// orig	ElemMill elMillOutside(nnZone  * iFlipSide,plOutside,dMillDepthOutside+dCncZOffset ,nToolIndexMill,-b0IsLeft,nTurnMill,nOverShootMill );
		ElemMill elMillOutside(nnZone  ,plOutside,dMillDepthOutside+dCncZOffset ,nToolIndexMill,-b0IsLeft,nTurnMill,nOverShootMill );
		elMillOutside.setVacuum(nVacuumMill);
//orig 	ElemNoNail elNoNailOutside(nnZone   * iFlipSide,plOutside);
		ElemNoNail elNoNailOutside(nnZone   ,plOutside);
		_Element[iEX[0]].addTool(elMillOutside);
		_Element[iEX[0]].addTool(elNoNailOutside);

		
		BeamCut bcOutside (ptMill , vx, -cs[iEX[0]].vecZ() * b0IsLeft * iFlipSide, _ZW,
			dBGL,dMillDepthOutside + dCncZOffset ,dHGL, -1,b0IsLeft,0);
		if (_bOnDebug) {
				Body bdOutside (ptMill , vx, -cs[iEX[0]].vecZ() * b0IsLeft * iFlipSide, _ZW,
					dBGL,dMillDepthOutside + dCncZOffset ,dHGL, -1,b0IsLeft,0);
				bdOutside .vis(5);
			}
		for ( int j = 0; j < sh0.length(); j++)
			sh0[j].addTool(bcOutside );

	
	csBc.setToTranslation(_ZW * dDrDist);
	plOutside.transformBy(csBc);
	plInside.transformBy(csBc);
	ptMill.transformBy(csBc);
	//bc0.transformBy(csBc);
	dr0.transformBy(csBc);
	dr1.transformBy(csBc);
}

if (_bOnInsert){
	_PtG[0]=p0 - vx * U(150) + _ZW * U(150);
}


// assign to both elems
assignToElementGroup(_Element[iEX[0]],FALSE,0,'E');
assignToElementGroup(_Element[iEX[1]],FALSE,0,'E');

//set Display systems
Display dp(0),dpY(0),dpZ0(0),dpZ1(3);
//define display of tsl in the layout
dpZ0.elemZone(_Element[iEX[0]],0,'Z'); 
dpZ1.elemZone(_Element[iEX[1]],0,'Z'); 


//Display of APfeil
Point3d pBl;
Vector3d vBlockOffset ;//(_ZW*0);
if (bm0.length()>0)	 vBlockOffset = 
	_ZW * (dAbstandU+ (iDrills-1)*dDrDist) - vx * (dOffsetGL + bm0[0].dD(vx));

double dOffsetPercentage=0.7;
if (iThinElem==1)
	if (iFlipSide == 1)
		dOffsetPercentage=0.5;
	else dOffsetPercentage=1;


pBl= (p0 + p1)*0.5 + cs[iEX[0]].vecZ() * dElemD[0] * iFlipSide *dOffsetPercentage+
	vBlockOffset;
pBl.vis(5);
Block blSymbol("APfeil");
dp.draw(blSymbol,pBl,vx,vx.crossProduct(_ZW),_ZW);

String sLayoutTxt = iDrills + T("x anbohren " + sIs5T);
if (dAnbohrT0==0) sLayoutTxt = iDrills + T("x GH einbauen " + sIs5T);

//Element0 view
dpZ0.textHeight(dTxtH);
dpZ0.addViewDirection(cs[iEX[0]].vecZ());
dpZ0.draw(iDrills + "x" + sIs5T + sExtraTxt, pBl - vx * U(85) + _ZW * U(10),
	    b0IsLeft * vx, _ZW,-b0IsLeft ,1);

PLine plAPfeil(cs[iEX[0]].vecZ());
plAPfeil.addVertex(pBl);
plAPfeil.addVertex(pBl - iFlipSide * -vx * U(91) - _ZW * U(19.5));
plAPfeil.addVertex(pBl -iFlipSide * -vx * U(91) - _ZW * U(1.3));
plAPfeil.addVertex(pBl - iFlipSide * -vx * U(221) - _ZW * U(1.3));
plAPfeil.addVertex(pBl - iFlipSide * -vx* U(221) + _ZW * U(1.3));
plAPfeil.addVertex(pBl - iFlipSide * -vx* U(91) + _ZW * U(1.3));
plAPfeil.addVertex(pBl - iFlipSide * -vx* U(91) + _ZW * U(19.5));
plAPfeil.addVertex(pBl);
dpZ0.draw(plAPfeil);


//Element1 view
dpZ1.textHeight(dTxtH);
dpZ1.addViewDirection(cs[iEX[1]].vecZ());
dpZ1.draw(sLayoutTxt + sExtraTxt, _PtG[0],
	    -b0IsLeft *_ZW,  vx ,-b0IsLeft, 1);//pBl + vx * dDistp0p1

//Planview
if (dAnbohrT0==0){
	dpY.textHeight(dTxtH);
	dpY.addViewDirection(cs[iEX[0]].vecY());
	dpY.draw("GH" + sIs5T, pDr1 + vx * U(20),
	    b0IsLeft *vx, b0IsLeft * -vx.crossProduct(_ZW),b0IsLeft ,0);
}
else {
	dpY.textHeight(dTxtH);
	dpY.addViewDirection(cs[iEX[0]].vecY());
	dpY.draw(sIs5T, pDr1 + vx * U(20),
	    b0IsLeft *vx, b0IsLeft * -vx.crossProduct(_ZW),b0IsLeft ,0);
}


//element
	Element el = _Element[iEX[0]];
	Vector3d vy = el.coordSys().vecY();
	Vector3d vz = el.coordSys().vecZ();
	
	Element el1 = _Element[iEX[1]];
	Vector3d vy1 = -el1.coordSys().vecY();
	Vector3d vz1 = -el1.coordSys().vecZ();


		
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
			double dHZone = el.zone(z*iFlipSide).dH();
			if (dHZone  > 0){
				sh = el.sheet(z*iFlipSide);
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
					//_Sheet.append(mySh);
					//Store sheet in map to control material if TSL Properties change
					String sShZone = z;
					if (iFlipSide< 0)
						sShZone = "_" + z;
					_Map.setEntity("sh"+ sShZone, mySh);
					
					//draw warning if sheeting size is smaller than 400
					Display dpSh(1);
					if (mySh.solidWidth() <= dMaxMB){
						PLine plCircle;
						plCircle.createCircle(mySh.ptCen(), vz, mySh.solidWidth()/2);
						//dpSh.draw(mySh.profShape(),_kDrawFilled);
						dpSh.draw(PlaneProfile(plCircle),_kDrawFilled);
						plCircle.createCircle(mySh.ptCen(), vy, mySh.solidWidth()/2);
						dpSh.draw(PlaneProfile(plCircle),_kDrawFilled);
						}
					
					ElemZone ez = el.zone(iFlipSide* z);


					//mySh.setColor(60);
					mySh.setMaterial("Montage " + ez.material());
					//hatch mounting sheet
					Display dpHatch(60);	
					dpHatch.elemZone(_Element[iEX[0]],-2,'Z');				
					PlaneProfile pp;
					pp = mySh.profShape();		

					// new hatch approach
					Hatch hatch ("ANSI31",dHatchDensity/10);
					dpHatch.draw(pp,hatch);
		/*
					// create hatch
					LineSeg ls = pp.extentInDir(mySh.vecX());
					PLine pl[] = pp.allRings();
	
					if (pl.length() < 1)
						continue;
					PLine plHatchOL = pl[0];
					Vector3d vHatch = mySh.vecX()+mySh.vecY();
					vHatch.normalize();
					Vector3d vHatchY = vHatch.crossProduct(mySh.vecZ());	
					double dHatchDensity = U(200);
					int nNumHatchLines = Vector3d(ls.ptStart() - ls.ptEnd()).length()/dHatchDensity * 2;
			
					Line ln(ls.ptStart() + mySh.vecX() * mySh.vecX().dotProduct(ls.ptStart() - ls.ptEnd()), vHatch);	
					for (int k = 0; k < nNumHatchLines ; k++){
						Point3d ptHatch[0];
						ptHatch = plHatchOL.intersectPoints(ln);
						ln.vis(k);
						for (int h = 0; h < ptHatch.length()-1; h++){
							PLine plHatch(ptHatch[h], ptHatch[h+1]);
							dpHatch.draw(plHatch);		
							h++;
						}//next h
						ln.transformBy(vHatchY * dHatchDensity );
					}// next k	
			*/
				}//end if sh>0					
			}// end if
		}
	}

// erste Platte von Element1 wird gesucht und Material und Farbe wieder geä.
if (abs(nOuterZone) > 1){
		// collect sheets on mounting side, but not in zone 1/-1
		for (int z = 2 ; z <= abs(nOuterZone); z++){
			Sheet sh[0];
			double dHZone = el1.zone(z*iFlipSide).dH();
			if (dHZone  > 0){
				sh = el1.sheet(z*iFlipSide);
				//sort them from connection
				for (int s = 0; s < sh.length();s++){
					for (int t = 0; t < sh.length()-1;t++){
						double dDist0 = vxToCorner.dotProduct(_Pt0 - sh[t].ptCen());	
						double dDist1 = vxToCorner.dotProduct(_Pt0 - sh[t+1].ptCen())	;
						if (dDist0 < dDist1){// AL von > auf < geä, 
							Sheet shTmp = sh[t];
							sh[t] = sh[t+1];
							sh[t+1] = shTmp;	
						}			
					}//next t										
				}//next s
				
				if (sh.length() > 0){
					Sheet mySh = sh[0];
					//_Sheet.append(mySh);
					ElemZone ez1 = el1.zone(iFlipSide* z);
					mySh.setColor(ez1.color());
					mySh.setMaterial(ez1.material());	
				//	}
				
				}//end if sh>0				
			}// end if
		}// end for
}// end if Material ändern

//data export time management
	if (el1.bIsValid()) 
	{
		Map mapItem;
		mapItem.setInt("Quantity",iDrills);
		ElemItem item(0,"Threaded Sleeve",_Pt0,el1.vecX(),mapItem );
		item.setShow(_kNo);
		el1.addTool(item);
		exportWithElementDxa(el1);
	}

// dxaout
	dxaout("Quantity", iDrills);
	dxaout("Group", el1.elementGroup());
	dxaout("Name",  T("|Threaded Sleeve|"));	
	dxaout("Diameter",  dDM0);	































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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P":N4H:OWF^O]!38AU(84`%
M`!0`4`(RAOO#--.P$9A'\)Q]:KF[CN,*.O49'J*=TQW&YI@+0`4`%`"JS*?E
M)%%P)4N2.&&?>J4A<I,LR-WQ]:JZ)LR2F(*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`@KE*&KU;Z_T%-B'4AA0`4`%
M`!0`4`%`!0`A56^\H-.[0$;0_P!T_G5*7<=R-E9?O"J33'<3-`"T`%`!0`JN
MR?=8BBX6)EN2/O#/N*KF)Y2994;HW/H:JZ%9CZ8@H`*`"@`H`*`"@`H`*`"@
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
K&!BHDK$=61U(!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#_V4F%
`
























#End
