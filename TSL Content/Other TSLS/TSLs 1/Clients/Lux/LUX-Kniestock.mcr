#Version 8
#BeginDescription
///  Version 1.29   22.03.2010  AL
///  Farbpalette erweitert

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 29
#KeyWords element;kneewall
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine Kniestockdefinition beim Einfügen oder Neuberechnen.
/// </summary>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>
/// Version 1.28   30.07.2009   th@hsbCAD.de
///    - potentielle GKB Platten werden an die Grenzfläche A gestreckt. Es muss eine Dachfläche mit dem
///      Code A in der gelichen Gruppe vorhanden sein.
/// Version 1.27   16.02.2009   th@hsbCAD.de
///    - Darstellung Stirnplatte korrigiert
/// Version 1.26   23.01.2009   th@hsbCAD.de
///    - Kettenmaß Pfette deaktiviert
/// Version 1.25   23.01.2009   th@hsbCAD.de
///    - Skalierfaktor Bemassung ergänzt
/// Version 1.24   22.01.2009   th@hsbCAD.de
///    - Parameterübergabe Bemassung korrigiert
/// Version 1.23   04.12.2008   th@hsbCAD.de
///    - die Bemassung von Pfetten ist nun objektabhängig
/// Version 1.22   10.06.2008   AL
///    - Farbpalette aktualisiert
/// Version 1.21   07.12.2007   AL
///    - Bei Pfettenbeschriftung der Bemassung Höhe und Breite getauscht. (Z1284+1286)
/// Version 1.20   04.10.2007   AL
///    - aktualisiert MAP gelöscht
/// Version 1.19   31.08.2007   AL
///    - Kniestock-Typ erweitert "DWD (Klinker)"
/// Version 1.18   27.07.2007   th@hsbCAD.de
///    - Boden/Deckel Darstellung ergänzt
/// Version 1.17   05.07.2007   th@hsbCAD.de
///    - Bemassung Pfette korrigiert
/// Version 1.16   05.07.2007   th@hsbCAD.de
///    - Pfettenbemassung: Griffe der Bemassung entfernt. Über Kontextbefehl kann
///      Griffbearbeitung aktiviert werden
///    - bugFix Pfettenkopf-Einfügung
/// Version 1.15   05.07.2007   th@hsbCAD.de
///    - Position Vertikalschnitt um 1m verschoben
///    - Pfettenbemassung
///         * Referenzpunkt auf Pfettenende gesetzt
///         * Beschriftung verbessert
///         * Kettenmaß aktiviert
///         * Pfettenkopf wird nur eingefügt, wenn Überstand je Seite > 60mm
/// Version 1.14   29.04.2007   AL
///    - aktualisiert
/// Version 1.13   02.04.2007   th@hsbCAD.de
///    - Übersetzung
/// Version 1.12   27.03.2007   AL
///    - aktualisiert
/// Version 1.11   27.02.2007   th@hsbCAD.de
///    - automatisches Einfügen des LUX-Vertikalschnittes
///    - Aussparungsbemassung referenziert sich auf Rahmen
///    - Pfettenbemassung ergänzt
/// Version 1.10   21.02.2007   AL
///    - Eig. Detail unten ergänzt.
/// Version 1.9   08.02.2007   th@hsbCAD.de
///    - Beschriftung wird immer angezeigt
///    - Sägelinien berücksichtigen Hobelmaß
///    - Korrektur bei Auswahl 'kein Pfettenkopf'
/// Version 1.8   02.02.2007   th@hsbCAD.de
///     - Darstellung Layout
///     - Bauteilerzeugung erweitert (beta)
/// Version 1.7   08.09.2006   th@hsbCAD.de
///    - Bauteilerzeugung für horizontale Verteilungen ergänzt (beta)
/// Version 1.6   29.08.2006   th@hsbCAD.de
///    - Bezeichungen der Kniestockausführungen vereinheitlicht
/// Version 1.5   29.08.2006   th@hsbCAD.de
///    - weitere Bemassungen ergänzt
///    - Eigenschaften nach Einfügen gesperrt
/// Version 1.4   29.08.2006   th@hsbCAD.de
///    - Sparrenbemassung ergänzt, benötigt das TSL hsbTslDim in der Zeichnung
///    - Farbe der Pfette auf 34 gesetzt
/// Version 1.3   28.08.2006   th@hsbCAD.de
///    - Ausrichtung Verteilungspunkte (Putz) unabhängig von Eingabe
/// Version 1.2   18.08.2006   th@hsbCAD.de
///    - Schürzenüberstände links/rechts/unten ergänzt
///    - Satelliten-TSL LUX-Sägelinie bei Putz integriert
///    - Stammdatenimport aus XML-Datei
/// Version 1.1   17.08.2006   th@hsbCAD.de
///    - Holzschalungen und Pfettenköpfe werden unterstützt
/// Version 1.0   11.08.2006   th@hsbCAD.de
///    - erzeugt Kniestockdefinition beim Einfügen oder Neuberechnen


// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	int nDebug = true;
	String sArCoat[] = {"Putz", "Holz waagerecht", "Holz senkrecht", "Holz diagonal", "Boden / Deckel", "Keilspund", "Rautenschalung", "DWD (Klinker)"};
	String sProfile[] = {"","Fase","","","","Keilspund", "Raute",""};
	double dProfileVisHeight[] = {0,U(135),0,0,0,U(119), U(73),0};
	PropString sCoat(0,sArCoat,T("Aufbau"));
	
	

	String sArColor[] = {T("Armierungsputz"), "S1", "S2", "S3", "S4", "S weiß", "S grün", "S grau", "S blau", "pastellblau", "RAL x", 
		"LD 01 Buche hell","LD 02 Pappel","LD 03 Birke","LD 04 Walnuss","LD 05 Mahagonibraun","LD 06 weiss","LD 07 moosgrün",
		"LD 08 platingrau","LD 09 lichtgrau","LD 10 graphitgrau","LD 11 zinkgelb","LD 12 braunrot", "LD 13 fernblau", "Lärche natur",
		"LL a transparent", "LL b hellbraun", "LL c dunkelbraun", "LL d hellgrau", "LL e dunkelgrau", "keine"};
	
	
	PropString sColKniest(1, sArColor, "Farbe Kniestock");
	PropDouble dZn1(0,U(60), "   " + T("Stärke Zone") + " 1"); 
	PropDouble dZn2(1,U(0), "   " + T("Stärke Zone") + " 2");	
	PropDouble dZn3(2,U(0), "   " + T("Stärke Zone") + " 3");	
	PropDouble dZn4(3,U(0), "   " + T("Stärke Zone") + " 4");	
	double dAllZn[] = {dZn1,dZn2, dZn3, dZn4};
	
	PropDouble dOffsetLeftZn(4, U(0), T("Schürzenüberstand") + " " + T("Links (bei Holz)"));	
	PropDouble dOffsetRightZn(5, U(0), T("Schürzenüberstand") + " " + T("Rechts (bei Holz)"));
	PropDouble dOffsetBot(8, 0, T("Schürzenüberstand") + " " + T("Unten (bei Holz)"));			
	PropDouble dDeckenSplD(6, 0, "Stärke Deckenspanpatten");		
	PropDouble dDBHoehe(7, 0,T("Deckenbalkenhöhe"));	
	
	
	PropDouble dAir(9,0,T("Hinterlüftung Giebel/KN"));	
	
	PropDouble dSparrenH(10, 0, "Sparrenhöhe");
	
			
	String sArPfettenKopf[] = {"kein","Nr.1","Nr.2","Nr.3","Nr.4","Nr.5","Nr.6","a","b","c","d","e"};
	PropString sPfettenKopf(2, sArPfettenKopf, "   Pfettenkopf-Typ");
	int nArColor[] = {255,52,42,30,16,255,82,8,5,150,210,31,32,33,22,21,255,98,253,253,253,52,32,141,32, 32,52,42,8,254, 7};
	PropString sColPlate(3, sArColor, "   " + "Pfettenkopf-Farbe");		
	
	PropDouble dOffsetLeft(12, U(0), "   " + T("Pfettenüberstand") + " " + T("Links (ab Rahmen)" ));	
	PropDouble dOffsetRight(13, U(0),"   " +  T("Pfettenüberstand") + " " + T("Rechts (ab Rahmen)"));	
	PropDouble dPfettenH(11, 0, "   " +  "Pfettenhöhe");
	dPfettenH.setDescription("Ist die Pfettenhöhe = 0, so kann eine vorhandene Pfette gewählt werden. Wird keine Pfette gewählt," +
		"wird der Obergurt der Wand als Pfette angenommen und bei einem von Null abweichenden Wert entsprechend in der Höhe geändert.");
	//PropString sPath (3, "", T("Path"));
		
	String sDetB3[] = {T("O7  8er Untergurt-mit 4cm Inth-Rücksprung AW31,2"),
							T("O7  6er Untergurt-mit 3cm Inth-Rücksprung AW23,2"),
							T("O2  10er Untergurt-mit 5cm Inth-Rücksprung AW23,2"),T("")};
	PropString sDetB(4,sDetB3,T("Detail  unten"));
	//PropString sDimStyle(4,_DimStyles,T("Dimstyle"));	
	PropString sDimStyle(5,"HSB25",T("Dimstyle"));
	
		
