#Version 8
#BeginDescription
/// Version 2.12   30.03.2010   th@hsbCAD.de
/// Toleranzverhalten verbessert



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 12
#KeyWords 
#BeginContents
/// <summary Lang=de>
///    - erzeugt eine Gehrungsverbindung zwischen zwei Wänden mit einem keilförmigen Stab
///    - die Wände müssen mit offener Ecke gezeichnet werden
///    - das TSL streckt die Wände bei Bedarf um den benötigten Betrag
///    - der Einfügepunkt des TSL's verändert die Geometrie des Keiles und sollte nur entlang der
///      Gehrungslinie verschoben werden
///    - die Tiefe des Keils kann zudem über die Auswahl der begrenzenden Zone verändert werden
///    - Standard-Keilstiele werden in der Farbe 22 (rostbraun), Sonder-Keilstiele in der Farbe 1 (rot)
///      dargestellt
///    - nach der Berechnung wird das TSL durch einen entsprechend gefärbten Ring visualisiert
/// </summary>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 2.12   30.03.2010   th@hsbCAD.de
/// Toleranzverhalten verbessert
/// Version 2.11   14.10.2009   th@hsbCAD.de
/// bugfix sägelinien beim öffnen der zeichnung
/// Version 2.10   16.03.2009   AL
/// Bei Außenecken wird das Vorgabedetail des Grifftaschen-Elementes auf D13 
/// Version 2.9   13.03.2009   th@hsbCAD.de
/// Bei Außenecken wird das Vorgabedetail des Grifftaschen-Elementes aus D14 und das Detail des anderen Elementes
/// auf D15 gesetzt
/// Version 2.8   30.01.2009   AL
///    - Vorgabe-Einstellungen geä.
/// Version 2.7   23.01.2009   th@hsbCAD.de
///    - Ausrichtung Erkersäge korrigiert
/// Version 2.6   21.01.2009   th@hsbCAD.de
///    - Erzeugung des Erkerstiels unterdrückt. Ausgabe beschränkt auf 2D Darstellung
/// Version 2.5   19.01.2009   AL
///    - GT-Länge und Bohrungsoffset geä.
/// Version 2.4   04.12.2008   th@hsbCAD.de
///    - Datenexport Zeitvorgabe
/// Version 2.3  20.11.2008    th@hsbCAD.de
///   - Erkennung Montageplatte verbessert, Sonderstiel Erkennung
/// Version 2.2  29.10.2008   AL
///    - Ausschlußfarbe auf 34
/// Version 2.1  19.06.2008   AL
///    - Wandtyp "F" erweitert
/// Version 2.0  26.05.2008   th@hsbCAD.de
///    - Erkennung Montageplatte auch bei Innenecken
///    - Ansichtspfeil ergänzt
/// Version 1.8  26.05.2008   th@hsbCAD.de
///    - Plattenschnittrichtung korrigiert
///    - Warnmeldung bei Richtungswechsel der Elemente
/// Version 1.7  26.05.2008   th@hsbCAD.de
///    - Vorgabedetail Innenecke AW = xxD14
///    - GT's und Bohrungen werden nur bei vorhandener Konstruktion erzeugt
/// Version 1.6  26.05.2008   th@hsbCAD.de
///    - Momtageplatten nur für Zone -2
/// Version 1.5  26.05.2008   th@hsbCAD.de
///   - LUX-Montageplatte wird erzeugt
/// Version 1.4   26.05.2008   th@hsbCAD.de
///    - Detaildefinition xxD15 wird bei Außenecken von Außenwänden verwendet
/// Version 1.3   05.05.2008   th@hsbCAD.de
///    - Erzeugung von LUX-GT und LUX-Balkenbohrung ergänzt
///    - diese TSL's benötigen die Anlage eines Katalogeintrages mit dem Namen 'Gehrung'
///    - Ausschlußfarbe der Bemassung Stiele = 22
/// Version 1.2   30.06.2006   th@hsbCAD.de
///    - bugFix
/// Version 1.1   29.06.2006   th@hsbCAD.de
///    - Standardformen ergänzt
///    - Sonderstiele werden neben der Elementgruppe auch der Gruppe <Haus>\Keile zugeordnet
///    - Beschriftung Keiltyp in Planansicht ergänzt
/// 
/// Version 1.0   09.06.2006   th@hsbCAD.de
///    - erzeugt eine Gehrungsverbindung zwischen zwei Wänden mit einem keilförmigen Stab
///    - die Wände müssen mit offener Ecke gezeichnet werden
///    - das TSL streckt die Wände bei Bedarf um den benötigten Betrag
///    - der Einfügepunkt des TSL's verändert die Geometrie des Keiles und sollte nur entlang der
///      Gehrungslinie verschoben werden
///    - die Tiefe des Keils kann zudem über die Auswahl der begrenzenden Zone verändert werden
///    - Standard-Keilstiele werden in der Farbe 22 (rostbraun), Sonder-Keilstiele in der Farbe 1 (rot)
///      dargestellt
///    - nach der Berechnung wird das TSL durch einen entsprechend gefärbten Ring visualisiert

// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};
	int nArZone[] = {-1,-2,-3,-4,-5};
	PropInt nZone(0,nArZone,T("|Reference Zone|"));
	nZone.setDescription("Definiert die Referenzzone der Keilposition");
	
	String sArSide[] = {T("Opposite Iconside"), T("Iconside")};
	PropString sSide(1, sArSide,T("|Side|"));
	sSide.setDescription("Definiert die Seite der Bohrung und Grifftasche");
	PropInt nDrills(1,4,T("|Qty Drills|"));	
	PropDouble dOffsetBottom ( 0, U(340), T("|Offset Bottom|"));
	dOffsetBottom.setDescription("Definiert den unteren Absatz von Bohrung und Grifftasche zum Element");	
	PropDouble dDistr( 1, U(678), T("|Module|"));	
	dDistr.setDescription("Definiert den Abstand zwischen den einzelnen Bohrungen und Grifftaschen");	
	PropDouble dOffsetMitre ( 2, U(100), T("|Offset Mitre|"));
	dOffsetBottom.setDescription("Definiert den Abstand der Grifftasche zum Elementanfang");			
	PropDouble dOffsetDrill ( 3, U(100), T("|Offset Drill|"));
	dOffsetBottom.setDescription("Definiert den Abstand der Bohrung zur Stabachse");	
	
	
//	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
	PropString sDimStyle(0,"HSB25",T("Dimstyle"));

	int nColor = 34;

// list of standard wedges
	String sWedgeName[] = {"S","K1", "K2", "K3", "K4", "K5"};
	double dWedgeLength0[] ={0, U(252), U(172), U(184), U(100), U(100)};
	double dWedgeLength1[] ={0, U(252), U(172), U(184), U(100), U(141.4)};
	
	
// on insert
	if (_bOnInsert){
		showDialog();
		PrEntity ssE(T("|Select 2 Element(s)|") , ElementWallSF());
		while (ssE.go())
		{
			_Element.append(ssE.elementSet());
			if (_Element.length() >= 2 || _Element.length()==0)
				break;
		}
		
		if (_Element.length() < 2)
		{
			eraseInstance();
			return;	
		}
		
	// declare standards
		ElementWallSF el[0];
		//Element el[0];
		for (int i = 0; i < _Element.length(); i++)
		{
			//el.append( _Element[i]);
			Element elTmp = _Element[i];
			el.append((ElementWallSF)elTmp);
		}
		CoordSys cs[0];
		Point3d ptOrg[0];
		Vector3d vx[0],vy[0],vz[0];
		double dElWidth[0];
		for (int i = 0; i < el.length(); i++){
			cs.append(el[i].coordSys());
			ptOrg.append(cs[i].ptOrg());
			vx.append(cs[i].vecX());
			vy.append(cs[i].vecY());
			vz.append(cs[i].vecZ());
			dElWidth.append(el[i].dPosZOutlineFront()-el[i].dPosZOutlineBack());
		}
		
	// identify type of connection
		Vector3d vc;
		PLine plC[0];
		int nLeftRight[2]; // -1 = left, 1 = right
		PLine pl0 = el[0].plOutlineWall();
		PLine pl1 = el[1].plOutlineWall();
		Point3d pt0[] = pl0.vertexPoints(TRUE);
		Point3d pt1[] = pl1.vertexPoints(TRUE);
		Point3d ptMid0, ptMid1;
		ptMid0.setToAverage(pl0.vertexPoints(TRUE));
		ptMid1.setToAverage(pl1.vertexPoints(TRUE));
		ptMid0.vis(3);		ptMid1.vis(3);	
	
	//Points on the mid of outline of element on iconside
		Point3d ptMidIcon[2];
		ptMidIcon[0] = pl0.closestPointTo(ptMid0 + vz[0] * 0.5 * el[0].dBeamWidth());
		ptMidIcon[1] = pl1.closestPointTo(ptMid1 + vz[1] * 0.5 * el[1].dBeamWidth());	
		ptMidIcon[0].vis(0);
		ptMidIcon[1].vis(1);
		
		Point3d ptC0[0];// points of 0 on 1
		for (int p = 0; p < pt0.length(); p++)
			if (pl1.isOn(pt0[p]))
				ptC0.append(pt0[p]);
		Point3d ptC1[0];// points of 1 on 0
		for (int p = 0; p < pt1.length(); p++)
			if (pl0.isOn(pt1[p]))
				ptC1.append(pt1[p]);
			
		int nNum0, nNum1;
		nNum0 = ptC0.length();
		nNum1 = ptC1.length();
		
		
		// check if original elements do intersect
		if (nNum0 < 1 && nNum1 < 1)
		{
			reportNotice("\n" + T("Die Wände müssen mit offener Ecke gezeichnet worden sein und sich an einem Punkt der Umrißlinie berühren."));	
			reportNotice("\n" + T("Tool will not be added to the drawing."));
			eraseInstance();
			return;
		}
		
		Vector3d vxC[2];		
					
		// check side element 0	
		if (nNum0 > 0)
		{
			if (vx[0].dotProduct(ptC0[0] - ptMid0) < 0)
				nLeftRight[0] = -1;// is left
			else
				nLeftRight[0] = 1;// is right	
			vxC[0] = vx[0] * nLeftRight[0];	
			vxC[0].vis(ptMid0,0);
		}	
	
		// check side element 1
		if (nNum1 > 0)
		{			
			if (vx[1].dotProduct(ptC1[0] - ptMid1) < 0)
				nLeftRight[1] = -1;// is left
			else
				nLeftRight[1] = 1;// is right	
			vxC[1] = vx[1] * nLeftRight[1];	
			vxC[1].vis(ptMid1,1);	
		}	
	
	// connection on iconside
		int bOnIcon[0];
		if (abs(vz[0].dotProduct(ptC0[0] - ptMidIcon[0])) > U(0.1))
			bOnIcon.append(FALSE);
		else
			bOnIcon.append(TRUE);		
		if (abs(vz[1].dotProduct(ptC0[0] - ptMidIcon[1])) > U(0.1))
			bOnIcon.append(FALSE);
		else
			bOnIcon.append(TRUE);
					
	// Icons on same side
		double dIsoSideOffset = 0;//((el[1].dBeamWidth();
		if (bOnIcon[0] != bOnIcon[1])
			dIsoSideOffset = el[1].dBeamWidth();
			
	// set _Pto
		if (!vx[0].isParallelTo(vx[1]))
		{
			String sCode = el[0].code();
			if (sCode == "A" || sCode == "B" || sCode == "C" || sCode == "F")
				_Pt0 = Line(ptOrg[0], vx[0]).intersect(Plane(ptOrg[1], vz[1]), - dIsoSideOffset);
			else
			{
				if (bOnIcon[0] != bOnIcon[1])
					dIsoSideOffset = dElWidth[1];
				_Pt0 = Line(ptMidIcon[0], vx[0]).intersect(Plane(ptMidIcon[1], vz[1]), - dIsoSideOffset);				
			}
			
		}

	// Mitre vector
		Vector3d vyM = vxC[0] + vxC[1];
		vyM.normalize();

	// interior/exterior connection
		int bIsInterior = FALSE;
		if (vz[0].dotProduct(vyM)<0)
			bIsInterior = TRUE;
			
	// set wallstart end
		Point3d ptRef = _Pt0;
		if (!bIsInterior )
			ptRef = Line(_Pt0, vyM).intersect(Plane(el[0].zone(nZone).ptOrg() - vz[0] * el[0].zone(nZone).dH(), vz[0]),0);	
		Wall wall[0];
		for (int i = 0; i < el.length(); i++)
		{
			Element elTmp = el[i];
			wall.append((Wall)elTmp);
			// project _Pt0 to baseline
			Point3d ptX = ptRef - vz[i] * vz[i].dotProduct(ptRef - wall[i].ptStart());
			ptX.vis(i);
			
			// set wall start/end
			double dStart, dEnd;
			dStart = vxC[i].dotProduct(ptX-wall[i].ptStart());
			dEnd = vxC[i].dotProduct(ptX-wall[i].ptEnd());
			if( dStart>dEnd )
			{
				//reportNotice("\nelement: " + i + " case: 0" + "  dIso:" + dIsoSideOffset + "   1:" + bOnIcon);
				wall[i].setStartEnd(wall[i].ptStart(), ptX);
				
			}
			else
			{
				//reportNotice("\nelement: " + i + " case: 1" +"   dIso:" + dIsoSideOffset + "   1:" + bOnIcon);			
				wall[i].setStartEnd(ptX, wall[i].ptEnd());
			}
				
		}

		// store aome flags in map
		_Map.setInt("IsInterior",bIsInterior);
		_Map.setInt("wallConnectionOnIcon0",bOnIcon[0]);
		_Map.setInt("wallConnectionOnIcon1",bOnIcon[1]);		
		_Map.setInt("connectedSide0",nLeftRight[0]);
		_Map.setInt("connectedSide1",nLeftRight[1]);		
			
		return;
	}// end if oninsert
	

