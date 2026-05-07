#Version 8
#BeginDescription
/// Version 1.6   30.11.2009   th@hsbCAD.de
/// bugfix T-Verbindung, Wanrmeldung bei ungültiger Auswahl










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/// History
/// Version 1.6   30.11.2009   th@hsbCAD.de
/// bugfix T-Verbindung, Wanrmeldung bei ungültiger Auswahl
/// Version 1.5   04.04.2008   th@hsbCAD.de
/// Version 1.4   06.09.2007   th@hsbCAD.de
///    - Namen Sateliten-TSL geändert: OLUX MultiCNC, OLUX Balkenbohrung
///    - Einfügepunkt für Bohrungsbeschriftung ergänzt
/// Version 1.3   13.12.2005   th@hsbCAD.de
///    - bugFix Bohrungsverteilung
/// Version 1.2   14.11.2005   th@hsbCAD.de
///    - Dokumentationsergänzung:
///    - um dieses TSL ordnungsgemäß ausführen zu können müssen folgende
///      Satelliten in der aktuellen Zeichnung vorhanden sein:
///          _OLUX-Balkenbohrung
///          _OLUX MultiCNC
///    - keine Programm-Änderungen im Vergleich zu Version 1.1
/// Version 1.1   12.08.2005   th@hsbcad.de
///    - erzeugt Verschraubungen und Grifftaschen
/// Version 1.0   11.08.2005   hs@hsbcad.de
///    - erkennt die Verbindung zwischen zwei Wänden
///    - abgeleitet von hsbCAD Multi-Wandknoten

// basics and props
	U(1,"mm");
	setExecutionLoops(2);
	String sArNY[] = {T("No"), T("Yes")};
	
	String sArSettings[] = {T("Auto Detection"), T("Manual"), T("Save Settings")};
	PropString sSettings(10, sArSettings, T("Settings"),1);
		
	//Side
	String sArSide[] = {T("Opposite Iconside"), T("Iconside")};
	PropString sSide(0,sArSide,"A   " + T("Side"));
	int nArOnIcon[] = {-1,1};
	int nOnIcon= nArOnIcon[sArSide.find(sSide,0)];

	String sArDir[] = {T("from Inside"), T("from Outside")};
	PropString sDir(1,sArDir,"A   " + T("Direction"));
	

	PropDouble dLateralOffset(0,U(0),"A   " +  T("Offset from Center") + " " + T("Zone") + " 0");
	double dVerticalOffset;
	PropDouble dVerticalOffsetB(1,U(200),"B   " +  T("Vertical Offset") + " " + T("Bottom"));
	PropDouble dVerticalOffsetT(2,U(200),"B   " +  T("Vertical Offset") + " " + T("Top"));
			
	PropInt nNumDr(7, 3, "B   " + T("Number of Drills"));
		
	PropDouble dDiam(3,U(13),"B   " + T("Diameter"));
	PropDouble dDepth(4,U(60),"B   " + T("Depth"));
	PropDouble dDiamSink(5,U(0),"B   " + T("Diameter") + " " + T("Sinkhole"));
	PropDouble dDepthSink(6,U(0),"B   " + T("Depth") + " " + T("Sinkhole"));
	PropString sDescScrew (6, "","B   " +  T("Description") + " " + T("Screw"));	
	PropString sMatScrew (7, "","B   " +  T("Material") + " " + T("Screw"));
	PropDouble dDiamScrew(14,U(12),"B   " +  T("Diameter") +" " +  T("Screw"));
	PropDouble dLengthScrew(15,U(180),"B   " +  T("Length")+ " " + T("Screw"));		
	


	
	PropString sWithGT(2, sArNY,"C   " + T("With Mounting Hole"));
	int nArZn[] = {1,2,3,4,5};
	PropInt nZone(6,nArZn,"C   " + T("Zone"),0);	
	PropDouble dWidth(7,U(200) ,"C   " + T("Width"));
	PropDouble dHeight(8,U(250) ,"C   " +  T("Height"));
	PropDouble dOffsetBm(9,U(0) ,"C   " +  T("Offset from Beam"));
	PropString sDesc(5, "","C   " +  T("Description Mounting Hole"));
	//Shape Mountinghole
	String sArShape[] = {T("Rectangular"), T("Round") + " " + T("as Mill"), T("Round") + " " + T("as Drill")};
	PropString sShape(4, sArShape,"C   " +  T("Shape"));
	int nShape = sArShape.find(sShape);	

	//varying width other zones
	PropDouble dMillWidth2(10,0,"C   " +  T("Width Milling") + " " + T("Zone") + " (2/-2)");
	PropDouble dMillWidth3(11,0,"C   " +  T("Width Milling") + " " + T("Zone") + " (3/-3)");
	PropDouble dMillWidth4(12,0,"C   " +  T("Width Milling") + " " + T("Zone") + " (4/-4)");
	PropDouble dMillWidth5(13,0,"C   " +  T("Width Milling") + " " + T("Zone") + " (5/-5)");
	
	PropInt nTI1(1,0,"C   " + T("Tooling index") + " 1");
	PropInt nTI2(2,0,"C   " + T("Tooling index") + " 2");
	PropInt nTI3(3,0,"C   " + T("Tooling index") + " 3");
	PropInt nTI4(4,0,"C   " + T("Tooling index") + " 4");
	PropInt nTI5(5,0,"C   " + T("Tooling index") + " 5");

	
	PropString sDimStyle(3,_DimStyles,"D  " + T("Dimstyle"));
	PropInt nColor (0,144,"D  " + T("Color"));
	String sArLayer [] = { T("I-Layer"), T("J-Layer"), T("T-Layer"), T("Z-Layer")};
	PropString sLayer (8, sArLayer,"D  " +  T("Layer"));
	PropString sLayerDesc (9, sArLayer,"D  " +  T("Layer") + " " + T("Description"));	

