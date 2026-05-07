#Version 6
#BeginDescription
#Version 1.0    Datum 19.11.2003    Author: TH











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#BeginContents
// © 2003 Thorsten Huck hsb-Systems gmbh
//Version: 1.0
//Datum: 19.11.03
U(1,"mm");
setExecutionLoops(2);

// START standard O-type code
if (_bOnInsert){
	String sMsgTxt;
	sMsgTxt = T("Element wählen") + "," + T("<ENTER> um fortzufahren");
	_Element.append(getElement(sMsgTxt));
	
	if (_Element.length()<=0) {
		reportMessage (_Element.length() + " " + T("Element(e) wurde(n) gewählt. ") + scriptName() + T(" wird wieder entfernt"));
		eraseInstance();
		return;
	}
	Element el[0];

	CoordSys cs[0];
	for (int i=0; i<_Element.length(); i++)  el.append(_Element[i]);
	for (int i=0; i<el.length(); i++)  cs.append(el[i].coordSys());
	
	// assign the array of beams of the elment to _Beam
	 _Beam =el[0].beam();
	//START optional point selection
	sMsgTxt= T("Einfügepunkt der Installation wählen");
	_Pt0 = getPoint(sMsgTxt);
	_PtG.append(_Pt0 + cs[0].vecZ() * U(100));
	_PtG.append(_Pt0 + cs[0].vecX() * U(100));
	return;
}



// check if TSL is attached to element, if not, do nothing
if (_Element.length()==0) return; // 0 is a valid index now

// use the el element reference further on
Element el[0]; 
for (int i=0; i<_Element.length(); i++)   el.append(_Element[i]);
CoordSys cs[0];
for (int i=0; i<el.length(); i++)   cs.append(el[i].coordSys());
ElemZone elZo0[0];
for (int i=0; i<el.length(); i++)   elZo0.append(el[i].zone(0));
Point3d p0[0];
Vector3d vx[0],vy[0],vz[0];
for (int i=0; i<cs.length(); i++)  {
	p0.append(cs[i].ptOrg());
	vx.append(cs[i].vecX());
	vy.append(cs[i].vecY());
	vz.append(cs[i].vecZ());
}

_Beam = el[0].beam();
_Sheet = el[0].sheet();


// get outline in planview of wall 0
PLine pl0 = el[0].plOutlineWall();

//move pt0 to outer edge of polyline
_Pt0=pl0.closestPointTo(_Pt0);

// collect points of polyline 0
Point3d pPl0[] = pl0.vertexPoints(TRUE);

// calculate the average point for each polylines
Point3d pCenPl0(0,0,0);
for (int i=0; i<pPl0.length(); i++) { pCenPl0 += pPl0[i]; }
pCenPl0 /=pPl0.length();

//calculate vector to outside of installation
Vector3d vzE =  _Pt0 -pCenPl0;
vzE = vzE - vzE.dotProduct(cs[0].vecX()) * cs[0].vecX();
vzE.normalize();
vzE.vis(_Pt0,3);

//if (_PtG.length() <= 0) { _PtG.append(_Pt0 + vzE * U(100));}

PropInt nAnz(0,1,"Anzahl");
PropInt nIndex(16,0);//indizes für s0 - s4
PropInt nIndex0(17,0);
PropInt nIndex1(18,0);
PropInt nIndex2(19,0);
PropInt nIndex3(20,0);
PropInt nIndex4(21,0);

String sInstList0[]={"Steckdose", "Ausschalter", "Wechselschalter", "Serienschalter", "Kreuzschalter", 
		"Ausschalter + Orientierungslicht", "Ausschalter + Kontrolllicht", "Taster", "Klingeltaster", "Rolloschalter"};
String sInstList1[]={"Telefon", "Antenne", "CAT5", "Twin", "Lautsprecher"};
String sInstList2[]={"Herdanschluss", "Geschirrspüler", "Waschmaschine", "Raumthermostat","Rollo"};
String sInstList3[]={"Haustüröffner", "Fensterkontakt"};
String sInstList4[]={"Wandauslass", "Sprechanlage", "Gong", "Bewegungsmelder", "baus Lampe mit BW", "baus Lampe mit BW + Taster"};

