#Version 7
#BeginDescription
Version 1.2    Datum 05.04.2004    th@hsb-systems.de
   Bezugshöhen mit RFB und FFB angepaßt
   Griff für Bemassung ergänzt
Version 1.1    Datum 27.02.2004    Author: TH
   Beschriftung RFB und FFB geändert
Version 1.0    Datum 15.10.2003    Author: TH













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
// basics and props
	U(1,"mm");
	int iXfach[] = {0,1,2,3,4,5};
	PropInt iAnz(0,iXfach,"Anzahl",1);
	String sA1[] = {"vertikal", "horizontal"};
	PropString sOrient (0,sA1,"Ausrichtung");
	String sSchalter[] = {"Steckdose","Ausschalter","Serienschalter","Wechselschalter",
		"Kreuzschalter","Taster","Telefon","Antenne","Leuchte allgemein",
		"Raumthermostat","Jalousiemotor-Schalter","Jalousie-Motor",
		"Ausschalter beleuchtet","Dimmer","Taster beleuchet"};
	PropString sTyp (1,sSchalter,"Installation");
	String sA2[] = {"unten und oben","unten", "oben","keine"};
	PropString sTool (2,sA2,"Fräsung",1);
	String sA3[] = {"BEM10","BEM15","BEM20","BEM25","BEM33","BEM50"};
	PropString sBem(3,sA3,"Bemassungsstil",3);
	PropString sExtraText(4,"","Extratext");
	String sA4[] = {"Links","Mitte","Rechts"};
	PropString sTextAlign(5,sA4,"Textausrichtung",2);
	String sA5[] = {"Ja","Nein"};
	PropString sShowSym(6,sA5,"in Elementansicht zeigen",0);
	int nTextAlign;
	if (sTextAlign == sA4[0]) nTextAlign = -1;
	if (sTextAlign == sA4[1]) nTextAlign = 0;
	if (sTextAlign == sA4[2]) nTextAlign = 1;

	//height of install
	double  arInstH[]={U(0),U(300), U(450),U(1100),U(1250),U(2050),U(2450)};
	double InstH;
	PropDouble InstSonderH(1,0,T("Sonderhöhe"));
	PropDouble InstStandardH;
	PropDouble dRFB(3,U(0),T("RFB"));
	if (InstSonderH==0)
		InstStandardH=PropDouble (0,arInstH,T("Höhe der Installation"),1);
	if (InstSonderH==0)InstH=InstStandardH;
	else InstH=InstSonderH;
	PropDouble dOK_FFB(2,U(160),T("OK FFB"));

	PropDouble InstDM(4,U(68),T("Durchmesser Installation"));
	PropDouble dTDrill (5, U(40),T("Tiefe Dose"));
	PropDouble InstAb(6,U(71),T("Achsmaß Dose"));
	//PropDouble BMill (7, U(50),T("Breite Schlitz"));
	double BMill =U(60);
	PropDouble TMill (8, U(30),T("Tiefe Schlitz"));
	PropDouble dSymbolAbst(9,U(150),T("Abstand Symbol"));
	PropDouble dSymbolScale(10,1,T("Skalierung Symbol"));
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
	Element elToUse[0];

	CoordSys cs[0];
	for (int i=0; i<_Element.length(); i++)  elToUse.append(_Element[i]);
	for (int i=0; i<elToUse.length(); i++)  cs.append(elToUse[i].coordSys());
	
	// assign the array of beams of the elment to _Beam
	 _Beam =elToUse[0].beam();
	//START optional point selection
	sMsgTxt= T("Einfügepunkt der Installation wählen");
	_Pt0 = getPoint(sMsgTxt);
	sMsgTxt= T("Bezugspunkt der Bemassung wählen");
	_PtG.append(getPoint(sMsgTxt));
	
//_PtG[1] = pl0.closestPointTo(_PtG[1]) + vzE * dSymbolAbst;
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





// get outline in planview of wall 0
	PLine pl0 = elToUse[0].plOutlineWall();

// collect points of polyline 0
	Point3d pPl0[] = pl0.vertexPoints(TRUE);

// calculate the average point for each polylines
	Point3d pCenPl0(0,0,0);
	for (int i=0; i<pPl0.length(); i++) { pCenPl0 += pPl0[i]; }
	pCenPl0 /=pPl0.length();

