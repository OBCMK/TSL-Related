#Version 8
#BeginDescription
/// Version 1.3   th@hsbCAD.de   28.07.2010
/// - verfügbare Katalogeinträge nun als Auswahlliste
/// - Auswahl von Kamin / Fenster übersteuert Katalogeintrag des Ausschnitt-TSL's
/// - neue Eigenschaft 'Modus' wechselt zwischen lotrechter oder winkelrechter Auswechslung
/// - die Lage der Wechsel ändert sich in Abhängigkeit

/// Diese TSL berechnet die Lage eines Lüfterziegels von einem Referenzpunkt.
/// Es wird die sichtbare Ziegelbreite und ein zusätzliches Abstandsmaß verwendet.
/// Der Einfügepunkt ist abhängig vom linken(rechten) Abstandsmaß zur Ziegeldurchdringung


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Diese TSL berechnet die Lage eines Lüfterziegels von einem Referenzpunkt.
/// Es wird die sichtbare Ziegelbreite und ein zusätzliches Abstandsmaß verwendet.
/// Der Einfügepunkt ist abhängig vom linken(rechten) Abstandsmaß zur Ziegeldurchdringung
/// </summary>

/// <remark Lang=de>
/// Benötigt das TSL BF-DDE Ausschnitt
/// </remark>

/// History
/// Version 1.3   th@hsbCAD.de   28.07.2010
/// - verfügbare Katalogeinträge nun als Auswahlliste
/// - Auswahl von Kamin / Fenster übersteuert Katalogeintrag des Ausschnitt-TSL's
/// Version 1.2   th@hsbCAD.de   27.07.2010
/// - neue Eigenschaft 'Modus' wechselt zwischen lotrechter oder winkelrechter Auswechslung
/// - die Lage der Wechsel ändert sich in Abhängigkeit
/// Version 1.1   th@hsbCAD.de   24.11.2009
/// - neue Eigenschaft 'Luft Auswechselung'
/// - neue Eigenschaften zur Definition der Sägetiefen. Alle anderen Eigenschaften werden 
///   über den gewählten Katalogeintrag festgelegt
/// - wird ein Referenzbauteil ausgewählt, so wird eine Auswechslung erzeugt
/// Version 1.0   th@hsbCAD.de   24.11.2009
/// initial
// basics and prop
	U(1,"mm");
	double dEps = U(0.01);
	String sArNY[] = {T("|No|"), T("|Yes|") };
		
			
	PropDouble dOffset(0,0, T("|Edge Offset|"));
	PropDouble dOffsetLath(1,U(85), T("|Offset to Lath|"));
	PropDouble dWidth(2,U(237), T("|Visible Tile Width|"));
//	PropDouble dLength(8,U(482), T("|Tile Length|"));
	PropDouble dTileCenterX(3,U(160), T("|Tile Center|") + " X");
//	PropDouble dTileCenterY(6,U(150), T("|Tile Center|") + " Y");
//	PropDouble dDN(7,U(100), T("|Diameter|"));
	PropDouble dOpWidth(4,U(200), T("|Width Opening|"));
	PropDouble dOpLength(5,U(280), T("|Length Opening|"));		

	PropDouble dGapConstruction(9, U(10), "Luft Auswechselung");

	String sArCatalog[0];
	sArCatalog.append(TslInst().getListOfCatalogNames("BF-DDE Ausschnitt"));
	PropString sCatalog(1,sArCatalog, T("|Catalog|") + " " + "BF-DDE Ausschnitt");	
	PropDouble dDepth1(6, U(22), T("Depth") + " " + T("Zone") + "  1");
	PropDouble dDepth3(7, U(18), T("Depth") + " " + T("Zone") + "  3");
	PropDouble dDepth2(8, U(18), T("Depth") + " " + T("Zone") + " -1");
		
	String sArMode[] = {T("|Window|"), T("|Chimney|")};
	PropString sMode(2, sArMode, T("|Mode|"));		
	PropString sShowGrid(0,sArNY, T("|Show Grid|"));		
	
