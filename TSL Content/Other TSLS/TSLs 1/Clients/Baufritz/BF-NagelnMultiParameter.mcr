#Version 7
#BeginDescription
erzeugt Nagelreihen in Abhängigkeit der Eigenschaften der zu vernagelnden Zonen
mit unterschiedlichen Parametern
Eine Leereingabe bei den Material, Namens, oder Labelfiltern schließt das entsprechende
Filterkriterium aus.
Filterkriterium aus.
Version 1.3  26.10.2006   th@hsbCAD.de
   - neue Berechnung der Nagelbereiche deckt auch zurückspringende
     Bereiche ab
   - Filtermechanismus verbessert
Version 1.2  08.08.2006   th@hsbCAD.de
   - Auswahl auf Dach/Decken- und Wandelemente beschränkt
   - bugfix Richtung Nagelreihe
Version 1.1  08.08.2006   th@hsbCAD.de
   - bugfix bei Bauteilen mit Holzverbindung
Version 1.0   31.07.2006   th@hsbCAD.de


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	int nDebugMaster = false;
	
 	int nArZoneA[]={-5,-4,-3,-2,-1,1,2,3,4,5};
 	int nArZoneB[]={-5,-4,-3,-2,-1,0,1,2,3,4,5};
	PropInt nZoneA(0,nArZoneA,T("Zone"),5);
	PropInt nZoneB(1,nArZoneB,T("Zone to nail on"),5);	
	
	PropDouble dMerge(0,U(5),T("Merging Gap"));		
		
	PropDouble dFilterWidth(1,U(60),T("Filter at Width") + " " + T("(0 = no section filter)"));
	
	PropDouble dDist1(2,U(125),T("Nailing distance") + " 1");
	PropDouble dShrinkDistSheet1(3,U(20), "   " + T("Distance to Edge") + " " + T("Sheet") + " 1");		
	PropDouble dShrinkDistBeam1(6,U(20), "   " + T("Distance to Edge") + " " + T("Beam") + " 1");
	PropString sName1(0,"","   " + T("Filter") + " " + T("Name") + " 1");
	PropString sMat1(1,"","   " + T("Filter") + " " + T("Material") + " 1");
	PropString sLab1(2,"","   " + T("Filter") + " " + T("Label") + " 1");	
	PropInt nToolIndex1(2,1,"   " + T("Tooling index") + " 1");		

	PropDouble dDist2(4,U(125),T("Nailing distance") + " 2");
	PropDouble dShrinkDistSheet2(5,U(20), "   " + T("Distance to Edge") + " " + T("Sheet") + " 1");					
	PropDouble dShrinkDistBeam2(7,U(20), "   " + T("Distance to Edge") + " " + T("Beam") + " 2");
	PropString sName2(3,"","   " + T("Filter") + " " + T("Name") + " 2");	
	PropString sMat2(4,"","   " + T("Filter") + " " + T("Material") + " 2");			
	PropString sLab2(5,"","   " + T("Filter") + " " + T("Label") + " 2");		
	PropInt nToolIndex2(3,1,"   " + T("Tooling index") + " 2");		
	
	double dShrinkDistSheetAll[] = {dShrinkDistSheet1,dShrinkDistSheet2};
	double dShrinkDistBeamAll[] = {dShrinkDistBeam1,dShrinkDistBeam2};
	double dDistAll[] = {dDist1,dDist2};
	int  nToolIndexAll[] = {nToolIndex1,nToolIndex2};
		
// bOnInsert
	if (_bOnInsert) {
  		// request the user for input properties
  		showDialog();

		//get element
		PrEntity ssEl("Select element(s)", ElementWallSF());
		ssEl.addAllowedClass(ElementRoof());
  		if (ssEl.go())
    		_Element = ssEl.elementSet();
		return;
	}// end bOnInsert

// can not nail on same zone
	if (nZoneA == nZoneB)
	{
		reportMessage("\n" + T("Can not nail on identical zone."));
		eraseInstance();
		return;	
	}	

// to upper
	String sNa1, sNa2, sMa1, sMa2, sLa1, sLa2;
	sNa1 = sName1; sNa1.makeUpper();
	sNa2 = sName2; sNa2.makeUpper();
	sLa1 = sLab1; sLa1.makeUpper();
	sLa2 = sLab2; sLa2.makeUpper();
	sMa1 = sMat1; sMa1.makeUpper();
	sMa2 = sMat2;	sMa2.makeUpper();