// on insert
	if (_bOnInsert){
		String sCurPath = dwgFullName();
		String sDwgName = dwgName();
		sCurPath = sCurPath.left(sCurPath.length() - sDwgName.length()-5);
		String sPath;
		
		// only if parent folder possible
		if (sCurPath.length() > 6)
		{
		// find parent
			int n;
			for (int i = 0; i < sCurPath.length(); i++)
			{
				n = sCurPath.find("\\",i);
				if (n == -1)
					break;
				sPath = sCurPath.left(n);
			}
			//sPath.set(sParPath);
		}
		
	// Map
		Map map;		
		map.readFromXmlFile(sPath + "\\Stammdat.xml");

	// preset values from XML
		sCoat.set(map.getString("KniestockTyp"));	
		dDeckenSplD.set(map.getDouble("UK_KNIEST_OK_DB"));
		dDBHoehe.set(map.getDouble("DECKENBALKENH"));	
		dOffsetBot.set(map.getDouble("SCHUERZENUEBER_U"));
		
		dSparrenH.set(map.getDouble("SPARRENH"));	
		sPfettenKopf.set(map.getString("sPfettenKopf"));
		sColPlate.set(map.getString("sColPlate"));//Pfette	
		sColKniest.set(map.getString("KniestockColor"));	

		int nCoat = sArCoat.find(sCoat);
		if (nCoat>0)
		{
			dAir.set(U(20));
			
			// preset zone thickness
			dZn1.set(U(40));
			if (nCoat == 1 || nCoat == 2 || nCoat == 3)
			{
				dZn2.set(U(40));	
				dZn3.set(U(18));					
			}
			else if (nCoat == 4)
			{
				dZn2.set(U(40));	
				dZn3.set(U(21));					
				dZn4.set(U(21));	
			}				
			else if (nCoat == 5)
			{
				dZn2.set(U(40));	
				dZn3.set(U(33));						
			}		
		}

			
	// the dialog	
		showDialog(T("|_Default|"));

	// control user / database entry
		if (sPfettenKopf == "kein")	
			sPfettenKopf.set(sArPfettenKopf[0]); // set to 'keiner'
					
	// selection of element		
		PrEntity ssEl(T("Select Element"), ElementWallSF());
		Element el[0];
  		if (ssEl.go())
    		el = ssEl.elementSet();
		if (el.length() > 0)
			_Element.append(el[0]);
		else
		{
			eraseInstance();
			return;
		}
			
	// check if this script is already attached to the element
		TslInst tslList[] = el[0].tslInstAttached();
		int bOk = true;
		String sScriptName, sInstName;
		sScriptName = scriptName();
		sScriptName.makeUpper();
		for (int t = 0; t < tslList.length(); t++)
		{
			sInstName = tslList[t].scriptName();
			sInstName.makeUpper();
			if (sInstName == sScriptName)
			bOk = false;
		}// next t
			
		if (!bOk)
		{
			reportNotice("\n*****************************************************************\n" + 
			scriptName() + ": " + T("Incorrect user input.") + "\n" + 
			T("An instance of this tsl is already attached to this element.") + "\n" + 
			T("Tsl will be deleted.") + "\n" +
			"*****************************************************************");
			eraseInstance();
			return;
		}
		
	//standards
		CoordSys cs = el[0].coordSys();;
		Point3d ptOrg = cs.ptOrg();
		Vector3d vx,vy,vz;

		vx=cs.vecX();
		vy=cs.vecY();
		vz=cs.vecZ();	
		
		
	// end already attached
	
		ERoofPlane erp = getERoofPlane();
		_Pt0 = el[0].ptOrg();


	// selection of knewall plate	
		if (dPfettenH == 0)
		{	
			PrEntity ssE(T("Select the kneewall plate") + " " + T("(optional)"), Beam());
			Beam ssBeams[0];
  			if (ssE.go())
    			ssBeams = ssE.beamSet();
			if (ssBeams.length() > 0)
				_Beam.append(ssBeams[0]);
		}
		
	// reread coating type		
		nCoat = sArCoat.find(sCoat);
		
		if (nCoat == 0){
			_PtG.append(getPoint(T("Select left distribution point")));
			_PtG.append(getPoint(T("Select right distribution point")));
		}	
		else// holz coating
		{
			Vector3d vx = el[0].vecX();
			Wall wall;
			wall = (Wall)el[0];
					
			// the outline
			PLine plOL = el[0].plOutlineWall();
			Point3d ptOL[] = plOL.vertexPoints(TRUE);

			// mid 
			Point3d ptMid;
			ptMid.setToAverage(ptOL);
			
			if (dOffsetLeftZn == 0)
			{
				if (vx.dotProduct(wall.ptEnd() - ptMid) < 0)
					wall.setStartEnd(wall.ptStart(), wall.ptEnd() - vx * dAir);	
				else
					wall.setStartEnd(wall.ptStart()- vx * dAir, wall.ptEnd());	
			}
			if (dOffsetRightZn == 0)
			{
				if (vx.dotProduct(wall.ptEnd() - ptMid) < 0)
					wall.setStartEnd(wall.ptStart() + vx * dAir, wall.ptEnd());	
				else
					wall.setStartEnd(wall.ptStart(), wall.ptEnd()+ vx * dAir);	
			}		
		}	
  		_Entity.append(erp);	


		// insert lux-vertikalschnitt
		
		// declare tsl props
		TslInst tsl;
		Vector3d vecUcsX = el[0].vecX();
		Vector3d vecUcsY = el[0].vecY();
		Entity lstEnts[1];
		Beam lstBeams[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];		

		lstEnts[0] = el[0];
		
		lstPoints.append(el[0].ptOrg() + el[0].vecX() * U(1400));
		Point3d ptOL[] =el[0].plOutlineWall().vertexPoints(TRUE);
		ptOL = Line(ptOrg, vx).orderPoints(ptOL);
		// set section 3m right of element
		if (ptOL.length() > 0)
			lstPoints.append(ptOL[ptOL.length()-1] + vx * U(4000));
		else
			lstPoints.append(ptOrg - vx * U(4000));	
			
		String sArView[] = {T("Welt"), T("Element")};
		String sArViewAlways[] = {T("Layout"), T("Modell")};			
		
		lstPropInt.append(134);					// color insulation hatch	

		lstPropString.append(sArView[1]);			
		lstPropString.append(sArViewAlways[1]);		
		lstPropString.append(sDimStyle);	
		
		Map mapSection;
		mapSection.setInt("nViewDir",1);
		tsl.dbCreate("LUX-Vertikalschnitt", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
					lstPropInt, lstPropDouble,lstPropString, _kModelSpace, mapSection);	
		return;	
	}
	
//__________________________________________________________________________________________________________________	


// set readOnly
	int bReadOnly;
	if (_bOnDbCreated || _bOnElementConstructed)
		bReadOnly = TRUE;
	if ( _bOnElementDeleted)
		bReadOnly = FALSE;		
	sCoat.setReadOnly(bReadOnly );
	dZn1.setReadOnly(bReadOnly );
	dZn2.setReadOnly(bReadOnly );
	dZn3.setReadOnly(bReadOnly );
	dZn4.setReadOnly(bReadOnly );
	dOffsetLeftZn.setReadOnly(bReadOnly );
	dOffsetRightZn.setReadOnly(bReadOnly );
	dOffsetBot.setReadOnly(bReadOnly );
	dDeckenSplD.setReadOnly(bReadOnly );
	dDBHoehe.setReadOnly(bReadOnly );
	dAir.setReadOnly(bReadOnly );
	dSparrenH.setReadOnly(bReadOnly );
	sPfettenKopf.setReadOnly(bReadOnly );
	sColPlate.setReadOnly(bReadOnly );
	dOffsetLeft.setReadOnly(bReadOnly );
	dOffsetRight.setReadOnly(bReadOnly );
	dPfettenH.setReadOnly(bReadOnly );



	
// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	
	Element elTmp = _Element[0];
	ElementWallSF el = (ElementWallSF) elTmp;
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();	
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);

	assignToElementGroup(el, TRUE,0, 'E');	


// declare tsl props
		TslInst tsl;
		Vector3d vecUcsX = vx;
		Vector3d vecUcsY = vy;
		Entity lstEnts[0];
		Beam lstBeams[1];
		Point3d lstPoints[1];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		
		
// order grips if existant
	if (_PtG.length() > 1)
		if (vx.dotProduct(_PtG[1] - _PtG[0]) < 0)
			_PtG.swap(0,1);
// declare a little squared pp
	PLine plQ(vz);
	plQ.addVertex(ptOrg);
	plQ.addVertex(ptOrg + vx * U(1));
	plQ.addVertex(ptOrg + vx * U(1) + vy * U(1));
	plQ.addVertex(ptOrg + vy * U(1));	
	plQ.close();	
	PlaneProfile ppQ(plQ);	
	CoordSys csQ;
	
// get erp from entity	
	ERoofPlane erp;
	for (int i=0; i<_Entity.length(); i++) {
		Entity ent= _Entity[i];
		if (ent.bIsKindOf(ERoofPlane()))
  			erp = (ERoofPlane)ent;	
	}
	CoordSys csErp = erp.coordSys();
	Vector3d vxErp,vyErp,vzErp;
	vxErp = csErp.vecX();
	vyErp = csErp.vecY();
	vzErp = csErp.vecZ();			
	Point3d ptOrgErp = csErp.ptOrg();
	PlaneProfile ppErp(erp.plEnvelope());
	
// collect potential parallel roofplane with code A
	Group grErp[] = erp.groups();
	ERoofPlane erpA;
	for (int i=0; i<grErp.length(); i++)
	{
		Entity ents[] = grErp[i].collectEntities(true,ERoofPlane(),_kModelSpace);	
		for (int e=0; e<ents.length(); e++)
		{
			ERoofPlane erpTmp =(ERoofPlane)ents[e];
			PlaneProfile ppInt(erpTmp.plEnvelope());
			ppInt.intersectWith(ppErp);
			// take only parallel and intersecting erps
			if (erpTmp!=erp &&
				erpTmp.coordSys().vecZ().isParallelTo(vzErp) &&
				ppInt.area() > pow(U(10),2) &&
				erpTmp.code().makeUpper()=="A")
			{
				// assuming that this is the one
				erpA = erpTmp;
				erpA.plEnvelope().vis(4);
				break;		
			}
		}
	}
	
// stretch potential GKB sheets to roof intersection
	if (erpA.bIsValid() && (_bOnDbCreated || _bOnElementConstructed || _bOnRecalc))
	{
		Line ln = Plane(erpA.coordSys().ptOrg(), erpA.coordSys().vecZ()).intersect(Plane(el.zone(-3).ptOrg(),vz));
		ln.vis(2);
		Sheet shGkb[] = el.sheet(-2);
		
		LineSeg lsMinMax = el.segmentMinMax();
		// test if this shape intersects with an upper dummy
		PLine pl;
		pl.createRectangle(LineSeg(ptOrg - vx*U(20000)-vy*U(20),ptOrg + vx*U(40000)+vy*U(20)), vx, vy);
		pl.transformBy(vy*abs(vy.dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd())));
		PlaneProfile ppTest(pl);
		ppTest.vis(1);
		
		for (int s=0; s<shGkb.length(); s++)
		{
			PlaneProfile  ppSh=shGkb[s].profShape();
			ppSh.intersectWith(ppTest);
			if (ppSh.area()<pow(U(2),2)) continue;
					
			
			// stretch to nearest
			ppSh=shGkb[s].profShape();
			Point3d pnts[]= ppSh.getGripEdgeMidPoints(); 

			// determine which point is closest to ptNear
			Point3d ptNear = ln.closestPointTo(shGkb[s].ptCenSolid());
			int nInd = -1;
			double dDistMin = 0;
			for (int p=0; p<pnts.length(); p++) 
			{
				Point3d pt = pnts[p];
				pt.vis();
				double dDist = Vector3d(ptNear-pt).length();
				if (p==0 || dDist<dDistMin) 
				{
					dDistMin = dDist;
					nInd = p;
				}
			}
			
			// move a grip point with a vector towards ptNear
			if (nInd>=0) 
				ppSh.moveGripEdgeMidPointAt(nInd, ptNear-pnts[nInd]);
		
			// the sheet will be replaced by the new one 
			Sheet shOld = shGkb[s];
			
			// new sheet
			Sheet shNew;
			shNew.dbCreate(ppSh,shGkb[s].dH(),1);
			shNew.assignToElementGroup(el,true,-2,'Z');
			shNew.setColor(shGkb[s].color());
			shNew.setName(shGkb[s].name());	
			shNew.setMaterial(shGkb[s].material());
			shGkb[s]=shNew;
			shOld.dbErase();			
		}// next sheet		
	}


// ints
	int nCoat = sArCoat.find(sCoat);	
	int nColor = nArColor[sArColor.find(sColPlate)];	
	int nDpColor[] = {128,136,nArColor[sArColor.find(sColKniest)],nArColor[sArColor.find(sColKniest)]};
	int nPfettenKopf = sArPfettenKopf.find(sPfettenKopf);	

// get ExtrProfiles
	// collect list of extrusion profiles
	ExtrProfile epList[] = ExtrProfile().getAllEntries();
	ExtrProfile ep;	
	for (int e=0; e<epList.length(); e++) {
		if (epList[e].entryName() == sProfile[nCoat] && sProfile[nCoat]!="")
		{
			ep = epList[e];	
			break;
		}
	}
	
// lines in roof	
	Line lnRoof = Plane(ptOrg+ vz * el.zone(1).dH() ,vz).intersect(Plane(ptOrgErp, vzErp));//
	Line lnUKRoof = Plane(ptOrg+ vz * el.zone(1).dH() ,vz).intersect(Plane(ptOrgErp - vzErp * (dSparrenH - U(4)), vzErp));//
	// U(4) = hobelmaß
	_PtG = lnUKRoof.projectPoints(_PtG); 	
	
// virtual thickness of zones on nCoat > 0
	double dZoneThick[0];
	Display dpZn[0];
	// loop all thicknesses
	for (int i=0; i<dAllZn.length(); i++)
	{	
		if (dAllZn[i] > 0)
		{
			dZoneThick.append(dAllZn[i]);
			dpZn.append(Display(nDpColor[i]));
			dpZn[i].elemZone(el,i+1,'I');	
			//dpZn[i].showInDispRep("hsbLayout");			
		}
		else
			break;
	}//next i

		
// declare varias for extrusion profiles drawn from map
//	PLine plProfile;
	int bDrawOk = TRUE;
	PLine plSym[0];
	Point3d ptOrgSym;
	Vector3d vxSym, vySym, vzSym;
	
// declare arrays for dim creation
	Point3d ptDimCutoutV[0], ptDimCutoutH[0], ptDimRafterCenter[0];
		
// set wall height
	Wall wall;
	wall = (Wall)el;
	double dHH = wall.baseHeight();
		
// set special details	
//orig 	el.setConstrDetailBottom(el.code() + "O2");
	el.setConstrDetailBottom(el.code() + sDetB.left(4));
	el.setConstrDetailTop(el.code() + "B8");
	
	//... for wooden coatings
	if (nCoat != 0)
	{
		if (dOffsetLeftZn > 0)
			el.setConstrDetailLeft(el.code() + "D7");
		else
			el.setConstrDetailLeft("");
		if (dOffsetRightZn > 0)
			el.setConstrDetailRight(el.code() + "D7");
		else
			el.setConstrDetailRight("");
	}
	//... for putz
	else
	{
		el.setConstrDetailLeft("");
		el.setConstrDetailRight("");
	}