// on insert
	if (_bOnInsert)
	{
		
		if (insertCycleCount()>1) { eraseInstance(); return; }

		// set my properties
		setPropValuesFromCatalog(T("|_LastInserted|"));

		showDialog("---");
		
		Entity ents[0];
		PrEntity ssE(T("|Select referencing lath|"), Beam());
		ssE.addAllowedClass(Sheet());
		if (ssE.go())
			ents = ssE.set(); 
		
		// test if the lath is part of an element
		ElementRoof el;
		for (int e=0;e<ents.length();e++)
		{
			GenBeam gb;
			if (ents[e].bIsKindOf(GenBeam()))
			{
				gb = (GenBeam)ents[e];	
				
				// get the connected element
				Element elTmp = gb.element();
				el = (ElementRoof)elTmp;
				if (el.bIsValid())
				{
					_Element.append(el);
					_Entity.append(gb);
					break;	
				}
			}	
		}
		
		// if is not part of an element we need to know the roofplane
		if (!el.bIsValid())
			_Entity.append(getERoofPlane(T("Select Roofplane")))	;		

		
		ssE =PrEntity("Balken zur Eigenschaftsübertragung der Auswechselung wählen (optional)", Beam());
		if (ssE.go())
			ents = ssE.set(); 
		for (int e=0;e<ents.length();e++)
			if (ents[e].bIsKindOf(Beam()))
				_Beam.append((Beam)ents[e]);

		_Pt0 = getPoint(T("|Pick reference point|"));
		_PtG.append(getPoint(T("|Pick approximate location point|")));
		_Map.setVector3d("vGrip",_PtG[0]-_PtW);
		return;		
	}// end on insert_______________________________________________________________________________________________

	


// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	
	ElementRoof el = (ElementRoof )_Element[0];

	assignToElementGroup(el, TRUE,0, 'E');	

	ERoofPlane erp;
	GenBeam gb;
	TslInst tslDDE;
	for (int e=0;e<_Entity.length();e++)
	{
		Entity ent = _Entity[e];
		if (_Entity[e].bIsKindOf(ERoofPlane()))
		{
			erp = (ERoofPlane)ent;
		}
		else if (_Entity[e].bIsKindOf(GenBeam()))
		{
			gb = (GenBeam)ent;
		}
		else if (_Entity[e].bIsKindOf(TslInst()))
		{
			TslInst tsl =(TslInst)ent;
			if (tsl.scriptName().makeUpper() == "BF-DDE AUSSCHNITT")
				tslDDE=tsl;
		}
	}	

// ints
	int bShowGrid = sArNY.find(sShowGrid);
	sCatalog.setReadOnly(true);	
	int nMode = sArMode.find(sMode);
	
// determine the coordinate system, if no valid element found use the roofplane instead
	Vector3d vx,vy,vz;
	Point3d ptOrg;

	if (el.bIsValid())
	{
		ptOrg =el.ptOrg();
		vx = el.vecX();
		vy = el.vecY();
		vz = el.vecZ();
	}	
	else if (erp.bIsValid())
	{
		ptOrg =erp.coordSys().ptOrg();
		vx = erp.coordSys().vecX();
		vy = erp.coordSys().vecY();
		vz = erp.coordSys().vecZ();
	}	
	else // invalid
	{
		eraseInstance();	
		return;	
	}
	
	if(!gb.bIsValid())// invalid
	{
		eraseInstance();	
		return;	
	}
	
	vx.vis(_Pt0, 1);
	vy.vis(_Pt0, 3);
	vz.vis(_Pt0, 150);

