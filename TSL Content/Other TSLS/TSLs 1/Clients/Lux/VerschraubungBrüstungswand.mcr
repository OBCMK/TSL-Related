#Version 7
#BeginDescription
Version 1.5     15.12.2005   AL
   - Extrastiele werden der Zone O ('Z') hinzugefügt.
Version 1.4     30.06.2005   th@hsbCAD.de
   - Richtung für versetzte Wände korrigiert
Version 1.3     Datum: 27.06.2005   AL
  CNC: Bohrungen/Fräsungen werden nicht vom WBZ hergestellt
Version 1.2     Datum: 03.05.2004   AL
   CNC: Bohrungen werden an Weinmann übergeben
Es ist zuerst die Brüstungswand und dann die durchl. Wand anzuklicken!
Verschraubt eine Brüstungswand mit einer durchlaufenden Wand. In der durchlaufenden Wand werden 2 Stiele eingezeichnet.
# Version 1.1 13.02.04 AL
Stiele werden der Gruppe Wand zugeordnet, Stielbreite auf 100 mm geä., Stielfarbe geä.,  Eig. hinzu., Bohrungseig. geä.
# Version 1.0 02.09.03  th@hsb-systems.de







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

// START standard O-type code
if (_bOnInsert){
	String sMsgTxt;
	sMsgTxt = T("Element wählen") + "," + T("<ENTER> um fortzufahren");
	while (1) {
   		PrEntity ssE(sMsgTxt,Element());
    		if (ssE.go()==_kOk) {
			Entity ents[0]; 
			ents = ssE.set();
			for (int i=0; i<ents.length(); i++) 	_Element.append( (Element)ents[i]);
			
    		}
    		else {// no proper selection
    			break; // out of infinite while
		}
	//allow max 2 elements
	if (_Element.length()>=1) break;
    	}
	
	if (_Element.length()<=0) {
		eraseInstance();
		return;
	}
	Element elToUse[0];

	CoordSys cs[0];
	for (int i=0; i<_Element.length(); i++)  elToUse.append(_Element[i]);
	for (int i=0; i<elToUse.length(); i++)  cs.append(elToUse[i].coordSys());
	_Pt0 = cs[0].ptOrg();
	// assign the array of beams of the elment to _Beam
	 _Beam =elToUse[1].beam();
	_Sheet = elToUse[0].sheet();	
	return;
}
// check if TSL is attached to element, if not, do nothing
if (_Element.length()==0) return; // 0 is a valid index now

// use the elToUse element reference further on
Element elToUse[0]; 
for (int i=0; i<_Element.length(); i++)   elToUse.append(_Element[i]);
CoordSys cs[0];
for (int i=0; i<elToUse.length(); i++)   cs.append(elToUse[i].coordSys());
ElemZone elZo0[0];
for (int i=0; i<elToUse.length(); i++)   elZo0.append(elToUse[i].zone(0));
Point3d p0[0];
Vector3d vx[0],vy[0],vz[0];
for (int i=0; i<cs.length(); i++)  {
	p0.append(cs[i].ptOrg());
	vx.append(cs[i].vecX());
	vy.append(cs[i].vecY());
	vz.append(cs[i].vecZ());
}

if (_bOnElementConstructed || _bOnElementRecalc || _bOnRecalc ) {
// assign the array of beams of the element to _Beam
	_Beam = elToUse[1].beam();
	_Sheet = elToUse[0].sheet();
}

if (_bOnElementDeleted){
  _Beam.setLength(0);
}

// Use the stored array of beams instead of requery the element
Beam arBeam[0];
arBeam = _Beam;
Sheet arSheet[0];
arSheet = _Sheet;
// END standard O-type code



//START get length of elements
double dElL[0];
for (int i = 0; i < elToUse.length(); i++) {
	//draw line in middle of zone x: here x = 0
	Line lnMid(elZo0[i].ptOrg() - elZo0[i].dH() * 0.5 * vz[i], vx[i]);
	Point3d pts[] = (elToUse[i].plEnvelope(elZo0[i].ptOrg())) .vertexPoints(TRUE); // take points of pl0
	pts = lnMid.projectPoints(pts); // project the points onto the line.
	pts = lnMid.orderPoints(pts);
	dElL.append( abs(vx[i].dotProduct(pts[0] - pts[(pts.length()-1)])));
}
//END get length of elements

//START find all verical and horizontal beams and sort it from ptOrg____________________________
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


