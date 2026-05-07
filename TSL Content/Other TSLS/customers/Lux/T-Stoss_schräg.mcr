#Version 7
#BeginDescription
Version 1.4    20.08.2004    th@hsb-systems.de
   - neue Option 'Gehrung schneiden'  Ja/<Nein>
   - Visualisierung des Gehrungsschnittes in der Planansicht
   - Visualisierung bei nicht berechneten W‰nden erweitert
Version 1.3    03.08.2004    AL
   Erzeugtem Stiel wird Material und Farbe zugewiesen!
Version 1.2    17.12.2003    Author: TH

berechnet schr‰gen Wandanschluﬂ und erzeugt Verbindungsstiele in durchlaufender Wand


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// © 2003 Thorsten Huck hsb-Systems gmbh
U(1,"mm");
setExecutionLoops(2);
PropDouble d0 ( 0,U(100),T("Stielbreite"));
PropDouble d1 ( 1,U(100),T("Abstand von Stoﬂ"));
PropDouble d2 ( 2,U(0),T("Bohrung ausrichten"));
PropDouble d3 ( 3, U(13), T("Bohrung Durchmesser"));
PropDouble d4 ( 4, U(30), T("Sackloch Tiefe"));
PropDouble d5 ( 5, U(300), T("Abstand unten"));// Maﬂ ge‰.AbstandU
PropDouble d6 ( 6, U(356), T("Abstand oben"));// Maﬂ ge‰.AbstandO

double dd3 = U(60);//, "Sackloch Durchmesser");
double dTxtH = U(90);

int nAr0[] = {0,1,2};
PropInt n0(0,nAr0,T("Anzahl Anschluﬂstiele"),1);
PropInt n1 ( 1, 4, T("Anzahl Bohrungen"));
showDialog();
String sYN[] = {T("Ja"),T("Nein")};
PropString sGenerateBm(7,sYN,T("Bauteile erzeugen"));
PropString sWithMitreCut(5, sYN, T("cut mitre"),1);

PropInt bBeamInserted(9,0);
if (sGenerateBm == sYN[0]) {bBeamInserted.set(0);   sGenerateBm.set(sYN[1]);}


//setExecutionLoops(2);
// START standard O-type code
if (_bOnInsert){
	String sMsgTxt;
	sMsgTxt = T("Elemente w‰hlen") + "," + T("<ESC> um abzubrechen");
	int bDone = FALSE;	
	while (_Element.length()<=2) {
   		PrEntity ssE(sMsgTxt,Element());
    		if (ssE.go()==_kOk) {
			Entity ents[0]; 
			ents = ssE.set();
			for (int i=0; i<ents.length(); i++) 	_Element.append( (Element)ents[i]);
	
    		}
    		else {// no proper selection
			bDone = TRUE;
    			break; // out of infinite while
		}
		if (bDone) break;
    	}
	if (_Element.length()<=0) {
		reportMessage (_Element.length() + " " + T("Element(e) wurde(n) gew‰hlt. ") + scriptName() + T(" wird wieder entfernt"));
		eraseInstance();
		return;
	}
	Element el[0];

	CoordSys cs[0];
	for (int i=0; i<_Element.length(); i++)  el.append(_Element[i]);
	for (int i=0; i<el.length(); i++)  cs.append(el[i].coordSys());
	_Pt0 = cs[0].ptOrg();
	bBeamInserted.set(0);
	return;
}
// check if TSL is attached to element, if not, do nothing
if (_Element.length()==0) return; // 0 is a valid index now

if (_bOnElementConstructed) bBeamInserted.set(0);
// use the el[] element reference further on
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

_Pt0 = cs[0].ptOrg();


//START find T-Connection________________________________________
// get outline in planview of wall 0 and 1
PLine pl0 = el[0].plOutlineWall();
PLine pl1 = el[1].plOutlineWall();