// bOnInsert
	if (_bOnInsert){
//		_Pt0 = getPoint();
		showDialogOnce();
  		PrEntity ssE(T("select two elements"), Element());
  		if (ssE.go() && _Element.length()<3) {
			_Element.append(ssE.elementSet());
		}
		_Element.setLength(2);
		Point3d ptDesc = getPoint(T("|Select insertion point of description|"));
		_Map.setPoint3d("ptDesc", ptDesc);
		return;
	}
	
	int nDir= sArDir.find(sDir,0);


// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(144);

// Desc point
	Point3d ptDesc = _Map.getPoint3d("ptDesc");
// declare standards
	Element el[0];
	el = _Element;
	if (el.length() < 2) 
		return;

	CoordSys cs[0];
	Point3d ptOrg[0];
	Vector3d vx[0],vy[0],vz[0];
	PLine plOL[0];
	
	for(int i = 0; i < el.length(); i++){
		cs.append(el[i].coordSys());
		ptOrg.append(cs[i].ptOrg());
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
		vx[i].vis(ptOrg[i],1);
		vy[i].vis(ptOrg[i],3);
		vz[i].vis(ptOrg[i],150);
		plOL.append(el[i].plOutlineWall());			
	}

// jedem Element wird eine Koordinatensystem mit dem Ursprung ptOrg und den Koordinatenachsen x,y,z zugewiesen.
// ptOrg liegt auf der Seite der Wand, auf der das Icon liegt, links unten an der Ecke des Stabes.
// weiterhin werden die Achsen mit vx[i].vis() sichtbar gemacht
// mit plOL.append(el[i].plOutlineWall()); werden die Umrisse der Grundrisse der einzelnen Wände dargestellt 

// set OutlineWall on same plane
	PLine plOLOffset[0];
	for(int i = 0; i < (el.length()); i++){	
		plOLOffset.append(plOL[1]);
		plOLOffset[i].transformBy((ptOrg[i] - ptOrg[0]).dotProduct(vy[0]) * vy[0]);
	}
	//plOL[1] = plOLOffset[1];
	
// definieren der Verbindungstypen

// Eckpunkte der Wandumrisslinien
	Point3d pt0[0];
	pt0.append(plOL[0].vertexPoints(TRUE));
	Point3d pt1[0];
	pt1.append(plOL[1].vertexPoints(TRUE));
	
// Punkte von element0 auf den Polylinien von element1	
	Point3d ptCom0[0];
	for(int i = 0; i < pt0.length(); i++){
		if(plOL[1].isOn(pt0[i])) 
			ptCom0.append(pt0[i]);
	}

// declare global common points 
	Point3d ptMyCommon[0];
	
// Punkte von element1 auf den Polylinien von element0	
	Point3d ptCom1[0];
	for(int i = 0; i < pt1.length(); i++){
		if(plOL[0].isOn(pt1[i])) 
			ptCom1.append(pt1[i]);
	}
// Anzahl der Punkte auf der Polylinie 0
	int nNum0 = ptCom0.length();
	
// Anzahl der Punkte auf der Polylinie 1
	int nNum1 = ptCom1.length();

	int nType;
	
// validate and report
	if (nNum0==0 && nNum1==0)
	{
		reportNotice("\n" +scriptName() + " konnte keine gültige Verbindung zwischen den Elementen " + el[0].number() + " und " + el[1].number() + " erkennen.");
		reportNotice("\nBitte überprüfen Sie die Wandkonturen, die Bearbeitung wurde entfernt");
		eraseInstance();
		return;

	}	
	
