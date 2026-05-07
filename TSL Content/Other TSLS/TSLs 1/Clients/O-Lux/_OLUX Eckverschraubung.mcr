#Version 7
#BeginDescription
Version 1.3   13.12.2005   th@hsbCAD.de
   - bugFix Bohrungsverteilung
Version 1.2   14.11.2005   th@hsbCAD.de
   - Dokumentationsergänzung:
   - um dieses TSL ordnungsgemäß ausführen zu können müssen folgende
     Satelliten in der aktuellen Zeichnung vorhanden sein:
         _OLUX-Balkenbohrung
         _OLUX MultiCNC
   - keine Programm-Änderungen im Vergleich zu Version 1.1
Version 1.1   12.08.2005   th@hsbcad.de
   - erzeugt Verschraubungen und Grifftaschen
Version 1.0   11.08.2005   hs@hsbcad.de
   - erkennt die Verbindung zwischen zwei Wänden
   - abgeleitet von hsbCAD Multi-Wandknoten

    






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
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
  		PrEntity ssE(T("select two elements"), Element());
  		if (ssE.go() && _Element.length()<3) {
			_Element.append(ssE.elementSet());
		}
		_Element.setLength(2);
		showDialog();
		return;
	}
	
	int nDir= sArDir.find(sDir,0);


// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(144);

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
	
	Body bdInt(_Pt0 , vxC[0] * nFlip, vyC[0], vzC[0],  dElW[0] + dElW[1], dZMax, U(1), 1, 1, 0);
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
		String sScriptName = "_OLUX MultiCNC";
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
		String sScriptNameDr = "_OLUX Balkenbohrung";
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
	
		lstPointsDr.setLength(1);
				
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
		dp1.draw(scriptName(),_Pt0, _XW,_YW, 0,0,_kDeviceX);	
		}	
	}// endif valid beams
	else{
		Display dpErr(1);
		dpErr.textHeight(U(10));
		dpErr.draw(scriptName(),_Pt0, _XW,_YW, 0,0,_kDeviceX);
		dpErr.draw(el[0].number() + "/" + el[0].number(),_Pt0, _XW,_YW, 0,-2.5,_kDeviceX);
		if (bm0.length() > 0 && bm1.length()> 0)
			dpErr.draw(T("No connecting beams found."),_Pt0, _XW,_YW, 0,-5,_kDeviceX);
	}
		 		
				
		


#End
#BeginThumbnail

#End
