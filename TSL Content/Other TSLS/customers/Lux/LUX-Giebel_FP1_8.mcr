#Version 7
#BeginDescription
/// Version 1.11   05.12.08   th@hsbCAD.de
///    - Datenexport Zeitvorgabe







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 11
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt Futterhölzer und Schnitte für Fußpunkt 1 und 8

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 1.11   05.12.08   th@hsbCAD.de
///    - Datenexport Zeitvorgabe
/// Version 1.10    14.03.2007    AL
///    - Material "S10_NH" berichtigt.
/// Version 1.09    01.07.2005    th@hsb-systems.de
///    - Schnittlinie in Elementlayout sichtbar
/// Version 1.08    30.06.2005    th@hsb-systems.de
///    - neue Optionen 'Bauteile schneiden' und 'Ständer an FP löschen'
///      bei FP8 werden die Ständer als Vorgabe nicht gelöscht, der FP-Schnitt wird
///      als Vorgabe nur visuell dargestllt aber nicht auf die BT angewendet.
/// Version 1.07    03.03.2005    th@hsb-systems.de
///    - Fehlerbehandlung verbessert
/// Version 1.06    25.02.2005    th@hsb-systems.de
///    - Zuordnung zur Elementgruppe bei unberechneten Elementen verbessert
/// Version 1.05    17.02.2005    th@hsb-systems.de
///    - bugFix
/// Version 1.04    17.02.2005    th@hsb-systems.de
///    - vertikale Stäbe im Bereich des Überhangs werden automatisch gelöscht
/// Version 1.03    02.12.2004    th@hsb-systems.de
///    - 'ptExtraDim<n>' für die Auswertung von Bemassungen ergänzt
/// Version 1.02    19.11.2004    th@hsb-systems.de
///    - tslFilter-Bemassung ergänzt
/// Version 1.01    21.10.2004    th@hsb-systems.de
///    - erzeugt optional auch Fußpunkt 8
/// Version 1.0    15.10.2004    th@hsb-systems.de
///    - erzeugt Futterhölzer und Schnitte für Fußpunkt 1

U(1,"mm");
//setExecutionLoops(2);

//props
	PropDouble dOverhang(0, U(400), T("Overhang"));
	PropDouble dHead(2, U(80), T("Headheight"));
	PropDouble dHeight(1, U(220), T("Deckenbalkenhöhe"));
	String sArNY[] = {T("No"), T("Yes")};
	PropString sCut(0, sArNY, T("Bauteile schneiden"));	
	PropString sErase(1, sArNY, T("Ständer an FP löschen"));	
 
// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		_Pt0 = getPoint();
	}	


// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Vector3d vx,vy,vz;
	Point3d pt0;

	cs = el.coordSys();
	pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

	_Pt0 = _Pt0 -  vz.dotProduct(_Pt0 - pt0) * vz;



// error display
	Display  dpErr(12);

// check attached tsl's
	String sTSLtoCheck[] = {"LUX-Giebeldefinition"};
	int nFound[1];
	TslInst tslList[] = el.tslInstAttached();
	for (int i = 0; i < tslList.length(); i++) {
		String sTSLName = tslList[i].scriptName();
		sTSLName.makeUpper();
		// flag list of tsl's to check if aleady attached to element
		int nCnt;
		for (int j = 0; j < sTSLtoCheck.length(); j++){
			String sTSLNameToCheck = sTSLtoCheck[j];
			sTSLNameToCheck.makeUpper();
			if (sTSLName == sTSLNameToCheck){
				nFound[nCnt]++;
				nCnt++;
			}
		}// next j
	}// next i

	if (nFound[0] > 2){
		reportMessage("\n" + el.number() + " " + T("already linked to ") + scriptName());
		eraseInstance();
		return;
	}	


// find local x-vector
	Point3d ptOL[] = el.plOutlineWall().vertexPoints(TRUE);
	Point3d ptMid;
	ptMid.setToAverage(ptOL);
	Vector3d vxLocale = vx;
	if (vx.dotProduct(_Pt0 - ptMid) < 0) vxLocale = -vx;
	vxLocale.vis(_Pt0,2);