// add triggers
	String sTrigger[] = {T("|Set Reference Side|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// trigger0: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		_Pt0 = getPoint(T("|Pick reference point|"));
	}

// origin moved
	if (_kNameLastChangedProp == "_Pt0")
		_PtG[0] = _PtW + _Map.getVector3d("vGrip");

// grip moved	
	if (_kNameLastChangedProp == "_PtG0")
		_Map.setVector3d("vGrip",_PtG[0]-_PtW);
		
// the reference point
	Point3d ptRef = _Pt0 - vy*(vy.dotProduct(_Pt0-gb.ptCenSolid())+.5*gb.dD(vy));
	double dZ = vz.dotProduct(gb.ptCenSolid()-ptOrg)+.5*gb.dD(vz);
	ptRef = ptRef.projectPoint(Plane(ptOrg,vz),dZ)-vy*dOffsetLath;
	ptRef.vis(2);

// the distribution direction
	Vector3d vxDistr = vx;
	if (vx.dotProduct(_PtG[0]-_Pt0)<0)vxDistr*=-1;
	
// snap approximate grip to grid
	double dCol = (abs(vx.dotProduct(_PtG[0]-_Pt0))-dOffset)/dWidth;
	int nCol = (abs(vx.dotProduct(_PtG[0]-_Pt0))-dOffset)/dWidth+1;	
	Point3d ptIns = ptRef+vxDistr *((nCol-1)*dWidth+dOffset+dTileCenterX);
	ptIns.vis(2);	

// create the insert poly
	PLine plRec;
	plRec.createRectangle(LineSeg(ptIns-vxDistr*dOpWidth/2,ptIns-vy*dOpLength+vxDistr*dOpWidth/2),vx,vy);	
	plRec.vis(1);	


// the projected ones
	PLine plRecProj = plRec;
	if (nMode ==1)
		plRecProj.projectPointsToPlane(Plane(ptOrg,vz),_ZW);
	plRecProj.vis(3);

	PLine plRecProj2 = plRec;
	if (nMode ==1)
		plRecProj2.projectPointsToPlane(Plane(ptOrg-vz*el.dBeamWidth(),vz),_ZW);
	plRecProj2.vis(3);

// grip or origin moved and valid auswechselung found -> move construction to new location	
	if (_kNameLastChangedProp == "_PtG0" || _kNameLastChangedProp == "_Pt0" || _kNameLastChangedProp == T("|Mode|"))
	{
		for (int i=0;i<_Map.length();i++)
			if (_Map.hasMap("Entry"+i))
			{
				Map map = _Map.getMap("Entry"+i);	
				Vector3d vec = map.getVector3d("vecRef");
				Entity ent = map.getEntity("ent");
				Beam bm = (Beam)ent;
				Vector3d vIns = ptIns-bm.ptCenSolid();
				bm.transformBy(vec+vIns);
				
				//if (nMode==1)
				{
					Point3d pt = bm.ptCenSolid()+vz*.5*bm.dD(vz);
					PLine plThis = plRecProj;
					double dGap = dGapConstruction;
					if (i==0)
					{
						dGap = dGapConstruction;
						plThis = plRecProj;
						pt.transformBy(-vy*(.5*bm.dD(vy)+dGapConstruction));
					}
					if (i==1) 
					{
						dGap = -dGapConstruction;
						plThis = plRecProj2;
						pt.transformBy(vy*(.5*bm.dD(vy)+dGapConstruction));
					}					
					Point3d ptNext = plThis.closestPointTo(pt);
					double d = vy.dotProduct(ptNext-pt);
					bm.transformBy(vy * d);					
				}
			}
	}

// test linked beam on creation time
	if (_bOnDbCreated && _Beam.length()>0 && !_Beam[0].vecX().isParallelTo(vz))
	{
		Beam bmNew, bmConstruction[0];
		double dY, dZ;
		dZ = _Beam[0].dD(vz);
		dY = _Beam[0].dD(_Beam[0].vecX().crossProduct(-vz));
			
		double dXVer= dOpLength+2*dGapConstruction;
		double dXHor = dOpWidth+2*dY+2*dGapConstruction;	

		Point3d pt = ptIns.projectPoint(Plane(ptOrg,vz),0)+vy*dGapConstruction;
		pt.vis(3);
		bmNew.dbCreate(pt, vx,vy,vz,dXHor,dY,dZ,0,1,-1);// top
		if (nMode==1)
		{
			Point3d ptNext = plRecProj.closestPointTo(pt);
			double d = vy.dotProduct(ptNext-pt)+dGapConstruction;
			bmNew.transformBy(vy * d);
		}
		
		bmConstruction.append(bmNew);
		
		pt.transformBy(-vy*(dOpLength+2*dGapConstruction));
		bmNew.dbCreate(pt, vx,vy,vz,dXHor,dY,dZ,0,-1,-1);	//bottom	
		
		if (nMode==1)
		{
			Point3d ptNext = plRecProj2.closestPointTo(pt);
			double d = vy.dotProduct(ptNext-pt)-dGapConstruction;
			bmNew.transformBy(vy * d);
		}		
		bmConstruction.append(bmNew);
		
		pt.transformBy(0.5 *(vx*(dOpWidth+2*dGapConstruction)+vy*(dOpLength+2*dGapConstruction)));
		bmNew.dbCreate(pt, vy,-vx,vz,dXVer,dY,dZ,0,-1,-1);	// right
		bmConstruction.append(bmNew);		

		pt.transformBy(-(vx*(dOpWidth+2*dGapConstruction)));		
		bmNew.dbCreate(pt, vy,-vx,vz,dXVer,dY,dZ,0,1,-1);	// left
		bmConstruction.append(bmNew);
		
		// stretch verticals
		bmConstruction[2].stretchDynamicTo(bmConstruction[0]);
		bmConstruction[2].stretchDynamicTo(bmConstruction[1]);				
		bmConstruction[3].stretchDynamicTo(bmConstruction[0]);
		bmConstruction[3].stretchDynamicTo(bmConstruction[1]);	
				
		// assign properties and store in map (for grip movement)
		for (int i=0;i<bmConstruction.length();i++)
		{
			bmConstruction[i].assignToGroups(_Beam[0]);
			bmConstruction[i].setMaterial(_Beam[0].material());
			bmConstruction[i].setGrade(_Beam[0].material());
			bmConstruction[i].setColor(_Beam[0].color());
			bmConstruction[i].setLabel(_Beam[0].label());
			bmConstruction[i].setSubLabel(_Beam[0].subLabel());
			_Beam.append(bmConstruction[i]);
			
			Map map;
			map.setVector3d("vecRef",bmConstruction[i].ptCenSolid()-ptIns);
			map.setEntity("ent", bmConstruction[i]);
			_Map.setMap("Entry"+i, map);
		}	
		
	}
	
	
// test for linked instance
	if (tslDDE.bIsValid())
	{
		dDepth1.setReadOnly(true);
		dDepth2.setReadOnly(true);
		dDepth3.setReadOnly(true);

		if (_kNameLastChangedProp == T("|Mode|"))
			tslDDE.setPropString(3,sMode);
		// update the map
		Map map = tslDDE.map();
		map.setPLine("insertPoly", plRec);
		tslDDE.setMap(map);
	}	
	else
	{
	// declare the tsl props
		TslInst tslNew;
		Vector3d vUcsX = vx;
		Vector3d vUcsY = vy;
		Beam bmAr[0];
		Entity entAr[1];
		Point3d ptAr[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		Map mapTsl;
		String sScriptname = "BF-DDE Ausschnitt";
	
		entAr.append(el);
		mapTsl.setPLine("insertPoly", plRec);
		tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
		if (tslNew.bIsValid())
		{
			tslNew.setPropValuesFromCatalog(sCatalog);
			tslNew.setPropDouble(0,dDepth1);
			tslNew.setPropDouble(1,dDepth2);		
			tslNew.setPropDouble(2,dDepth3);
			tslNew.setPropString(3,sMode);
			_Entity.append(tslNew);		
		}

	}




// Display
	Display dp(8);
	dp.lineType("STRICHLINIE");
	
// show grid
	PLine plGrid(ptRef+vy*dOpLength,ptRef-2*vy*dOpLength);
	plGrid.transformBy(vxDistr *dOffset);
	for(int i=0;i<nCol+1;i++)
	{
		plGrid.vis(7);	
		if (bShowGrid)			
			dp.draw(plGrid);

		plGrid.transformBy(vxDistr *dWidth);		
	}
	
// draw tile
	/*PLine plTile;
	plTile.createRectangle(LineSeg(ptIns-vxDistr*dWidth/2,ptIns-vy*dLength+vxDistr*dWidth/2),vx,vy);	
	dp.color(24);	
	dp.lineType("CONTINUOUS");		
	dp.draw(plTile);
	PLine plCirc;
	plCirc.createCircle(ptIns-vy*dTileCenterY,vz,dDN/2);
	dp.draw(plCirc);	*/


	



// symbol definition
	PLine plSym1(_ZW);
	Point3d plSym1_PT = _PtW + Point3d( U(61.408319), U(-190), 0);
	plSym1.addVertex( plSym1_PT);
	Point3d plSym1_PT0 = plSym1_PT + Point3d( 0, U(220), 0);
	plSym1.addVertex( plSym1_PT0);
	Point3d plSym1_PT1 = plSym1_PT0 + Point3d( U(33.495378), 0, 0);
	plSym1.addVertex( plSym1_PT1);
	Point3d plSym1_PT2 = plSym1_PT1 + Point3d( U(1.4999632), U(1.5105027), 0);
	plSym1.addVertex( plSym1_PT2, 0.41626585);
	Point3d plSym1_PT3 = plSym1_PT2 + Point3d( U(-80.706484), U(155.51209), 0);
	plSym1.addVertex( plSym1_PT3, 0.24032697);
	Point3d plSym1_PT4 = plSym1_PT3 + Point3d( U(-9.2888567), U(2.9774121), 0);
	plSym1.addVertex( plSym1_PT4, 0.15635014);
	Point3d plSym1_PT5 = plSym1_PT4 + Point3d( U(-9.2888567), U(-2.9774121), 0);
	plSym1.addVertex( plSym1_PT5, 0.15635014);
	Point3d plSym1_PT6 = plSym1_PT5 + Point3d( U(-80.706484), U(-155.51209), 0);
	plSym1.addVertex( plSym1_PT6, 0.24032697);
	Point3d plSym1_PT7 = plSym1_PT6 + Point3d( U(1.4999632), U(-1.5105027), 0);
	plSym1.addVertex( plSym1_PT7, 0.41626585);
	Point3d plSym1_PT8 = plSym1_PT7 + Point3d( U(33.495378), 0, 0);
	plSym1.addVertex( plSym1_PT8);
	Point3d plSym1_PT9 = plSym1_PT8 + Point3d( 0, U(-220), 0);
	plSym1.addVertex( plSym1_PT9);
	PLine plSym2(_ZW);
	Point3d plSym2_PT = _PtW + Point3d( U(89.782656), U(30), 0);
	plSym2.addVertex( plSym2_PT);
	Point3d plSym2_PT0 = plSym2_PT + Point3d( U(-1.4922729), U(1.3479422), 0);
	plSym2.addVertex( plSym2_PT0, -0.38477457);
	Point3d plSym2_PT1 = plSym2_PT0 + Point3d( U(-22.106226), U(67.179659), 0);
	plSym2.addVertex( plSym2_PT1, 0.1086012);
	Point3d plSym2_PT2 = plSym2_PT1 + Point3d( U(-2.5819442), U(1.4723992), 0);
	plSym2.addVertex( plSym2_PT2, 0.26509582);
	Point3d plSym2_PT3 = plSym2_PT2 + Point3d( U(-5.8835304), 0, 0);
	plSym2.addVertex( plSym2_PT3);
	Point3d plSym2_PT4 = plSym2_PT3 + Point3d( U(-2.9263379), U(2.3392835), 0);
	plSym2.addVertex( plSym2_PT4, -0.35057194);
	Point3d plSym2_PT5 = plSym2_PT4 + Point3d( U(-32.447562), U(67.046875), 0);
	plSym2.addVertex( plSym2_PT5, 0.11483522);
	Point3d plSym2_PT6 = plSym2_PT5 + Point3d( U(-15.936464), U(7.6138419), 0);
	plSym2.addVertex( plSym2_PT6, 0.22661371);
	Point3d plSym2_PT7 = plSym2_PT6 + Point3d( U(-15.936464), U(-7.6138419), 0);
	plSym2.addVertex( plSym2_PT7, 0.22661371);
	Point3d plSym2_PT8 = plSym2_PT7 + Point3d( U(-32.447562), U(-67.046875), 0);
	plSym2.addVertex( plSym2_PT8, 0.11483522);
	Point3d plSym2_PT9 = plSym2_PT8 + Point3d( U(-2.9263379), U(-2.3392835), 0);
	plSym2.addVertex( plSym2_PT9, -0.35057194);
	Point3d plSym2_PT10 = plSym2_PT9 + Point3d( U(-5.8835304), 0, 0);
	plSym2.addVertex( plSym2_PT10);
	Point3d plSym2_PT11 = plSym2_PT10 + Point3d( U(-2.5819442), U(-1.4723992), 0);
	plSym2.addVertex( plSym2_PT11, 0.26509582);
	Point3d plSym2_PT12 = plSym2_PT11 + Point3d( U(-22.106226), U(-67.179659), 0);
	plSym2.addVertex( plSym2_PT12, 0.1086012);
	Point3d plSym2_PT13 = plSym2_PT12 + Point3d( U(-1.4922729), U(-1.3479422), 0);
	plSym2.addVertex( plSym2_PT13, -0.38477457);

	dp.color(24);	
	dp.lineType("CONTINUOUS");
	CoordSys cs;
	cs.setToAlignCoordSys(_PtW, _XW,_YW,_ZW,ptIns-vy*U(90), vx*.5,vy*.5,vz*.5);
	plSym1.transformBy(cs);
	plSym2.transformBy(cs);
	dp.draw(plSym1);
	dp.draw(plSym2);
	
	
	
	
	
			


#End
#BeginThumbnail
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
L9:C_`,B]<_[R_P#H2UZ;H7_(&M_^!?\`H1KWN'/]Y?I+\X'%F'\->J_4_]E>
`



#End