// collect rafters of roofplane
	ToolEnt tent = (ToolEnt)erp;
	Beam bmAll[0], bmRafter[0];
	if (tent.bIsValid()){
		bmAll = tent.beam();	
	}	
	for (int i = 0; i < bmAll.length(); i++)
		if (!bmAll[i].vecX().isPerpendicularTo(vz))
			bmRafter.append(bmAll[i]);

		
// the outline
	PLine plOL = el.plOutlineWall();
	Point3d ptOL[] = plOL.vertexPoints(TRUE);
	ptOL = Line(ptOrg,vx).orderPoints(ptOL);

// mid 
	Point3d ptMid;
	ptMid.setToAverage(ptOL);

	
// element width
	double dElWidth = el.dPosZOutlineFront() - el.dPosZOutlineBack();	
	
// add floorplan shape
	PLine plLeft, plRight;
	plLeft.addVertex(ptOL[0]);
	plLeft.addVertex(ptOL[0] - vx * dOffsetLeft);	
	plLeft.addVertex(ptOL[0] - vx * dOffsetLeft - vz * vz.dotProduct(ptOL[0]-ptOL[1]));		
	plLeft.addVertex(ptOL[1]);
	plLeft.vis(1);

	plRight.addVertex(ptOL[ptOL.length()-1]);
	plRight.addVertex(ptOL[ptOL.length()-1] + vx * dOffsetRight);	
	plRight.addVertex(ptOL[ptOL.length()-1] + vx * dOffsetRight - vz * vz.dotProduct(ptOL[ptOL.length()-1]-ptOL[ptOL.length()-2]));		
	plRight.addVertex(ptOL[ptOL.length()-2]);
	plRight.vis(1);

// frame reference
	Point3d ptRefFrame[0];

// plate dim
	Point3d ptPlateDim[0];
	
// action on insert/elemConstr/debug
	Sheet sh[0];
	Beam bm[0],bmV[0], bmH[0];
	if (_bOnDbCreated || _bOnElementConstructed || nDebug || _bOnRecalc)
	{
		bm = el.beam();
		bmV = vx.filterBeamsPerpendicularSort(bm);
		bmH = (-vy).filterBeamsPerpendicularSort(bm);
		// collect horizontal frame dim points
		for (int i = 0; i < bm.length(); i++)
			if (bm[i].color() != 34 || _Beam.find(bm[i])<0)
				ptRefFrame.append(bm[i].realBody().extremeVertices(vx));	
		ptRefFrame = Line(ptOrg, vx).orderPoints(ptRefFrame);		
	}
	if (_bOnDbCreated || _bOnElementConstructed || nDebug)
	{	


		
		if (bmH.length() > 0)
		{
			// assigning user selected plate
			if (_Beam.length() > 0)
			{
				Beam bmErase = bmH[0];
				bmH[0] = _Beam[0];
				//bmErase.dbErase();
				bmH[0].assignToElementGroup(el,FALSE,0,'Z');
			}	
			
			// use the wall defined plate
			else
			{		
				// adjust plate height
				if (dPfettenH > 0)
				{
					double dTransPlate = 0.5 * (dPfettenH - bmH[0].dD(vy));
					bmH[0].setD(vy, dPfettenH);
					bmH[0].transformBy(-vy * dTransPlate);
					_Beam.setLength(1);
					_Beam[0] = bmH[0];
				}
				
			// set color of top plate
				bmH[0].setColor(34);
					
			
			
			// set tsl props and ents
				if (nPfettenKopf != 0)
				{ 
					lstBeams[0] = bmH[0];
					if (ptRefFrame.length() > 0)
						lstPoints[0] = ptRefFrame[0] - vx * dOffsetLeft;

					else
						lstPoints[0] = ptOL[0] - vx * dOffsetLeft;	
					ptPlateDim.append(lstPoints[0]);
					lstPropString.append(sPfettenKopf);
					lstPropString.append(sColPlate);
			
					// insert pk only if overhang > 60
					if (dOffsetLeft > U(60))
						tsl.dbCreate("LUX-Pfettenkopf", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
							lstPropInt, lstPropDouble,lstPropString );	

					if (ptRefFrame.length() > 0)				
						lstPoints[0] = ptRefFrame[ptRefFrame.length()-1] + vx * dOffsetRight;					
					else
						lstPoints[0] = ptOL[ptOL.length()-1] + vx * dOffsetRight;
					ptPlateDim.append(lstPoints[0]);					
						
					// insert pk only if overhang > 60
					if (dOffsetRight > U(60))
						tsl.dbCreate("LUX-Pfettenkopf", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
							lstPropInt, lstPropDouble,lstPropString );	
					lstPoints.setLength(1);
				}
			}	
			
			// now stretch to plate
			for (int i = 0; i < bmV.length(); i++)
				bmV[i].stretchDynamicTo(bmH[0]);	
										
		}// end if bmH.length() > 0
		//  ----------------START PLATE
		
		// START SAWLINE  -/-/-/-/-/-/-/-/-/-/-/-/
		if (_PtG.length() > 1)
		{
			Point3d ptSaw[0];
		//LEFT
			if (vx.dotProduct(_PtG[0] - ptOL[0])>0)
			{
				ptSaw.append(lnRoof.closestPointTo(_PtG[0]));
				ptSaw.append(_PtG[0]);
			}
			else// limit to element range
				ptSaw.append(_PtG[0] - vx * vx.dotProduct(_PtG[0] - ptOL[0]));
				
		//RIGHT
			if (vx.dotProduct(_PtG[1] - ptOL[ptOL.length()-1])<0)
			{		
				ptSaw.append(_PtG[1]);	
				ptSaw.append(lnRoof.closestPointTo(_PtG[1]));
			}
			else// limit to element range
				ptSaw.append(_PtG[1] - vx * vx.dotProduct(_PtG[1] - ptOL[ptOL.length()-1]));			
							
			for (int p = 0; p < ptSaw.length(); p++)
				ptSaw[p].vis(p);
				
			// set tsl props and ents
			if (ptSaw.length() > 1)
			{
				lstBeams.setLength(0);
				lstEnts.setLength(0);
				lstPoints.setLength(0);
				lstPropInt.setLength(0);
				lstPropDouble.setLength(0);
				lstPropString.setLength(0);				
				
				lstPropInt.append(1);//zone
				lstPropInt.append(1);//Tooling index
				
				lstPropInt.append(_kLeft);//Side
				lstPropInt.append(_kOverShoot);//Overshoot	
				lstPropString.append(T("No"));//	cut sheets		
				lstPoints = ptSaw;												
				lstEnts.append(el);
				
				if (!nDebug)
					tsl.dbCreate("LUX-Sägelinie", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
						lstPropInt, lstPropDouble,lstPropString );	
				else
				{
					PLine plSaw(vz);
					for (int p = 0; p < lstPoints.length();p++)
						plSaw.addVertex(lstPoints[p]);	
					ElemSaw elemSaw(1, plSaw, el.zone(1).dH(), 1, _kLeft, _kTurnAgainstCourse, _kOverShoot);
					el.addTool(elemSaw);
				}
				
				//publish as dim points
				ptDimCutoutV = ptSaw;
				ptDimCutoutH.append(ptSaw);
				if (ptRefFrame.length() > 0)
					ptDimCutoutH.append(ptRefFrame[0]);						
				else
					ptDimCutoutH.append(ptOL[0]);

				ptDimCutoutH[ptDimCutoutH.length()-1].setZ(ptDimCutoutH[0].Z());
				if (ptRefFrame.length() > 0)
					ptDimCutoutH.append(ptRefFrame[ptRefFrame.length() -1]);						
				else
					ptDimCutoutH.append(ptOL[ptOL.length()-1]);				
				ptDimCutoutH[ptDimCutoutH.length()-1].setZ(ptDimCutoutH[0].Z());				
				ptDimCutoutH = Line(ptOrg,vx).orderPoints(ptDimCutoutH);
				
			}// end if ptSaw.length() > 1)
		}	
		// -/-/-/-/-/-/-/-/-/-/-/-/ END SAWLINE  
		
	}// end if (_bOnInsert || _bOnElementConstructed || _bOnDebug)

// collect sheets in zone 1
	sh = el.sheet(1);	
		if (nCoat > 0)
			for (int i = 0; i < sh.length(); i++)
				sh[i].dbErase();	
	