// define overhang
	Point3d ptX;
	ptX = _Pt0   + vy * dHeight;
	ptX = ptX -  vz.dotProduct(pt0 - ptX) * vz;
	ptX.vis(2);


// collectbeam and sheets
	Beam bm[0];
	bm = el.beam();
	Sheet sh[0];
	sh = el.sheet();

// find bottom beam

	if (bm.length()<=0) {
		dpErr.draw( scriptName(), _Pt0, _XW, _YW,1,1,_kDeviceX);
		return;
	}

	Beam bmHor[0];
	bmHor = vy.filterBeamsPerpendicularSort(bm);

	Beam bmVer[0];
	bmVer = vx.filterBeamsPerpendicularSort(bm);

	Beam bmBot[0];
	for (int i = 0; i < bmHor.length(); i++) {
		LineBeamIntersect lbi(_Pt0 - vxLocale * U(30), vy,bmHor[i],-1);
		if (lbi.nNumPoints() > 0 && lbi.bHasContact()){
			bmBot.append(bmHor[i]);
		}
	}// next i



// delete vertical beams in range of overhang
	if (sErase == sArNY[1]){
		for (int i = 0; i < bmVer.length(); i++) 
			if (vxLocale.dotProduct(_Pt0 - bmVer[i].ptCen()) < dOverhang)
				bmVer[i].dbErase();
	}

// find top beam
	Beam bmTop[0];

	for (int i = 0; i < bm.length(); i++) {
		LineBeamIntersect lbi(_Pt0 - vxLocale * U(60), vy,bm[i],1);
		if (lbi.nNumPoints() > 0 && lbi.bHasContact()){
			double dDist = abs(bm[i].vecX().dotProduct(lbi.pt1() - bm[i].ptCen())) -U(200);
			double dHalfBeamL = bm[i].solidLength()/2;
			if (dDist  <= dHalfBeamL  && !bm[i].vecX().isParallelTo(vx)){
				bmTop.append(bm[i]);
				//bm[i].realBody().vis(3);
				//lbi.pt1().vis(i);
			}
		}
	}// next i


// calculate thickness of blocking
	if (bmHor.length()<=0 || bmTop.length() <= 0) {
		dpErr.textHeight(U(10));
		dpErr.draw(T("Error occured in") +" " + scriptName(), _Pt0, _XW, _YW,1,1,_kDeviceX);
		dpErr.draw(T("linked to element") +" " + el.number(), _Pt0, _XW, _YW,1,-2,_kDeviceX);
		return;
	}
	double dThick = (dHeight - bmHor[0].dD(vy))/2;

// define cuts
	// top cut
		Cut ct1(ptX, -vy);
	// bottom cut
		Point3d ptCt2 = ptX - vy * dHeight - vxLocale * dOverhang;
		Vector3d vxCt2 = (ptX - vy * (dHeight - dHead)) - ptCt2;
		vxCt2.normalize();
		Vector3d vyCt2 = vz.crossProduct(vxCt2);
		// flip vector for right end side
		if (vx.isCodirectionalTo(vxLocale)) vyCt2 = -vyCt2;
		vyCt2.vis(ptX,3);	
		Cut ct2(ptCt2, vyCt2);

ptCt2.vis(8);
// create pline for sosu
	PLine plSoSu(vz);
	plSoSu.addVertex(_Pt0);
	plSoSu.addVertex(ptX);
	plSoSu.addVertex(ptCt2);
	plSoSu.close();
	

// creation
	if (_bOnElementConstructed || _bOnInsert){
		Beam bmBlock, bmBlock1;
		bmBlock.dbCreate(ptX, vxLocale, vy, vz, dOverhang, dThick, el.zone(0).dH(), -1, -1, -1);
		bmBlock.setColor(32);
		bmBlock.setMaterial("S10_NH");
//		bmBlock.setGrade("S10");
		bmBlock.assignToElementGroup(el,TRUE,0, 'Z');
		bmHor.append(bmBlock);
		bmBlock1 = bmBlock.dbCopy();
		bmBlock1.transformBy(-vy * dThick);
		bmBlock1.assignToElementGroup(el,TRUE,0, 'Z');
		bmHor.append(bmBlock1);

		for (int i = 0; i < bmVer.length(); i++)
			if (abs(vx.dotProduct(bmVer[i].ptCen() - _Pt0)) < dOverhang)
				bmVer[i].stretchDynamicTo(bmBlock);


	}