// collect points of polyline 0
Point3d pPl0[] = pl0.vertexPoints(TRUE);
Point3d pPl1[] = pl1.vertexPoints(TRUE);

// collect the points of pl0 which are on pl1
Point3d pCommon0[0];
for (int i=0; i<pPl0.length(); i++) {
	if (pl1.isOn(pPl0[i])) {
		pCommon0.append(pPl0[i]);
		pPl0[i].vis(3);
		}
}

// collect the points of pl1 which are on pl0
Point3d pCommon1[0];
for (int i=0; i<pPl1.length(); i++) {
	if (pl0.isOn(pPl1[i])) {
		pCommon1.append(pPl1[i]);
		pPl1[i].vis(2);}
}

// determine |-element
Point3d pT,pU;
int iEX[0];//Elementindex 0  = |-element

if (pCommon0.length()==pCommon1.length()) {
	reportNotice("\n" + T("Die Art der Eckverbindung konnte nicht eindeutig erkannt werden.") + "\n" + T("Bitte ¸berpr¸fen Sie die Verbindung zwischen Element") + _Element0.number() + " " + T("und") + " " + T("Element") + " " + _Element1.number() + "!");
	//eraseEntity();
	return;
}
else if (pCommon0.length()==2) {
	pT=pCommon0[0];
	pU=pCommon0[1];
	//p1=pntsCommon0[1];
	iEX.append(0);
	iEX.append(1);	
}
else if (pCommon1.length()==2) {
	pT=pCommon1[0];
	pU=pCommon1[1];
	//p1=pntsCommon1[1];
	iEX.append(1);
	iEX.append(0);
}
else if ((pCommon0.length()<2) && (pCommon1.length()<2)) {
	reportMessage("\nDie gew‰hlten Elemente ber¸hren sich nicht oder die Art der Eckverbindung wurde nicht korrekt gew‰hlt. Bitte ¸berpr¸fen Sie die Verbindung zwischen Element" + _Element0.number() + " und Element " + _Element1.number() + "!");
	//eraseEntity();
	return;
}

assignToElementGroup(el[iEX[0]],TRUE,0,'D');
p0[iEX[0]].vis(0);
p0[iEX[1]].vis(1);

//END find T-Connection________________________________________