// get pp of sheets
	PlaneProfile pp;
	for (int i = 0; i < sh.length(); i++)
	{
		if (sh[i].bIsKindOf(Sheet()))
		{
			PlaneProfile ppSh = sh[i].profShape();
			ppSh.shrink(U(10));
			if (pp.area() < U(10))
				pp = ppSh;	
			else
				pp.unionWith(ppSh);	
		}
	}
	if (pp.area() > U(100))
		pp.shrink(-U(10));
	//pp.vis(6);
		
			
// get biggest ring
	PLine plPP[0], pl0;
	plPP = pp.allRings();
	double dArea;
	for(int i = 0; i < plPP.length(); i++)
		if (plPP[i].area() > dArea)
		{
			dArea = plPP[i].area();
			pl0 = plPP[i];
		}
		
// createa intersecting pp at top		
	pp = PlaneProfile(pl0);
	LineSeg ls = pp.extentInDir(vx);
	Point3d ptTop[0];
	ptTop.append(ls.ptStart());
	ptTop.append(ls.ptEnd());	
	if (ptTop.length() < 2)
		return;
	if (vy.dotProduct(ptTop[0] - ptTop[1]) < 0) ptTop.swap(0,1);
	ptTop[1] = ptTop[1] - vy * vy.dotProduct(ptTop[1] - ptTop[0]);
	PLine plInt(vz);
	plInt.addVertex(ptTop[0] - vy * U(1));
	plInt.addVertex(ptTop[0] + vy * U(1));
	plInt.addVertex(ptTop[1] + vy * U(1));
	plInt.addVertex(ptTop[1] - vy * U(1));
	plInt.close();
	plInt.vis(3);
	PlaneProfile ppInt(plInt);
	//ppInt.vis(2);		

// max zone dimensions
	double dMaxX[0], dMaxY[0];
	Point3d ptOrgZn[0];
	