// Festlegen von Typ0(rechtwinklige Ecke)
	if(nNum0 == 1 && nNum1 == 2){ 
		el.swap(0,1);
		vx.swap(0,1);
		vy.swap(0,1);
		vz.swap(0,1);
		ptOrg.swap(0,1);
		plOL.swap(0,1);
		nType = 0;
		ptMyCommon = ptCom1;
	}
	else
		ptMyCommon = ptCom0;	

// swap t
	if (nNum0==0 && nNum1 == 2)
	{
		el.swap(0,1);
		vx.swap(0,1);
		vy.swap(0,1);
		vz.swap(0,1);
		ptOrg.swap(0,1);
		plOL.swap(0,1);		
		int n=nNum0;
		nNum0=nNum1;
		nNum1 = n;
	}
	
	for (int i = 0; i < ptMyCommon.length(); i++)
		ptMyCommon[i].vis(i);

// Festlegen von Typ0 (rechtwinklige Ecke)	
	if(nNum0 == 2 && vx[0].isPerpendicularTo(vx[1]) && nNum1 == 1) 
		nType = 0;
	
// Festlegen von Typ1(rechtwinklige Ecke, verschoben)
	if(nNum0 == 1 && nNum1 == 1 && vx[0].isPerpendicularTo(vx[1])) 
		nType = 1;	

// Festlegen von Typ2(Gehrung)
	if(nNum0 == 2 && nNum1 == 2 &! vx[0].isParallelTo(vx[1])) 
		nType = 2;	

// Festlegen von Typ3(längs hintereinander)
	if(nNum0 == 2 && nNum1 == 2 && vx[0].isParallelTo(vx[1])) 
		nType = 3;	
	
// Festlegen von Typ4(kein Kontakt)
	if(nNum0 == 0) 
		nType = 4;

// Festlegen von Typ5(T-Verbindung)
	if(nNum0 == 2 && vx[0].isPerpendicularTo(vx[1]) && nNum1 == 0) 
		nType = 5;

// anzeigen der Elementumrisse
	for(int i = 0; i < el.length(); i++)	
		plOL[i].vis(i);	
		
// ermitteln von Schnittpunkt _PtO von Element0 und Element1 durch Schneiden einer Linie und einer Ebene	

// definieren der Linie mit Richtung vx[0] durch ptOrg[0]
	Line ln(ptOrg[0], vx[0]);
	
// definieren der Ebene mit Normalenvektor vz[1] durch ptOrg[1]
	Plane pn(ptOrg[1], vz[1]);

if (vx[0].isPerpendicularTo(vz[1]))
	reportNotice("\nthe sect:" + el[0].number()+"/"+ el[1].number());
// Schnittpunkt ermitteln
	if(nType == 3)
		_Pt0 = ptCom0[0];
	else{
		_Pt0 = ln.intersect(pn, U(0));

	}	

// Mittelpunkt der Umrisse ermitteln ptMid;
// Vektoren ermitteln 
	Point3d ptMid[el.length()];
	Vector3d vxC[el.length()], vyC[el.length()], vzC[el.length()];
	
	for(int i = 0; i < el.length(); i++){	
		ptMid[i].setToAverage(plOL[i].vertexPoints(TRUE));
		ptMid[i].vis(i);
		vxC[i] = vx[i];
		if(vx[i].dotProduct(ptMid[i]-_Pt0) > 0)
			vxC[i] = -vx[i];
		vxC[i].vis(ptMid[i], i);	
		vyC[i] = vy[i];
		vzC[i] = vyC[i].crossProduct(vxC[i]);
		vzC[i].normalize();
		vzC[i].vis(ptMid[i], 150);		 
	}
	

// linke Seite der Elemente definieren
	int bIsLeft[el.length()];
	
	for(int i = 0; i < el.length(); i++){
		if(vx[i].isCodirectionalTo(vxC[i])){
			bIsLeft[i] = FALSE;
		}
		else{
			bIsLeft[i] = TRUE;
		}
	}

	
// in ElementWallSF (StickFrame) umdeklarieren, um Details einfügen zu können
	ElementWallSF elWallSF[el.length()];
	
	for(int i = 0; i < el.length(); i++){	
		ElementWallSF elWallSF = (ElementWallSF) el[i];
		if (!elWallSF.bIsValid()) 
			return;
	}

	String sCode[el.length()]; 
	String sDetN[el.length()];
	String sDetail[el.length()];
	
// definieren eines int der Aussage darüber trifft, ob bIsLeft von den beiden betrachteten Elementen
// unterschiedlich sind (TRUE) oder nicht (FALSE)
	int bGU[el.length()];

// Position des ptMid von z.B. el1 gesehen auf el0
	int bNY[el.length()];

// assign detail to Integer
	int nDetail;

			