//START get valid beams of element 0______________________________________________________
String arCodes[]={"AE","BE","CE", "IE","JE","KE","LE"};//codes for valid beams
Beam bmAll0[0];
bmAll0 = elToUse[0].beam();
Beam bmV0[0],bmH0Bot,bmH0Top;
for (int i = 0; i < bmAll0.length(); i++) {
	// find endbeams
	String sTokenM = bmAll0[i].name("beamcode").token(0);
	if (arCodes.find(sTokenM)>=0) {// found
		bmV0.append(bmAll0[i]);
		bmV0[bmV0.length()-1].ptCen().vis(bmV0.length()-1);
	}
	else if (bmAll0[i].name("beamcode").token(0) == "U")
		bmH0Bot = bmAll0[i];
	else if (bmAll0[i].name("beamcode").token(0) == "O")
		bmH0Top = bmAll0[i];
}
//END get valid beams of element 0_________________________________________________________

//vector towards element 1

// get outline in planview of wall 0 and 1
PLine plOL0 = elToUse[0].plOutlineWall();
PLine plOL1 = elToUse[1].plOutlineWall();
// collect points of polyline 0
Point3d pOL0[] = plOL0.vertexPoints(TRUE);
Point3d pOL1[] = plOL1.vertexPoints(TRUE);
// calculate the average point for each polylines
Point3d pCenOL0(0,0,0);
for (int i=0; i<pOL0.length(); i++) { pCenOL0 += pOL0[i]; }
pCenOL0 /=pOL0.length();
Point3d pCenOL1(0,0,0);
for (int i=0; i<pOL1.length(); i++) { pCenOL1 += pOL1[i]; }
pCenOL1 /=pOL1.length();

Vector3d vT;
pCenOL1.setZ(pCenOL0.Z());
vT = pCenOL1 - vx[0].dotProduct(pCenOL1 - pCenOL0) * vx[0] - pCenOL0;
vT.normalize();


for (int i = 0; i <bmV.length(); i++) bmV[i].ptCen().vis(i);

//preset amount of drills
int nDrPreset;
if (bmV0.length()<0) return;
double  dHofBm = bmH0Bot.dD(vy[0]) + bmH0Top.dD(vy[0]) + bmV0[0].solidLength();
nDrPreset = (dHofBm) / U(678) +1;

PropDouble dDM0 ( 0, U(16), T("Bohrungsdurchmesser"));
PropDouble dSDM1 ( 1, U(63), T("Sacklochdurchmesser"));
PropDouble dSDepth ( 2, U(25), T("Sacklochtiefe"));
//double dSDepth = U(25);
PropDouble  dAbO(3,U(200), T("Abstand oben"));
PropDouble  dAbU(4,U(300), T("Abstand unten"));
PropInt iDrills ( 0, nDrPreset, "Anzahl Bohrungen");
PropInt nToolIndex(1,0,T("Toolindex"));
String sYN[] = {T("Ja"),T("Nein")};
PropString sGenerateBm(0,sYN,"Stäbe erzeugen",1);
double dTxtH = U(70);

//set ElemThickness
double dElemD[0];
dElemD.append(elToUse[0].dPosZOutlineFront() - elToUse[0].dPosZOutlineBack());
dElemD.append(elToUse[1].dPosZOutlineFront() - elToUse[1].dPosZOutlineBack());

//START set Displaysystem____________________________________________________________________
assignToElementGroup(elToUse[0],TRUE,0,'Z');
Block blSymbol("APfeil");
Display dpGeneral(1);
Display dpModel(1);
dpModel.addHideDirection(_ZW);
Display dpElement(3);
dpElement.addViewDirection(vz[0]);
dpElement.textHeight(dTxtH);
Display dpPlan(7);
dpPlan.addViewDirection(_ZW);
dpPlan.textHeight(dTxtH);
//END set Displaysystem_____________________________________________________________________

//START Zonenindex festlegen
int nZoneIn = 1;
_Pt0 = _Element[0].plOutlineWall().closestPointTo(_Pt0);
//pCenOL1.vis(134);
//pCenOL0.vis(134);
//_Pt0.vis(1);
if (vT.dotProduct(_Pt0 - pCenOL0) > U(1)) nZoneIn = -1;
//int text (vT.dotProduct(_Pt0 - pCenOL0));
//END Zonenindex