// declare subtract pline
	PLine plSub(vz);	
	PlaneProfile ppZn[0]; // the coating profile
	
	if (nCoat == 0 && _PtG.length() > 1)
	{
		
		plSub.addVertex(_PtG[0]);
		plSub.addVertex(_PtG[1]);
		plSub.addVertex(_PtG[1] + vy * U(5000));
		plSub.addVertex(_PtG[0] + vy * U(5000));
		plSub.close();			
		plSub.vis(4);
	}
	
	// holzschalung
	else
	{
		double dAllCoat;
		PlaneProfile ppRafter, ppBrutto;

		// declaration for square pp generation
		PlaneProfile ppTmp();
		double dQX, dQY;
		LineSeg lsExt;		
		
		// loop all coatings
		for (int j = 0; j < dZoneThick.length(); j++)
		{	
			PlaneProfile ppSub;
			dAllCoat += dZoneThick[j];	
			// loop all beams
			for (int i = 0; i < bmRafter.length(); i++)
			{
				// get slice at zone
				ppRafter = bmRafter[i].envelopeBody().getSlice(Plane(ptOrg + vz * dAllCoat,vz));
				ppRafter.transformBy(vy * U(4));// planer offset
				PlaneProfile ppTmp = ppRafter;
				ppTmp.transformBy(vy * bmRafter[i].dD(vy));
				ppRafter.unionWith(ppTmp); 
				if (ppSub.area() < U(10))
					ppSub = ppRafter;
				else
					ppSub.unionWith(ppRafter);
			}//next i
			ppRafter = ppSub;
			
			PLine plEnv=  el.plEnvelope(ptOrg);
			plEnv.transformBy(vz * dAllCoat);
			
			// get vertices and off set to erp
			Point3d ptEnv[] = plEnv.vertexPoints(TRUE);
			ptEnv = Line(ptEnv[0], -vy).orderPoints(ptEnv);
			Line lnErp = Plane(ptOrgErp,vzErp).intersect( Plane(ptEnv[0],vz));
			ppZn.append(PlaneProfile(plEnv));
			plEnv.transformBy(vy * vy.dotProduct(lnErp.ptOrg() - ptEnv[0]));
			ppZn[j].unionWith(PlaneProfile(plEnv));

	// START EXTENSIONS	 *********	
		//LEFT			
			// intersecting pp left
			if (j == dZoneThick.length()-1)	//outmost zone
			{
				dQX = U(10);
				dQY = U(10000);
				csQ.setToAlignCoordSys(ptOrg,vx, vy, vz, ptOL[0] - 0.5 * vx * dQX - 0.5 * vy * dQY, vx * dQX , vy * dQY, vz);
				ppTmp= ppQ;
					ppTmp.transformBy(csQ);
							
				ppTmp.intersectWith(ppZn[j]);

				// shape left
				lsExt = ppTmp.extentInDir(vy);
				Point3d ptExtrL[0]; 
				ptExtrL.append(lsExt.ptStart() - vx * vx.dotProduct(lsExt.ptStart() - ptOL[0]));	 
				ptExtrL.append(lsExt.ptEnd() - vx * vx.dotProduct(lsExt.ptEnd() - ptOL[0]));
				if (vy.dotProduct(ptExtrL[1] - ptExtrL[0]) < 0) ptExtrL.swap(0,1);
					dQX = dOffsetLeftZn;
				dQY = abs(vy.dotProduct(lsExt.ptStart() - lsExt.ptEnd()));				
				csQ.setToAlignCoordSys(ptOrg,vx, vy, vz, ptExtrL[0] - vx * dQX, vx * dQX , vy * dQY, vz);
				ppTmp= ppQ;				
				ppTmp.transformBy(csQ);
				if (dQX > 0)		
					ppZn[j].unionWith(ppTmp);	
				else
					ppZn[j].subtractProfile(ppTmp);
			
			}
			//RIGHT			;	
			// intersecting pp right
			if (j == dZoneThick.length()-1)	//outmost zone
			{	
				dQX = U(10);
				dQY = U(10000);
				csQ.setToAlignCoordSys(ptOrg,vx, vy, vz, ptOL[ptOL.length()-1]- 0.5 * vx * dQX- 0.5 * vy * dQY, vx * dQX , vy * dQY, vz);
				ppTmp= ppQ;
				ppTmp.transformBy(csQ);
				ppTmp.intersectWith(ppZn[j]);
			
			
				// shape right
				lsExt = ppTmp.extentInDir(vy);
				Point3d ptExtrR[0]; 
				ptExtrR.append(lsExt.ptStart() - vx * vx.dotProduct(lsExt.ptStart() - ptOL[ptOL.length()-1]));	 
				ptExtrR.append(lsExt.ptEnd() - vx * vx.dotProduct(lsExt.ptEnd() - ptOL[ptOL.length()-1]));
					if (vy.dotProduct(ptExtrR[1] - ptExtrR[0]) < 0) ptExtrR.swap(0,1);	
					dQX = dOffsetRightZn;	
				dQY = abs(vy.dotProduct(lsExt.ptStart() - lsExt.ptEnd()));				
				csQ.setToAlignCoordSys(ptOrg,vx, vy, vz, ptExtrR[0], vx * dQX , vy * dQY, vz);
				ppTmp= ppQ;				
				ppTmp.transformBy(csQ);			
				if (dQX > 0)		
					ppZn[j].unionWith(ppTmp);	
				else
					ppZn[j].subtractProfile(ppTmp);	
							
			}
			
			//BOTTOM			
			// intersecting pp bottom
			dQX = U(30000);
			dQY = U(10);
			csQ.setToAlignCoordSys(ptOrg,vx, vy, vz, ptMid- 0.5 * (vx * dQX + vy * dQY), vx * dQX , vy * dQY, vz);
			ppTmp= ppQ;
			ppTmp.transformBy(csQ);
			ppTmp.vis(3);
			ppTmp.intersectWith(ppZn[j]);				
				// shape bottom
			lsExt = ppTmp.extentInDir(vy);
			Point3d ptExtrB[0]; 
			ptExtrB.append(lsExt.ptStart() - vy * vy.dotProduct(lsExt.ptStart() - lsExt.ptMid()));	 
			ptExtrB.append(lsExt.ptEnd() - vy * vy.dotProduct(lsExt.ptEnd() - lsExt.ptMid()));	
			dQX = abs(vx.dotProduct(ptExtrB[1] - ptExtrB[0]));
			double dYY = vy.dotProduct(ptExtrB[0] - ptOrg);
			if (j == 2 || j == 3)	//outmost zone
				dQY = -dOffsetBot - dDeckenSplD-dDBHoehe-dYY;	
			else if (j == 0 || j == 1)	//inner 2 zones		
				dQY = - dDeckenSplD-dDBHoehe-dYY;	
			csQ.setToAlignCoordSys(ptOrg,vx, vy, vz, ptExtrB[0], vx * dQX , vy * dQY, vz);
			ppTmp= ppQ;				
			ppTmp.transformBy(csQ);	
			if (dQY < 0)		{
				ppZn[j].unionWith(ppTmp);	
				if (j==2)				
					ppZn[j].vis(1);	
				}
			else{
				ppZn[j].subtractProfile(ppTmp);
				if (j==2)				
					ppZn[j].vis(3);	
				}				
							
	// ********* END EXTENSIONS	 
			
//			}	
			
			// brutto profile
			ppBrutto = ppZn[j];
					
			// subtract profile
			ppZn[j].subtractProfile(ppSub);
			
			//store max XY dim for each zone
			LineSeg lsPPZn = ppZn[j].extentInDir(vx);
			dMaxX.append(abs(vx.dotProduct(lsPPZn.ptStart() - lsPPZn.ptEnd())));
			dMaxY.append(abs(vy.dotProduct(lsPPZn.ptStart() - lsPPZn.ptEnd())));			
			ptOrgZn.append(lsPPZn.ptStart());
			
			ptOrgZn[j].vis(j);
			if (_bOnDebug)reportNotice("\n max Y of zone " + j + ": " +dMaxY[j] );
		}//next j
		
		
	// horizontal top cut and bottom cut for outer zone
		double dOffsetErp = U(10);
		Line lnCut = Plane(ptOrgErp-vzErp *dOffsetErp,vzErp).intersect(Plane(ptOrg + vz * dAllCoat,vz));
		lnCut.vis(222);
		Cut ctErp(Plane(lnCut.ptOrg(),vy),lnCut.ptOrg()-vy * U(10),0);

		CoordSys csRot;
		Plane pnCut(ptOrgZn[ptOrgZn.length()-1], -vy);
		csRot.setToRotation(7,vx,ptOrgZn[ptOrgZn.length()-1]);
		pnCut.transformBy(csRot);
		Cut ctBot(pnCut,ptOrg,0);
		
		
		
	//START Display-------------------------------------------
		Display dpModel(nColor);	
		// loop all virtual zones					
		for (int j = 0; j < dZoneThick.length(); j++)
		{	
			// the constructors
			Body bd, bdCopy;
			if (j == dZoneThick.length()-1 && dProfileVisHeight[nCoat] > 0)
			{
				// extract extreme dimension from pp
				LineSeg lsZone = ppZn[j].extentInDir(vy);
				double dProfHeight = abs(vy.dotProduct(lsZone.ptStart() - lsZone.ptEnd()));
				double dProfLength = abs(vx.dotProduct(lsZone.ptStart() - lsZone.ptEnd()));
				// insertion point for profiles
				Point3d ptRefProfile = lsZone.ptMid() - vz * dZoneThick[j];
				ptRefProfile = ptRefProfile - vy * 0.5 * dProfHeight;
				
				int nNumBoards = dProfHeight / dProfileVisHeight[nCoat] + 0.99;
				Body bdProf;
				//loop all boards
				for (int n = 0; n < nNumBoards; n++)
				{
					// do only for first profile
					if (n==0)
					{
						CoordSys csSym;
						csSym.setToAlignCoordSys(ptOrgSym, vxSym, vySym, vzSym, ptRefProfile ,vy, vz,vx);
					}
					else
					{
						Body bdTmp = bdProf;
						// workaround to avoid strnage cutbehaviour on cutErp * 1.00004
						bdTmp.transformBy(n * vy * dProfileVisHeight[nCoat] * 1.00004);
					}
				}// next n
			}// end if profile transformation for outmost[...]

			// get biggest ring
			PLine plTmp[] = ppZn[j].allRings();
			PLine plZn;
			for (int i = 0; i < plTmp.length(); i++)
				if (plZn.area() < plTmp[i].area())
					plZn = plTmp[i];
							
			// create model display without any profile definition		
			bd = Body (plZn, -vz * dZoneThick[j]);	
			bd.addTool(ctBot,0);
			// draw the zone body
			dpZn[j].draw(bd);


		
		// start zone creation   -z-z-z-z-z-z-z-z--z-z-z-z-z-z-z-z--z-z-z-z-z-z-z-z--z-z-z-z-z-z-z-z- start zone creation
		// loop all coatings
		if ((_bOnElementConstructed || _bOnDbCreated || _bOnRecalc) && j == 0)
		{
			Plane pnRafterBottomFace;
			if (bmRafter.length() > 0)
				pnRafterBottomFace = Plane(bmRafter[0].ptCen() - bmRafter[0].vecD(_ZW) * 0.5 * bmRafter[0].dD(_ZW),bmRafter[0].vecD(_ZW));
			
			
			for (int z = 0; z < dZoneThick.length(); z++)
			{
				//first zone with valid (horizontal) profile
				if (z == 0 && ep.bIsValid())
				{
					Point3d ptRefSub = ptOrgZn[z] + vy * vy.dotProduct(ptOrg - ptOrgZn[z]);
					Beam bmLath;
					// create vertical lath in zone 1
					if (nCoat == 4 && bmRafter.length() > 0)// Boden/deckel
					{
						Point3d ptMaxZ = Line(ptOrgZn[z], vy).intersect(pnRafterBottomFace,0);
						double dShHeight = abs(vy.dotProduct(ptMaxZ  - ptOrgZn[z]));
						Sheet shLath;
						shLath.dbCreate(ptOrgZn[z], vx, vy, vz, dMaxX[z], dShHeight , dZoneThick[z], 1,1,-1 );
						shLath.setColor(nDpColor[z]);
						shLath.setMaterial("Dämmung");
						shLath.assignToElementGroup(el,TRUE, z+1, 'Z');
					}						
					else if (nCoat != 4)
					{
						Beam bmLath;
						bmLath.dbCreate(ptRefSub , vx, vz, vy, dMaxX[z], dZoneThick[z], U(60), 1,-1,1 );
						bmLath.setColor(1);//nDpColor[j]);
						bmLath.assignToElementGroup(el,TRUE, z+1, 'Z');
					}
				}
				//second zone with valid (horizontal) profile
				else if (z == 1 && ep.bIsValid())
				{
					Point3d ptRefSub = ptOrgZn[z];
					Beam bmLath;
					// create horizontal lath's in zone 2
					if (nCoat == 4 && bmRafter.length() > 0)// Boden/deckel
					{
						bmLath.dbCreate(ptRefSub , vx, vz, vy, dMaxX[z], dZoneThick[z], U(60), 1,-1,1 );
						bmLath.setColor(nDpColor[z]);
						bmLath.assignToElementGroup(el,TRUE, z+1, 'Z');	

						bmLath.dbCreate(ptOrgZn[z] + vy * vy.dotProduct(ptOrg - ptOrgZn[z]), vx, vz, vy, dMaxX[z], dZoneThick[z], U(60), 1,-1,1 );
						bmLath.setColor(nDpColor[z]);
						bmLath.assignToElementGroup(el,TRUE, z+1, 'Z');
						
						Point3d ptMaxZ = Line(ptOrgZn[z], vy).intersect(pnRafterBottomFace,0);		
						bmLath.dbCreate(ptMaxZ, vx, vz, vy, dMaxX[z], dZoneThick[z], U(60), 1,-1,-1 );
						bmLath.setColor(nDpColor[z]);
						bmLath.assignToElementGroup(el,TRUE, z+1, 'Z');									
					}						
					else if (nCoat != 4)
					{						
						bmLath.dbCreate(ptRefSub , vx, vz, vy, dMaxX[z], dZoneThick[z], dMaxY[z], 1,-1,1 );
						bmLath.setColor(nDpColor[z]);
						bmLath.assignToElementGroup(el,TRUE, z+1, 'Z');
						bmLath.addToolStatic(ctBot);
					}	
				}
				else if ((z == 3 || z == 2) && nCoat == 4)// third/fourth zone and boden deckel
				{
					Point3d ptRefSub = ptOrgZn[z];
					Sheet shLath;
					shLath.dbCreate(ptRefSub , vy, vx, vz, dMaxY[z], dMaxX[z],dZoneThick[z], 1,1,-1 );
					shLath.setColor(nDpColor[z]);	
					shLath.setMaterial("Boden/Deckel");				
					shLath.assignToElementGroup(el,TRUE, z+1, 'Z');
					shLath.addToolStatic(ctBot);
				}
				// outmots zone with valid profile
				if (z == dZoneThick.length()-1 && dProfileVisHeight[nCoat] > 0 && ep.bIsValid() )
				{
					int nNumBoards = dMaxY[z] / dProfileVisHeight[nCoat]+0.99;
					if (_bOnDebug)reportNotice("\n num of boards of " + z + ": " +nNumBoards  );	
					//loop all boards
					for (int n = 0; n < nNumBoards; n++)
					{
						if (vy.dotProduct(lnCut.ptOrg() - ptOrgZn[z]) > (n -0.5) * dProfileVisHeight[nCoat])
						{			
							Beam bmProf;
							bmProf.dbCreate(ptOrgZn[z] - vy * U(10), vx, -vz, vy, dMaxX[z], U(1), dProfileVisHeight[nCoat], 1,1,1 );
							bmProf.setExtrProfile(ep.entryName());
							bmProf.transformBy(-vz * 0.5 * bmProf.dD(vz) + vy * n * dProfileVisHeight[nCoat]);
							bmProf.setColor(nDpColor[z]);
							bmProf.assignToElementGroup(el,TRUE, z+1, 'Z');
					
							if (n==0)// do only for first profile
							{
								/*CoordSys csRot;
								Plane pnCut(ptOrgZn[j], -vy);
								csRot.setToRotation(7,vx,ptOrgZn[j]);
								pnCut.transformBy(csRot);
								Cut ctBot(pnCut,ptOrg,0);*/
								bmProf.addToolStatic(ctBot);	
							}
							else if(n> nNumBoards-3)// do for last 2 profiles
								bmProf.addToolStatic(ctErp);
						}
					}// next n				
				}
			}//next z		
		}// end if (_bOnElementConstructed || _bOnDbCreated)
		// end zone creation   -z-z-z-z-z-z-z-z--z-z-z-z-z-z-z-z--z-z-z-z-z-z-z-z--z-z-z-z-z-z-z-z-   end zone creation

			
		// get extreme of outer zone body
			if (j == dZoneThick.length()-1)
			{
				Point3d ptExtr[] = bd.extremeVertices(vy);
				dQX = U(50000);
				dQY = U(2000);
				csQ.setToAlignCoordSys(ptOrg,vx, vy, vz, ptExtr[1] - 0.5 * vx * dQX, vx * dQX, vy * dQY, vz);
				ppTmp= ppQ;
				ppTmp.transformBy(csQ);
				ppRafter.subtractProfile(ppTmp);
			}

			// collect dimpoints oninsert and elemConstructed ---------------------------------------------------
			if (j == dZoneThick.length()-1 && (_bOnElementConstructed || _bOnDbCreated || _bOnRecalc))
			{
				
				// zone extremes
				ptDimCutoutH.append(bd.extremeVertices(vx));
				
				PlaneProfile ppDim = ppBrutto;
				ppDim.intersectWith(ppRafter);
				//bd.extractContactFaceInPlane(Plane(ptOrg + vz * dAllCoat, vz),U(1));
				PLine plDim[0];
				plDim = ppDim.allRings();
				for (int r = 0; r < plDim.length(); r++)
				{
					PlaneProfile ppRing(plDim[r]);
					LineSeg lsRing = ppRing.extentInDir(vx);
					ptDimCutoutH.append(lsRing.ptStart());
					ptDimCutoutH.append(lsRing.ptEnd());
					ptDimCutoutV.append(lsRing.ptStart());
					ptDimCutoutV.append(lsRing.ptEnd());
					ptDimRafterCenter.append(lsRing.ptMid());
				}

				ptDimCutoutH = lnCut.projectPoints(ptDimCutoutH);
				ptDimCutoutH = lnCut.orderPoints(ptDimCutoutH);					

				if (ptDimCutoutV.length() > 0)
				{
					Line lnV(ptDimCutoutV[0], vy);
					ptDimCutoutV = lnV.projectPoints(ptDimCutoutV );
					ptDimCutoutV = lnV.orderPoints(ptDimCutoutV);					
				}
													
				if (ptDimRafterCenter.length() > 0)
				{
					ptDimRafterCenter.append(bd.extremeVertices(vx));
					Line lnCen(ptDimRafterCenter[0], vx);
					ptDimRafterCenter= lnCen.projectPoints(ptDimRafterCenter);
					ptDimRafterCenter= lnCen.orderPoints(ptDimRafterCenter);					
				}		
			}// end if collect dimpoints oninsert and ele...------------------------------------------------------------------
		}// next j
		//ppRafter.vis(3);
		//ppBrutto.vis(2);
	}// end holzschalung
	