// Art der Eckverbindung für nType0 definieren	
	if(nType == 0){
		if(vz[0].dotProduct(vxC[1]) < 0)
			bNY[0] = TRUE;
		else if (vz[0].dotProduct(vxC[1]) > 0)
			bNY[0] = FALSE;
		if(bIsLeft[0] && !bIsLeft[1])
			bGU[0] = TRUE;
		if(!bIsLeft[0] && bIsLeft[1])
			bGU[0] = TRUE;				 
		if(bIsLeft[0] && bIsLeft[1])
			bGU[0] = FALSE;
		//if(!bIsLeft[0] == FALSE && !bIsLeft[1])
		//	bGU[0] = FALSE;
		if(bNY[0] && bGU[0]){
			sDetN[0] = "H1";
			nDetail = 1;
		}
		if(!bNY[0] && bGU[0]){
			sDetN[0] = "H2";
			nDetail = 2;
		}
		if(bNY[0] && !bGU[0]){
			sDetN[0] = "H3";
			nDetail = 3;
		}
		if(!bNY[0] && !bGU[0]){
			sDetN[0] = "H4";
			nDetail = 4;
		}
			

			
	}			

	
			
// Art der Eckverbindung für nType1 definieren			
	if(nType == 1){
		nDetail = 0;
	}

// Art der Eckverbindung für nType2 definieren
	if(nType == 2){
		nDetail = 7;
	}

// Art der Eckverbindung für nType3 definieren
	if(nType == 3){
		nDetail = 8;
	}

// Art der Eckverbindung für nType4 definieren
	if(nType == 4){
		nDetail = 0;
	}

// Art der Eckverbindung für nType5 definieren	
	if(nType == 5){
		if(vz[0].dotProduct(vxC[1]) < 0)
			bNY[0] = TRUE;
		else
			bNY[0] = FALSE;
		if(bIsLeft[0] && !bIsLeft[1])
			bGU[0] = TRUE;
		if(!bIsLeft[0] && bIsLeft[1])
			bGU[0] = TRUE;				 
		if(bIsLeft[0] && bIsLeft[1])
			bGU[0] = FALSE;
		if(!bIsLeft[0] == FALSE && !bIsLeft[1])
			bGU[0] = FALSE;
		if(bNY[0] && bGU[0]){
			sDetN[0] = "T1";
			nDetail = 5;
		}
		if(!bNY[0] && bGU[0]){
			sDetN[0] = "T2";
			nDetail = 6;
		}
		if(bNY[0] && !bGU[0]){
			sDetN[0] = "T2";
			nDetail = 6;
		}
		if(!bNY[0] && !bGU[0]){
			sDetN[0] = "T1";
			nDetail = 5;
		}	
	}	
			
// define references
	//_Pt0 = 

// nDetail = 0: rechtwinklige Ecke verschoben oder kein Kontakt
// nDetail = 1: Ecktyp 1
// nDetail = 2: Ecktyp 2
// nDetail = 3: Ecktyp 3
// nDetail = 4: Ecktyp 4
// nDetail = 5: T-Verbindung 1
// nDetail = 6: T-Verbindung 2
// nDetail = 7: Gehrung
// nDetail = 8: Längsstoß