//move pt0 to outer edge of polyline
	_Pt0=pl0.closestPointTo(_Pt0);
	Point3d pE0=_Pt0 + cs[0].vecY() * (InstH + dOK_FFB);
	pE0.vis(3);

//calculate vector to outside of installation
	Vector3d vzE =  _Pt0 -pCenPl0;
	vzE = vzE - vzE.dotProduct(cs[0].vecX()) * cs[0].vecX();
	vzE.normalize();
	vzE.vis(_Pt0,3);

// check side of elektra
	int bIsOnIconSide;
	if (vzE.isCodirectionalTo(cs[0].vecZ())) bIsOnIconSide=1;
	else bIsOnIconSide=-1;





	_Beam = elToUse[0].beam();
	_Sheet = elToUse[0].sheet();
	if (_Beam.length() <= 0) return;

	if (_bOnElementDeleted){
  		_Beam.setLength(0);
  		_Sheet.setLength(0);
	}

// Use the stored array of beams instead of requery the element
	Beam arBeam[0];
	arBeam = _Beam;
	Sheet arSheet[0];
	arSheet = _Sheet;



// find thickness of zone
	double dSheetD=0;
	int nDrawZone=0;
	for (int i=1; i<=5; i++) {
		dSheetD =dSheetD +elToUse[0].zone(bIsOnIconSide*i).dH();
		if ( elToUse[0].zone(bIsOnIconSide*i).dH() > 0 ) nDrawZone = i;
	}

	assignToElementGroup(elToUse[0],TRUE,0,'E');

	Point3d p00;
	Vector3d vOff;
	Display dpPoly(142);
	if (sOrient == "horizontal") vOff = cs[0].vecX();
	else  vOff = cs[0].vecY();
	p00 = pE0 - vOff * InstAb * (iAnz-1)/2;
	for ( int i = 1; i <= iAnz; i++) {
	//dp.elemZone(_Element[0],1,'Z');
	p00.vis(2);
	
	//START display a polyline
	PLine pl2(cs[0].vecZ());
	pl2.addVertex(p00+cs[0].vecX()*0.5*InstDM,1);
	pl2.addVertex(p00-cs[0].vecX()*0.5*InstDM,1);
	pl2.addVertex(p00+cs[0].vecX()*0.5*InstDM,1);
	dpPoly.draw(pl2);
	dpPoly.addViewDirection(vzE);
	if (i == 1) dpPoly.draw("h=" + (InstH + dOK_FFB - dRFB), 
		p00 + (bIsOnIconSide * vx[0] + vy[0]) * InstDM, bIsOnIconSide * vx[0], vy[0],1,1);
	//END

	Drill dr0(p00, p00 - vzE * dTDrill, InstDM / 2);
	dr0.excludeMachineForCNC(_kAnyMachine);
	for ( int j = 0; j < arSheet.length(); j++) arSheet[j].addTool(dr0);
	for ( int j = 0; j < arBeam.length(); j++) arBeam[j].addTool(dr0);
	//ElemDrill InstDrill(1, p00, -vz, dSheetD,0);
	//_Element[0].addTool(InstDrill);
	p00 = p00 + vOff * InstAb;
}