String sInstList[0];
if (nIndex == 4) sInstList = sInstList4;
else if (nIndex == 3) sInstList = sInstList3;
else if (nIndex == 2) sInstList = sInstList2;
else if (nIndex == 1) sInstList =sInstList1;
else sInstList =sInstList0;

PropString s0(0,sInstList,T("Installation 1"),nIndex0);
PropString s1(1,sInstList,T("Installation 2"),nIndex1);
PropString s2(2,sInstList,T("Installation 3"),nIndex2);
PropString s3(3,sInstList,T("Installation 4"),nIndex3);
PropString s4(4,sInstList,T("Installation 5"),nIndex4);

String sMill[] = {T("oben"),T("unten"),T("beide"),T("Kabelführung versetzen")};
PropString s5(5,sMill,T("Ausklinkung"));

String sOrient[] = {T("horizontal"),T("vertikal")};
PropString s6(6,sOrient,T("Ausrichtung"));

PropDouble d0(0,U(400),T("Höhe"));
PropDouble d1(1,U(60),T("Breite"));
PropDouble d2(2,U(30),T("Tiefe"));
PropDouble d3(3,U(68),T("Durchmesser"));
PropDouble d4(4,U(68),T("Tiefe Installation"));

double dInstAb = U(72);

Point3d pE;
pE = _Pt0 + d0 * vy[0];
pE.vis(5);

if (_PtG.length() <= 0) _PtG.append(_Pt0 + vzE * U(100));
if (_PtG.length() <= 1) _PtG.append(_Pt0 + vx[0] * U(100));
_PtG[0] = _PtG[0] - vy[0].dotProduct(_PtG[0]- p0[0]) * vy[0];
_PtG[1] = _PtG[1] - vy[0].dotProduct(_PtG[1]- p0[0]) * vy[0];
//START find all verical and horizontal beams and sort it from ptOrg____________________________
Beam arBeam[0];
arBeam = _Beam;
Beam bmV[0], bmH[0], bmHTop[0], bmHBot[0], bmTemp;
for (int i = 0; i < arBeam.length(); i++) {
//arBeam[i].ptCen().vis(4);
	//find verticals
	if (arBeam[i].vecX().isParallelTo(_ZW)) {
		bmV.append(arBeam[i]);
		//bmV[bmV.length()-1].ptCen().vis(bmV.length()-1);
	}
	else if (arBeam[i].name("beamcode").token(0) == "U" ||
	           arBeam[i].name("beamcode").token(0) == "O") {
		bmH.append(arBeam[i]);
	}
}

//sort verticals
for (int i = 0; i < bmV.length(); i++) {
	for (int j = 0 ; j < bmV.length() - 1; j++) {
		if ( vx[0].dotProduct(bmV[j].ptCen() - p0[0]) > 
		    vx[0].dotProduct(bmV[j+1].ptCen() - p0[0])) {
			bmTemp = bmV [j+1];
			bmV [j+1] = bmV [j];
			bmV [j] = bmTemp;
		}
	}
}
//sort horizontals
for (int i = 0; i < bmH.length(); i++) {
	for (int j = 0 ; j < bmH.length() - 1; j++) {
		if ( vy[0].dotProduct(bmH[j].ptCen() - p0[0]) > 
		    vy[0].dotProduct(bmH[j+1].ptCen() - p0[0])) {
			bmTemp = bmH [j+1];
			bmH [j+1] = bmH [j];
			bmH [j] = bmTemp;
		}
	}
}
//sort top and bottom horizontals
for (int i = 0; i < bmH.length(); i++) {
	if (bmH[i].name("beamcode").token(0) == "U") bmHBot.append(bmH[i]);
	else if (bmH[i].name("beamcode").token(0) == "O") bmHTop.append(bmH[i]);
}
//END find all verical and horizontal beams and sort it from ptOrg______________________________