// settings autodetection or save
	if (sSettings == sArSettings[0] || sSettings == sArSettings[2]){
		int nOnInsert = FALSE;
		if (_Map.hasInt("onInsert"))
			nOnInsert =TRUE;
		_Map.readFromXmlFile(_kPathRoamableRoot + "\\" + scriptName() + ".xml");	//_kPathHsbWallDetail
		if (nOnInsert)
			_Map.setInt("onInsert",1);
			
		String sSpecialKey;		
		String sCorner = el[0].code()+el[1].code()+"_" + nDetail + "_" + sSpecialKey;
					
		Map mapSub;
		
		if (_Map.hasMap(sCorner) && sSettings == sArSettings[0]){
			mapSub = _Map.getMap(sCorner);
			sSide.set(mapSub.getString("Side"));
			sDir.set(mapSub.getString("Direction"));		
			dLateralOffset.set(mapSub.getDouble("dLateralOffset"));	
			dVerticalOffsetB.set(mapSub.getDouble("dVerticalOffsetB"));
			dVerticalOffsetT.set(mapSub.getDouble("dVerticalOffsetT"));		
			nNumDr.set(mapSub.getInt("nNumDr"));	
			dDiam.set(mapSub.getDouble("dDiam"));	
			dDepth.set(mapSub.getDouble("dDepth"));
			dDepthSink.set(mapSub.getDouble("dDepthSink"));
			dDiamScrew.set(mapSub.getDouble("dDiamScrew"));
			dLengthScrew.set(mapSub.getDouble("dLengthScrew"));		
			sDescScrew .set(mapSub.getString("sDescScrew"));
			sMatScrew .set(mapSub.getString("sMatScrew"));	
			sWithGT.set(mapSub.getString("sWithGT"));	
			nZone.set(mapSub.getInt("nZone"));		
			dWidth.set(mapSub.getDouble("dWidth"));
			dHeight.set(mapSub.getDouble("dHeight"));
			dOffsetBm.set(mapSub.getDouble("dOffsetBm"));
			sDesc.set(mapSub.getString("sDesc"));//Description Mounting Hole
			sShape.set(mapSub.getString("sShape"));
			dMillWidth2.set(mapSub.getDouble("dMillWidth2"));
			dMillWidth3.set(mapSub.getDouble("dMillWidth3"));
			dMillWidth4.set(mapSub.getDouble("dMillWidth4"));	
			dMillWidth5.set(mapSub.getDouble("dMillWidth5"));			
			nTI1.set(mapSub.getInt("nTI1"));	
			nTI2.set(mapSub.getInt("nTI2"));	
			nTI3.set(mapSub.getInt("nTI3"));	
			nTI4.set(mapSub.getInt("nTI4"));	
			nTI5.set(mapSub.getInt("nTI5"));								
			sDimStyle.set(mapSub.getString("sDimStyle"));
			sLayer.set(mapSub.getString("sLayer"));		
			sLayerDesc.set(mapSub.getString("sLayerDesc"));	
			nColor.set(mapSub.getInt("nColor"));			
		}
		else{
			mapSub.setString("Side", sSide);
			mapSub.setString("Direction", sDir);
			mapSub.setDouble("dLateralOffset", dLateralOffset);	
			mapSub.setDouble("dVerticalOffsetB", dVerticalOffsetB);
			mapSub.setDouble("dVerticalOffsetT", dVerticalOffsetT);		
			mapSub.setInt("nNumDr", nNumDr);	
			mapSub.setDouble("dDiam", dDiam);	
			mapSub.setDouble("dDepth", dDepth);
			mapSub.setDouble("dDepthSink", dDepthSink);
			mapSub.setDouble("dDiamScrew", dDiamScrew);
			mapSub.setDouble("dLengthScrew", dLengthScrew);		
			mapSub.setString("sDescScrew", sDescScrew );
			mapSub.setString("sMatScrew", sMatScrew );	
			mapSub.setString("sWithGT", sWithGT);	
			mapSub.setInt("nZone", nZone);		
			mapSub.setDouble("dWidth", dWidth);
			mapSub.setDouble("dHeight", dHeight);
			mapSub.setDouble("dOffsetBm", dOffsetBm);
			mapSub.setString("sDesc", sDesc);//Description Mounting Hole
			mapSub.setString("sShape", sShape);
			mapSub.setDouble("dMillWidth2", dMillWidth2);
			mapSub.setDouble("dMillWidth3", dMillWidth3);
			mapSub.setDouble("dMillWidth4", dMillWidth4);	
			mapSub.setDouble("dMillWidth5", dMillWidth5);			
			mapSub.setInt("nTI1", nTI1);	
			mapSub.setInt("nTI2", nTI2);	
			mapSub.setInt("nTI3", nTI3);	
			mapSub.setInt("nTI4", nTI4);	
			mapSub.setInt("nTI5", nTI5);								
			mapSub.setString("sDimStyle", sDimStyle);
			mapSub.setString("sLayer", sLayer);		
			mapSub.setString("sLayerDesc", sLayerDesc);	
			mapSub.setInt("nColor", nColor);		
			_Map.setMap(sCorner,mapSub);	
			_Map.writeToXmlFile(_kPathRoamableRoot + "\\" + scriptName() + ".xml");
		}
		sSettings.set(sArSettings[0]);
	}


// direction flipper
	int nFlip = 1;
	if (nDir == 1)
		nFlip = -1;
	
// relocate _Pt0
	Point3d ptInt[0];
	Line lnInt(ptOrg[0] - vz[0] * (0.5 * el[0].zone(0).dH() -dLateralOffset), vxC[0]);
	ptInt = plOL[1].intersectPoints(lnInt);
	if (ptInt.length()> 1)
		_Pt0 = ptInt[nDir];

// determine wall height at _Pt0 and Elementthickness
	double dZMax;
	double dElW[0];	
	for (int i = 0; i < el.length(); i++){
		dElW.append(el[i].dPosZOutlineFront() - el[i].dPosZOutlineBack());
		Point3d ptEnv[0];
		ptEnv = el[i].plEnvelope(_Pt0).intersectPoints(Line(_Pt0, vy[0]));
		for (int p = 0; p < ptEnv.length(); p++)
			if (ptEnv[p].Z() > dZMax)
				dZMax = ptEnv[p].Z()	;
	}
	if (dZMax == 0)
		dZMax = U(20000);
	


	