//add ring to intersecting sheets
	if (_bOnInsert || _bOnElementConstructed || _bOnDbCreated || _bOnDebug)
	{	
		for (int i = 0; i < sh.length(); i++)
		{
			// end sheet
			if (sh[i].dD(vz) > el.zone(1).dH()+U(1) && nCoat == 0)// do only for putz
			{
				PlaneProfile ppCap = sh[i].envelopeBody().getSlice(Plane(sh[i].ptCen(), vx));
				ppCap.vis(5);
				LineSeg lsCap = ppCap.extentInDir(vz);
				Point3d ptCap[0];
				ptCap.append(lsCap.ptStart());
				ptCap.append(lsCap.ptEnd());				
				if (vy.dotProduct(ptCap[0] - ptCap[1]) > 0) ptCap.swap(0,1);
				ptCap[1] = ptCap[1] - vy * vy.dotProduct(ptCap[1] - ptCap[0]);
				ptCap[0].vis(2);
				ptCap[1].vis(1);
				
				double dCapOffset = 0;			
				Vector3d vzCap = vx;
				
				//check if on right side
				if (vx.dotProduct(ptMid-ptCap[0])< 0)
				{
					vzCap = -vx;
					if (vx.dotProduct(ptCap[0] - _PtG[1]) < (el.zone(1).dH() * 0.5))
						dCapOffset = -dSparrenH; 	
				}
				// offset for left side
				else
				{
					if (vx.dotProduct(_PtG[0] - ptCap[0]) < (el.zone(1).dH() * 0.5))
						dCapOffset = -dSparrenH; 	 
				}
	
				vzCap.vis(ptCap[0],i);
				
				// createpline of new cap sheet
				PLine plCap(vzCap);
				Point3d ptCapIns = ptCap[0];
				plCap.addVertex(ptCap[0]);
				plCap.addVertex(ptCap[1]);
				plCap.addVertex(Line(ptCap[1],vy).intersect(Plane(ptOrgErp, vzErp),dCapOffset));
				plCap.addVertex(Line(ptCap[0],vy).intersect(Plane(ptOrgErp, vzErp),dCapOffset));
				plCap.close();
				plCap.vis(1);
				
				// create sheet
				Sheet shCap;
				shCap.dbCreate(ptCapIns , vy, vz, vzCap, U(10), U(10), el.zone(1).dH(),1,-1,0);
				shCap.joinRing(plCap,_kAdd);
				shCap.assignToGroups(sh[i]);
				shCap.setMaterial(sh[i].material());
				shCap.setGrade(sh[i].grade());
				shCap.setColor(sh[i].color());
				shCap.setLabel(sh[i].label());								
				shCap.setSubLabel(sh[i].subLabel());	
				
				sh[i].dbErase();
			}
			// regular
			else
			{
				PlaneProfile ppSh;
				if (sh[i].bIsKindOf(Sheet()))
				{
					ppSh = sh[i].profShape();
					ppSh.intersectWith(ppInt);
					ppSh.vis(i);
				}
				// add
				if (ppSh.area() > U(10))
				{
					Point3d ptAdd[0], ptAddTop[0];
					LineSeg lsSh = ppSh.extentInDir(vx);
					//lsSh.vis(i);
					double dShWidth = abs(vx.dotProduct(lsSh.ptEnd() -lsSh.ptStart()));
					ptAdd.append(lsSh.ptMid() - vx * 0.5 * dShWidth -vz * vz.dotProduct(lsSh.ptMid()-lnRoof.ptOrg()));
					ptAdd.append(lsSh.ptMid() + vx * 0.5 * dShWidth -vz * vz.dotProduct(lsSh.ptMid()-lnRoof.ptOrg()));
					ptAddTop = lnRoof.projectPoints(ptAdd);
					//ptAddTop[1].vis(6);
					//ptAddTop[0].vis(5);
					ptAdd.append(ptAddTop[1]);
					ptAdd.append(ptAddTop[0]);		
					PLine plAdd(vz);
					for (int p = 0; p < ptAdd.length(); p++)	
						plAdd.addVertex(ptAdd[p]);
					plAdd.close();
					plAdd.vis(i);
					sh[i].joinRing(plAdd,_kAdd);
					sh[i].joinRing(plSub,_kSubtract);
				}
			}// end regular sheet	
		}	
	}// end on insert/ onconstructed