//Milling wirechase
	Point3d pBc0;
	pBc0 = _Pt0 - vzE * vzE.dotProduct(_Pt0 - p0[0]);
	double dExtraVertOffset;
	int nNumWirechase = 1;
	//no nailing plines
	PLine plNoNail[0];

	//vertical milling to mid of top inst
		if (sOrient == "vertikal") dExtraVertOffset = 0.5 * (iAnz-1) * InstAb;
	//horizontal milling
		else
			if (iAnz > 1)	{

				// change presettings for two canals
				nNumWirechase = 2;
				BMill = U(30);
				pBc0 = pBc0 - vx[0] * 0.5 * (iAnz-1) * InstAb;

				// add horizontal wirechase
					Point3d pBc1 = pBc0 - vx[0] * 0.5 * BMill + vy[0] * (InstH + dOK_FFB);

				// pline for nonail
					PLine plHor(vzE);
					plHor.addVertex(pBc1 - vy[0] * 0.5 * BMill);
					plHor.addVertex(pBc1 + vy[0] * 0.5 * BMill);
					plHor.addVertex(pBc1 + vx[0] * ((iAnz-1) * InstAb + BMill) + vy[0] * 0.5 * BMill);
					plHor.addVertex(pBc1 + vx[0] * ((iAnz-1) * InstAb + BMill) - vy[0] * 0.5 * BMill);
					plHor.close();
					plNoNail.append(plHor);

				// tooling for beams
					BeamCut bc1(pBc1, vx[0], vy[0], vzE, (iAnz-1) * InstAb + BMill, BMill, TMill,1,0,-1);
					int nBeams = bc1.addMeToGenBeamsIntersect(arBeam);
					if (_bOnDebug) MetalPart mpTest1(pBc1, vx[0], vy[0], vzE, (iAnz-1) * InstAb + BMill, BMill, TMill,1,0,-1);
			}
			
	if ( sTool != "keine") {
		double dLengthCanal;

		// determine canal length
			if (sTool == "unten") dLengthCanal = InstH + dOK_FFB + dExtraVertOffset ;
			else if (sTool == "oben") {
				pBc0 = pBc0 + vy[0] * (InstH + dOK_FFB - dExtraVertOffset );
			}

		for (int i = 0; i < nNumWirechase; i++) {
			if (sTool != "unten") {
				Point3d pInter[0];
				Body bdInter ( pBc0 , vy[0], vzE, vx[0], U(10000), U(1000), U(60),0,0,0);
				//find intersection with temp body
				for (int j = 0; j < arBeam.length(); j++)
					if (bdInter.hasIntersection(arBeam[j].envelopeBody()) && !arBeam[j].vecX().isParallelTo(vy[0])){
						Line lnY(pBc0, vy[0]);
						Plane pnInter(arBeam[j].ptCen(), arBeam[j].vecD(vy[0]));

						pInter.append(lnY.intersect(pnInter, 0.5 * arBeam[j].dD(vy[0])));
						
					}
				pInter = Line(pBc0, -vy[0]).orderPoints(pInter);
				pInter[0].vis(3);
				if (sTool == "oben") dLengthCanal = vy[0].dotProduct(pInter[0]- pE0);
				else dLengthCanal = vy[0].dotProduct(pInter[0]- _Pt0);
			}	
						
	
			// pline for nonail
				PLine plVer(vzE);
				plVer.addVertex(pBc0 - vx[0] * 0.5 * BMill);
				plVer.addVertex(pBc0 - vx[0] * 0.5 * BMill + vy[0] * dLengthCanal);
				plVer.addVertex(pBc0 + vx[0] * 0.5 * BMill + vy[0] * dLengthCanal);
				plVer.addVertex(pBc0 + vx[0] * 0.5 * BMill);
				plVer.close();
				plNoNail.append(plVer);	

			// the wirechase itself	
			BeamCut bc0(pBc0,vy[0],vx[0],-vzE,dLengthCanal,BMill,TMill,1,0,1);
			if (_bOnDebug) MetalPart mpTest0(pBc0,vy[0],vx[0],-vzE,dLengthCanal,BMill,TMill,1,0,1);
			int nBeams = bc0.addMeToGenBeamsIntersect(arBeam);
			pBc0 = pBc0 + vx[0]  * (iAnz-1) * InstAb;
		}
	}
	pBc0.vis(7);


	//add no nailareas
	for (int i = 0; i < plNoNail.length(); i++){
		ElemNoNail elNoNail(1, plNoNail[i]);
		elToUse[0].addTool(elNoNail);	
	}



//Visualisation
Block blSymbol(sTyp);

//offset Grip
//_PtG[1] = pl0.closestPointTo(_PtG[1]) + vzE * dSymbolAbst;
if (_PtG.length() < 2) _PtG.append(_Pt0 + vz[0] * U(150)* bIsOnIconSide);
if (_PtG.length() < 3) _PtG.append(_Pt0 + vy[0] * (InstH + dOK_FFB));

CoordSys csRot;
csRot.setToRotation(bIsOnIconSide * 90,vx[0],_Pt0);

Display dpModel(142);
dpModel.addHideDirection(vzE);
//_PtG[1] = _PtG[1] - vy[0].dotProduct(p0[0] - _PtG[1]) * vy[0];
_PtG[1].setZ(p0[0].Z());

dpModel.draw(blSymbol,_PtG[1],bIsOnIconSide * dSymbolScale * vx[0],
	           -bIsOnIconSide * dSymbolScale * vz[0],dSymbolScale * vy[0]);