// find connecting beams
	Beam bm0[0], bm1[0];
	bm0 = el[0].beam();
	bm1 = el[1].beam();
	
	Body bdInt(_Pt0 , vxC[0] , vyC[0], vzC[0],  dElW[0] + dElW[1], dZMax, U(1), 0, 1, 0);//* nFlip
	bdInt.vis(2);
	
	Beam bmC0[0], bmC1[0];
	for (int i = 0; i < bm0.length(); i++)
		if (bm0[i].vecX().isParallelTo(vy[0]) && bdInt.hasIntersection(bm0[i].envelopeBody()))
			bmC0.append(bm0[i]);
	bmC0= (-vxC[0]).filterBeamsPerpendicularSort(bmC0);
	
	for (int i = 0; i < bm1.length(); i++)
		if (bm1[i].vecX().isParallelTo(vy[0]) && bdInt.hasIntersection(bm1[i].envelopeBody()))
			bmC1.append(bm1[i]);
	bmC1= (-vxC[0]).filterBeamsPerpendicularSort(bmC1);
	
	for (int i = 0; i < bmC0.length(); i++)
		bmC0[i].envelopeBody().vis(1);
	for (int i = 0; i < bmC1.length(); i++)
		bmC1[i].envelopeBody().vis(3);
		
		