// START-----------------------DIM------------------------------------------
	if (_bOnDbCreated || _bOnElementConstructed || _bOnRecalc)
	{
	// erasae dim tsl if existant
		String sEntName;
		sEntName = "tslDimCutoutsH";
		if (_Map.hasEntity(sEntName ))
		{
			Entity ent = 	_Map.getEntity(sEntName );		ent.dbErase();
			_Map.removeAt(sEntName, TRUE);
		}
		sEntName = "tslDimCutoutsV";
		if (_Map.hasEntity(sEntName ))
		{
			Entity ent = 	_Map.getEntity(sEntName );		ent.dbErase();
			_Map.removeAt(sEntName, TRUE);
		}
		sEntName = "tslDimRafterCenter";
		if (_Map.hasEntity(sEntName ))
		{
			Entity ent = 	_Map.getEntity(sEntName );		ent.dbErase();
			_Map.removeAt(sEntName, TRUE);
		}
		sEntName = "tslDimPlate";
		if (_Map.hasEntity(sEntName ))
		{
			Entity ent = 	_Map.getEntity(sEntName );		ent.dbErase();
			_Map.removeAt(sEntName, TRUE);
		}

	// reset lst arrays
		String sArDisplayMode[] = {T("|Parallel|"),T("|Perpendicular|"),T("|None|")};
		
		lstBeams.setLength(0);
		lstEnts.setLength(0);
		lstPoints.setLength(0);
		lstPropInt.setLength(0);
		lstPropDouble.setLength(0);
		lstPropDouble.append(U(10));					// 0	linear scale factor
		
		lstPropString.setLength(0);
		lstPropString.append("HSB25");				// 0	dimstyle
		lstPropString.append(sArDisplayMode[0]);		// 1	DisplayModeDelta
		lstPropString.append(sArDisplayMode[2]);		// 2	DisplayModeChain
		lstPropString.append(sArNY[0]);				// 3	MirrorDim
		lstPropString.append("");						// 4	Alias
		lstPropString.append("");						// 5	TslToDim
		lstPropString.append("");						// 6	AddDims
		lstPropString.append(sArNY[1]);				// 7	DeltaOnTop
		
		lstPropInt.append(92);//color		
		
		
		
	// create dim lines	
		Point3d pt[0];
		// create plate dim
		if (_Beam.length() > 0)
		{
			//lstEnts.append(_Beam[0]);
			pt.append(_Beam[0].ptCen() - 0.5 * vx * _Beam[0].dL());	
			pt.append(ptRefFrame[0]);			
			pt.append(_Beam[0].ptCen() + 0.5 * vx * _Beam[0].dL());			
			pt.append(ptRefFrame[ptRefFrame.length()-1]);			

			lstPoints.setLength(0);
			lstPoints.append(ptRefFrame[ptRefFrame.length()-1] + vx * U(1000));	
			lstPoints[0].setZ(ptDimCutoutH[0].Z() + U(1700));	
			
			lstEnts.append(_Beam[0]);	
			//lstPoints.append(_Beam[0].ptCen() - 0.5 * vx * _Beam[0].dL());
			lstPoints.append(ptRefFrame[0]);			
			//lstPoints.append(_Beam[0].ptCen() + 0.5 * vx * _Beam[0].dL());
			lstPoints.append(ptRefFrame[ptRefFrame.length()-1]);
												
			String sVal;
			sVal.formatUnit(_Beam[0].dD(vz)/10, sDimStyle);
			lstPropString[4] = "Pfette " + sVal;	
			sVal.formatUnit(_Beam[0].dD(vy)/10, sDimStyle);
			lstPropString[4] = lstPropString[4] +"/" + sVal + " " + _Beam[0].material();
			Map map;
			map.setVector3d("vx",vx);	

			for (int i = 0; i < pt.length(); i++)// store all grips in map
				map.setVector3d("v" + i, pt[i] - _PtW);
								
			map.setInt("dimSide_"+_Beam[0].handle(),2); // dim left and right
			tsl.dbCreate("hsbTslDim", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString,_kModelSpace,map );

			tsl.assignToElementGroup(el, TRUE, 0, 'D');
			_Map.setEntity("tslDimPlate",tsl);
			lstEnts.setLength(0);
		}		
		
		
		lstPropString[2] = sArDisplayMode[2];
		
		pt = ptDimCutoutH;
		// cutouts horizontal
		if (pt .length() > 1)
		{
			lstEnts.setLength(0);
			lstPoints.setLength(0);
			lstPoints.append(pt[pt.length()-1] + vx * U(1000) +vy * U(2000));
			lstPoints.append(pt);
			
			
			lstPropString[4] = "Ausschnitte";						
			tsl.dbCreate("hsbTslDim", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString );
			Map map;
			map.setVector3d("vx",vx);
			for (int i = 0; i < pt.length(); i++)// store all grips in map
				map.setVector3d("v" + i, pt[i] - _PtW);
			tsl.setMap(map);	
			tsl.assignToElementGroup(el, TRUE, 0, 'D');
			_Map.setEntity("tslDimCutoutsH", tsl);
		}
		
		// cutouts vertical
		pt = ptDimCutoutV;
		if (pt .length() > 1)
		{
			lstPoints.setLength(0);
			Point3d ptRefDim;
			// set the reference 1m offseted to upper beam
			if (_Beam.length() > 0)
				ptRefDim = _Beam[0].ptCen() + vx * (0.5 * _Beam[0].dL() + U(1000)) -vy * U(1000);
			// set ref to average
			else
			{
				ptRefDim.setToAverage(ptDimCutoutV);
				ptRefDim = ptRefDim - vx * vx.dotProduct(ptRefDim - ptDimCutoutH[ptDimCutoutH.length()-1]) + vx * U(1000) - vy * U(1000);		
			}		
			lstPoints.append(ptRefDim);
			lstPoints.append(pt);
			lstPropString[4] = "Ausschnitte";						
			tsl.dbCreate("hsbTslDim", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString );
			Map map;
			map.setVector3d("vx",vy);
			for (int i = 0; i < pt.length(); i++)// store all grips in map
				map.setVector3d("v" + i, pt[i] - _PtW);
			tsl.setMap(map);	
			tsl.assignToElementGroup(el, TRUE, 0, 'D');
			_Map.setEntity("tslDimCutoutsV", tsl);
		}

		// rafter center
		pt = ptDimRafterCenter;
		if (pt.length() > 1)
		{
			lstPoints.setLength(0);
			lstPoints.append(ptDimCutoutH[ptDimCutoutH.length()-1] + vx * U(1000) +vy * U(2400));								
			lstPoints.append(pt);
			lstPropString[4] = "Achse Sparren";					
			tsl.dbCreate("hsbTslDim", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString );
			Map map;
			map.setVector3d("vx",vx);
			for (int i = 0; i < pt.length(); i++)// store all grips in map
				map.setVector3d("v" + i, pt[i] - _PtW);
			tsl.setMap(map);	
			tsl.assignToElementGroup(el, TRUE, 0, 'D');
			_Map.setEntity("tslDimRafterCenter", tsl);
		}		
	}//END DIM ------------------------------------END DIM -------------------------------------------------------
	
// display
	Display dpD(51);
	dpD.elemZone(el,0,'Z');
	dpD.textHeight(U(40));
	//if (!bReadOnly)
	dpD.draw(scriptName(), (ptOL[0] + ptOL[ptOL.length()-1])/2, _XW, _YW,1,1,_kDeviceX);
		
		

		
	



















#End
#BeginThumbnail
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
@MUQ7`%\<?]<D]O:IO^$LUO'_`!^_^0D_PHHH8TV?_]D_
`


#End