_Beam =el[iEX[0]].beam();
_Sheet =el[iEX[0]].sheet();
//START find all verical and horizontal beams and sort it from ptOrg____________________________
Beam arBeam[0];
arBeam = _Beam;
Beam bmV[0], bmH[0], bmHTop[0], bmHBot[0], bmTemp;
for (int i = 0; i < arBeam.length(); i++) {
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

double dElemD[0];
dElemD.append(el[iEX[0]].dPosZOutlineFront() - el[iEX[0]].dPosZOutlineBack());
dElemD.append(el[iEX[1]].dPosZOutlineFront() - el[iEX[1]].dPosZOutlineBack());

//check IconSide of el0
int bOnIcon0 = 1;
if (vz[iEX[0]].dotProduct (p0[iEX[0]]-pT) > U(0.001)) bOnIcon0 = -1;
//check IconSide of el1
int bOnIcon1 = 1;
if (vz[iEX[1]].dotProduct (p0[iEX[1]]-pT) > U(0.001)) bOnIcon1 = -1;

//check side of connection -1=isLeft, 1 = isRight
int bIsLeft = 1;
if (Vector3d(pT - p0[iEX[0]]).length() == 0 ) bIsLeft = -1 ;

Vector3d vxC, vyC, vzC;
vxC = - vz[iEX[1]] * bOnIcon1;	vxC.vis(pT,1);
vyC = vx[iEX[1]] * bOnIcon1;	vyC.vis(pT,3);
vzC = vy[iEX[0]];			vzC.vis(pT,150);

Point3d pMid;
for (int i = 0; i < pPl0.length(); i++) pMid = pPl0[i] + pMid;
pMid = pMid / pPl0.length();
pMid.vis(3);
Vector3d vxC0 = pT - (pMid- vz[iEX[0]].dotProduct(pMid-pT) * vz[iEX[0]]) ;
vxC0.normalize();
vxC0.vis(_Pt0,3);

Point3d pDr0,pDr1;
pDr0 = (pT + pU)/ 2 + vyC * d2;
Point3d pRef=pT - vxC0 * d1;
Vector3d vyBm = pU - pT;
int nRefIsLeft = -1;
if (vx[iEX[0]].dotProduct(vx[iEX[1]]) > 0) {
	pRef = pU - vxC0 * d1;
	nRefIsLeft = 1;
	vyBm = -vyBm;
}
pRef.vis(1);

vyBm.normalize();
Vector3d vDr = pDr0 - pRef;
vDr.normalize();
//vDr.vis(pRef,3);

//START CREATION
//bBeamInserted.set(  0);
//START create beams_____________________________________________________________________
if (bBeamInserted == 0 && _Beam.length() >0) {
	bBeamInserted.set(1);//beams will be inserted
	Point3d pBm;
	if (nRefIsLeft == 1)pBm = pU - vz[iEX[1]].dotProduct(pU - p0[iEX[1]]) * vz[iEX[1]];
	if (nRefIsLeft == -1) pBm = pT - vz[iEX[1]].dotProduct(pT - p0[iEX[1]]) * vz[iEX[1]];
	for (int i = 1; i <= n0;i++) {
		Beam bm;
		bm.dbCreate(pBm, vzC,vyBm,vxC ,
			U(300),d0,elZo0[iEX[1]].dH(),1, 1,bOnIcon1);
		bm.stretchDynamicTo(bmHBot[0]);
		bm.stretchDynamicTo(bmHTop[0]);
		bm.setColor(40);
		bm.setSubLabel("tslExtrastab");
		//bm.setMaterial("S10_NH");
		bm.setMaterial(bmV[0].name("material"));
		bm.assignToElementGroup(el[iEX[1]], TRUE);
		_Beam.append(bm);
		pBm = pBm + d0 * vyBm;
	}
}
// find shortest connection beam and drill distance______________________________________
double dMaxDist;
Line lnZ((pU + pT)/2, _ZW);
PLine plelzo= _Element[iEX[0]].plEnvelope((pU + pT)/2);
Point3d pTmp[] = plelzo.intersectPoints(lnZ);
pTmp = lnZ.orderPoints(pTmp);
dMaxDist = pTmp[1].Z() - _Pt0.Z();


PLine plelzo1= _Element[iEX[1]].plEnvelope((pU + pT)/2);
pTmp = plelzo1.intersectPoints(lnZ);
pTmp = lnZ.orderPoints(pTmp);
if (dMaxDist > pTmp[1].Z() - _Pt0.Z()) dMaxDist = pTmp[1].Z() - _Pt0.Z();
double dDrDist = (dMaxDist - d5 - d6) / (n1-1);


// cutmitre if desired
	Cut ct1(pU,vxC);
	if (sWithMitreCut == sYN[0]) {
		for (int j = 0; j <_Beam.length();j++) _Beam[j].addTool(ct1,0);
		for (int j = 0; j <_Sheet.length();j++) _Sheet[j].addTool(ct1,0);
	}

double dDrL = (pRef - (pU-pT)/2).length();
pRef = pRef + d5 * _ZW;
for (int i = 0; i <n1;i++) {
   Drill dr0 (pRef, pRef + dDrL * vDr, d3);
   Drill dr1 (pRef - vDr * U(1000), pRef + d4 * vDr, dd3/2);
   dr0.excludeMachineForCNC(_kHundegger);
   dr1.excludeMachineForCNC(_kHundegger);
   for (int j = 0; j <_Beam.length();j++) _Beam[j].addTool(dr0);
   for (int j = 0; j <_Beam.length();j++) _Beam[j].addTool(dr1);
   for (int j = 0; j <_Sheet.length();j++) _Sheet[j].addTool(dr1);
   pRef.vis(3);
   pRef = pRef + _ZW * dDrDist;
}

Display  dpGeneral(1);
Block blSym("APfeil");
dpGeneral.draw(blSym,pRef - _ZW * dDrDist,vDr,vDr.crossProduct(_ZW),_ZW);

//define dimlines
Display  dpElement(92);
dpElement.addViewDirection(vz[0]);
dpElement.dimStyle("HSB25");

DimLine dl;
Dim dim;
dl=DimLine(p0[0] - vy[iEX[0]]*  U(600),vx[iEX[0]],vy[iEX[0]]);
//if (bOnIcon0 == 1) dl=DimLine(pDim[2] + vy[iEX[0]]* U(100),vx[iEX[0]],vy[iEX[0]]);
dim=Dim(dl,"<>","<>",_kDimDelta);
dim.append(pT);//pDim[2]);
dim.append(pU);//pDim[1]);
dpElement.draw(dim);

pRef -= dDrDist * _ZW;
PLine plAPfeil(vz[0]);
plAPfeil.addVertex(pRef);
plAPfeil.addVertex(pRef + vx[0] * U(91) - _ZW * U(19.5));
plAPfeil.addVertex(pRef + vx[0] * U(91) - _ZW * U(1.3));
plAPfeil.addVertex(pRef + vx[0] * U(221) - _ZW * U(1.3));
plAPfeil.addVertex(pRef + vx[0] * U(221) + _ZW * U(1.3));
plAPfeil.addVertex(pRef + vx[0] * U(91) + _ZW * U(1.3));
plAPfeil.addVertex(pRef + vx[0] * U(91) + _ZW * U(19.5));
plAPfeil.addVertex(pRef);
dpElement.draw(plAPfeil);

pT.vis(2);
pU.vis(2);
	// draw cutting line at mitre in planview
	Display dpMitre(170);
	dpMitre.elemZone(_Element[iEX[0]], 0, 'C');
	PLine plMitreCut(_ZW);
	plMitreCut.addVertex(pT - vxC * U(3) - vyC * U(100));
	plMitreCut.addVertex(pT + vxC * U(3) - vyC * U(100));
	plMitreCut.addVertex(pU + vxC * U(3) + vyC * U(100));
	plMitreCut.addVertex(pU - vxC * U(3) + vyC * U(100));
	plMitreCut.close();
	PlaneProfile ppMitreCut(plMitreCut);
	dpMitre.draw(ppMitreCut, _kDrawFilled);


if (_Beam.length() <=0){
	dpGeneral.color(242);
	dpGeneral.textHeight(U(15));
	dpGeneral.draw(scriptName(), _Pt0, vz[0].crossProduct(_ZW), vz[0],0,-2);
	dpGeneral.draw(_Element[0].number() + " & " + _Element[1].number(), _Pt0, vz[0].crossProduct(_ZW), vz[0],0,-6);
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!M8C"@`H`*`"@`H`*`"@`H
M`*`+$#Y&T]12`EH`IRJ890R]#S5+4:+*L&4$=Z0"T`%`!0`4`%`!0`4`%`!0
M`4`!'IU'2@!1AUZ<'L:0C,FC,4A4].H^E;1=T(CI@%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0!;K$84`%`!0`4`%`!0`4`%`!0`JDJP(ZB@"VI#*"
M.](!LJ>8A7\J:`KV[['*-Z_K3?<HLTA!0`4`%`!0`4`%`!0`4`%`!0`=&]C0
M!'<Q>;'Q]X<BA.SN(S:V$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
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
F`4`.4_(1[C^M)[@+_P`LW^F?U%+JA$-6`4`%`!0`4`%`!0``_]D!
`




#End