// all elements
	for (int e = 0; e< _Element.length(); e++){
		// declare standards
		Element el = _Element[e];
		if (!el.bIsValid()) continue;

		CoordSys cs;
		Point3d ptOrg;
		Vector3d vx,vy,vz;

		cs = el.coordSys();
		ptOrg = cs.ptOrg();
		_Pt0 = ptOrg;
		vx=cs.vecX();
		vy=cs.vecY();
		vz=cs.vecZ();
	
		vx.vis(ptOrg, 1);
		vy.vis(ptOrg, 3);
		vz.vis(ptOrg, 150);	


		// remove all nailing lines of nZone with color nColorIndex
		NailLine nlOld[] = el.nailLine(nZoneA);
		for (int n=0; n<nlOld.length(); n++) {
			NailLine nl = nlOld[n];
			int nCol = nl.color();
			 
			if (nl.color()==nToolIndex1 || nl.color() == nToolIndex2)
				nl.dbErase();
		}

		
		Sheet sh[0];
		GenBeam gbB[0];
		sh = el.sheet(nZoneA);
		gbB = el.genBeam(nZoneB);

		GenBeam gb1[0], gb2[0];
		// filter valid beams
		for (int s = 0; s < gbB.length(); s++)
		{
			String sMat, sLab, sName;
			sMat = gbB[s].material();
			sName = gbB[s].name();
			sLab = gbB[s].label();
			sMat.makeUpper();
			sLab.makeUpper();
			sName.makeUpper();
			
			Vector3d vyGb = vz.crossProduct(gbB[s].vecX());
			vyGb.normalize();
			double dWidth = gbB[s].dD(vyGb);
			
			int bMatchWidth1, bMatchWidth2, bMatchName1, bMatchLab1, bMatchMat1, bMatchName2, bMatchLab2, bMatchMat2;
			if (dWidth <= dFilterWidth || dFilterWidth == 0) bMatchWidth1 = TRUE;
			if (dWidth > dFilterWidth || dFilterWidth == 0) bMatchWidth2 = TRUE;			
			if (sName == sNa1 || (sNa1 == "" && sNa2 == "")) bMatchName1= TRUE;
			if (sName == sNa2 || (sNa2 == "" && sNa1 == "")) bMatchName2= TRUE;
			if (sLab == sLa1 || (sLa1 == "" && sLa2 == "")) bMatchLab1= TRUE;
			if (sLab == sLa2 || (sLa2 == "" && sLa1 == "")) bMatchLab2= TRUE;
			if (sMat == sMa1 || (sMa1 == "" && sMa2 == "")) bMatchMat1= TRUE;
			if (sMat == sMa2 || (sMa2 == "" && sMa1 == "")) bMatchMat2= TRUE;
			
			
			int nIndex = -1;
			if (bMatchWidth1 && bMatchName1 && bMatchLab1 && bMatchMat1)
				gb1.append(gbB[s]);
			else if (bMatchWidth2 && bMatchName2 && bMatchLab2 && bMatchMat2)
				gb2.append(gbB[s]);
			
		}// next s
		
		int nSide = 1;
  		if (nZoneA<0) nSide = -1;

  		// get coordSys of the back of zone 1 or -1, the surface of the beams
  		CoordSys csBeam = el.zone(nSide).coordSys();
  		// get the coordSys of the back of the zone to nail
  		CoordSys csSheet = el.zone(nZoneA).coordSys();

  		Plane planeBeam(csBeam.ptOrg(),csBeam.vecZ());
  		double dTolDistPlaneBeam = U(3);
  		Plane planeSheet(csSheet.ptOrg(),csSheet.vecZ());
  		double dTolDistPlaneSheet = U(3);
  		int bAllowSheetsToMerge = TRUE;
  		double dShrinkDistNailLine = U(5);

	// valid nailareas
		GenBeam gbeams[0];
		gbeams = gb1;
		
		// loop both parameters
		for (int p = 0; p < 2; p++)
		{
  		// calculate the nailing lines
 			LineSeg arSeg[] = NailLine().calculateAllowedNailLineSegments(
     			gbeams, planeBeam, dTolDistPlaneBeam, dShrinkDistBeamAll[p],
      			sh, planeSheet, dTolDistPlaneSheet, dShrinkDistSheetAll[p],
      			bAllowSheetsToMerge, dShrinkDistNailLine ,TRUE);


  		// now add nailing lines
  			for (int n=0; n<arSeg.length(); n++) {
    			Point3d ptStart = arSeg[n].ptStart();
    			Point3d ptEnd = arSeg[n].ptEnd();
    			// make ElemNail tool to be used in the construction of a nailing line
    			int nToolIndex = 0;
    			ElemNail enl(nZoneA, ptStart, ptEnd, dDistAll[p], nToolIndexAll[p]);
    			// add the nailing line to the database
    			NailLine nl; nl.dbCreate(el, enl);
    			nl.setColor(nToolIndexAll[p]);	 // set color of Nailing line
  			}
			gbeams = gb2;
		}// next p
	}// next e	
	
	if (!nDebugMaster)
		eraseInstance();



#End
#BeginThumbnail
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
K"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`__V0``
`



#End