Display dpPlan(1);
dpPlan.addViewDirection(_ZW);
dpPlan.addHideDirection(vzE);
dpPlan.addHideDirection(-vzE);
dpPlan.dimStyle(sBem);
//dpPlan.textHeight(U(40));
dpPlan.draw("n=" + iAnz + " h=" + (InstH),
		_PtG[1] - vzE * U(10) - vx[0] * U(10) * nTextAlign * bIsOnIconSide, 
		-bIsOnIconSide * dSymbolScale * vx[0],
		bIsOnIconSide * dSymbolScale * vz[0],
		nTextAlign,-1);
dpPlan.draw(sExtraText,
		_PtG[1] - vzE * U(110) - vx[0] * U(10) * nTextAlign * bIsOnIconSide, 
		-bIsOnIconSide * dSymbolScale * vx[0],
		bIsOnIconSide * dSymbolScale * vz[0],
		nTextAlign,-1);
PLine plTxt(_Pt0, _Pt0 + vzE * 0.1 * dSymbolAbst, _PtG[1] - vzE * U(100),
		 _PtG[1] );
dpPlan.draw(plTxt);

Display dpElement(1);
if (sShowSym == sA5[0]) {
	dpElement.addViewDirection(vzE);
	dpElement.dimStyle(sBem);
	dpElement.elemZone(elToUse[0],0,'Z');//nDrawZone * bIsOnIconSide,'Z');
	//dpElement.draw(blSymbol,_PtG[2] - vy[0] * dSymbolAbst,bIsOnIconSide * dSymbolScale * vx[0],
	//           dSymbolScale * vy[0],dSymbolScale * vz[0]);
	//plTxt.transformBy(csRot);
	//dpElement.draw(plTxt);
}
Display dpDimXZ(1);
double test = bIsOnIconSide * nDrawZone;
dpDimXZ.elemZone(elToUse[0],bIsOnIconSide * nDrawZone,'Z');
dpDimXZ.dimStyle(sBem);
dpDimXZ.addViewDirection(vzE);
Point3d pdimXZ[] = {pE0, _PtG[0]};
DimLine dlXZ (_PtG[2], bIsOnIconSide * vx[0],  vy[0]);
Dim dimXZ (dlXZ,pdimXZ,"<>","<>",_kDimDelta);
dpDimXZ.draw(dimXZ);


for (int i = 0; i< _PtG.length(); i++) _PtG[i].vis(i);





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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*WWC]:2*EN_4
M2F2%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`:
M>!Z"LK&-D&!Z"BP608'H*+!9!@>@HL%D&!Z"BP608'H*+!9!@>@HL%D&!Z"B
MP608'H*+!9!@>@HL%D&!Z"BP608'H*+!9!@>@HL%D&!Z"BP608'H*+!9!@>@
MHL%D&!Z"BP608'H*+!9!@>@HL%D&!Z"BP608'H*+!9!@>@HL%D&!Z"BP608'
MH*+!9!@>@HL%D&!Z"BP608'H*+!9!@>@HL%D&!Z"BP608'H*+!9!@>@HL%D&
M!Z"BP608'H*+!9!@>@HL%D&!Z"BP608'H*+!9!@>@HL%D&!Z"BP608'H*+!9
M!@>@HL%D&!Z"BP608'H*+!9!@>@HL%D&!Z"BP608'H*+!9!SZ"@-0Y]!0&H<
M^@H#4.?04!J'/H*`U#GT%`:ASZ"@-0Y]!0&H<^@H#4.?04!J'/H*`U#GT%`:
MASZ"@-0Y]!0&H<^@H#4.?04!J'/H*`U#GT%`:ASZ"@-0Y]!0&H<^@H#4.?04
M!J'/H*`U#GT%`:ASZ"@-0Y]!0&H<^@H#4.?04!J'/H*`U#GT%`:ASZ"@-0Y]
M!0&H<^@H#4.?04!J'/H*`U#GT%`:ASZ"@-0Y]!0&H<^@H#4.?04!J'/H*`U#
MGT%`:ASZ"@-0Y]!0&H<^@H#46F`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!M/J/R
MI&GLWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LW
MW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4
M?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'L
MWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?
M4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'
MLWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:
M?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0
M'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#:?4?E0'LWW#
M:?4?E0'LWW'4C0*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
6`*`"@`H`*`"@`H`*`"@`H`*`"@#_V0`H
`


#End