// find projected contact face for max distribution
	if (bmC0.length() > 0 && bmC1.length() > 0){
		double dD0 = bmC0[0].dD(vxC[0]);
		double dD1 = bmC1[0].dD(vxC[0]);
		
		double dDistBm2Bm = abs(vxC[0].dotProduct(bmC0[0].ptCen() - bmC1[0].ptCen()));	
		PlaneProfile pp0, pp1;
		Plane pnBm (bmC1[0].ptCen() - 0.5 * vxC[0] * dD1, -vxC[0]);
		pp0 = bmC0[0].realBody().extractContactFaceInPlane(pnBm, dDistBm2Bm);	
		pnBm = Plane (bmC0[0].ptCen() + 0.5 * vxC[0] * dD0, vxC[0]);
		pp1 = bmC1[0].realBody().extractContactFaceInPlane(pnBm, dDistBm2Bm);
		pp0.intersectWith(pp1);	
		LineSeg ls = pp0.extentInDir(vy[0]);
		ls.vis(3);
		
		//calculate vertical offset
		double dLMax = abs(vy[0].dotProduct(ls.ptStart() - ls.ptEnd()));
		double dDist = dLMax  - dVerticalOffsetB - dVerticalOffsetT;
		dVerticalOffset = dDist / (nNumDr-1);
		
		// calculate offset from _Pt0 to surface of referenced beam
		double dRefOff;
		if (nDir)
			dRefOff = vxC[0].dotProduct(_Pt0 - (bmC1[0].ptCen() + 0.5 * vxC[0] * dD1));
		else
			dRefOff = vxC[0].dotProduct(_Pt0 - (bmC0[0].ptCen() - 0.5 * vxC[0] * dD0));
		
		
		// declare tsl props
		TslInst tsl;
		String sScriptName = "OLUX MultiCNC";
		Vector3d vecUcsX = vxC[0];
		Vector3d vecUcsY = vyC[0];	
		Vector3d vecUcsZ =  vzC[0];
		Beam lstBeams[0];
		Entity lstEnts[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];

		lstEnts.append(el[0]);
		lstEnts.append(el[1]);
		
		lstPropInt.append(nZone);//				0	zone		
		lstPropInt.append(nTI1);//					1		nTI1
		lstPropInt.append(nTI2);//					2		nTI2
		lstPropInt.append(nTI3);//					3		nTI3
		lstPropInt.append(nTI4);//					4		nTI4
		lstPropInt.append(nTI5);//					5		nTI5
		lstPropInt.append(nColor);//				6	color

		lstPropDouble.append(dWidth);//			0	GT Width
		lstPropDouble.append(dHeight);//			1	GT Height
		lstPropDouble.append(0);//					2	GT Rotation	
		lstPropDouble.append(0);//					3	GT Rabbet Width
		lstPropDouble.append(0);//					4	GT Rabbet Height				
		lstPropDouble.append(dMillWidth2);//	5	GT Width Zone 2			
		lstPropDouble.append(dMillWidth3);//	6	GT Width Zone 3	
		lstPropDouble.append(dMillWidth4);//	7	GT Width Zone 4	
		lstPropDouble.append(dMillWidth5);//	8	GT Width Zone 5								

		lstPropString.append(sArNY[0]);			// 0	with rabbet		
		lstPropString.append(T("Left"));			// 1	horizontal alignment
		lstPropString.append(T("Middle"));			// 2	vertical alignment		
		lstPropString.append(T("With course"));	//	3	cnc turn		
		lstPropString.append(sArNY[0]);				//	4	cnc overshoot		
		lstPropString.append(sArNY[0]);//		5	cnc vacuum	
		lstPropString.append(sArNY[1]);//		6	complete mill			
		lstPropString.append(sDimStyle);//		7	Dimstyle	
		lstPropString.append(sSide);//			8	Side
		lstPropString.append(sShape);//			9	Shape
		lstPropString.append(sDesc);//			10	Description			
		
		lstPoints.setLength(1);

		//redefine for drill from outside
		if (nDir == 1){
			lstEnts.swap(0,1);
			//set alignment to center
			lstPropString[1] = (T("Middle"));
			
			//set side of drill like GT 
			if (nDetail == 2 || nDetail == 3 || nDetail == 6)			
				lstPropString[8] = sArSide[1];//to iconside
			else if (nDetail == 1 || nDetail == 4 || nDetail == 5)			
				lstPropString[8] = sArSide[1];//to opposite iconside
								
			//	set shape to round	
			if (lstPropString[9] == sArShape[0])
				lstPropString[9] = sArShape[2];
			// diameter
			lstPropDouble[0] = dDiam;
			if (dDiamSink > 0)
				lstPropDouble[0] = dDiamSink;
				

				
		}
		
		int lstPropIntDr[0];
		double lstPropDoubleDr[0];
		String lstPropStringDr[0];
		Point3d lstPointsDr[0];		
		String sScriptNameDr = "OLUX Balkenbohrung";
		lstPropDoubleDr.append(dDiam);//			0	Diameter
		lstPropDoubleDr.append(dDepth);//		1	Depth
		lstPropDoubleDr.append(dDiamSink);//	2	Diameter Sinkhole
		lstPropDoubleDr.append(dDepthSink);//	3	Depth Sinkhole	
		lstPropDoubleDr.append(dDiamScrew);//	4	Depth Sinkhole	
		lstPropDoubleDr.append(dLengthScrew);//	5	Depth Sinkhole					

		lstPropStringDr.append(sDimStyle);//			0	Dimstyle
		lstPropStringDr.append(sMatScrew);//			1	Material Screw
		lstPropStringDr.append(sDescScrew);//			2	Description Screw
		lstPropStringDr.append(sLayer );//				3	Description Screw
		lstPropStringDr.append(sLayerDesc );//			4	Description Screw		

		lstPropIntDr.append(nColor );//			0	Color		
	
		lstPointsDr.setLength(2);
				
		// get drill points
		Point3d ptDr = _Pt0;
		Point3d ptMyDr[0];
		Point3d ptLsStart = ls.ptStart();
		if (ls.ptStart().Z() > ls.ptEnd().Z())
			ptLsStart = ls.ptEnd();
		ptDr.transformBy(vy[0] * (vy[0].dotProduct(ptLsStart - _Pt0) + dVerticalOffsetB) - vxC[0] * dRefOff);
		ptDr.vis(2);
		ptMyDr.append(ptDr);
		for (int i = 0; i < nNumDr-1; i++){
			ptDr.transformBy(vy[0] * dVerticalOffset);
			ptDr.vis(1);
			ptMyDr.append(ptDr);
		}
		

		
		//loop over all drill points
		for (int i = 0; i < ptMyDr.length(); i++){
			//insert mounting hole
			if(!_Map.hasInt("onInsert") || _bOnElementConstructed){
				if(sWithGT == sArNY[1] && nDir == 0){
					lstPoints[0] = ptMyDr[i] - vxC[0] * dOffsetBm;
					tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
						lstPropInt, lstPropDouble,lstPropString );
				}
				else if (nDir == 1){
					lstPoints[0] = ptMyDr[i] + vxC[0] * dRefOff;
					tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
						lstPropInt, lstPropDouble,lstPropString );
				}					
				lstPointsDr[0] = ptMyDr[i];
				lstPointsDr[1] = ptDesc;
				lstPointsDr[1].setZ(lstPointsDr[0].Z());
				tsl.dbCreate(sScriptNameDr, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPointsDr,
						lstPropIntDr, lstPropDoubleDr,lstPropStringDr );
				Map mapTsl;
				mapTsl.setVector3d("vxT", vxC[0] * nFlip);
				mapTsl.setVector3d("vyT", vyC[0]);
				tsl.setMap(mapTsl);
				if (i == ptMyDr.length()-1)
					_Map.setInt("onInsert", 1);
			}
			
		Display dp1(3);
		dp1.textHeight(U(3));
		//dp1.draw(scriptName(),_Pt0, _XW,_YW, 0,0,_kDeviceX);	
		}	
	}// endif valid beams
	else{
		Display dpErr(1);
		dpErr.textHeight(U(10));
		//dpErr.draw(scriptName(),_Pt0, _XW,_YW, 0,0,_kDeviceX);
		dpErr.draw(el[0].number() + "/" + el[1].number(),_Pt0, _XW,_YW, 0,0,_kDeviceX);
		if (bm0.length() > 0 && bm1.length()> 0)
			dpErr.draw(T("No connecting beams found."),_Pt0, _XW,_YW, 0,-5,_kDeviceX);
	}
		 		
				
		