// apply cuts
	if (sCut == sArNY[1]){
		for (int i = 0; i < bmHor.length(); i++)
			bmHor[i].addTool(ct2,0);	
		for (int i = 0; i < sh.length(); i++)
			sh[i].addTool(ct2,0);
	}
	if ( bmTop.length() > 0) 
		bmTop[0].addTool(ct1,0);


// check distance
	Plane pnTop(bmTop[0].ptCen() + bmTop[0].vecD(vy) * 0.5 * bmTop[0].dD(vy), bmTop[0].vecD(vy));
	Line lnX (ptX, vx);
	Point3d ptX2 = lnX.intersect(pnTop, 0);// bmTop[0].dD(vy) * 0.5):
	ptX2.vis(1);
	double dDistXX = abs(vx.dotProduct(ptX - ptX2));
	String sSide = T("left");
	if (vx.isCodirectionalTo(vxLocale)) sSide = T("Right");
	if ( dDistXX <= U(25) || dDistXX > U(30))
		reportNotice("\n******************************************************************************" +
						"\n" + scriptName() + ": " + T("Element") + " " + el.number() + " " + sSide + 
						"\nHINWEIS:\nDie Höhe der Dachfläche oder der Traufüberstand entsprechen\nnicht den Konventionen" +
						"\n******************************************************************************");

// add TSL-Filter dimensioning
	_Map.setPoint3d("pLayoutDimL", _Pt0);
	_Map.setPoint3d("ptExtraDim0", ptX2);
	_Map.setPoint3d("ptExtraDim1", ptCt2);
	_Map.setPoint3d("pLayoutDimM", ptX);


// display and assign
	Display dp(2);
	PLine plCircle;
	plCircle.createCircle(ptX, vz, U(2));
	dp.draw(plCircle);

// draw cutting line at mitre in planview
	Display dpMitre(170);
	dpMitre.elemZone(el, 0, 'Z');
	PLine plMitreCut(vz);
	plMitreCut.addVertex(ptCt2 - vyCt2 * U(3));
	plMitreCut.addVertex(ptX - vy * (dHeight - dHead)  - vyCt2 * U(3));
	plMitreCut.addVertex(ptX - vy * (dHeight - dHead)  + vyCt2 * U(3));
	plMitreCut.addVertex(ptCt2 + vyCt2 * U(3));
	plMitreCut.close();
	PlaneProfile ppMitreCut(plMitreCut);
	dpMitre.draw(ppMitreCut, _kDrawFilled);


// on debug
	if (_bOnDebug){
		//Display dpDebug(-1);
		Display dpDebug(32);
		//dpDebug.draw(scriptName(), _Pt0, _XW, _YW,1,1,_kDeviceX);
		for (int i = 0; i < bm.length(); i++)
			dpDebug.draw(bm[i].realBody());

		Sheet shDebug[0];
		shDebug = el.sheet(1);
		dpDebug.color(40);
		for (int i = 0; i < shDebug.length(); i++)
			dpDebug.draw(shDebug[i].realBody());
	}


//Datenexport Zeitvorgabe
	if (el.bIsValid()) 
	{
		assignToElementGroup(el,TRUE,0,'E');
		Map mapItem;
		mapItem.setInt("Quantity",1);
		ElemItem item(0,"FP1_8",_Pt0,el.vecX(),mapItem);
		item.setShow(_kNo);
		el.addTool(item);
		exportWithElementDxa(el);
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!U9&H4`%`#'3/(ZT"(CQ3$
M%,`H`*`"@`H`<K8^E)H"3K4``XH`L1R[N&ZU<9=Q-$M:$A0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%2LC4
M*`"@`H`:RAOK0(B((.#3$)3`*`"@`H`*`%5L4F@)`<BI`6D!-%+_``M^=5&5
MA-$]:DA0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`5*R-0H`*`"@`H`1E##F@"%E*FF2)3`*`"@`H`*`%5MII-7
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
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
?"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`#_V0H`
`








#End