//START add Drills and displays_____________________________________________________________
for (int j = 0; j<=1; j++) {
	Point3d pDr = bmV0[j].ptCen() - vy[0].dotProduct( bmV0[j].ptCen() - p0[0])  * vy[0] ;
	pDr = plOL0.closestPointTo(pDr - vT * dElemD[0] );
	pDr = pDr + vy[0] * dAbU; 
	pDr.vis(6);
	Drill dr0 (pDr, pDr + vT * dElemD[0], dDM0/2);
	Drill dr1 (pDr, pDr + vT * dSDepth, dSDM1/2);
      dr0.excludeMachineForCNC(_kAnyMachine);// Bohrung nicht von WBZ
      dr1.excludeMachineForCNC(_kAnyMachine);// Bohrung nicht von WBZ
	ElemDrill elemDr1,elemDr2;
	elemDr1 = ElemDrill(nZoneIn, pDr , vT, dElemD[0] - 2 , dDM0 ,nToolIndex);//Bohrung 16 mm
	elemDr2 = ElemDrill(nZoneIn, pDr  , vT, dSDepth , dSDM1 , nToolIndex);//Sackloch 60 mm

	CoordSys csT;
	double dMaxDist = (dHofBm - dAbU -dAbO) / (iDrills-1);
	csT.setToTranslation(dMaxDist*vy[0]);
	for (int i = 0; i <iDrills; i++) {
		bmV0[j].addTool(dr0);
		bmV0[j].addTool(dr1);
		_Element[0].addTool(elemDr1);
		_Element[0].addTool(elemDr2);
		for (int j = 0; j < arSheet.length(); j++) {
			arSheet[j].addTool(dr0);
			arSheet[j].addTool(dr1);
		}
		dr0.transformBy(csT);
		dr1.transformBy(csT);
	elemDr1.transformBy(csT);
	elemDr2.transformBy(csT);
	}
	Point3d pB = pDr + vy[0] * (iDrills-1) * dMaxDist;
	if (_PtG.length() < 2) _PtG.append( pB  - vT * U(200) + vx[0] * U(60));
	dpGeneral.draw(blSymbol, pB, vT, vx[0], vy[0]);
	dpPlan.draw(iDrills + "x",_PtG[j] ,vx[0],nZoneIn*vT,0,1);
	if (nZoneIn == 1) dpElement.draw(iDrills + "x durchbohren v.d.S.",_PtG[j] ,vy[0], -vx[0],-1,0);
	else {dpElement.color(4);
		dpElement.draw(iDrills + "x durchbohren geg.",_PtG[j] ,vy[0], -vx[0],-1,0);}
}
//END add Drills and displays_______________________________________________________________

//START project all centerpoints to axis of elem1_____________________________________________
Point3d pAxis1 = elZo0[1].ptOrg() + 0.5 * elZo0[1].dH() * elZo0[1].vecZ();
pAxis1.vis(4);
Line lnAxis1 (pAxis1, vx[1]);
Point3d pPA0[0];//points of el0 projected to axisline
Point3d pPA1[0];//points of el1 projected to axisline
for (int i = 0; i<bmV.length(); i++) {
	pPA1.append(lnAxis1.closestPointTo( bmV[i].ptCen()));
	pPA1[pPA1.length()-1].vis(pPA1.length());
}
for (int i = 0; i<bmV0.length(); i++) {
	pPA0.append(lnAxis1.closestPointTo( bmV0[i].ptCen()));
	pPA0[pPA0.length()-1].vis(pPA0.length());
}
//END  project all centerpoints to axis of elem1________________________________________________

//START generate Beams___________________________________________________________________
double dBmWidth = U(100);
Beam bmTmp;
PropInt bBeamInserted(9,0);
if (sGenerateBm == sYN[0]) {
	bBeamInserted.set(0);
	sGenerateBm.set(sYN[1]);
}
for (int i = 0; i<pPA1.length();i++) {
	for (int j = 0; j<pPA0.length();j++) {
		if (bBeamInserted <= j +1){
			bmTmp.dbCreate(pPA0[j] + bmH0Bot.dD(vy[1]) * vy[1], vy[1], vx[1], vz[1], bmV[0].solidLength(), dBmWidth, elZo0[1].dH(),1,0,0);
			bmTmp.setColor(40);
			bmTmp.setSubLabel("tslExtrastab");
			bmTmp.setMaterial(bmV[0].name("material"));
			bmTmp.assignToElementGroup(elToUse[1], TRUE,0,'Z'); // AL --> Stiel der Gr. durchl. Wand hinzu
			_Beam.append(bmTmp);
			bBeamInserted.set(j+2);
		}
	}
}
//END generate Beams______________________________________________________________________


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
M!0`4`%`!0`Y/OCZTGL-;EFLC0*`"@`H`@K0@*`&MUIH3&TQ!0!<7[H^E8O<Y
MWN+2$%`!0!%+]X?2KCL:1V(FZ52+0RJ*+2_='TK)FB%I#"@`H`BD^]^%6B6,
M;I5(D93$2Q0/(,]%]34RFD!*!'%]T;V'\1_I4:RW&-9F8Y8YII)`)3`<B,_W
M1^-2VD`[$:=3O/H.E+5^0#7D9SR?PII)`-J@(*L04`%`!0`4`%`!0`4`%`!0
M`4`%`!0`Y/OCZTGL-;EFLC0*`"@`H`@K0@*`&MUIH3&TQ!0!<7[H^E8O<YWN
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
E`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`#_V0H`
`







#End