#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`:P!K``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$``("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("
M`@("`@,#`@(#`@("`P0#`P,#!`0$`@,$!`0$!`,$!`,!`@("`@("`@("`@,"
M`@(#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#
M`P,#`P,#`__$`:(```$%`0$!`0$!```````````!`@,$!08'"`D*"P$``P$!
M`0$!`0$!`0````````$"`P0%!@<("0H+$``"`0,#`@0#!04$!````7T!`@,`
M!!$%$B$Q008346$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I
M*C0U-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'
MB(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7
MV-G:X>+CY.7FY^CIZO'R\_3U]O?X^?H1``(!`@0$`P0'!00$``$"=P`!`@,1
M!`4A,08205$'87$3(C*!"!1"D:&QP0DC,U+P%6)RT0H6)#3A)?$7&!D:)B<H
M*2HU-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H*#A(6&
MAXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&Q\C)RM+3U-76
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`10!D@,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`/W\H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@#P3_AIWX'_]#I+_`.$KXS_^9VOF?]=>#?\`HK<E_P##I@?_
M`)>>#_K5PQ_T4>5_^'#"?_+@_P"&G?@?_P!#I+_X2OC/_P"9VC_77@W_`**W
M)?\`PZ8'_P"7A_K5PQ_T4>5_^'#"?_+@_P"&G?@?_P!#I+_X2OC/_P"9VC_7
M7@W_`**W)?\`PZ8'_P"7A_K5PQ_T4>5_^'#"?_+@_P"&G?@?_P!#I+_X2OC/
M_P"9VC_77@W_`**W)?\`PZ8'_P"7A_K5PQ_T4>5_^'#"?_+@_P"&G?@?_P!#
MI+_X2OC/_P"9VC_77@W_`**W)?\`PZ8'_P"7A_K5PQ_T4>5_^'#"?_+@_P"&
MG?@?_P!#I+_X2OC/_P"9VC_77@W_`**W)?\`PZ8'_P"7A_K5PQ_T4>5_^'#"
M?_+@_P"&G?@?_P!#I+_X2OC/_P"9VC_77@W_`**W)?\`PZ8'_P"7A_K5PQ_T
M4>5_^'#"?_+@_P"&G?@?_P!#I+_X2OC/_P"9VC_77@W_`**W)?\`PZ8'_P"7
MA_K5PQ_T4>5_^'#"?_+@_P"&G?@?_P!#I+_X2OC/_P"9VC_77@W_`**W)?\`
MPZ8'_P"7A_K5PQ_T4>5_^'#"?_+@_P"&G?@?_P!#I+_X2OC/_P"9VC_77@W_
M`**W)?\`PZ8'_P"7A_K5PQ_T4>5_^'#"?_+@_P"&G?@?_P!#I+_X2OC/_P"9
MVC_77@W_`**W)?\`PZ8'_P"7A_K5PQ_T4>5_^'#"?_+@_P"&G?@?_P!#I+_X
M2OC/_P"9VC_77@W_`**W)?\`PZ8'_P"7A_K5PQ_T4>5_^'#"?_+@_P"&G?@?
M_P!#I+_X2OC/_P"9VC_77@W_`**W)?\`PZ8'_P"7A_K5PQ_T4>5_^'#"?_+@
M_P"&G?@?_P!#I+_X2OC/_P"9VC_77@W_`**W)?\`PZ8'_P"7A_K5PQ_T4>5_
M^'#"?_+@_P"&G?@?_P!#I+_X2OC/_P"9VC_77@W_`**W)?\`PZ8'_P"7A_K5
MPQ_T4>5_^'#"?_+@_P"&G?@?_P!#I+_X2OC/_P"9VC_77@W_`**W)?\`PZ8'
M_P"7A_K5PQ_T4>5_^'#"?_+@_P"&G?@?_P!#I+_X2OC/_P"9VC_77@W_`**W
M)?\`PZ8'_P"7A_K5PQ_T4>5_^'#"?_+@_P"&G?@?_P!#I+_X2OC/_P"9VC_7
M7@W_`**W)?\`PZ8'_P"7A_K5PQ_T4>5_^'#"?_+@_P"&G?@?_P!#I+_X2OC/
M_P"9VC_77@W_`**W)?\`PZ8'_P"7A_K5PQ_T4>5_^'#"?_+@_P"&G?@?_P!#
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
G;']''H%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`?__9
`



#End
