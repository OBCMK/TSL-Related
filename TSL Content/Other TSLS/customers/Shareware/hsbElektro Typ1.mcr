#Version 7
#BeginDescription
Version 1.41   23.01.2007   th@hsbCAD.de
   - bugFix
Version 1.40    23.01.2007   th@hsbCAD.de
   - bugFix
Version 1.39    22.01.2007   th@hsbCAD.de
   - neue Option ' Leitungsführung gegenüberliegend'
Version 1.38    17.11.2006   th@hsb-systems.de
   - CNC Bearbeitungen deaktiviert
Version 1.37    04.04.2005   th@hsb-systems.de
   - automatische Vermassung auch bei Option 'Kabelführung versetzen'
Version 1.36    18.02.2005   th@hsb-systems.de
   - Darstellung Dosentiefe auch in Planansicht
   - Lesbarkeit der Beschriftung in Planansicht verbessert
   - Richtung CNC Bohrung korrigiert
Version 1.35    16.02.2005   th@hsb-systems.de
   - dynamischer Bemassungstext für Planansicht unterdrückt
Version 1.34    16.02.2005   th@hsb-systems.de
   - Bemassungstext in Elementansicht passt auch bei gespiegelten
     Plänen lesbar
   - CNC Ausgabe möglich
Version 1.33    01.02.2005   th@hsb-systems.de
   - automatische Vermassung über TSL 'LayoutBemassung' möglich
     (Option Bemassungsobjekt = tslFilter, Filtername = hsbElektro Typ1,
     optional Beschreibungs-Alias = Elektro)
Version 1.32    21.01.2005   th@hsb-systems.de
   - Text in Planansicht frei verschiebbar
Version 1.31    11.01.2005   th@hsb-systems.de
   - Speicherung der letzten Eingabewerte unabhängig von Einheiten (metrisch)
Version 1.3    13.12.2004   th@hsb-systems.de
   - Speicherung der letzten Eingabewerte für VB Interface
Version 1.2    13.12.2004   th@hsb-systems.de
   - Darstellung der Installation auf gewählte Zone begrenzt (Infolayer Zone)
Version 1.1    25.11.2004   th@hsb-systems.de
   - Texthöhe abhängig von Bemassungsstil 'AEC Bemassung 1-50'
Version 1.0    26.10.2004   th@hsb-systems.de
   erzeugt Elektroinstallationen












#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 39
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
*  hsb SYSTEMS gmbh
*  Germany
*
*  The program may be used and/or copied only with the written
*  permission from hsb SYSTEMS gmbh, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Thorsten Huck 070123
* Change:  1.41
*
*/
U(1,"mm");

// list of installtion types == blocknames
	String sInstList[]={"","Steckdose", "Ausschalter", "Wechselschalter", "Serienschalter", "Kreuzschalter", 
		"Ausschalter + Orientierungslicht", "Ausschalter + Kontrolllicht", "Taster", "Klingeltaster", "Rolloschalter",
		"Telefon", "Antenne", "CAT5", "Twin", "Lautsprecher", 
		"Herdanschluss", "Geschirrspüler", "Waschmaschine", "Raumthermostat","Rollo",
		"Haustüröffner", "Fensterkontakt",
		"Wandauslass", "Sprechanlage", "Gong", "Bewegungsmelder", "baus Lampe mit BW", "baus Lampe mit BW + Taster"};

// props

	PropDouble dHeight(0, U(400), T("Height of Installation"));

	PropString s0(0,sInstList,T("Installation 1"));
	PropString s1(1,sInstList,T("Installation 2"));
	PropString s2(2,sInstList,T("Installation 3"));
	PropString s3(3,sInstList,T("Installation 4"));
	PropString s4(4,sInstList,T("Installation 5"));

	String sAllInsts[] = {s0,s1,s2,s3,s4};

	String sArMill[] = {T("Bottom"),T("Both"),T("Top"),T("Kabelführung versetzen"), T("none")};
	PropString sMill(5,sArMill,T("Milling"));
	PropDouble dMillWidth(1,U(60),T("Width of milling"));
	PropDouble dMillDepth(2,U(30),T("Depth of milling"));
	PropDouble dDiam(3,U(68),T("Diameter"));
	PropDouble dDepthInst(4,U(68),T("Tiefe Installation"));

	String sArOrient[] = {T("horizontal"),T("vertical")};
	PropString sOrient(6,sArOrient,T("Allignment"));
	String sArNY[] = { T("|No|"), T("|Yes|")};
	PropString sMillOpposite(7,sArNY,T("Milling on opposite side"));
	
	double dInstOffset = U(72);

	PropDouble dDepthCNC(5,U(70),T("Depth CNC"));
	PropInt nToolingIndex(2,1,T("Tooling index"));



	PropInt nDigits(0,2,T("Digits"));
	PropInt nColor(1,140,T("Color"));

// on insert
	if (_bOnInsert){
	//if (!_Map.hasInt("bTslInserted")){
		//reportMessage("\nsetting");
		//_Map.setInt("bTslInserted", TRUE);
		showDialog();
		_Element.append(getElement(T("Select element")));
		_Pt0 = getPoint(T("Select insertion point"));
	}