Vector3d vOff = vx[0];
if (s6 == sOrient [1]) vOff = vy[0];
Point3d pE0 = pE;
pE = pE - vOff * dInstAb * (nAnz-1)/2;
for ( int i = 1; i <= nAnz; i++) {
	// make body
	Body bd0 (pE, pE - vzE * d4, d3 / 2);
	SolidSubtract sosu (bd0,_kSubtract);
	MetalPart mpDose (pE, pE - vzE * d4, d3 / 2);
	for ( int j = 0; j < _Sheet.length(); j++) _Sheet[j].addTool(sosu);
	for ( int j = 0; j < _Beam.length(); j++) _Beam[j].addTool(sosu);
	pE = pE + vOff * dInstAb;
}

/* add gripPointfor versetzen
if (s5 == sMill[3] && _PtG.length() <= 1) {
	reportNotice("Nu aber ");
	_PtG.append(_Pt0 + vx[0] * U(500));
	//getPoint("\n" + T("Punkt zum versetzen angeben") + ": "));
}*/
//move pt0 to outer edge of polyline
_PtG[1]=pl0.closestPointTo(_PtG[1]);

PLine plLeitung(vzE);
BeamCut bcU (pE0, vx[0], vy[0], vz[0], d1, U(10000) , d2,0,-1,-1);
BeamCut bcO (pE0, vx[0], vy[0], vz[0], d1, U(10000) , d2,0,1,-1);
if (s5 == sMill[0] || s5 == sMill[2]) {//oben/beide/versetzen	
	for ( int j = 0; j < _Beam.length(); j++) _Beam[j].addTool(bcO);
	Point3d pO = pE0;
	pO.setZ(bmHTop[0].ptCen().Z());
	plLeitung.addVertex(pO);	
}
if (s5 == sMill[1] || s5 == sMill[2] || s5 == sMill[3]) {//unten/beide/versetzen		
	for ( int j = 0; j < _Beam.length(); j++) _Beam[j].addTool(bcU);
	plLeitung.addVertex(pE0);
	plLeitung.addVertex(_Pt0);
}
if (s5 == sMill[3]) {//versetzen
	BeamCut bc1 (_PtG[1], vx[0], vy[0], vz[0], d1, U(10000) , d2,0,1,-1);
	bmHBot[0].addTool(bc1);
	bmHTop[0].addTool(bc1);
	plLeitung.addVertex(_PtG[1]);
	Point3d pO = _PtG[1];
	pO.setZ(bmHTop[0].ptCen().Z());
	plLeitung.addVertex(pO);
}

Display dpGeneral(140);
dpGeneral.dimStyle("AEC 1-100");
dpGeneral.textHeight(U(100));
dpGeneral.draw(plLeitung);
dpGeneral.draw("h=" + d0,pE0 + vx[0] * d3 * 1.2 + + vy[0] * d3 * 1.2, vx[0],vy[0],1,1);


Display dpPlan(140);
dpPlan.dimStyle("AEC 1-100");
dpPlan.textHeight(U(100));
PLine plHilf(_Pt0, _PtG[0]);
dpPlan.draw(plHilf);
Point3d pSym = _PtG[0];
Vector3d vOffPlan = vx[0];
if (s6 == sOrient [1]) vOffPlan = vzE;
pSym = pSym - vOffPlan * dInstAb * (nAnz-1)/2;
String sHText ;
sHText.formatUnit(d0,2,2);
dpPlan.draw(sHText,pSym - vx[0] * dInstAb * 1.5,vx[0],-vzE,-1,0);
String sBlockNames[] = {s0,s1,s2,s3,s4};
for ( int i = 1; i <= nAnz; i++) {
	Block bl (sBlockNames[i-1]);
	dpPlan.draw(bl,pSym, vx[0],-vzE,vy[0]);	
	pSym = pSym + vOffPlan * dInstAb * 1.5;
}

#End
#BeginThumbnail

#End