// declare standards
	if (_Element.length() < 2)
	{
		eraseInstance();
		return;
	}		

// flag to force creation of GT and drill
	int bCreateSubs;

// add triggers
	String sTrigger[] = {T("|Swap Elements|"), T("|Insert Drills and Mountingholes|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);
			
// swap elements
// trigger0: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		_Element.swap(0,1);
		int nTmp;
		nTmp = _Map.getInt("wallConnectionOnIcon0");
		_Map.setInt("wallConnectionOnIcon0",_Map.getInt("wallConnectionOnIcon1"));		
		_Map.setInt("wallConnectionOnIcon1",nTmp);			
		nTmp = _Map.getInt("connectedSide0");
		_Map.setInt("connectedSide0",_Map.getInt("connectedSide1"));		
		_Map.setInt("connectedSide1",nTmp);	
		
		// remove all drill and GT tsl's
		Map mapDependencies = _Map.getMap("dependencies");		
		for (int i = 0; i<mapDependencies .length();i++)
		{
			if (mapDependencies.hasEntity("tsl"))
			{
				Entity ent = 	mapDependencies .getEntity(i);
				if(ent.bIsValid())
					ent.dbErase();
				//reportNotice("\nremove "+i);					
			}		
		}	
		_Map.removeAt("dependencies",TRUE);		
		_Map.setInt("drillCreated", FALSE);	
		_Map.setInt("gtCreated", FALSE);	
		bCreateSubs=true;
		
		reportNotice("\n\n\n*******************************************************************************************************************\n" + 
			scriptName() + ": " + "Wichtiger Hinweis" + "\n" + 
			"Durch einen Wechsel der Ausrichtung wird u.U. auch die Lage der Montageplatte verändert." + "\n" + 
			"Diese Veränderung wird NICHT durch dieses TSL kontrolliert sondern erfodert eine manuelle Überprüfung." + "\n" +
			"*******************************************************************************************************************");
	}		
	
// trigger1: insert drills and mountingholes
	if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{
		// remove all drill and GT tsl's
		Map mapDependencies = _Map.getMap("dependencies");		
		for (int i = 0; i<mapDependencies .length();i++)
		{
			if (mapDependencies.hasEntity("tsl"))
			{
				Entity ent = 	mapDependencies.getEntity(i);
				if(ent.bIsValid())
					ent.dbErase();
				reportNotice("\nremove "+i);					
			}		
		}	
		_Map.removeAt("dependencies",TRUE);		
		_Map.setInt("drillCreated", FALSE);	
		_Map.setInt("gtCreated", FALSE);	
		bCreateSubs=true;			
	}
	
		
// declare standards
	ElementWallSF el[0];
	//Element el[0];
	for (int i = 0; i < _Element.length(); i++)
	{
		//el.append( _Element[i]);
		Element elTmp = _Element[i];
		el.append((ElementWallSF)elTmp);
	}
	CoordSys cs[0];
	Point3d ptOrg[0];
	Vector3d vx[0],vy[0],vz[0];
	double dElWidth[0];
	for (int i = 0; i < el.length(); i++){
		cs.append(el[i].coordSys());
		ptOrg.append(cs[i].ptOrg());
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
		dElWidth.append(el[i].dPosZOutlineFront()-el[i].dPosZOutlineBack());
	}	
	
	assignToElementGroup(el[0], false, 0, 'E');
	assignToElementGroup(el[1], false, 0, 'E');	

	
// Display
	Display dp(34);
	dp.dimStyle(sDimStyle);	
	dp.addHideDirection(vz[1]);	
	Display dpPlan(34);
	dpPlan.dimStyle(sDimStyle);
	dpPlan.addViewDirection(vy[0]);
	dpPlan.textHeight(U(30));	
	Display dpModelElem0(34);
	dpModelElem0.dimStyle(sDimStyle);
	dpModelElem0.textHeight(U(30));	
	dpModelElem0.elemZone(el[0],0,'Z');
	dpModelElem0.textHeight(U(30));	
	Display dpPlanElem1(34);
	dpPlanElem1.dimStyle(sDimStyle);
	dpPlanElem1.addViewDirection(vy[0]);
	dpPlanElem1.textHeight(U(30));	
	dpPlanElem1.elemZone(el[1],0,'Z');
	Display dpElement(34);
	dpElement.dimStyle(sDimStyle);
	dpElement.textHeight(U(80));	
	dpElement.addViewDirection(vz[1]);
	dpElement.elemZone(el[1],0,'I');
	dpElement.draw("Erkerstiel montieren", _Pt0, vy[1], vx[1], 1.5,1,_kDevice);
	if (_bOnDebug)
		dp.draw(scriptName(), _Pt0, vx[0], vy[0], 0,0, _kDeviceX);	


// detect side
	int nLeftRight[2]; // -1 = left, 1 = right
	PLine pl0 = el[0].plOutlineWall();
	PLine pl1 = el[1].plOutlineWall();
	Point3d pt0[] = pl0.vertexPoints(TRUE);
	Point3d pt1[] = pl1.vertexPoints(TRUE);
	Point3d ptMid0, ptMid1;
	ptMid0.setToAverage(pl0.vertexPoints(TRUE));
	ptMid1.setToAverage(pl1.vertexPoints(TRUE));
	ptMid0.vis(3);		ptMid1.vis(3);	

// connection vectors
	Vector3d vxC[0];
	vxC.append(vx[0]);
	nLeftRight[0] = 1;
	if (vx[0].dotProduct(_Pt0 - ptMid0)<0)
	{
		vxC[0] = - vx[0];	
		nLeftRight[0]*=-1;
	}
	vxC.append(vx[1]);	
	nLeftRight[1] = 1;	
	if (vx[1].dotProduct(_Pt0 - ptMid1)<0)
	{
		vxC[1] = - vx[1];
		nLeftRight[1]*=-1;
	}		
	vxC[0].vis(ptMid0,0);	
	vxC[1].vis(ptMid1,1);	

// Mitre vector
	Vector3d vyM = vxC[0] + vxC[1];
	vyM.normalize();
	vyM.vis(_Pt0, 3);
	Vector3d vxM =vy[0].crossProduct(vyM);

// interior/exterior connection
	int bIsInterior = FALSE;
	if (vz[0].dotProduct(vyM)<0)
	{	
		bIsInterior = TRUE;
		vxM =-vxM;
	}
	vxM.vis(_Pt0, 1);		

// set details for exterior connection
	String sExteriorWallCodes[] = {"A","B","C","D", "E","F","G","H"};
	if (!bIsInterior)
	{
		for (int e = 0; e<el.length(); e++)
		{
			if (sExteriorWallCodes.find(el[e].code())>-1)
			{
				if (nLeftRight[e]==1 && e==0)
					el[e].setConstrDetailRight(el[e].code()+"D13");
				else if (nLeftRight[e]==1 && e==1)
					el[e].setConstrDetailRight(el[e].code()+"D15");
				else if (nLeftRight[e]==-1 && e==0)
					el[e].setConstrDetailLeft(el[e].code()+"D13");
				else if (nLeftRight[e]==-1 && e==1)
					el[e].setConstrDetailLeft(el[e].code()+"D15");	
			}			
		}	
	}
	// interior connection
	else
	{
		for (int e = 0; e<el.length(); e++)
		{
			if (sExteriorWallCodes.find(el[e].code())>-1)
			{
				if (nLeftRight[e]==TRUE)
					el[e].setConstrDetailRight(el[e].code()+"D14");
				else
					el[e].setConstrDetailLeft(el[e].code()+"D14");	
			}			
		}	
	}
// calc wedge
	Point3d ptZn = el[0].zone(nZone).ptOrg() - vz[0] * el[0].zone(nZone).dH();
	double dWedgeOffset = vz[0].dotProduct(_Pt0 - ptZn);
	Point3d ptWedge[4];
	ptWedge[0] = _Pt0;
	ptWedge[2] = Line(_Pt0, vyM).intersect(Plane(_Pt0, vz[0]),-dWedgeOffset );	
	if (!bIsInterior )
	{
		ptWedge.swap(0,2);		
		ptWedge[1] = Line(ptWedge[0], vz[0]).intersect(Plane(ptWedge[0], vz[0]),dWedgeOffset );			
		ptWedge[3] = Line(ptWedge[0], vz[1]).intersect(Plane(ptWedge[2], vz[1]),0);			
	}	
	else
	{
		ptWedge[1] = Line(ptWedge[0], vz[0]).intersect(Plane(ptWedge[0], vz[0]),-dWedgeOffset );	
		ptWedge[3] = Line(ptWedge[0], vz[1]).intersect(Plane(ptWedge[2], vz[1]),0);		
	}

	
// calc distance of wedge edges
	double dWedgeEdge0 = Vector3d(ptWedge[0] - ptWedge[1]).length();
	double dWedgeEdge1 = Vector3d(ptWedge[0] - ptWedge[3]).length();	

// check if wedge is standard
	int nWedgeType;
		
// display standard orspecial, tolerance 1°
	double dAngle = 180 - vxC[0].angleTo(vxC[1]);
	int bIsStandard;
	if (dAngle < 44 || dAngle > 46)
		nColor = 1;
	else
	{
		nColor = 34;	
		bIsStandard=true;	
	}
	dp.color(nColor);	
	
// query wedgtypes 	
	if (bIsStandard)
		for (int i = 0; i < sWedgeName.length(); i++)
		{
			double dDiff0_0 = abs(dWedgeLength0[i] - dWedgeEdge0);	
			double dDiff1_1 = abs(dWedgeLength1[i] - dWedgeEdge1);		
			double dDiff0_1 = abs(dWedgeLength0[i] - dWedgeEdge1);	
			double dDiff1_0 = abs(dWedgeLength1[i] - dWedgeEdge0);		
			if (dDiff0_0 < U(0.1) && dDiff1_1 < U(0.1) ||
				dDiff0_1 < U(0.1) && dDiff1_0 < U(0.1))	
			{
				nWedgeType= i;
				break;
			}					
		}
	
// wedge in plan view	
	PLine plWedge(vy[0]);
	for (int p = 0; p < ptWedge.length(); p++)
	{
		plWedge.addVertex(ptWedge[p]);
		ptWedge[p].vis(p);
	}
	plWedge.close();
	PlaneProfile ppWedge(plWedge);
	plWedge.vis(1);	

// collect beams and sheets
	Beam bm0[0], bm1[0];
	Sheet sh0[0], sh1[0], sh0_Z0[0], sh1_Z0[0], shAll0[0], shAll1[0];
	bm0 = el[0].beam();
	_Beam.append(bm0);
	bm1 = el[1].beam();	
	_Beam.append(bm1);
	
	shAll0 = el[0].sheet();
	_Sheet.append(shAll0);
	for (int i=0;i<shAll0.length();i++)
	{
		if (shAll0[i].myZoneIndex() == 1)
		{
			sh0_Z0.append(shAll0[i]);
			sh0.append(shAll0[i]);
		}
		else if (shAll0[i].myZoneIndex() == -2)
			sh0.append(shAll0[i]);
	}






	shAll1 = el[1].sheet();
	_Sheet.append(shAll1);
	for (int i=0;i<shAll1.length();i++)
	{
		if (shAll1[i].myZoneIndex() == 1)
		{
			sh1_Z0.append(shAll1[i]);
			sh1.append(shAll1[i]);
		}
		else if (shAll1[i].myZoneIndex() == -2)
			sh1.append(shAll1[i]);
	}	
	
		
	//sh0 = el[0].sheet(1);
	//sh1 = el[1].sheet(1);	
	//sh0_Z0 = sh0;
	//sh1_Z0 = sh1;	
	//sh0.append(el[0].sheet(-2));//GKB
	//sh1.append(el[1].sheet(-2));//GKB

// reset map entry on element deleted
	if (_bOnElementDeleted && bm0.length() == 0)
		_Map.removeAt("wedgeCreated", TRUE);	

	
// no beams display	


	Point3d ptWegdeCen;
	ptWegdeCen.setToAverage(ptWedge);
	if (bm0.length() < 1 || bm1.length() < 1)
	{
		dpPlanElem1.draw(ppWedge, _kDrawFilled);	
		dpPlanElem1.color(255);
		dpPlanElem1.draw(sWedgeName[nWedgeType], ptWegdeCen, vx[0], vz[0], 0, 0,_kDevice);		
	}
	else
	{
		PlaneProfile ppSub = ppWedge;
		ppSub.shrink(U(5));
		ppWedge.subtractProfile(ppSub);
		dpPlanElem1.color(nColor);			
		dpPlanElem1.draw(ppWedge, _kDrawFilled);	
		dpPlanElem1.draw(sWedgeName[nWedgeType], ptWegdeCen, vx[0], vz[0], 0, 0, _kDevice);			
	}	
	//reset color for beam creation
	nColor = 34;						


// sheets		
	Body bdInt (_Pt0, vy[0], vyM, vyM.crossProduct(vy[0]), U(30000),U(1000),U(200), 0,-1,0 );
	bdInt.addPart(Body(_Pt0, vy[0], vz[0], vz[0].crossProduct(vy[0]), U(30000),U(1000),U(200), 0,-1,0 ));
	Point3d ptExtr[0];
	bdInt.vis(3);

	Sheet shInt0[0],shInt1[0];		
	shInt0 = bdInt.filterGenBeamsIntersect(sh0);
	shInt1 = bdInt.filterGenBeamsIntersect(sh1);


	if (_bOnElementConstructed || _bOnDbCreated || bCreateSubs)
	{

	// declare tsl props
		TslInst tslNew;
		Vector3d vUcsX = vx[0];
		Vector3d vUcsY = vy[0];
		Beam bmAr[0];
		Entity entAr[0];
		Point3d ptAr[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		Map mapTsl;

		Vector3d vxCut = vxC[0].crossProduct(vyM).crossProduct(-vyM);
		for (int b = 0; b < shInt0.length(); b++)
		{
			shInt0[b].addToolStatic(Cut(ptWedge[0], vxCut));	
			
			// append LUX-Montageplatte for GKB
			if (shInt0[b].myZoneIndex() == -2)
			{
				entAr.setLength(1);
				entAr[0] = shInt0[b];
				// create tsl
				tslNew.dbCreate("LUX-Montageplatte", vUcsX,vUcsY,bmAr, entAr, ptAr, 
			   		nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
			}
		}	
		for (int b = 0; b < shInt1.length(); b++)
			shInt1[b].addToolStatic(Cut(ptWedge[0], -vxCut));		



	// beams
		bdInt = Body (_Pt0, vy[0], vyM, vyM.crossProduct(vy[0]), U(30000),U(1000),U(100), 0,0,0 );
		Beam bmInt0[0],bmInt1[0];
		bmInt0 = bdInt.filterGenBeamsIntersect(bm0);
		bmInt1 = bdInt.filterGenBeamsIntersect(bm1);

		Body bdBm;
		for (int b = 0; b < bmInt0.length(); b++)
		{
			Body bdTmp = bmInt0[b].envelopeBody();
			if (!bmInt0[b].vecX().isParallelTo(vy[0]))
				bdTmp.transformBy(vxC[0] * U(5));
			//bdTmp.vis(6);
			//reportNotice(TN("added " + b + " vol: " + bdTmp.volume()));
			bdBm.addPart(bdTmp );	
		}
		for (int b = 0; b < bmInt1.length(); b++)
		{
			Body bdTmp =bmInt1[b].realBody();// bmInt1[b].envelopeBody();
			if (!bmInt1[b].vecX().isParallelTo(vy[1]))			
				bdTmp.transformBy(vxC[1] * U(5));	

			CoordSys cs;
			double dX, dY, dZ;
			dX = (bmInt1[b].solidLength()+U(.1))/bmInt1[b].solidLength();
			dY = (bmInt1[b].solidWidth()+U(.1))/bmInt1[b].solidLength();
			dZ = (bmInt1[b].solidHeight()+U(.1))/bmInt1[b].solidLength();
			
			cs.setToAlignCoordSys(bmInt1[b].ptCen(),bmInt1[b].vecX(),bmInt1[b].vecY(),bmInt1[b].vecZ(),
				bmInt1[b].ptCen(),bmInt1[b].vecX()*(1+dX),bmInt1[b].vecY()*(1+dY),bmInt1[b].vecZ()*(1+dZ));
			bdTmp.transformBy(cs);	
			//reportNotice(TN("added " + b + " vol: " + bdTmp.volume()) + " cycle " + insertCycleCount());						
			bdBm.addPart(bdTmp);//bmInt1[b].realBody());	

		}
		
		bdInt.intersectWith(bdBm);
		//bdInt.vis(1);
		ptExtr = bdInt.extremeVertices(vy[0]);		
		
		for (int p = 0; p < ptExtr.length(); p++)
		{
			ptExtr[p] = ptExtr[p] -vx[0] * vx[0].dotProduct(ptExtr[p] - ptWedge[0]) -  vz[0] * vz[0].dotProduct( ptExtr[p] - ptWedge[0]);
			ptExtr[p].vis(p);
		}	

		if (ptExtr.length() > 0)
		{
			double dLength = vy[0].dotProduct(ptExtr[1] - ptExtr[0]);		
				// beam creation			
			if ((_bOnElementConstructed || _bOnDbCreated) && !_Map.getInt("wedgeCreated"))	
			{
				double dWidth = abs(vxC[0].dotProduct(ptWedge[1] - ptWedge[3]));
				double dHeight = abs(vz[0].dotProduct(ptWedge[1] - ptWedge[0]));
				Vector3d vzBm = -vz[0];

				int nCutDir = -1;
				if (!bIsInterior )
				{
					vzBm = vz[0];
					nCutDir = 1;	
				}
				if (_Map.getInt("wallConnectionOnIcon0") != _Map.getInt("wallConnectionOnIcon1"))
					nCutDir *= -1;
					
				//Beam bm;
				//bm.dbCreate(ptWedge[0], vy[0], vzBm, vxC[0], dLength, dHeight , dWidth, 1, 1, 1);
				//bm.setMaterial("BSH11_NH");
				//bm.setSubLabel2("Keil");
				//bm.setColor(nColor);
				//bm.addToolStatic(Cut(ptWedge[0], -vxC[1]));
				//bm.addToolStatic(Cut(ptWedge[2], nCutDir * vz[1]));
				// bm.assignToElementGroup(el[1], TRUE, 0, 'J');
				
				// 
				//if (nWedgeType == 0)
				//{
				//	String sGrName = el[0].elementGroup().namePart(0) + "\\Sonderkeile";
				//	reportNotice("\n" + T("Element") + " " + el[0].number() + " benötigt eine Sonderform des Keilstiels." + "\n" +
				//		"Der Stiel wurde der Gruppe" + " " +  sGrName + " hinzugefügt.");
				//	Group grWedge(sGrName);	
				//	grWedge.addEntity(bm, FALSE);	
				//}
				
				//_Beam.append(bm);
				_Map.setInt("wedgeCreated", TRUE);
			}		
		}//end	if (ptExtr.length() > 0)			
	}
	

// drills and mountingholes_______________

// reference
	int nSide = sArSide.find(sSide,0);
	Point3d ptRef, ptDrRef ;
	Vector3d vzDr = vz[0];
	ptRef =ptOrg[0];
	if (!nSide)
	{	
		ptRef.transformBy(-el[0].vecZ()*el[0].dBeamWidth());
		vzDr *= -1;	
	}
	ptRef = Line(ptRef,el[0].vecX()).intersect(Plane(_Pt0,vxM),0);	
	ptRef = el[0].plOutlineWall().closestPointTo(ptRef);	
	ptRef.transformBy(-vxC[0]*dOffsetMitre);		
	ptDrRef = ptRef- vzDr * dOffsetDrill;			
	ptRef.vis(6);

// filter connecting beam
	PlaneProfile ppDr(CoordSys(ptOrg[0], vx[0], -vz[0], vy[0]));
	Beam bmC[0], bmV[0];
	bmV = (-vxC[0]).filterBeamsPerpendicularSort(bm0);
	Body bdDrInt(ptRef, vy[0], vxC[0], vxC[0].crossProduct(vy[0]), U(30000),U(1000)+dOffsetMitre,U(1000), 0,1,0 );
	bdDrInt.intersectWith(el[0].realBody());	//	bdDrInt.vis(180);	
	for(int i = 0; i<bmV.length() ; i++)	
	{
		// check if beam is fully inside element
		Body bdBm = bmV[i].envelopeBody();
		Body bdInside = bdBm ;
		bdInside.subPart(el[0].realBody());
		if (bdBm.hasIntersection(bdDrInt) && 
			bmC.find(bmV[i])<0 &&
			// && bdInside.volume() <= U(0.1)*U(0.1)*U(0.1) &&
			bmV[i].subLabel2() != "Keil"
			)
		{
			bmC.append(bmV[i]);
			if (ppDr.area() < U(1)*U(1))
				ppDr = bdBm.shadowProfile(Plane(ptOrg[0], vy[0]));
			else
				ppDr.unionWith(bdBm.shadowProfile(Plane(ptOrg[0], vy[0])));
			//bmV[i].realBody().vis(6);
		}
	}

// get distribution
	/*double dDistr;
	if (bmC.length() >0)
	{
		Body bdDistr(bmC[0].ptCen(), bmC[0].vecX(), bmC[0].vecY(), bmC[0].vecZ(), 
			U(30000),bmC[0].dD(bmC[0].vecY()),bmC[0].dD(bmC[0].vecZ()), 0,0,0 );
		bdDistr.intersectWith(el[0].realBody());
		bdDistr.vis(5);
		dDistr = (bdDistr.lengthInDirection(vy[0]) - dOffsetBottom - dOffsetTop) / (nDrills-1);	
		
	}*/

// declare tsl props
	TslInst tsl;			
	Vector3d vxTsl = vxC[0];
	Vector3d vyTsl = vy[0];			
	int nProps_GT[0],nProps_DR[0];
	double dProps_GT[0],dProps_DR[0];
	String sProps_GT[0],sProps_DR[0];	
	Map mapTsl_GT,mapTsl_DR;	
	Beam arBm_GT[0], arBm_DR[0];
	Entity arEnts[0];
	Point3d arPt_GT[1],arPt_DR[1];	

	arEnts.append(el[0]);
	mapTsl_DR.setVector3d("vxT", vxC[0]);
	mapTsl_DR.setVector3d("vyT", vy[0]);	
	mapTsl_DR.setString("catalogEntry", "Gehrung");
	
	Map mapDependencies = _Map.getMap("dependencies");
	
// loop drills
	ppDr.vis(5);
	LineSeg lsDr = ppDr.extentInDir(vxC[0]);
	lsDr.vis(3);
	ptDrRef.transformBy(vxC[0] * (vxC[0].dotProduct(lsDr.ptMid()-ptDrRef) - 0.5 * abs(vxC[0].dotProduct(lsDr.ptEnd()-lsDr.ptStart()))));
	ptDrRef = ptDrRef + vy[0] * dOffsetBottom;
	ptDrRef .vis(3);
	if (!_Map.getInt("drillCreated") && bmC.length()>0)
	{
		for(int i = 0; i < nDrills; i++)
		{
			arPt_DR[0] = ptDrRef;			
			ptDrRef.transformBy(vy[0]*dDistr );
			tsl.dbCreate("LUX-Balkenbohrung", vxTsl,vyTsl,arBm_DR, arEnts,arPt_DR,
						nProps_DR, dProps_DR,sProps_DR, _kModelSpace, mapTsl_DR);	
			mapDependencies.appendEntity("tsl", tsl);							
		}
		_Map.setInt("drillCreated", TRUE);
	}


	// set outmost zone
	int n=1;
	int nOutmostZone;
	if (nSide==0)n*=-1;
	for(int z = 0; z < 6; z++)
		if(el[0].zone((z+1)*n).dH()>0)
			nOutmostZone++;
	nProps_GT.append(nOutmostZone);

// loop GT's
	ptRef = ptRef + vy[0] * dOffsetBottom;
	if (!_Map.getInt("gtCreated") && bmC.length()>0)
	{

		
		
		for(int i = 0; i < nDrills; i++)
		{
			arPt_GT[0] = ptRef;
			
			ptRef.transformBy(vy[0]*dDistr );
			tsl.dbCreate("LUX-GT", vxTsl,vyTsl,arBm_GT, arEnts,arPt_GT,
						nProps_GT, dProps_GT,sProps_GT, _kModelSpace, mapTsl_GT);
			// reset alignment
			if (vxC[0].isCodirectionalTo(vx[0]))
				tsl.setPropString(1, T("Left"));
			else
				tsl.setPropString(1, T("Right"));	
			// reset side
			tsl.setPropString(3, sSide);			
			tsl.setPropDouble(0, U(287));			
			mapDependencies.appendEntity("tsl", tsl);							
		}
		_Map.setInt("gtCreated", TRUE);
	}
	_Map.setMap("dependencies",mapDependencies); 

// display APfeil
	int nArSide[] = {-1,1};
	Point3d ptAPfeil = ptRef + vz[0] * nArSide[nSide] * U(100) + vy[0] * ((nDrills-1)* dDistr);//+
	dpModelElem0.draw(Block("APfeil"), ptAPfeil, vxC[0], vy[0], vxC[0].crossProduct(vy[0]));
	ptAPfeil.vis(3);
	
// sawline for outer walls
	String sCode = el[0].code();
	String sArOuterWallCodes [] = {"A", "B", "C", "D", "E", "F"};
	if (sArOuterWallCodes.find(sCode) >-1)
	{
		Point3d ptSawRef;
		double dSawAngle;
		ElemSaw elSaw;
		int nSawZn;

		if (bIsInterior)
		{
			ptSawRef = Line(ptWedge[0], vyM).intersect(Plane(el[0].zone(1).ptOrg(), vz[0]), el[0].zone(1).dH())	;
			nSawZn = 1;
			dSawAngle = 90-vyM.angleTo(vxC[0]);
		}
		else
		{
			ptSawRef = Line(ptWedge[0], vyM).intersect(Plane(el[0].zone(-2).ptOrg(), vz[0]), -el[0].zone(-2).dH())	;			
			nSawZn = -2;
			dSawAngle = 90 -vyM.angleTo(vxC[0]);
		}
	
		Point3d ptSawExtr[0];
		ptSawExtr = el[0].plEnvelope(ptSawRef).intersectPoints(ptSawRef, vy[0]);	

		if (ptSawExtr.length() > 1)
		{
			double dSawDepth = Vector3d(ptWedge[0] - ptSawRef).length();	
			PLine plSaw(ptSawExtr[0], ptSawExtr[1]);
			plSaw.vis(5);
			
		// side
			int nSawSide[0];
			nSawSide.append(_kLeft)	;
			nSawSide.append(_kRight)	;
			
			
		// swap angle
			if (bIsInterior && nLeftRight[0]==1) 
			{
				dSawAngle*=-1;
				nSawSide.swap(0,1);	
			}
					
		// element 0	
			if (shInt0.length() > 0)
			{
				
				elSaw = ElemSaw (nSawZn, plSaw,dSawDepth ,1, nSawSide[0],1,1);
				elSaw.setAngle(dSawAngle );
				el[0].addTool(elSaw);
			}
		// element 1
			if (shInt1.length() > 0)
			{	
				elSaw = ElemSaw (nSawZn, plSaw,dSawDepth ,1, nSawSide[1],1,1);
				elSaw.setAngle(-dSawAngle );
				el[1].addTool(elSaw);
			}
		}// end   if (ptSawExtr.length() > 1)
	}// end if valid code
	

//Datenexport Zeitvorgabe
	if (el.length()>1 && el[1].bIsValid()) 
	{
		int nQty;
		double dLength;
		for (int b=0;b<_Beam.length();b++)
			if(_Beam[b].subLabel2()=="Keil")
			{
				nQty++;
				dLength += _Beam[b].solidLength();	
			}
		
		//assignToElementGroup(el,TRUE,0,'E');
		Map mapItem;
		mapItem.setDouble("Length",dLength);
		mapItem.setInt("Quantity",nQty);
		ElemItem item(0,"Wedge",_Pt0,el[1].vecX(),mapItem);
		item.setShow(_kNo);
		el[1].addTool(item);
		exportWithElementDxa(el[1]);
	}




















#End
#BeginThumbnail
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
>M-0345*I2C.2BFY-13DTDY-I6NV]2K7`=H4`?__9
`












#End