// write props to xml
	if (!_Map.hasInt("bXMLWritten")){
		Map mapOut;
		mapOut.setDouble("dHeight",dHeight,_kLength);
		mapOut.setDouble("dMillWidth",dMillWidth,_kLength);
		mapOut.setDouble("dMillDepth",dMillDepth,_kLength);
		mapOut.setDouble("dDepthInst",dDepthInst,_kLength);
		mapOut.setDouble("dDiam",dDiam,_kLength);
		mapOut.setDouble("dUnit",1);		
		mapOut.setInt("nDigits",nDigits);
		mapOut.setInt("nColor",nColor);
		mapOut.setString("s0",s0);
		mapOut.setString("s1",s1);
		mapOut.setString("s2",s2);
		mapOut.setString("s3",s3);
		mapOut.setString("s4",s4);
		mapOut.setString("sMill",sMill);
		mapOut.setString("sOrient",sOrient);
		mapOut.writeToXmlFile(_kPathHsbInstall + "\\vb\\hsbElektro Typ1.xml");
	_Map.setInt("bXMLWritten",TRUE);
	}



// declare standards
	Element el = _Element[0];
	/*if (!el.bIsValid()) {
		reportMessage("\n" + T("No element found, TSL will be removed"));
		eraseInstance();
		return;
	}*/

	CoordSys cs;
	Point3d p0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	p0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();


// adjust color if needed
	if (nColor < 0 || nColor > 255) nColor.set(140);

	
// relocate _Pt0
	_Pt0.setZ(p0.Z());
	PLine plOL = el.plOutlineWall();
	_Pt0 = plOL.closestPointTo(_Pt0);
	_Pt0.vis(8);


// define installation vector and offset to zone 0
	Vector3d vzE = vz;
	double dOffsetZone0;
	int nSide=1;
	if (vz.dotProduct(_Pt0 - p0) < 0){
		vzE = - vzE;
		dOffsetZone0 = el.dPosZOutlineBack() + el.zone(0).dH();
		nSide = -1;
	}
	else
		dOffsetZone0 = el.dPosZOutlineFront();



// some ints
	int nNumInst;
	for (int i = 0; i < sAllInsts.length(); i++)
		if ( sAllInsts[i] != "")
			nNumInst ++;

	int nMillType;
	for (int i = 0; i < sArMill.length(); i++)
		if ( sArMill[i] == sMill)
			nMillType = i-1;
	
	// outmost zone
	int nZone;
	for (int i = 1; i < 6; i++)
		if (el.zone(nSide * i).dH() > 0)
			nZone = nSide * i;


// append grip for guideline
	if (_PtG.length() <= 0)
		_PtG.append(_Pt0 + vzE * U(100));

// relocate grip if insertion moved
   double dxE;
	dxE = vx.dotProduct(_Pt0 - _PtG[0]);
	Vector3d vxE = vx;
	if (dxE > 0)
		vxE = -vxE;
	vxE.vis(_PtG[0],21);
	if (_kNameLastChangedProp == "_Pt0")
		_PtG[0] = _Pt0 + vzE * U(100) - vx * dxE;


// define point of installation
	Point3d ptInst = _Pt0 - vz * dOffsetZone0 + vy * dHeight;
	ptInst.vis(2);


// collect beams & sheets
	Beam bm[0];
	bm= el.beam();
	Sheet sh[0];
	sh= el.sheet();	

// declare Display for elementview
	Display dpElement(nColor);
	dpElement.addHideDirection(vy);
	dpElement.dimStyle("Bemassung 1-25");
	dpElement.elemZone(el,nZone, 'I');	
// Display
	Display dpPlan(nColor);
	dpPlan.addViewDirection(vy);
	dpPlan.dimStyle("Bemassung 1-25");
	//dpPlan.textHeight(U(100));
	dpPlan.elemZone(el,0, 'I');	
	

// diplay drills
	Vector3d vyE = vy;
	if (sOrient == sArOrient[0])
		vyE = vx;
	Point3d ptDrill = ptInst + nSide * vzE * dOffsetZone0 - ((double)nNumInst-1)/2 * vyE * dInstOffset;
	for ( int i = 1; i <= nNumInst; i++) {		
		Body bdDose ( ptDrill, ptDrill - vzE * dDepthInst, dDiam/2);
		dpElement.draw(bdDose);
		dpPlan.draw(bdDose);
		Drill dr( ptDrill, ptDrill - vzE * dDepthInst, dDiam/2);
		//ElemDrill elemDr(nZone, ptDrill, -vzE ,  dDepthCNC,  dDiam, nToolingIndex);// 17.11.2006
		//el.addTool(elemDr);// 17.11.2006
		ptDrill.transformBy(vyE * dInstOffset);
		dr.addMeToGenBeamsIntersect(bm);
		dr.addMeToGenBeamsIntersect(sh);

	}



// define milling
	int nMillOpp = sArNY.find(sMillOpposite);
	Vector3d vzEBc = vzE;
	Point3d ptBc = ptInst;
	if (nMillOpp){
		vzEBc *=-1;
		ptBc = ptBc + vzEBc * el.dBeamWidth();
	}
	ptBc.vis(1);
	BeamCut bc0(ptBc , vy , vx, vzEBc , U(20000), dMillWidth, dMillDepth * 2, nMillType, 0, 0);
	BeamCut bc1;
		if (_PtG.length() <= 1)
			_PtG.append(_Pt0 + vx * U(400));
	if(nMillType == 2){
		// add another grip

		bc0.transformBy(-vy * U(20000) + vx * vx.dotProduct(_PtG[1] - _Pt0));

		bc1 = BeamCut(ptBc , vy , vx, vzEBc , U(20000), dMillWidth, dMillDepth * 2, -1, 0, 0);
	}

	
// add tools to beams
	if (nMillType != 4) // none
		for (int i = 0; i < bm.length(); i++){
			bm[i].addTool(bc0);
			if(nMillType == 2)
				bm[i].addTool(bc1);
		}
	
// collect points on ptIns
	Point3d ptEnvelope[0];
	ptEnvelope = el.plEnvelope().intersectPoints(ptInst, vy);
	Line(ptInst, vy).orderPoints(ptEnvelope);


// define pline for tubes
	PLine pl(vz);
	if (nMillType == -1 || nMillType == 1)
		pl.addVertex(ptInst);
	if (nMillType == 0 || nMillType == 1 || nMillType == 2)
		if (ptEnvelope.length() > 0)
			pl.addVertex(ptEnvelope[ptEnvelope.length() -1]);
	if (nMillType <= 0 || nMillType == 2)
		if (ptEnvelope.length() > 0)
		  pl.addVertex(ptEnvelope[0]);

	if (nMillType == 2){
		pl.transformBy(vx * vx.dotProduct(_PtG[1] - _Pt0));
		pl.addVertex(_Pt0 - vz * dOffsetZone0);
		pl.addVertex(ptInst);
	}


// Display for elementview
	//dpElement.textHeight(U(100));	

	dpElement.draw(pl);

	// text instheight
	  String sVText ;
	  sVText.formatUnit(dHeight,2,nDigits);
	  if (_PtG.length() <= 2)
		_PtG.append(ptInst + (vx + vy) * dDiam);
	  if (_PtG.length()>2)
		dpElement.draw(T("h=") + sVText,_PtG[2] ,vx,vy,1,1,_kDevice );





	// guideline
	  PLine plHilf(_Pt0, _PtG[0]);
	  dpPlan.draw(plHilf);

	// text instheight
	  String sHText ;
	  sHText.formatUnit(dHeight,2,nDigits);
	  if (_PtG.length() < 4)
		_PtG.append(_PtG[0] + vxE * dInstOffset);
	  	dpPlan.draw(sHText,_PtG[3] ,nSide * vx,-vzE,nSide,0,_kDevice);

	// draw blocks
	  Vector3d vxBlock = vx;
		double dScaleFactor = 1.6;
	  Point3d ptBlock = _PtG[0];
	  if (sOrient ==	 sArOrient[1])
		vxBlock = vzE;
	  else
		ptBlock.transformBy(- vxBlock * (nNumInst -1)/2 * dInstOffset * dScaleFactor);
	  for (int i = 0; i < sAllInsts.length(); i++){
		if ( sAllInsts[i] != ""){
			Block bl0(sAllInsts[i]);
			dpPlan.draw(bl0,ptBlock, nSide * vxE,-vzE,vy);
			ptBlock.transformBy(vxBlock * dInstOffset * dScaleFactor);
		}
	  }

// assigning
	assignToElementGroup(el,TRUE,0,'E');


	for (int i = 0; i < _PtG.length(); i++)
		_PtG[i].vis(i);

// assign dim points to map to achieve dims with layoutbem
	_Map.setPoint3d("ptExtraDim0",ptInst);
	if (sMill == sArMill[3])
		_Map.setPoint3d("ptExtraDim1",_PtG[1]);
	else
		_Map.setPoint3d("ptExtraDim1",ptInst);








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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`.C_UB_44G
ML-;ERL34A;[Q^M6B!*8!0!:@_P!4*QEN!)4@%`!0`4`%`!0`4`-?[M-;C1$>
M`:LH@K0@*`"@"XG"+]*P>X#J0!0`4`%`!0`4`%`#).U4BD1.<*:M;C9#5D!0
M`JC+`>II/8"[6`!0`4`%`!0`4`%`!0!')U`JD4C.KI,@H`*`"@`H`?",RKFI
MEL..Y;K(U(*T("@`H`MQ#$:_2L9;@/J0"@`H`*`"@`H`*`&2?=_&J0T1.<*:
MI;E,AK0@*`"@"]7.`4`%`!0`4`%`!0`4`1R=0*I%(BD/RU:W!D562%`#XAF1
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
/4`%`!0`4`%`!0`4``/_9
`













#End
